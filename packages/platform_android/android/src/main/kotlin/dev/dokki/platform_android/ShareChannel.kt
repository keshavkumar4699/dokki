package dev.dokki.platform_android

import android.Manifest
import android.app.Activity
import android.app.PendingIntent
import android.content.ComponentName
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import dev.dokki.platform_android.intake.IntakeActivity
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.io.File
import java.util.concurrent.Executors

/**
 * `dokki/vault_share` — the §7.1 "export output" path: hands plaintext
 * files from the share cache (one, or an ID's sides / a document's pages
 * as images) to the system chooser through this plugin's
 * own [FileProvider] (`<applicationId>.dokki.share`, rooted at
 * `cache/export_tmp`), with a read grant scoped to the app the user
 * picks and nothing else.
 *
 * Nothing is copied anywhere: the file the Dart side wrote is the file
 * the receiver reads — under the name the user gave it — so sweeping the
 * share cache is sweeping every plaintext copy there is. A line of text
 * can go along (`EXTRA_TEXT`: where to get the app), or go alone
 * (`shareText`). The call answers when the chooser closes,
 * with the chosen component (or null when it was dismissed); the receiver
 * may still be reading the file at that moment, so the Dart side keeps
 * it a little longer before discarding.
 */
class ShareChannel(private val context: Context) :
    MethodChannel.MethodCallHandler,
    PluginRegistry.ActivityResultListener,
    PluginRegistry.RequestPermissionsResultListener {
    private val main = Handler(Looper.getMainLooper())
    private val io = Executors.newSingleThreadExecutor()
    private var activity: Activity? = null
    private var pending: MethodChannel.Result? = null

    /** A Downloads save waiting for the storage permission (Android 8–9 only). */
    private var awaitingPermission: (() -> Unit)? = null
    private var permissionDenied: (() -> Unit)? = null

    fun attach(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.addActivityResultListener(this)
        binding.addRequestPermissionsResultListener(this)
    }

    fun detach(binding: ActivityPluginBinding?) {
        binding?.removeActivityResultListener(this)
        binding?.removeRequestPermissionsResultListener(this)
        activity = null
        pending?.success(mapOf("chosen" to null))
        pending = null
        permissionDenied?.invoke()
        awaitingPermission = null
        permissionDenied = null
    }

    fun shutdown() = io.shutdown()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "shareFile" -> shareFile(call, result)
            "shareText" -> shareText(call, result)
            "saveToDownloads" -> saveToDownloads(call, result)
            "cacheDirectory" -> result.success(File(context.cacheDir, CACHE_DIR).absolutePath)
            else -> result.notImplemented()
        }
    }

    /**
     * Copies one share-cache file into the user's Downloads and answers
     * with the name it really landed under ("Photo (1).jpg" when "Photo.jpg"
     * was taken). Export saves here on its own (2026-12-22): the user
     * asked for files to be in Downloads without a second tap.
     *
     * Android 10 and later: MediaStore's Downloads collection, which
     * needs no permission. Android 8–9 have no such collection, so the
     * public Download folder is written directly; that needs the storage
     * permission, asked for once, the first time (`maxSdkVersion` 28 in
     * the manifest keeps it off newer phones entirely).
     *
     * This is the one place a plaintext export leaves the app's own
     * storage on purpose — the export sheet says so (§7.1: the file is
     * no longer sealed once it is out).
     */
    private fun saveToDownloads(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        val displayName = call.argument<String>("displayName")
        val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
        if (path == null || displayName == null) {
            result.error("ARGS", "path and displayName are required", null)
            return
        }
        val source = File(path)
        val cacheRoot = File(context.cacheDir, CACHE_DIR).canonicalFile
        // Only ever a file this app wrote for sharing.
        if (!startsWithCacheRoot(source.canonicalFile, cacheRoot) || !source.isFile) {
            result.error("PATH", "not a share-cache file", null)
            return
        }
        val save = {
            io.execute {
                val outcome = runCatching {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                        saveViaMediaStore(source, displayName, mimeType)
                    } else {
                        saveToPublicFolder(source, displayName, mimeType)
                    }
                }
                main.post {
                    outcome.fold(
                        onSuccess = { result.success(mapOf("name" to it)) },
                        onFailure = { result.error("STORAGE_IO", null, null) },
                    )
                }
            }
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q || hasLegacyWrite()) {
            save()
            return
        }
        val current = activity
        if (current == null || awaitingPermission != null) {
            result.error("DOWNLOADS_DENIED", null, null)
            return
        }
        awaitingPermission = save
        permissionDenied = { result.error("DOWNLOADS_DENIED", null, null) }
        ActivityCompat.requestPermissions(
            current,
            arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
            PERMISSION_REQUEST_CODE,
        )
    }

    private fun hasLegacyWrite(): Boolean =
        ContextCompat.checkSelfPermission(context, Manifest.permission.WRITE_EXTERNAL_STORAGE) ==
            PackageManager.PERMISSION_GRANTED

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != PERMISSION_REQUEST_CODE) return false
        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        val proceed = awaitingPermission
        val refuse = permissionDenied
        awaitingPermission = null
        permissionDenied = null
        if (granted) proceed?.invoke() else refuse?.invoke()
        return true
    }

    /** Android 10+: written pending, published in one step, real name read back. */
    private fun saveViaMediaStore(source: File, displayName: String, mimeType: String): String {
        val resolver = context.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Downloads.DISPLAY_NAME, displayName)
            put(MediaStore.Downloads.MIME_TYPE, mimeType)
            put(MediaStore.Downloads.IS_PENDING, 1)
        }
        val collection = MediaStore.Downloads.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        val uri = resolver.insert(collection, values) ?: throw java.io.IOException("insert refused")
        try {
            resolver.openOutputStream(uri).use { out ->
                if (out == null) throw java.io.IOException("no output stream")
                source.inputStream().use { it.copyTo(out) }
            }
            resolver.update(
                uri,
                ContentValues().apply { put(MediaStore.Downloads.IS_PENDING, 0) },
                null,
                null,
            )
        } catch (e: Exception) {
            runCatching { resolver.delete(uri, null, null) }
            throw e
        }
        // MediaStore renames a clash ("name (1).jpg") when it publishes.
        return resolver.query(uri, arrayOf(MediaStore.MediaColumns.DISPLAY_NAME), null, null, null)
            ?.use { cursor -> if (cursor.moveToFirst()) cursor.getString(0) else null }
            ?: displayName
    }

    /** Android 8–9: the public Download folder, a free name, then the media scanner. */
    private fun saveToPublicFolder(source: File, displayName: String, mimeType: String): String {
        @Suppress("DEPRECATION")
        val folder = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        if (!folder.isDirectory && !folder.mkdirs()) throw java.io.IOException("no Download folder")
        val target = freeName(folder, displayName)
        source.copyTo(target)
        MediaScannerConnection.scanFile(context, arrayOf(target.absolutePath), arrayOf(mimeType), null)
        return target.name
    }

    private fun freeName(folder: File, displayName: String): File {
        val dot = displayName.lastIndexOf('.')
        val stem = if (dot > 0) displayName.substring(0, dot) else displayName
        val extension = if (dot > 0) displayName.substring(dot) else ""
        var candidate = File(folder, displayName)
        var n = 1
        while (candidate.exists()) {
            candidate = File(folder, "$stem ($n)$extension")
            n++
        }
        return candidate
    }

    private fun startsWithCacheRoot(file: File, root: File): Boolean =
        file.absolutePath.startsWith(root.absolutePath)

    private fun shareFile(call: MethodCall, result: MethodChannel.Result) {
        val paths = call.argument<List<String>>("paths")
            ?: listOfNotNull(call.argument<String>("path"))
        val root = File(context.cacheDir, CACHE_DIR).canonicalFile
        val files = paths.map { File(it) }
        // Only ever files this app wrote for sharing.
        if (files.isEmpty() || files.any { !it.canonicalFile.toPath().startsWith(root.toPath()) || !it.isFile }) {
            result.error("STORAGE_IO", null, null)
            return
        }
        val mime = call.argument<String>("mimeType") ?: "application/octet-stream"
        val uris = files.map { FileProvider.getUriForFile(context, "${context.packageName}.$AUTHORITY_SUFFIX", it) }
        val clip = android.content.ClipData.newRawUri(null, uris.first())
        uris.drop(1).forEach { clip.addItem(android.content.ClipData.Item(it)) }
        val send = if (uris.size == 1) {
            Intent(Intent.ACTION_SEND).apply { putExtra(Intent.EXTRA_STREAM, uris.first()) }
        } else {
            Intent(Intent.ACTION_SEND_MULTIPLE).apply {
                putParcelableArrayListExtra(Intent.EXTRA_STREAM, ArrayList(uris))
            }
        }.apply {
            type = mime
            clipData = clip
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            // A caption in a chat, the body and the subject in a mail; an
            // app that wants only the file ignores both.
            call.argument<String>("text")?.let { putExtra(Intent.EXTRA_TEXT, it) }
            call.argument<String>("subject")?.let { putExtra(Intent.EXTRA_SUBJECT, it) }
        }
        choose(send, result)
    }

    /** Words alone: the user telling someone about the app. */
    private fun shareText(call: MethodCall, result: MethodChannel.Result) {
        val text = call.argument<String>("text")
        if (text.isNullOrBlank()) {
            result.error("ARGS", "text is required", null)
            return
        }
        choose(
            Intent(Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(Intent.EXTRA_TEXT, text)
            },
            result,
        )
    }

    /** Opens the system chooser on [send]; answered in [onActivityResult]. */
    private fun choose(send: Intent, result: MethodChannel.Result) {
        val current = activity
        if (current == null) {
            result.error("USER_CANCELLED", null, null)
            return
        }
        if (pending != null) {
            result.error("NATIVE_SHARE_IN_PROGRESS", null, null)
            return
        }
        val chosenSender = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, ShareTargetReceiver::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or mutableFlag(),
        ).intentSender
        val chooser = Intent.createChooser(send, null, chosenSender)
            // Handing a file from dokki to dokki helps nobody.
            .putExtra(Intent.EXTRA_EXCLUDE_COMPONENTS, arrayOf(ComponentName(context, IntakeActivity::class.java)))
        ShareTargetReceiver.chosen = null
        pending = result
        current.startActivityForResult(chooser, REQUEST_CODE)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val result = pending ?: return true
        pending = null
        // The chooser reports the chosen target through the broadcast a
        // moment before (or after) it finishes; give it that moment.
        main.postDelayed({
            val chosen = ShareTargetReceiver.chosen
            ShareTargetReceiver.chosen = null
            result.success(mapOf("chosen" to chosen?.flattenToShortString()))
        }, 150)
        return true
    }

    /** The chooser fills in `EXTRA_CHOSEN_COMPONENT`, so the intent must stay mutable (API 31+). */
    private fun mutableFlag(): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0

    companion object {
        const val CACHE_DIR = "export_tmp"
        const val AUTHORITY_SUFFIX = "dokki.share"
        private const val REQUEST_CODE = 0xD0C1
        private const val PERMISSION_REQUEST_CODE = 0xD0C2
    }
}

/** Receives the chooser's "component chosen" broadcast (API 22+). */
class ShareTargetReceiver : android.content.BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        @Suppress("DEPRECATION")
        chosen = intent.getParcelableExtra(Intent.EXTRA_CHOSEN_COMPONENT)
    }

    companion object {
        @Volatile
        var chosen: ComponentName? = null
    }
}
