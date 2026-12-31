package dev.dokki.platform_android.intake

import android.app.Activity
import android.content.ClipData
import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import java.util.UUID

/**
 * dokki's place in other apps' share sheets: a picture from WhatsApp, a PDF
 * from DigiLocker. It shows nothing. It brings dokki itself to the front —
 * the one there is, with whatever is open on it — and hands the files on.
 * Were dokki's own screen on the share sheet instead, Android would start
 * a second one inside the other app, beside the first.
 */
class IntakeActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val files = SharedFiles.sentWith(intent, this)
        try {
            startActivity(SharedFiles.handOn(this, files))
        } catch (_: SecurityException) {
            // The other app named files that it does not let dokki read.
            startActivity(SharedFiles.handOn(this, emptyList()))
        }
        finish()
    }
}

/** How [IntakeActivity] hands files to dokki's own screen. */
internal object SharedFiles {
    /** More at once than anybody means to file. */
    private const val MOST = 50
    private const val SHARE = "dev.dokki.platform_android.share"

    /** The files another app sent along with [intent]. */
    fun sentWith(intent: Intent, context: Context): List<Uri> = when (intent.action) {
        Intent.ACTION_SEND -> listOfNotNull(intent.stream())
        Intent.ACTION_SEND_MULTIPLE -> intent.streams()
        else -> emptyList()
    }.filter { isForeign(it, context) }.distinct().take(MOST)

    /**
     * Only what another app gives out itself. A path (`file:`) would be
     * read with dokki's own rights, and so would dokki's own files: a
     * share must not be a way to reach either.
     */
    fun isForeign(uri: Uri, context: Context): Boolean = isForeign(uri.scheme, uri.authority, context.packageName)

    /** An address may name a user of the phone in front of whose files it means: `0@com.example.files`. */
    fun isForeign(scheme: String?, authority: String?, dokki: String): Boolean {
        val whose = authority?.substringAfterLast('@')
        return scheme == ContentResolver.SCHEME_CONTENT && !whose.isNullOrEmpty() &&
            whose != dokki && !whose.startsWith("$dokki.")
    }

    /** Brings dokki to the front with [files], and lets its screen read them. */
    fun handOn(context: Context, files: List<Uri>): Intent {
        val open = checkNotNull(context.packageManager.getLaunchIntentForPackage(context.packageName))
        open.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        open.putExtra(SHARE, UUID.randomUUID().toString())
        if (files.isNotEmpty()) {
            open.clipData = ClipData.newRawUri(null, files.first()).apply {
                files.drop(1).forEach { addItem(ClipData.Item(it)) }
            }
            open.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        return open
    }

    /** Which share dokki was opened with, or `null` when with none. */
    fun shareOf(intent: Intent): String? = intent.getStringExtra(SHARE)

    fun filesOf(intent: Intent): List<Uri> = intent.clipData.uris()

    fun ClipData?.uris(): List<Uri> = (0 until (this?.itemCount ?: 0)).mapNotNull { this?.getItemAt(it)?.uri }

    @Suppress("DEPRECATION")
    private fun Intent.stream(): Uri? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            getParcelableExtra(Intent.EXTRA_STREAM)
        }

    @Suppress("DEPRECATION")
    private fun Intent.streams(): List<Uri> =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            getParcelableArrayListExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM)
        }.orEmpty()
}
