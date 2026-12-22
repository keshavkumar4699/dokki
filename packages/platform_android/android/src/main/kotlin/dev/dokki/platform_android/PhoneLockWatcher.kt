package dev.dokki.platform_android

import android.app.KeyguardManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager

/**
 * Tells when the phone's own lock comes on — the one moment the vault
 * locks (2026-12-22: "don't ask for fingerprint until the phone is
 * locked"). The screen going dark is not that moment: with "lock after
 * 30 seconds" or Smart Lock the phone is still open, and someone picking
 * it straight back up must find dokki open too.
 *
 *  - Screen off: already locked ("power button instantly locks") → lock.
 *    Otherwise look again while the screen stays dark; a short wake lock
 *    keeps the first few seconds of looks on time, later ones run
 *    whenever the CPU next wakes.
 *  - Screen on: the phone is showing its lock screen → lock.
 *  - User present: the lock screen was just dismissed, so the phone was
 *    locked, whatever the looks saw → lock. (Coming back before the lock
 *    delay ran out shows no lock screen and sends no such broadcast.)
 *  - [check]: the app came to the front; a cached process may have been
 *    frozen with its broadcasts queued (Android 14+).
 *
 * The receiver lives with the process, not with one Flutter engine.
 */
class PhoneLockWatcher(
    private val context: Context,
    private val isVaultOpen: () -> Boolean,
    private val onPhoneLocked: () -> Unit,
    private val onStillUnlocked: () -> Unit,
) {
    private val keyguard = context.getSystemService(Context.KEYGUARD_SERVICE) as? KeyguardManager
    private val power = context.getSystemService(Context.POWER_SERVICE) as? PowerManager
    private val main = Handler(Looper.getMainLooper())
    private val look = Runnable { tick() }
    private var looks = 0
    private var wakeLock: PowerManager.WakeLock? = null

    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            when (intent.action) {
                Intent.ACTION_SCREEN_OFF -> onScreenOff()
                Intent.ACTION_SCREEN_ON -> onScreenOn()
                Intent.ACTION_USER_PRESENT -> lockNow()
            }
        }
    }

    fun start() {
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_OFF)
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_USER_PRESENT)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            // System broadcasts still arrive at a not-exported receiver.
            context.registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            context.registerReceiver(receiver, filter)
        }
    }

    /** One more look, for when the app comes back to the front. */
    fun check() {
        if (isVaultOpen() && phoneLocked()) lockNow()
    }

    private fun onScreenOff() {
        if (!isVaultOpen()) return
        if (phoneLocked()) {
            lockNow()
            return
        }
        looks = 0
        holdAwake()
        schedule()
    }

    private fun onScreenOn() {
        stopLooking()
        if (!isVaultOpen()) return
        if (phoneLocked()) {
            lockNow()
            return
        }
        // Dark, and back, and never locked: the warm session's sleep stamp
        // moves on so a later restart still counts it as unlocked.
        onStillUnlocked()
    }

    private fun tick() {
        if (!isVaultOpen()) {
            stopLooking()
            return
        }
        if (phoneLocked()) {
            lockNow()
            return
        }
        looks++
        schedule()
    }

    private fun schedule() {
        val delay = LOOK_GAPS_MS.getOrNull(looks)
        if (delay == null) {
            stopLooking()
            return
        }
        main.postDelayed(look, delay)
        if (looks >= AWAKE_LOOKS) releaseAwake()
    }

    private fun lockNow() {
        stopLooking()
        onPhoneLocked()
    }

    private fun stopLooking() {
        main.removeCallbacks(look)
        releaseAwake()
    }

    private fun phoneLocked(): Boolean = keyguard?.isDeviceLocked == true

    private fun holdAwake() {
        releaseAwake()
        wakeLock = power?.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "dokki:lockcheck")?.apply {
            setReferenceCounted(false)
            acquire(AWAKE_MS)
        }
    }

    private fun releaseAwake() {
        wakeLock?.let { if (it.isHeld) it.release() }
        wakeLock = null
    }

    companion object {
        /**
         * Gaps between looks while the screen is dark: every second at
         * first ("lock after 5 seconds" is the usual setting), then rarer,
         * up to half an hour — the longest lock delay Android offers.
         */
        private val LOOK_GAPS_MS = longArrayOf(
            1_000, 1_000, 1_000, 1_000, 1_000, 2_000, 3_000,
            5_000, 15_000, 30_000, 60_000, 120_000, 300_000, 600_000, 900_000,
        )

        /** The CPU is held awake only through the first looks. */
        private const val AWAKE_LOOKS = 8
        private const val AWAKE_MS = 16_000L
    }
}
