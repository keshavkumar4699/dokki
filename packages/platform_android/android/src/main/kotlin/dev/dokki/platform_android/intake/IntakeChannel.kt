package dev.dokki.platform_android.intake

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.net.Uri
import android.provider.OpenableColumns
import dev.dokki.platform_android.WorkerChannel
import dev.dokki.platform_android.imaging.UndecodableImageException
import dev.dokki.platform_android.pdf.PdfAnswer
import dev.dokki.platform_android.pdf.PdfPages
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.IOException
import java.util.UUID
import java.util.concurrent.ConcurrentHashMap
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/** A refusal the Dart side knows by [code]. */
class IntakeRefused(val code: String) : Exception(code)

/**
 * `dokki/intake` — files that come from outside: shared to dokki by another
 * app ([IntakeActivity]), or picked with the phone's own file picker. Both
 * are pictures or PDFs, and a PDF's pages become pictures ([PdfPages]).
 *
 * A shared file waits as nothing but its address until the vault is open
 * and dokki asks for it. Only then is it copied, to this app's own cache,
 * where the vault seals it like a camera shot; `drop` deletes the copy, and
 * what a crash left behind goes at the next start.
 */
class IntakeChannel(
    private val context: Context,
    /** The picture in these bytes, upright, with about so many pixels. */
    private val decode: (ByteArray, Long) -> Bitmap,
) : WorkerChannel(), PluginRegistry.NewIntentListener, PluginRegistry.ActivityResultListener {
    private class Incoming(val uri: Uri?) {
        val id: String = UUID.randomUUID().toString()
        var copy: File? = null
        var pdf: PdfPages? = null
    }

    /** Tells the Dart side that something was shared. */
    var onArrived: () -> Unit = {}

    private val known = ConcurrentHashMap<String, Incoming>()

    /** Shared, and not asked for yet. */
    private val waiting = mutableListOf<Incoming>()
    private val room = File(context.cacheDir, DIRECTORY)
    private val memory = context.getSharedPreferences("dokki_intake", Context.MODE_PRIVATE)
    private var activity: Activity? = null
    private var picking: MethodChannel.Result? = null

    init {
        room.deleteRecursively()
    }

    fun attach(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.addOnNewIntentListener(this)
        binding.addActivityResultListener(this)
        binding.activity.intent?.let(::onNewIntent)
    }

    fun detach(binding: ActivityPluginBinding?) {
        binding?.removeOnNewIntentListener(this)
        binding?.removeActivityResultListener(this)
        activity = null
        picking?.success(emptyList<Any>())
        picking = null
    }

    fun close() {
        known.values.forEach(::release)
        known.clear()
        shutdown()
    }

    // ── Shared ──────────────────────────────────────────────────────────────

    override fun onNewIntent(intent: Intent): Boolean {
        val share = SharedFiles.shareOf(intent) ?: return false
        // Android hands the same intent out again when it brings dokki back
        // after having stopped it, or from the list of recent apps.
        val taken = memory.getString(TAKEN, null).orEmpty().split(' ').filter(String::isNotEmpty)
        if (share in taken) return true
        memory.edit().putString(TAKEN, (taken + share).takeLast(REMEMBERED).joinToString(" ")).apply()
        // None at all: the other app kept them to itself. Said when opened.
        val files = SharedFiles.filesOf(intent).filter { SharedFiles.isForeign(it, context) }
        arrive(if (files.isEmpty()) listOf(Incoming(null)) else files.map(::Incoming))
        return true
    }

    private fun arrive(files: List<Incoming>) {
        synchronized(waiting) { waiting += files }
        onArrived()
    }

    // ── Picked ──────────────────────────────────────────────────────────────

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "pick") pick(call.argument<Boolean>("several") ?: false, result) else super.onMethodCall(call, result)
    }

    private fun pick(several: Boolean, result: MethodChannel.Result) {
        val current = activity
        if (current == null || picking != null) {
            result.success(emptyList<Any>())
            return
        }
        val choose = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
            .putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/pdf", "image/*"))
            .putExtra(Intent.EXTRA_ALLOW_MULTIPLE, several)
        try {
            picking = result
            current.startActivityForResult(choose, REQUEST_CODE)
        } catch (_: ActivityNotFoundException) {
            picking = null
            result.error("NO_PICKER", null, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val result = picking
        picking = null
        val uris = with(SharedFiles) { data?.clipData.uris() }.ifEmpty { listOfNotNull(data?.data) }
        val files = uris.distinct().filter { SharedFiles.isForeign(it, context) }.map(::Incoming)
        if (result != null) {
            onWorker(result) { describe(files) }
        } else if (files.isNotEmpty()) {
            // Android stopped dokki while the picker was open, as it does
            // when memory is short. Nobody waits for the answer any more,
            // so the files come in like shared ones.
            arrive(files)
        }
        return true
    }

    // ── Taking in ───────────────────────────────────────────────────────────

    override fun handle(call: MethodCall): Any? = when (call.method) {
        "waiting" -> describe(synchronized(waiting) { waiting.toList().also { waiting.clear() } })
        "open" -> open(incoming(call), call.argument<String>("password"))
        "page" -> page(incoming(call), call.int("index"))
        "glance" -> glance(incoming(call), call.int("index"), call.int("longest"))
        "drop" -> { known.remove(call.string("id"))?.let(::release); null }
        else -> throw NotImplementedError()
    }

    private fun incoming(call: MethodCall): Incoming = known[call.string("id")] ?: throw IntakeRefused("GONE")

    private fun describe(files: List<Incoming>): List<Map<String, Any?>> = files.map {
        known[it.id] = it
        mapOf("id" to it.id, "name" to it.uri?.let(::nameOf))
    }

    /** What the other app calls the file; nobody has to say. */
    private fun nameOf(uri: Uri): String? = runCatching {
        context.contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
    }.getOrNull()

    /** Copies [file] here if it is not yet, and says what it is: a picture, or a PDF of so many pages. */
    private fun open(file: Incoming, password: String?): Map<String, Any?> {
        val copy = file.copy ?: copied(file)
        if (isPdf(copy)) {
            val pdf = file.pdf ?: PdfPages(context).also { file.pdf = it }
            when (pdf.open(copy, File(copy.parentFile, "open"), password)) {
                PdfAnswer.DONE -> Unit
                PdfAnswer.LOCKED -> throw IntakeRefused("PDF_LOCKED")
                PdfAnswer.WRONG_PASSWORD -> throw IntakeRefused("PDF_WRONG_PASSWORD")
                PdfAnswer.OTHER_LOCK -> throw IntakeRefused("PDF_OTHER_LOCK")
                PdfAnswer.UNREADABLE -> throw IntakeRefused("UNREADABLE")
            }
            if (pdf.count == 0) throw IntakeRefused("UNREADABLE")
            return mapOf("pages" to pdf.count)
        }
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(copy.path, bounds)
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) throw UndecodableImageException()
        return mapOf("path" to copy.path, "size" to copy.length())
    }

    private fun copied(file: Incoming): File {
        val uri = file.uri ?: throw IntakeRefused("GONE")
        val directory = File(room, file.id)
        if (!directory.isDirectory && !directory.mkdirs()) throw IOException("no room")
        val copy = File(directory, "in")
        try {
            val source = context.contentResolver.openInputStream(uri) ?: throw IntakeRefused("GONE")
            source.use { from ->
                copy.outputStream().use { to ->
                    val chunk = ByteArray(64 * 1024)
                    var size = 0L
                    while (true) {
                        val read = from.read(chunk)
                        if (read < 0) break
                        size += read
                        if (size > MOST_BYTES) throw IntakeRefused("TOO_LARGE")
                        to.write(chunk, 0, read)
                    }
                }
            }
        } catch (e: Exception) {
            copy.delete()
            // Taken back, deleted, or never dokki's to read.
            throw if (e is IntakeRefused || e is IOException) e else IntakeRefused("GONE")
        }
        file.copy = copy
        return copy
    }

    /** A PDF says so itself, somewhere at its start; what the sender calls it does not count. */
    private fun isPdf(file: File): Boolean {
        val start = ByteArray(1024)
        val read = file.inputStream().use { it.read(start) }
        return read > 0 && String(start, 0, read, Charsets.ISO_8859_1).contains("%PDF-")
    }

    /** One page of an open PDF as a picture of its own. Dart deletes it once it is sealed. */
    private fun page(file: Incoming, index: Int): Map<String, Any?> {
        val pdf = file.pdf ?: throw IntakeRefused("UNREADABLE")
        val picture = File(file.copy?.parentFile ?: throw IntakeRefused("UNREADABLE"), "page$index.jpg")
        if (pdf.draw(index, picture) != PdfAnswer.DONE) {
            picture.delete()
            throw IntakeRefused("UNREADABLE")
        }
        return mapOf("path" to picture.path, "size" to picture.length())
    }

    /** A small picture of what is in the file: of a PDF, page [index]. */
    private fun glance(file: Incoming, index: Int, longest: Int): ByteArray {
        val copy = file.copy ?: throw IntakeRefused("GONE")
        val pdf = file.pdf
        if (pdf != null) {
            val small = File(copy.parentFile, "glance.jpg")
            try {
                if (pdf.draw(index, small, longest) != PdfAnswer.DONE) throw IntakeRefused("UNREADABLE")
                return small.readBytes()
            } finally {
                small.delete()
            }
        }
        val picture = decode(copy.readBytes(), longest.toLong() * longest)
        val scale = min(1.0, longest.toDouble() / max(picture.width, picture.height))
        val small = Bitmap.createBitmap(
            max(1, (picture.width * scale).roundToInt()),
            max(1, (picture.height * scale).roundToInt()),
            Bitmap.Config.ARGB_8888,
        )
        // A signature may have no ground of its own.
        small.eraseColor(Color.WHITE)
        Canvas(small).drawBitmap(
            picture,
            null,
            android.graphics.Rect(0, 0, small.width, small.height),
            android.graphics.Paint(android.graphics.Paint.FILTER_BITMAP_FLAG),
        )
        picture.recycle()
        val out = ByteArrayOutputStream()
        small.compress(Bitmap.CompressFormat.JPEG, 88, out)
        small.recycle()
        return out.toByteArray()
    }

    private fun release(file: Incoming) {
        file.pdf?.close()
        file.pdf = null
        file.copy?.parentFile?.deleteRecursively()
        file.copy = null
    }

    override fun codeFor(e: Throwable): String = if (e is IntakeRefused) e.code else super.codeFor(e)

    private companion object {
        const val DIRECTORY = "intake_tmp"
        const val TAKEN = "taken"
        const val REMEMBERED = 20
        const val REQUEST_CODE = 0xD0C3
        const val MOST_BYTES = 200L * 1024 * 1024
    }
}
