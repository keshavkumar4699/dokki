package dev.dokki.platform_android.keystore

import android.app.KeyguardManager
import android.content.Context
import android.os.Build
import android.os.SystemClock
import android.provider.Settings
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import java.io.File
import java.nio.ByteBuffer
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * Keeps the vault open when Android stops dokki's process while the phone
 * stays unlocked (2026-12-22: "if the phone is unlocked and the app is
 * switched or opened after some time, keep it unlocked").
 *
 * The master keys are written to `noBackupFilesDir` under a Keystore key
 * of their own, `vault.warm`, which
 *  - opens only within [VALIDITY_SECONDS] of the phone's last strong
 *    unlock (fingerprint or screen-lock PIN, pattern, password) — the
 *    secure hardware enforces that, not this code;
 *  - on Android 15 and later cannot be used at all while the phone is
 *    locked (`setUnlockedDeviceRequired`; Google documents that flag as
 *    unreliable on Android 12–14, so earlier versions rely on the checks
 *    below instead).
 *
 * The blob is only used when [WarmStamp.isFresh]: the same boot, the
 * phone not locked now, and no deep sleep since it was written (a phone
 * that slept had its screen off and may have locked). Anything else
 * deletes it and the vault asks as usual. Every lock deletes it too.
 *
 * Known limit (docs/THREAT_MODEL.md): a lock and unlock of the phone
 * while dokki's process was dead *and* the phone never slept (on a
 * charger, say) is not seen. Whoever unlocked the phone passed its lock.
 */
class WarmSession(private val context: Context) {
    companion object {
        const val ALIAS = "vault.warm"
        private const val FILE = "warm-session.bin"

        /** How long after the phone's last strong unlock the warm key opens at all. */
        const val VALIDITY_SECONDS = 12 * 60 * 60
    }

    private val keyStore: KeyStore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
    private val file: File get() = File(context.noBackupFilesDir, FILE)
    private val keyguard = context.getSystemService(Context.KEYGUARD_SERVICE) as? KeyguardManager

    /**
     * Keeps [snapshot] for a restart, if [stillOpen] is true once written.
     * Best effort: any failure only means the next start asks again.
     */
    @Synchronized
    fun remember(snapshot: KeySession.Snapshot, stillOpen: () -> Boolean) {
        val epochs = snapshot.keys.keys.sorted()
        val stamp = WarmStamp(bootCount(), WarmStamp.sleptMs(), snapshot.active, epochs)
        val header = stamp.encode()
        val plain = ByteArray(epochs.size * 32)
        try {
            epochs.forEachIndexed { i, epoch -> snapshot.keys.getValue(epoch).copyInto(plain, i * 32) }
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(Cipher.ENCRYPT_MODE, keyOrCreate())
            cipher.updateAAD(header)
            val sealed = cipher.iv + cipher.doFinal(plain)
            val tmp = File(context.noBackupFilesDir, "$FILE.tmp")
            tmp.writeBytes(ByteBuffer.allocate(4 + header.size + sealed.size)
                .putInt(header.size).put(header).put(sealed).array())
            if (!tmp.renameTo(file)) {
                tmp.delete()
                return
            }
            // A lock that came while this was being written already ran
            // its forget(); this blob must not outlive it.
            if (!stillOpen()) forget()
        } catch (e: Exception) {
            forget()
        } finally {
            plain.fill(0)
        }
    }

    /** Puts the keys back into [session] when the phone has stayed unlocked; true if it did. */
    @Synchronized
    fun restore(session: KeySession): Boolean {
        val bytes = file.takeIf { it.isFile }?.readBytes() ?: return false
        var plain: ByteArray? = null
        return try {
            val buffer = ByteBuffer.wrap(bytes)
            val header = ByteArray(buffer.int).also { buffer.get(it) }
            val sealed = ByteArray(buffer.remaining()).also { buffer.get(it) }
            val stamp = WarmStamp.decode(header)
            val locked = keyguard?.isDeviceLocked != false
            if (!stamp.isFresh(bootCount(), WarmStamp.sleptMs(), locked)) {
                forget()
                return false
            }
            val key = keyStore.getKey(ALIAS, null) as? SecretKey ?: run {
                forget()
                return false
            }
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(128, sealed.copyOfRange(0, 12)))
            cipher.updateAAD(header)
            plain = cipher.doFinal(sealed.copyOfRange(12, sealed.size))
            stamp.epochs.forEachIndexed { i, epoch ->
                session.bindMasterKey(epoch, plain.copyOfRange(i * 32, i * 32 + 32), active = epoch == stamp.active)
            }
            true
        } catch (e: Exception) {
            // Past the hardware's time window, a removed screen lock, a
            // torn write: ask as usual.
            forget()
            false
        } finally {
            plain?.fill(0)
        }
    }

    @Synchronized
    fun forget() {
        file.delete()
    }

    private fun bootCount(): Int =
        Settings.Global.getInt(context.contentResolver, Settings.Global.BOOT_COUNT, -1)

    private fun keyOrCreate(): SecretKey {
        (keyStore.getKey(ALIAS, null) as? SecretKey)?.let { return it }
        val builder = KeyGenParameterSpec.Builder(
            ALIAS,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
        )
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
            .setUserAuthenticationRequired(true)
            .setInvalidatedByBiometricEnrollment(false)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            builder.setUserAuthenticationParameters(
                VALIDITY_SECONDS,
                KeyProperties.AUTH_BIOMETRIC_STRONG or KeyProperties.AUTH_DEVICE_CREDENTIAL,
            )
        } else {
            @Suppress("DEPRECATION")
            builder.setUserAuthenticationValidityDurationSeconds(VALIDITY_SECONDS)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.VANILLA_ICE_CREAM) {
            builder.setUnlockedDeviceRequired(true)
        }
        return KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore").run {
            init(builder.build())
            generateKey()
        }
    }
}

/**
 * What the warm blob was written under, authenticated with it: the boot,
 * how long the phone had slept by then, and which epochs it holds.
 * Pure, so the freshness rule is unit-tested on the JVM.
 */
data class WarmStamp(val boot: Int, val slept: Long, val active: Int, val epochs: List<Int>) {
    companion object {
        private const val VERSION: Byte = 1

        /** Sleep shorter than this is clock noise between two reads, not a sleeping phone. */
        const val SLEEP_TOLERANCE_MS = 2_000L

        /** Time spent in deep sleep since boot: only a dark screen lets the phone sleep. */
        fun sleptMs(): Long = SystemClock.elapsedRealtime() - SystemClock.uptimeMillis()

        fun decode(bytes: ByteArray): WarmStamp {
            val b = ByteBuffer.wrap(bytes)
            require(b.get() == VERSION) { "unknown warm stamp" }
            val boot = b.int
            val slept = b.long
            val active = b.int
            val epochs = List(b.int) { b.int }
            require(epochs.isNotEmpty() && active in epochs) { "bad warm stamp" }
            return WarmStamp(boot, slept, active, epochs)
        }
    }

    fun encode(): ByteArray = ByteBuffer.allocate(1 + 4 + 8 + 4 + 4 + 4 * epochs.size)
        .put(VERSION).putInt(boot).putLong(slept).putInt(active).putInt(epochs.size)
        .apply { epochs.forEach { putInt(it) } }
        .array()

    /**
     * Same boot, phone not locked now, and it has not slept since: it
     * cannot have been locked in between, except on a charger that kept
     * it awake (the documented limit).
     */
    fun isFresh(bootNow: Int, sleptNow: Long, lockedNow: Boolean): Boolean =
        !lockedNow && bootNow == boot && bootNow != -1 &&
            sleptNow - slept in -SLEEP_TOLERANCE_MS..SLEEP_TOLERANCE_MS
}
