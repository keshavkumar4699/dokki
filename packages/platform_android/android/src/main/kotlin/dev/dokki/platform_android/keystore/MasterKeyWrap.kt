package dev.dokki.platform_android.keystore

import android.util.Base64
import dev.dokki.platform_android.crypto.Primitives
import dev.dokki.platform_android.crypto.TagVerificationFailed
import org.json.JSONObject

class AuthFailedException : Exception("wrong recovery passphrase")

/**
 * How the master key is wrapped for `wrap_alg = KEYSTORE_AES_GCM_V2`:
 *
 *   wrapped_mk_device   = 0x02 || iv(12) || Keystore-AES-GCM(MK)(32+16)
 *
 *   KEK_recovery        = Argon2id(passphrase, recovery_salt)   (m=256 MiB)
 *   wrapped_mk_recovery = nonce(12) || AES-GCM(KEK_recovery, MK)(32+16)
 *
 * There is no app PIN: the device wrap is opened by the hardware key
 * alone, and the hardware key opens only after the phone's own
 * authentication (fingerprint, face, or the screen-lock PIN / pattern /
 * password — [UserAuthGate]). The recovery wrap is what a new phone, a
 * reinstall, or a changed screen lock falls back to.
 *
 * V1 blobs (0x01, which mixed an app PIN into the KEK) are not read: they
 * surface as an invalidated key, which the app answers with the recovery
 * words.
 */
class MasterKeyWrap(private val keystore: KeystoreKek) {
    companion object {
        const val ALG = "KEYSTORE_AES_GCM_V2"
        private const val VERSION: Byte = 2
        private const val KS_BLOB = 12 + 32 + 16
    }

    class KdfParams(val recovery: Primitives.Argon2Params, val recoverySalt: ByteArray) {
        fun toJson(): String = JSONObject()
            .put("alg", ALG)
            .put("recovery", JSONObject().put("m", recovery.memoryKiB).put("t", recovery.iterations).put("p", recovery.parallelism)
                .put("salt", Base64.encodeToString(recoverySalt, Base64.NO_WRAP)))
            .toString()

        fun withRecoverySalt(salt: ByteArray) = KdfParams(recovery, salt)

        companion object {
            fun fresh() = KdfParams(Primitives.recoveryParams, Primitives.randomBytes(16))

            /** Reads the recovery block; anything else in the JSON (a V1 `pin` block) is ignored. */
            fun parse(json: String): KdfParams {
                val r = JSONObject(json).getJSONObject("recovery")
                return KdfParams(
                    Primitives.Argon2Params(r.getInt("m"), r.getInt("t"), r.getInt("p")),
                    Base64.decode(r.getString("salt"), Base64.NO_WRAP),
                )
            }
        }
    }

    class Wrapped(val device: ByteArray, val recovery: ByteArray, val params: KdfParams, val alias: String, val strongBox: Boolean)

    /** Wraps [masterKey] under a NEW Keystore key for [epoch] plus the passphrase. */
    fun wrapNew(epoch: Int, masterKey: ByteArray, passphrase: String): Wrapped {
        val alias = KeystoreKek.aliasFor(epoch)
        keystore.delete(alias)
        val strongBox = keystore.create(alias)
        val params = KdfParams.fresh()
        val ksBlob = keystore.encrypt(alias, masterKey)
        check(ksBlob.size == KS_BLOB) { "unexpected keystore blob size ${ksBlob.size}" }
        val device = byteArrayOf(VERSION) + ksBlob
        return Wrapped(device, wrapRecovery(masterKey, passphrase, params), params, alias, strongBox)
    }

    /** Unwraps MK from the device blob; an unreadable blob is an invalidated key. */
    fun unwrapDevice(alias: String, wrapped: ByteArray): ByteArray {
        if (wrapped.size != 1 + KS_BLOB || wrapped[0] != VERSION) throw KeyInvalidatedException()
        return keystore.decrypt(alias, wrapped.copyOfRange(1, wrapped.size))
    }

    fun wrapRecovery(masterKey: ByteArray, passphrase: String, params: KdfParams): ByteArray {
        val kek = Primitives.argon2id(passphrase, params.recoverySalt, params.recovery)
        try {
            return Primitives.wrap(kek, masterKey)
        } finally {
            kek.fill(0)
        }
    }

    fun unwrapRecovery(wrapped: ByteArray, passphrase: String, params: KdfParams): ByteArray {
        val kek = Primitives.argon2id(passphrase, params.recoverySalt, params.recovery)
        try {
            return Primitives.unwrap(kek, wrapped)
        } catch (e: TagVerificationFailed) {
            throw AuthFailedException()
        } finally {
            kek.fill(0)
        }
    }
}
