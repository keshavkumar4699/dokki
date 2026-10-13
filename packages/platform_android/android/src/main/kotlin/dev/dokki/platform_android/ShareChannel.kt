package dev.dokki.platform_android

import android.app.Activity
import android.app.PendingIntent
import android.content.ComponentName
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.core.content.FileProvider
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import android.provider.MediaStore
import io.flutter.plugin.common.PluginRegistry
import java.io.File

/**
 * `dokki/vault_share` — the §7.1 "export output" path: hands ONE plaintext
 * file from the share cache to the system chooser through this plugin's
 * own [FileProvider] (`<applicationId>.dokki.share`, rooted at
 * `cache/export_tmp`), with a read grant scoped to the app the user
 * picks and nothing else.
 *
 * Nothing is copied anywhere: the file the Dart side wrote is the file
 * the receiver reads, so sweeping the share cache is sweeping every
 * plaintext copy there is. The call answers when the chooser closes,
 * with the chosen component (or null when it was dismissed); the receiver
 * may still be reading the file at that moment, so the Dart side keeps
 * it a little longer before discarding.
 */
class ShareChannel(private val context: Context) :
    MethodChannel.MethodCallHandler, PluginRegistry.ActivityResultListener {
    private val main = Handler(Looper.getMainLooper())
    private var activity: Activity? = null
    private var pending: MethodChannel.Result? = null

    fun attach(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.addActivityResultListener(this)
    }

    fun detach(binding: ActivityPluginBinding?) {
        binding?.removeActivityResultListener(this)
        activity = null
        pending?.success(mapOf("chosen" to null))
        pending = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "shareFile" -> shareFile(call, result)
            "saveToDownloads" -> saveToDownloads(call, result)
            "cacheDirectory" -> result.success(File(context.cacheDir, CACHE_DIR).absolutePath)
            else -> result.notImplemented()
        }
    }

    /**
     * Copies one share-cache file into the user's Downloads collection
     * through MediaStore and answers with the display name it landed
     * under. MediaStore owns the destination, so no storage permission
     * is asked for and nothing outside Downloads is touched; a name
     * already taken gets Android's usual "(1)" treatment.
     *
     * This is the one place a plaintext export leaves the app's own
     * storage on purpose — the caller warns first (§7.1: the file is no
     * longer sealed once it is out).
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
        try {
            val values = ContentValues().apply {
                put(MediaStore.Downloads.DISPLAY_NAME, displayName)
                put(MediaStore.Downloads.MIME_TYPE, mimeType)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    put(MediaStore.Downloads.IS_PENDING, 1)
                }
            }
            val resolver = context.contentResolver
            val collection = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                MediaStore.Downloads.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            } else {
                MediaStore.Files.getContentUri("external")
            }
            val uri = resolver.insert(collection, values)
            if (uri == null) {
                result.error("SAVE", "Downloads rejected the file", null)
                return
            }
            resolver.openOutputStream(uri).use { out ->
                if (out == null) {
                    result.error("SAVE", "Downloads rejected the file", null)
                    return
                }
                source.inputStream().use { it.copyTo(out) }
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                resolver.update(
                    uri,
                    ContentValues().apply { put(MediaStore.Downloads.IS_PENDING, 0) },
                    null,
                    null,
                )
            }
            result.success(mapOf("name" to displayName))
        } catch (e: Exception) {
            result.error("SAVE", e.message, null)
        }
    }

    private fun startsWithCacheRoot(file: File, root: File): Boolean =
        file.absolutePath.startsWith(root.absolutePath)

    private fun shareFile(call: MethodCall, result: MethodChannel.Result) {
        val current = activity
        if (current == null) {
            result.error("USER_CANCELLED", null, null)
            return
        }
        if (pending != null) {
            result.error("NATIVE_SHARE_IN_PROGRESS", null, null)
            return
        }
        val file = File(call.argument<String>("path")!!)
        val root = File(context.cacheDir, CACHE_DIR).canonicalFile
        if (!file.canonicalFile.toPath().startsWith(root.toPath()) || !file.isFile) {
            result.error("STORAGE_IO", null, null)
            return
        }
        val mime = call.argument<String>("mimeType") ?: "application/octet-stream"
        val uri = FileProvider.getUriForFile(context, "${context.packageName}.$AUTHORITY_SUFFIX", file)
        val send = Intent(Intent.ACTION_SEND).apply {
            type = mime
            putExtra(Intent.EXTRA_STREAM, uri)
            clipData = android.content.ClipData.newRawUri(null, uri)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        val chosenSender = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, ShareTargetReceiver::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or mutableFlag(),
        ).intentSender
        val chooser = Intent.createChooser(send, null, chosenSender)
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
