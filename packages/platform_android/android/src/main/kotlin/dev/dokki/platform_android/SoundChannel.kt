package dev.dokki.platform_android

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.SoundPool
import android.os.SystemClock
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * `dokki/vault_sounds` — the app's few short sounds (2026-12-22): the
 * vault opening, a shot taken, something done, a place in the form kit
 * filled. Files in `res/raw` (CC0, see NOTICE.md), held ready in a
 * [SoundPool] so one starts with the tap that caused it.
 *
 * They count as the phone's system sounds: silent and vibrate modes mute
 * them, the phone's own volume for such sounds sets how loud they are,
 * and music carries on underneath — audio focus is never asked for. The
 * app's own switch for them lives on the Dart side, which then simply
 * does not call.
 */
class SoundChannel(private val context: Context) : MethodChannel.MethodCallHandler {
    private val audio = context.getSystemService(AudioManager::class.java)
    private var pool: SoundPool? = null
    private val samples = HashMap<String, Int>()
    private val loaded = HashSet<Int>()

    /** Asked for while its file was still loading, and when. */
    private var waiting: Pair<Int, Long>? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "prepare" -> {
                open()
                result.success(null)
            }
            "play" -> result.success(play(call.argument<String>("name") ?: ""))
            else -> result.notImplemented()
        }
    }

    fun shutdown() {
        pool?.release()
        pool = null
        samples.clear()
        loaded.clear()
        waiting = null
    }

    private fun open(): SoundPool {
        pool?.let { return it }
        val opened = SoundPool.Builder()
            .setMaxStreams(2)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            .build()
        opened.setOnLoadCompleteListener { from, sample, status ->
            if (status != 0) return@setOnLoadCompleteListener
            loaded.add(sample)
            val (wanted, since) = waiting ?: return@setOnLoadCompleteListener
            if (wanted != sample) return@setOnLoadCompleteListener
            waiting = null
            // Later than this it would no longer belong to the tap.
            if (SystemClock.uptimeMillis() - since < LATE_MS) start(from, sample)
        }
        for ((name, file) in SOUNDS) samples[name] = opened.load(context, file, 1)
        pool = opened
        return opened
    }

    /** False when nothing will be heard: phone on silent, in a call, or no such sound. */
    private fun play(name: String): Boolean {
        if (audio.ringerMode != AudioManager.RINGER_MODE_NORMAL) return false
        if (audio.mode != AudioManager.MODE_NORMAL) return false
        val opened = open()
        val sample = samples[name] ?: return false
        if (sample !in loaded) {
            waiting = sample to SystemClock.uptimeMillis()
            return true
        }
        return start(opened, sample)
    }

    private fun start(from: SoundPool, sample: Int): Boolean =
        from.play(sample, VOLUME, VOLUME, 1, 0, 1f) != 0

    private companion object {
        const val VOLUME = 0.7f
        const val LATE_MS = 400L

        /** The names the Dart side uses (`DokkiSound`). */
        val SOUNDS = mapOf(
            "open" to R.raw.dokki_open,
            "snap" to R.raw.dokki_snap,
            "done" to R.raw.dokki_done,
            "ready" to R.raw.dokki_ready,
        )
    }
}
