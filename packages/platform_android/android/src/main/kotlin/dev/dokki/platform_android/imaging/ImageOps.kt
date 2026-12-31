package dev.dokki.platform_android.imaging

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Matrix
import android.graphics.Paint
import org.json.JSONArray
import org.json.JSONObject
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/** An op the native pipeline cannot run (Phase 8 CV ops). */
class UnsupportedOpException(val op: String) : Exception("unsupported op $op")

/**
 * The deterministic op set (§5.3), applied to ARGB_8888 bitmaps with the
 * same semantics as the Dart reference `DartImageProcessor`: normalised
 * crop rectangles, multiplicative brightness, mid-grey-anchored contrast,
 * exposure as 2^ev, a 3×3 sharpen kernel with clamped edges, Rec.601
 * luminance for grayscale/sepia, a 0.5 luminance threshold for b/w.
 *
 * Every op returns a new bitmap and recycles its input, so peak memory is
 * two images, never a chain.
 */
object ImageOps {
    fun parse(opsJson: String): List<JSONObject> {
        val array = JSONArray(opsJson)
        return List(array.length()) { array.getJSONObject(it) }
    }

    /** What [CutPlaces] needs to know of [op]. */
    internal fun step(op: JSONObject): CutPlaces.Step = CutPlaces.Step(
        op.getString("op"),
        when (op.getString("op")) {
            "filter" -> op.getString("id")
            "background" -> op.getJSONObject("spec").optString("method", "floodFill")
            else -> null
        },
    )

    fun apply(input: Bitmap, op: JSONObject): Bitmap = when (op.getString("op")) {
        "crop" -> crop(input, op.getJSONObject("rect"))
        "rotate" -> rotate(input, op.getInt("quarterTurns"))
        "brightness" -> pixels(input) { PixelOps.brightness(it, op.getDouble("delta")) }
        "contrast" -> pixels(input) { PixelOps.contrast(it, op.getDouble("factor")) }
        "exposure" -> pixels(input) { PixelOps.exposure(it, op.getDouble("ev")) }
        "sharpen" -> sharpen(input, op.getDouble("amount"))
        "resize" -> resize(
            input,
            if (op.isNull("width")) null else op.getInt("width"),
            if (op.isNull("height")) null else op.getInt("height"),
            op.optString("fit", "contain"),
            Color.WHITE,
        )
        "filter" -> if (op.getString("id") == Eraser.ID) erase(input, op) else filter(input, op.getString("id"))
        "perspective" -> perspective(
            input,
            op.getJSONObject("quad"),
            op.optDouble("aspect").takeIf { it.isFinite() && it > 0 },
        )
        "denoise" -> denoise(input, op.getString("strength"))
        "background" -> background(input, op.getJSONObject("spec"))
        "adjust" -> adjust(input, op)
        else -> throw UnsupportedOpException(op.getString("op"))
    }

    // ── Phase 8 CV ops (§17) ────────────────────────────────────────────────

    /**
     * Perspective correction: warp the normalised quad to a rectangle.
     * The homography maps quad corners → output frame; output size follows
     * the quad's own edge lengths at the decoded scale (§5.3 normalised
     * coordinates hold at any decode size), in the sheet's true shape
     * when the recipe knows it ([aspect], width ÷ height).
     */
    fun perspective(input: Bitmap, quadJson: JSONObject, aspect: Double? = null): Bitmap {
        val w = input.width
        val h = input.height
        val quadPx = FloatArray(8)
        for (i in 0 until 4) {
            val p = quadJson.getJSONObject("p$i")
            quadPx[i * 2] = (p.getDouble("x") * w).toFloat()
            quadPx[i * 2 + 1] = (p.getDouble("y") * h).toFloat()
        }
        val (outW, outH) = CvOps.warpOutputSize(quadPx, aspect)
        val dst = floatArrayOf(
            0f, 0f,
            outW.toFloat(), 0f,
            outW.toFloat(), outH.toFloat(),
            0f, outH.toFloat(),
        )
        val hInv = CvOps.homography(dst, quadPx)
        val src = IntArray(w * h)
        input.getPixels(src, 0, w, 0, 0, w, h)
        val warped = CvOps.warpPerspective(src, w, h, hInv, outW, outH)
        val out = Bitmap.createBitmap(outW, outH, Bitmap.Config.ARGB_8888)
        out.setPixels(warped, 0, outW, 0, 0, outW, outH)
        return replace(input, out)
    }

    /** Bilateral denoise; the strength maps to the kernel radius (§5.3). */
    fun denoise(input: Bitmap, strength: String): Bitmap {
        val radius = when (strength) {
            "light" -> 1
            "medium" -> 2
            "strong" -> 3
            else -> throw UnsupportedOpException("denoise:$strength")
        }
        val src = IntArray(input.width * input.height)
        input.getPixels(src, 0, input.width, 0, 0, input.width, input.height)
        val filtered = CvOps.denoise(src, input.width, input.height, radius)
        val out = Bitmap.createBitmap(input.width, input.height, Bitmap.Config.ARGB_8888)
        out.setPixels(filtered, 0, input.width, 0, 0, input.width, input.height)
        return replace(input, out)
    }

    // ── Geometry ────────────────────────────────────────────────────────────

    fun crop(input: Bitmap, rect: JSONObject): Bitmap {
        val w = input.width
        val h = input.height
        val x = (rect.getDouble("left") * w).roundToInt().coerceIn(0, w - 1)
        val y = (rect.getDouble("top") * h).roundToInt().coerceIn(0, h - 1)
        val right = (rect.getDouble("right") * w).roundToInt().coerceIn(x + 1, w)
        val bottom = (rect.getDouble("bottom") * h).roundToInt().coerceIn(y + 1, h)
        return replace(input, Bitmap.createBitmap(input, x, y, right - x, bottom - y))
    }

    fun rotate(input: Bitmap, quarterTurns: Int): Bitmap {
        val turns = ((quarterTurns % 4) + 4) % 4
        if (turns == 0) return input
        val matrix = Matrix().apply { postRotate(90f * turns) }
        return replace(input, Bitmap.createBitmap(input, 0, 0, input.width, input.height, matrix, true))
    }

    /** Same contract as the Dart `resizeToFit`: one null edge follows the aspect ratio. */
    fun resize(input: Bitmap, width: Int?, height: Int?, fit: String, background: Int): Bitmap {
        if (width == null && height == null) return input
        val aspect = input.width.toDouble() / input.height
        val targetW = width ?: (height!! * aspect).roundToInt().coerceAtLeast(1)
        val targetH = height ?: (width!! / aspect).roundToInt().coerceAtLeast(1)
        return when (fit) {
            "stretch" -> replace(input, Bitmap.createScaledBitmap(input, targetW, targetH, true))
            "cover" -> {
                val scale = max(targetW.toDouble() / input.width, targetH.toDouble() / input.height)
                val scaled = Bitmap.createScaledBitmap(
                    input,
                    Math.ceil(input.width * scale).toInt().coerceAtLeast(targetW),
                    Math.ceil(input.height * scale).toInt().coerceAtLeast(targetH),
                    true,
                )
                val cropped = Bitmap.createBitmap(
                    scaled,
                    (scaled.width - targetW) / 2,
                    (scaled.height - targetH) / 2,
                    targetW,
                    targetH,
                )
                if (cropped !== scaled) scaled.recycle()
                replace(input, cropped)
            }
            else -> {
                val scale = min(targetW.toDouble() / input.width, targetH.toDouble() / input.height)
                val w = (input.width * scale).roundToInt().coerceIn(1, targetW)
                val h = (input.height * scale).roundToInt().coerceIn(1, targetH)
                val scaled = Bitmap.createScaledBitmap(input, w, h, true)
                if (fit == "contain") return replace(input, scaled)
                val canvas = Bitmap.createBitmap(targetW, targetH, Bitmap.Config.ARGB_8888)
                canvas.eraseColor(background)
                Canvas(canvas).drawBitmap(scaled, ((targetW - w) / 2).toFloat(), ((targetH - h) / 2).toFloat(), null)
                if (scaled !== input) scaled.recycle()
                replace(input, canvas)
            }
        }
    }

    // ── Tone and filters (kernels in PixelOps, JVM-tested) ──────────────────

    /** `AdjustOp`: the editor's sliders, one pass (PixelOps.adjust). */
    fun adjust(input: Bitmap, op: JSONObject): Bitmap {
        val a = PixelOps.Adjust(
            brightness = op.optDouble("brightness", 0.0),
            contrast = op.optDouble("contrast", 0.0),
            exposure = op.optDouble("exposure", 0.0),
            highlights = op.optDouble("highlights", 0.0),
            shadows = op.optDouble("shadows", 0.0),
            saturation = op.optDouble("saturation", 0.0),
            warmth = op.optDouble("warmth", 0.0),
            sharpness = op.optDouble("sharpness", 0.0),
        )
        return pixels(input) { PixelOps.adjust(it, input.width, input.height, a) }
    }

    fun sharpen(input: Bitmap, amount: Double): Bitmap {
        if (amount <= 0) return input
        return pixels(input) { PixelOps.sharpen(it, input.width, input.height, amount) }
    }

    /**
     * Background replacement (§5.3), by either route:
     *
     * - `floodFill` grows a region in from the border while the colour
     *   stays near the border's mean. Arithmetic, deterministic, and fine
     *   on a plain wall — but it has no idea what a subject is, so a busy
     *   room behind the sitter either survives or eats them.
     * - `segment` cuts the person out with two networks ([CutoutNet]) and
     *   takes the old background's colour out of the edge ([Backdrop]).
     *   Its mask belongs to an earlier step of the recipe ([CutPlaces]),
     *   so `NativeImaging.process` runs it: [mask], then [backdrop].
     *
     * An unknown method is refused rather than quietly skipped, so a
     * recipe from a future build cannot silently produce other pixels.
     */
    fun background(input: Bitmap, spec: JSONObject): Bitmap {
        val method = spec.optString("method", "floodFill")
        if (method != "floodFill") throw UnsupportedOpException("background:$method")
        return pixels(input) {
            CvOps.replaceBackground(
                it,
                input.width,
                input.height,
                spec.getInt("color"),
                spec.optDouble("tolerance", 0.18),
                spec.optDouble("blurRadius", 0.0).roundToInt(),
            )
        }
    }

    /** Who stays in [input], with the brush strokes of a `segment` backdrop's [spec] on it. */
    internal fun mask(input: Bitmap, spec: JSONObject, cutouts: CutoutNet, checkpoint: () -> Unit): CutoutMemory.Held {
        val w = input.width
        val h = input.height
        val src = IntArray(w * h)
        input.getPixels(src, 0, w, 0, 0, w, h)
        return cutouts.mask(src, w, h, strokes(spec.optJSONArray("strokes")), checkpoint)
    }

    /** [color] behind what [mask] keeps of [input]. */
    internal fun backdrop(input: Bitmap, mask: CutoutMemory.Held, color: Int): Bitmap = pixels(input) {
        Backdrop.paint(it, input.width, input.height, mask.alpha, mask.width, mask.height, color)
    }

    private fun strokes(json: JSONArray?): List<BrushStroke> = List(json?.length() ?: 0) {
        val stroke = json!!.getJSONObject(it)
        val points = stroke.getJSONArray("points")
        BrushStroke(
            stroke.getBoolean("keep"),
            stroke.getDouble("radius").toFloat(),
            FloatArray(points.length() / 2 * 2) { i -> points.getDouble(i).toFloat() },
        )
    }

    /** `EraseOp`: what the brush went over is clean paper again ([Eraser]). */
    private fun erase(input: Bitmap, op: JSONObject): Bitmap = pixels(input) {
        Eraser.wipe(it, input.width, input.height, strokes(op.optJSONArray("strokes")))
    }

    fun filter(input: Bitmap, id: String): Bitmap = when (id) {
        "grayscale" -> pixels(input, PixelOps::grayscale)
        "sepia" -> pixels(input, PixelOps::sepia)
        "invert" -> pixels(input, PixelOps::invert)
        "bw" -> pixels(input, PixelOps::blackAndWhite)
        "thumb" -> thumbImpression(input)
        else -> pixels(input) {
            Looks.apply(it, input.width, input.height, id) ?: throw UnsupportedOpException("filter:$id")
        }
    }

    /** `FilterOp('thumb')`: ink cleanup and a square crop (CvOps). */
    private fun thumbImpression(input: Bitmap): Bitmap {
        val w = input.width
        val h = input.height
        val src = IntArray(w * h)
        input.getPixels(src, 0, w, 0, 0, w, h)
        val sized = CvOps.thumbImpression(src, w, h)
        val out = Bitmap.createBitmap(sized.width, sized.height, Bitmap.Config.ARGB_8888)
        out.setPixels(sized.pixels, 0, sized.width, 0, 0, sized.width, sized.height)
        return replace(input, out)
    }

    /** Runs an array kernel over [input]'s pixels into a fresh bitmap. */
    private fun pixels(input: Bitmap, kernel: (IntArray) -> IntArray): Bitmap {
        val w = input.width
        val h = input.height
        val src = IntArray(w * h)
        input.getPixels(src, 0, w, 0, 0, w, h)
        val dst = kernel(src)
        val out = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        out.setPixels(dst, 0, w, 0, 0, w, h)
        return replace(input, out)
    }

    private fun replace(old: Bitmap, new: Bitmap): Bitmap {
        if (new !== old) old.recycle()
        return new
    }

    /** JPEG has no alpha: composite onto [background] so transparency is not black. */
    fun flatten(input: Bitmap, background: Int): Bitmap {
        if (!input.hasAlpha()) return input
        val out = Bitmap.createBitmap(input.width, input.height, Bitmap.Config.ARGB_8888)
        out.eraseColor(background)
        Canvas(out).drawBitmap(input, 0f, 0f, Paint())
        return out
    }
}
