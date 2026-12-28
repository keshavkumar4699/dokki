package dev.dokki.platform_android.imaging

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Matrix
import android.media.ExifInterface
import dev.dokki.platform_android.crypto.EnvelopeReader
import dev.dokki.platform_android.crypto.EnvelopeWriter
import dev.dokki.platform_android.crypto.SealedFileInfo
import dev.dokki.platform_android.keystore.KeySession
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.OutputStream
import java.security.MessageDigest
import org.opencv.core.CvType
import org.opencv.core.Mat
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.sqrt

/** The decoder could not make sense of the bytes. */
class UndecodableImageException : Exception("undecodable image")

/** The source exceeds the decode ceiling even at the coarsest subsampling. */
class DecodeTooLargeException(val width: Int, val height: Int, val limit: Long) :
    Exception("${width}x$height exceeds $limit px")

/** The caller cancelled the job between stages. */
class JobCancelledException : Exception("cancelled")

class DecodedImage(val bitmap: Bitmap, val mime: String, val sourceWidth: Int, val sourceHeight: Int)

/**
 * Phase 4 (§17): the native image pipeline. Sealed file → decrypt in
 * native memory → `BitmapFactory` at the smallest sufficient
 * `inSampleSize` → EXIF orientation baked → ops → encode → seal. No
 * full-resolution plaintext ever reaches Dart (§8.4, R2).
 *
 * [memoryCeilingPixels] caps every decode below what the device can hold
 * (two ARGB bitmaps at once), whatever the caller asked for.
 */
class NativeImaging(
    session: KeySession,
    private val memoryCeilingPixels: () -> Long = { Long.MAX_VALUE },
    /** Bytes the phone can spare, for the networks of the backdrop and of reading. */
    private val spareBytes: () -> Long = { Long.MAX_VALUE },
) {
    private val reader = EnvelopeReader(session)
    private val writer = EnvelopeWriter(session)
    private val cutouts = CutoutNet(spareBytes)

    /** What is remembered of pictures goes with the keys. */
    fun forget() = cutouts.forget()

    // ── Inspection ──────────────────────────────────────────────────────────

    class Info(val width: Int, val height: Int, val mime: String)

    /**
     * Dimensions as the pipeline will present them: EXIF orientation is
     * baked into every decode, so a portrait phone photo stored as
     * landscape+rotate-90 reports portrait here too. The version's meta
     * must agree with its pixels (viewer aspect, PDF layout).
     */
    fun inspect(file: File, purpose: Int): Info {
        val plaintext = reader.readAll(file, purpose)
        try {
            return inspectBytes(plaintext)
        } finally {
            plaintext.fill(0)
        }
    }

    fun inspectBytes(plaintext: ByteArray): Info {
        val opts = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(plaintext, 0, plaintext.size, opts)
        if (opts.outWidth <= 0 || opts.outHeight <= 0) throw UndecodableImageException()
        val swap = orientationSwapsAxes(plaintext)
        return Info(
            if (swap) opts.outHeight else opts.outWidth,
            if (swap) opts.outWidth else opts.outHeight,
            opts.outMimeType ?: "application/octet-stream",
        )
    }

    /** EXIF 5–8: the upright image has the stored width and height exchanged. */
    private fun orientationSwapsAxes(plaintext: ByteArray): Boolean = when (exifOrientation(plaintext)) {
        ExifInterface.ORIENTATION_ROTATE_90,
        ExifInterface.ORIENTATION_ROTATE_270,
        ExifInterface.ORIENTATION_TRANSPOSE,
        ExifInterface.ORIENTATION_TRANSVERSE -> true
        else -> false
    }

    // ── Decode ──────────────────────────────────────────────────────────────

    /**
     * Decodes at the coarsest power-of-two subsampling that still yields
     * at least [targetPixels] pixels (or the full image if it is smaller),
     * then keeps halving until the result fits under [maxPixels] and the
     * device ceiling: a 108 MP capture becomes a 27 MP decode, never an
     * OOM (R2). Only a source that cannot be brought under the ceiling at
     * all is refused.
     */
    fun decode(sealed: File, purpose: Int, targetPixels: Long, maxPixels: Long): DecodedImage {
        val plaintext = reader.readAll(sealed, purpose)
        try {
            return decodeBytes(plaintext, targetPixels, maxPixels)
        } finally {
            plaintext.fill(0)
        }
    }

    fun decodeBytes(plaintext: ByteArray, targetPixels: Long, maxPixels: Long): DecodedImage {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(plaintext, 0, plaintext.size, bounds)
        val w = bounds.outWidth
        val h = bounds.outHeight
        if (w <= 0 || h <= 0) throw UndecodableImageException()
        val ceiling = min(maxPixels, memoryCeilingPixels())
        val sample = sampleSizeFor(w, h, targetPixels, ceiling)
            ?: throw DecodeTooLargeException(w, h, ceiling)
        val opts = BitmapFactory.Options().apply {
            inSampleSize = sample
            inPreferredConfig = Bitmap.Config.ARGB_8888
            inMutable = false
        }
        val bitmap = BitmapFactory.decodeByteArray(plaintext, 0, plaintext.size, opts)
            ?: throw UndecodableImageException()
        val upright = bakeOrientation(bitmap, plaintext)
        // Source dimensions as presented (upright), like `inspect`: the
        // export's "upscaled beyond source" check compares against these.
        val swap = orientationSwapsAxes(plaintext)
        return DecodedImage(
            upright,
            bounds.outMimeType ?: "image/jpeg",
            if (swap) h else w,
            if (swap) w else h,
        )
    }

    private fun exifOrientation(bytes: ByteArray): Int = try {
        ExifInterface(ByteArrayInputStream(bytes))
            .getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)
    } catch (e: Exception) {
        ExifInterface.ORIENTATION_NORMAL
    }

    /** Applies the EXIF orientation so every downstream coordinate is upright. */
    private fun bakeOrientation(bitmap: Bitmap, bytes: ByteArray): Bitmap {
        val orientation = exifOrientation(bytes)
        val matrix = Matrix()
        when (orientation) {
            ExifInterface.ORIENTATION_ROTATE_90 -> matrix.postRotate(90f)
            ExifInterface.ORIENTATION_ROTATE_180 -> matrix.postRotate(180f)
            ExifInterface.ORIENTATION_ROTATE_270 -> matrix.postRotate(270f)
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> matrix.preScale(-1f, 1f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> matrix.preScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> { matrix.postRotate(90f); matrix.preScale(-1f, 1f) }
            ExifInterface.ORIENTATION_TRANSVERSE -> { matrix.postRotate(270f); matrix.preScale(-1f, 1f) }
            else -> return bitmap
        }
        val rotated = Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
        if (rotated !== bitmap) bitmap.recycle()
        return rotated
    }

    // ── Process (ImageProcessor.apply / applyChain / preview) ──────────────

    class Processed(val width: Int, val height: Int, val mime: String, val sealed: SealedFileInfo)

    fun process(
        input: File,
        inputPurpose: Int,
        output: File,
        outputPurpose: Int,
        epoch: Int,
        opsJson: String,
        decodeTargetPixels: Long,
        maxDecodedPixels: Long,
        maxEdge: Int,
        preferredMime: String?,
        quality: Int,
        isCancelled: () -> Boolean = { false },
    ): Processed {
        fun checkpoint() {
            if (isCancelled()) throw JobCancelledException()
        }
        checkpoint()
        val decoded = decode(input, inputPurpose, decodeTargetPixels, maxDecodedPixels)
        var bitmap = decoded.bitmap
        try {
            // Cancellation is cooperative and checked between stages
            // (§11.3): after the decode, between ops, before the encode
            // and before the seal — never mid-kernel.
            val ops = ImageOps.parse(opsJson)
            // A backdrop's mask is taken earlier than its colour is painted.
            val places = CutPlaces.of(ops.map(ImageOps::step))
            val masks = HashMap<Int, CutoutMemory.Held>()
            for ((i, op) in ops.withIndex()) {
                checkpoint()
                places[i]?.let { masks[it] = ImageOps.mask(bitmap, ops[it].getJSONObject("spec"), cutouts, ::checkpoint) }
                val mask = masks.remove(i)
                bitmap = if (mask == null) {
                    ImageOps.apply(bitmap, op)
                } else {
                    ImageOps.backdrop(bitmap, mask, op.getJSONObject("spec").getInt("color"))
                }
            }
            checkpoint()
            if (maxEdge > 0) {
                val longest = max(bitmap.width, bitmap.height)
                if (longest > maxEdge) {
                    val scale = maxEdge.toDouble() / longest
                    bitmap = ImageOps.resize(
                        bitmap,
                        (bitmap.width * scale).roundToInt().coerceIn(1, maxEdge),
                        (bitmap.height * scale).roundToInt().coerceIn(1, maxEdge),
                        "stretch",
                        Color.WHITE,
                    )
                }
            }
            val mime = preferredMime ?: decoded.mime
            val encoded = encode(bitmap, mime, quality)
            try {
                checkpoint()
                val sealed = writer.sealTo(output, encoded, epoch, outputPurpose)
                return Processed(bitmap.width, bitmap.height, outputMime(mime), sealed)
            } finally {
                encoded.fill(0)
            }
        } finally {
            bitmap.recycle()
        }
    }

    // ── Encode ──────────────────────────────────────────────────────────────

    fun encode(bitmap: Bitmap, mime: String, quality: Int): ByteArray {
        val out = ByteArrayOutputStream()
        encodeTo(out, bitmap, mime, quality)
        return out.toByteArray()
    }

    fun encodeTo(out: OutputStream, bitmap: Bitmap, mime: String, quality: Int) {
        val ok = when (mime) {
            "image/png" -> bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
            else -> {
                val flat = ImageOps.flatten(bitmap, Color.WHITE)
                try {
                    flat.compress(Bitmap.CompressFormat.JPEG, quality.coerceIn(1, 100), out)
                } finally {
                    if (flat !== bitmap) flat.recycle()
                }
            }
        }
        if (!ok) throw UndecodableImageException()
    }

    fun outputMime(mime: String): String = if (mime == "image/png") "image/png" else "image/jpeg"

    // ── Edge detection (Phase 8, §5.3) ──────────────────────────────────────

    /**
     * Finds the page in a sealed image ([PageFinder.inStill]) and returns
     * its corners normalised to 0..1 — or null when there is none to be
     * sure of (the caller falls back to manual corners). [held] is the
     * outline the scanner was drawing when the shot was taken, normalised
     * too.
     */
    fun detectQuad(sealed: File, purpose: Int, held: FloatArray? = null): FloatArray? {
        val decoded = decode(sealed, purpose, DETECT_MAX_EDGE * DETECT_MAX_EDGE * 3L / 4, 4 * 1024 * 1024L)
        // Corners are normalised, so the scale never leaves this method.
        val bitmap = fitWithin(decoded.bitmap, DETECT_MAX_EDGE)
        try {
            val w = bitmap.width
            val h = bitmap.height
            val src = IntArray(w * h)
            bitmap.getPixels(src, 0, w, 0, 0, w, h)
            val quad = PageFinder.inStill(src, w, h, held?.let { q -> FloatArray(8) { q[it] * (if (it % 2 == 0) w else h) } })
                ?: return null
            return FloatArray(8) { (quad[it] / (if (it % 2 == 0) w else h)).coerceIn(0f, 1f) }
        } finally {
            bitmap.recycle()
        }
    }

    // ── Reading (2026-12-28) ────────────────────────────────────────────────

    /**
     * What is printed on the paper in a sealed picture ([TextReader]). The
     * corners are shares of the picture, so the scale it was read at never
     * leaves this method. Nothing is kept: what was read is as private as
     * the paper.
     */
    fun read(sealed: File, purpose: Int, isCancelled: () -> Boolean = { false }): List<ReadLine> {
        fun checkpoint() {
            if (isCancelled()) throw JobCancelledException()
        }
        checkpoint()
        // The same library finds the page in the scanner; without it, nothing is read.
        if (!DocDetector.available()) return emptyList()
        // Reading starts by itself: it must not be what makes the phone close apps.
        if (spareBytes() < READ_BYTES) throw OutOfMemoryError("reading a paper")
        val picture = bgr(decode(sealed, purpose, READ_PIXELS, READ_MAX_PIXELS).bitmap)
        try {
            checkpoint()
            return TextReader.read(picture, ::checkpoint)
        } finally {
            picture.release()
        }
    }

    /** [bitmap] for OpenCV, copied in bands so a large page never lies on the Java heap; the bitmap is gone after. */
    private fun bgr(bitmap: Bitmap): Mat {
        val w = bitmap.width
        val h = bitmap.height
        val mat = Mat(h, w, CvType.CV_8UC3)
        try {
            val argb = IntArray(w * min(h, BAND))
            val bytes = ByteArray(argb.size * 3)
            for (top in 0 until h step BAND) {
                val rows = min(BAND, h - top)
                bitmap.getPixels(argb, 0, w, 0, top, w, rows)
                var to = 0
                for (i in 0 until w * rows) {
                    val c = argb[i]
                    bytes[to++] = c.toByte()
                    bytes[to++] = (c shr 8).toByte()
                    bytes[to++] = (c shr 16).toByte()
                }
                mat.put(top, 0, bytes, 0, to)
            }
            return mat
        } finally {
            bitmap.recycle()
        }
    }

    private fun fitWithin(bitmap: Bitmap, maxEdge: Int): Bitmap {
        val longest = max(bitmap.width, bitmap.height)
        if (longest <= maxEdge) return bitmap
        val scale = maxEdge.toDouble() / longest
        val scaled = Bitmap.createScaledBitmap(
            bitmap,
            (bitmap.width * scale).roundToInt().coerceAtLeast(1),
            (bitmap.height * scale).roundToInt().coerceAtLeast(1),
            true,
        )
        if (scaled !== bitmap) bitmap.recycle()
        return scaled
    }

    // ── Export rasters (RasterEngine) ───────────────────────────────────────

    class Raster(val bitmap: Bitmap, val sourceWidth: Int, val sourceHeight: Int, val background: Int) {
        /**
         * The last probe's bytes, when small enough to keep: the size
         * solver's final `encode` is always at a quality it just measured,
         * so handing those bytes back saves one full pass over the bitmap.
         * Probes bigger than [MAX_CACHED_PROBE] stay encode-to-count.
         */
        @Volatile
        var lastProbe: Probe? = null
    }

    class Probe(val mime: String, val quality: Int, val bytes: ByteArray)

    fun prepareRaster(
        input: File,
        purpose: Int,
        width: Int?,
        height: Int?,
        fit: String,
        grayscale: Boolean,
        bw: Boolean,
        background: Int?,
        maxDecodedPixels: Long,
        patches: List<Patch> = emptyList(),
    ): Raster {
        // Decode no more than needed: the plan's target (if any) times a
        // small margin so resampling has real pixels to work from.
        val target = if (width != null && height != null) {
            width.toLong() * height.toLong() * 4
        } else if (width != null) {
            width.toLong() * width.toLong() * 4
        } else if (height != null) {
            height.toLong() * height.toLong() * 4
        } else {
            maxDecodedPixels
        }
        val decoded = decode(input, purpose, min(target, maxDecodedPixels), maxDecodedPixels)
        var bitmap = decoded.bitmap
        if (width != null || height != null) {
            bitmap = ImageOps.resize(bitmap, width, height, fit, background ?: Color.WHITE)
        }
        bitmap = Patch.lay(patches, coloured(bitmap, grayscale, bw), background ?: Color.WHITE)
        return Raster(bitmap, decoded.sourceWidth, decoded.sourceHeight, background ?: Color.WHITE)
    }

    private fun coloured(bitmap: Bitmap, grayscale: Boolean, bw: Boolean): Bitmap = when {
        bw -> ImageOps.filter(bitmap, "bw")
        grayscale -> ImageOps.filter(bitmap, "grayscale")
        else -> bitmap
    }

    /** A picture on a sheet and its place there, in the sheet's pixels. */
    class SheetCell(
        val input: File,
        val purpose: Int,
        val left: Int,
        val top: Int,
        val right: Int,
        val bottom: Int,
        val fit: String,
    )

    /**
     * Several pictures put together on one of [width] × [height]: an ID's
     * two sides, a photo with the signature under it. They are decoded one
     * after the other, each no larger than its place needs. A phone that
     * cannot hold a sheet of that size gets a smaller one rather than none.
     */
    fun prepareSheet(
        width: Int,
        height: Int,
        cells: List<SheetCell>,
        grayscale: Boolean,
        bw: Boolean,
        background: Int?,
        maxDecodedPixels: Long,
        patches: List<Patch> = emptyList(),
    ): Raster {
        val factor = fitFactor(width.toLong() * height, min(maxDecodedPixels, memoryCeilingPixels()))
        fun at(px: Int): Int = (px * factor).roundToInt()
        val paper = background ?: Color.WHITE
        val sheet = Bitmap.createBitmap(
            at(width).coerceAtLeast(1),
            at(height).coerceAtLeast(1),
            Bitmap.Config.ARGB_8888,
        )
        sheet.eraseColor(paper)
        val canvas = Canvas(sheet)
        for (cell in cells) {
            val w = (at(cell.right) - at(cell.left)).coerceAtLeast(1)
            val h = (at(cell.bottom) - at(cell.top)).coerceAtLeast(1)
            val decoded = decode(cell.input, cell.purpose, min(w.toLong() * h * 4, maxDecodedPixels), maxDecodedPixels)
            val fitted = ImageOps.resize(decoded.bitmap, w, h, cell.fit, paper)
            canvas.drawBitmap(
                fitted,
                (at(cell.left) + (w - fitted.width) / 2).toFloat(),
                (at(cell.top) + (h - fitted.height) / 2).toFloat(),
                null,
            )
            fitted.recycle()
        }
        // Painted over in full: nothing on it is see-through any more.
        sheet.setHasAlpha(false)
        return Raster(Patch.lay(patches, coloured(sheet, grayscale, bw), paper), width, height, paper)
    }

    /**
     * Encode-to-count: bytes the encoder would produce. A bounded probe is
     * kept on the raster for [encodeRaster] to reuse; a huge one is only
     * counted, never held.
     */
    fun measure(raster: Raster, mime: String, quality: Int): Long {
        val q = if (mime == "image/png") 100 else quality.coerceIn(1, 100)
        raster.lastProbe?.let { if (it.mime == mime && it.quality == q) return it.bytes.size.toLong() }
        val keeper = KeepingOutputStream(MAX_CACHED_PROBE)
        encodeTo(keeper, raster.bitmap, mime, quality)
        raster.lastProbe = keeper.bytes()?.let { Probe(mime, q, it) }
        return keeper.count
    }

    /** The final bytes at [quality]: the cached probe when it matches, else a fresh encode. */
    fun encodeRaster(raster: Raster, mime: String, quality: Int): ByteArray {
        val q = if (mime == "image/png") 100 else quality.coerceIn(1, 100)
        raster.lastProbe?.let { if (it.mime == mime && it.quality == q) return it.bytes }
        return encode(raster.bitmap, mime, quality)
    }

    fun downscale(raster: Raster, factor: Double): Raster {
        val w = (raster.bitmap.width * factor).roundToInt().coerceIn(1, raster.bitmap.width)
        val h = (raster.bitmap.height * factor).roundToInt().coerceIn(1, raster.bitmap.height)
        val scaled = Bitmap.createScaledBitmap(raster.bitmap, w, h, true)
        return Raster(scaled, raster.sourceWidth, raster.sourceHeight, raster.background)
    }

    /** Counts every byte; keeps them too while the total stays under [limit]. */
    private class KeepingOutputStream(private val limit: Int) : OutputStream() {
        var count = 0L
        private var buffer: ByteArrayOutputStream? = ByteArrayOutputStream()

        override fun write(b: Int) {
            count++
            keep { it.write(b) }
        }

        override fun write(b: ByteArray, off: Int, len: Int) {
            count += len
            keep { it.write(b, off, len) }
        }

        private inline fun keep(block: (ByteArrayOutputStream) -> Unit) {
            val buf = buffer ?: return
            if (count > limit) {
                buffer = null
                return
            }
            block(buf)
        }

        fun bytes(): ByteArray? = buffer?.toByteArray()
    }

    companion object {
        /** `inSampleSize` never goes past this: a 2^15 subsample of anything is a dot. */
        private const val MAX_SAMPLE = 1 shl 15

        /**
         * A paper is read from at least so many pixels, if it has them:
         * small print on a full page is some twenty pixels high then.
         */
        private const val READ_PIXELS = 5_000_000L
        private const val READ_MAX_PIXELS = 16_000_000L

        /** What that takes: up to 172 MB for the finder (measured), the page beside it. */
        private const val READ_BYTES = 260L * 1024 * 1024

        /** Rows copied at a time. */
        private const val BAND = 128

        /** A probe up to this size is kept for the final encode; beyond it, counted only. */
        const val MAX_CACHED_PROBE = 4 * 1024 * 1024

        fun sha256Hex(bytes: ByteArray): String =
            MessageDigest.getInstance("SHA-256").digest(bytes).joinToString("") { "%02x".format(it) }

        /**
         * The `inSampleSize` for a `width × height` source: the largest
         * power of two that still keeps at least [target] pixels, then
         * doubled until the decode fits under [ceiling]. `null` when even
         * the coarsest subsample exceeds the ceiling.
         */
        fun sampleSizeFor(width: Int, height: Int, target: Long, ceiling: Long = Long.MAX_VALUE): Int? {
            val want = max(1L, target)
            var sample = 1
            while (sample < MAX_SAMPLE && pixelsAt(width, height, sample * 2) >= want) sample *= 2
            while (sample < MAX_SAMPLE && pixelsAt(width, height, sample) > ceiling) sample *= 2
            return if (pixelsAt(width, height, sample) > ceiling) null else sample
        }

        private fun pixelsAt(width: Int, height: Int, sample: Int): Long =
            (width.toLong() / sample) * (height.toLong() / sample)

        /**
         * A decode ceiling from what the device can actually hold: the
         * pipeline keeps at most two ARGB (4 B/px) bitmaps alive, and
         * bitmaps live in native memory (API 26+), so a third of the
         * available RAM is the budget for both.
         */
        /** Longest edge a page's corners are placed in: fine enough to cut along the paper. */
        const val DETECT_MAX_EDGE = 1600

        fun memoryCeilingFor(availableBytes: Long): Long =
            max(4L * 1024 * 1024, availableBytes / 3 / 4 / 2)

        fun fitFactor(currentPixels: Long, targetPixels: Long): Double =
            if (currentPixels <= targetPixels) 1.0 else sqrt(targetPixels.toDouble() / currentPixels)
    }
}
