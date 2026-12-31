package dev.dokki.platform_android.pdf

import java.security.MessageDigest
import java.text.Normalizer
import java.util.Locale
import javax.crypto.Cipher
import javax.crypto.spec.IvParameterSpec
import javax.crypto.spec.SecretKeySpec

/** The PDF is locked in a way that no password opens here: a certificate, or a maker's own scheme. */
internal class PdfLockUnknown(what: String) : Exception(what)

/**
 * A PDF's standard lock (ISO 32000-1, 7.6, and ISO 32000-2, 7.6.4): from the
 * password to the file's key, and from that to every string and stream.
 * All its kinds, from the 40-bit RC4 of 1999 to today's AES-256: papers
 * that are years old still come with the lock of their time.
 *
 * [id] is the first half of the file's own identifier, which the older
 * locks are made with.
 */
internal class PdfLock(dictionary: PdfValue.Dictionary, private val id: ByteArray) {
    /** How strings and streams are enciphered. */
    enum class Kind { NONE, RC4, AES128, AES256 }

    private val version = dictionary.count("V")
    private val revision = dictionary.count("R")
    private val owner = dictionary.bytes("O")
    private val user = dictionary.bytes("U")
    private val ownerKey = dictionary.bytes("OE")
    private val userKey = dictionary.bytes("UE")
    private val permissions = ((dictionary["P"] as? PdfValue.Number)?.value ?: 0.0).toLong().toInt()

    /** Whether the file's description of itself is locked too. */
    val metadata = (dictionary["EncryptMetadata"] as? PdfValue.Word)?.word != "false"

    private val filters: Map<String, Kind>

    /** In bytes. */
    private val keySize: Int
    val strings: Kind
    val streams: Kind

    init {
        val maker = (dictionary["Filter"] as? PdfValue.Name)?.name
        if (maker != "Standard") throw PdfLockUnknown("filter $maker")
        if (version !in intArrayOf(1, 2, 4, 5) || revision !in 2..6) throw PdfLockUnknown("$version.$revision")
        val named = (dictionary["CF"] as? PdfValue.Dictionary)?.entries.orEmpty()
            .mapValues { it.value.value as? PdfValue.Dictionary }
        filters = named.mapValues { (_, filter) ->
            when (val method = (filter?.get("CFM") as? PdfValue.Name)?.name) {
                null, "None" -> Kind.NONE
                "V2" -> Kind.RC4
                "AESV2" -> Kind.AES128
                "AESV3" -> Kind.AES256
                else -> throw PdfLockUnknown("method $method")
            }
        }
        if (version < 4) {
            strings = Kind.RC4
            streams = Kind.RC4
            keySize = if (version == 1) 5 else bytesOf(dictionary.count("Length", 40))
        } else {
            val main = (dictionary["StmF"] as? PdfValue.Name)?.name
            strings = kindOf((dictionary["StrF"] as? PdfValue.Name)?.name)
            streams = kindOf(main)
            keySize = when {
                version == 5 -> 32
                streams == Kind.RC4 -> bytesOf(named[main]?.count("Length").takeIf { it != 0 } ?: dictionary.count("Length", 128))
                else -> 16
            }
        }
        val need = if (revision >= 5) 48 else 32
        if (owner.size < need || user.size < need) throw PdfLockUnknown("too short")
        if (revision >= 5 && (ownerKey.size < 32 || userKey.size < 32)) throw PdfLockUnknown("too short")
    }

    /** A key's size is meant in bits, and by some written in bytes. */
    private fun bytesOf(length: Int) = (if (length < 40) length else length / 8).coerceIn(5, 16)

    /** What the filter a stream names for itself does. */
    fun kindOf(name: String?): Kind = if (name == null || name == "Identity") Kind.NONE else filters[name] ?: Kind.NONE

    /**
     * The file's key, or `null` when [password] opens nothing. The
     * opening password or the owner's will do. What people type into a
     * phone comes with a space at the end or in small letters: a paper
     * whose password is RAVI1990 opens with "ravi1990 " as well.
     */
    fun key(password: String): ByteArray? {
        val typed = password.trim()
        val spellings = linkedSetOf(password, typed, typed.uppercase(Locale.ROOT), typed.lowercase(Locale.ROOT))
        for (spelling in spellings) {
            val key = if (revision >= 5) {
                val bytes = Normalizer.normalize(spelling, Normalizer.Form.NFKC).toByteArray(Charsets.UTF_8)
                newKey(bytes.copyOf(minOf(bytes.size, 127)))
            } else {
                oldKey(spelling.toByteArray(Charsets.ISO_8859_1)) ?: oldKey(spelling.toByteArray(Charsets.UTF_8))
            }
            if (key != null) return key
        }
        return null
    }

    /**
     * [data] as it was before it was locked, or `null` when it cannot have
     * been. [number] and [generation] are of the object it is part of.
     */
    fun open(kind: Kind, key: ByteArray, number: Int, generation: Int, data: ByteArray): ByteArray? = when (kind) {
        Kind.NONE -> null
        Kind.RC4 -> rc4(objectKey(key, number, generation, SALT_NONE), data)
        Kind.AES128 -> aes(objectKey(key, number, generation, SALT_AES), data)
        Kind.AES256 -> aes(key, data)
    }

    // ── Up to 128 bits (revisions 2 to 4) ───────────────────────────────────

    private fun oldKey(password: ByteArray): ByteArray? =
        openedBy(password) ?: openedBy(openingPassword(password))

    /** The key, if [password] is the one that opens the file. */
    private fun openedBy(password: ByteArray): ByteArray? {
        val md5 = MessageDigest.getInstance("MD5")
        md5.update(padded(password))
        md5.update(owner, 0, 32)
        for (shift in 0..24 step 8) md5.update((permissions shr shift).toByte())
        md5.update(id)
        if (revision >= 4 && !metadata) md5.update(ByteArray(4) { -1 })
        var digest = md5.digest()
        if (revision >= 3) repeat(50) { digest = md5.digest(digest.copyOf(keySize)) }
        val key = digest.copyOf(keySize)

        if (revision == 2) return key.takeIf { rc4(key, PADDING).contentEquals(user.copyOf(32)) }
        md5.update(PADDING)
        var check = md5.digest(id)
        for (round in 0..19) check = rc4(key.turned(round), check)
        return key.takeIf { check.contentEquals(user.copyOf(16)) }
    }

    /** The owner's password locks the opening one away: that, if [password] is the owner's. */
    private fun openingPassword(password: ByteArray): ByteArray {
        val md5 = MessageDigest.getInstance("MD5")
        var digest = md5.digest(padded(password))
        if (revision >= 3) repeat(50) { digest = md5.digest(digest) }
        val key = digest.copyOf(keySize)
        var opened = owner.copyOf(32)
        for (round in (if (revision == 2) 0 else 19) downTo 0) opened = rc4(key.turned(round), opened)
        return opened
    }

    private fun ByteArray.turned(round: Int) = ByteArray(size) { (this[it].toInt() xor round).toByte() }

    private fun padded(password: ByteArray) =
        ByteArray(32) { if (it < password.size) password[it] else PADDING[it - minOf(password.size, 32)] }

    /** Every object has a key of its own. */
    private fun objectKey(key: ByteArray, number: Int, generation: Int, salt: ByteArray): ByteArray {
        val md5 = MessageDigest.getInstance("MD5")
        md5.update(key)
        for (shift in 0..16 step 8) md5.update((number shr shift).toByte())
        for (shift in 0..8 step 8) md5.update((generation shr shift).toByte())
        return md5.digest(salt).copyOf(minOf(key.size + 5, 16))
    }

    // ── 256 bits (revisions 5 and 6) ────────────────────────────────────────

    private fun newKey(password: ByteArray): ByteArray? {
        val userHash = user.copyOf(48)
        if (hash(password, owner, 32, userHash).contentEquals(owner.copyOf(32))) {
            return unwrapped(hash(password, owner, 40, userHash), ownerKey)
        }
        if (hash(password, user, 32, NOTHING).contentEquals(user.copyOf(32))) {
            return unwrapped(hash(password, user, 40, NOTHING), userKey)
        }
        return null
    }

    private fun unwrapped(key: ByteArray, wrapped: ByteArray): ByteArray =
        cbc(Cipher.DECRYPT_MODE, key, ByteArray(16), wrapped.copyOf(32))

    /** The 8 bytes of salt are at [saltAt] in [salted]. */
    private fun hash(password: ByteArray, salted: ByteArray, saltAt: Int, extra: ByteArray): ByteArray {
        var hash = MessageDigest.getInstance("SHA-256").digest(password + salted.copyOfRange(saltAt, saltAt + 8) + extra)
        if (revision == 5) return hash
        var round = 0
        while (true) {
            val once = password + hash + extra
            val much = ByteArray(once.size * 64) { once[it % once.size] }
            val mixed = cbc(Cipher.ENCRYPT_MODE, hash.copyOf(16), hash.copyOfRange(16, 32), much)
            // The first 16 bytes as one number, modulo 3.
            val rest = (0 until 16).sumOf { mixed[it].toInt() and 0xFF } % 3
            hash = MessageDigest.getInstance(DIGESTS[rest]).digest(mixed)
            round++
            if (round >= 64 && (mixed.last().toInt() and 0xFF) <= round - 32) return hash.copyOf(32)
        }
    }

    // ── The ciphers ─────────────────────────────────────────────────────────

    private fun aes(key: ByteArray, data: ByteArray): ByteArray? {
        // An empty string stays one; anything else brings 16 bytes to start from.
        val whole = data.size / 16 * 16
        if (whole < 16) return null
        if (whole == 16) return NOTHING
        val plain = cbc(Cipher.DECRYPT_MODE, key, data.copyOf(16), data.copyOfRange(16, whole))
        val fill = plain.last().toInt() and 0xFF
        return if (fill in 1..16) plain.copyOf(plain.size - fill) else plain
    }

    private fun cbc(mode: Int, key: ByteArray, start: ByteArray, data: ByteArray): ByteArray =
        Cipher.getInstance("AES/CBC/NoPadding")
            .apply { init(mode, SecretKeySpec(key, "AES"), IvParameterSpec(start)) }
            .doFinal(data)

    private fun rc4(key: ByteArray, data: ByteArray): ByteArray {
        val state = IntArray(256) { it }
        var j = 0
        for (i in 0..255) {
            j = (j + state[i] + (key[i % key.size].toInt() and 0xFF)) and 0xFF
            state[i] = state[j].also { state[j] = state[i] }
        }
        val out = ByteArray(data.size)
        var i = 0
        j = 0
        for (at in data.indices) {
            i = (i + 1) and 0xFF
            j = (j + state[i]) and 0xFF
            state[i] = state[j].also { state[j] = state[i] }
            out[at] = (data[at].toInt() xor state[(state[i] + state[j]) and 0xFF]).toByte()
        }
        return out
    }

    private fun PdfValue.Dictionary.count(key: String, otherwise: Int = 0): Int =
        (this[key] as? PdfValue.Number)?.int ?: otherwise

    private fun PdfValue.Dictionary.bytes(key: String): ByteArray = (this[key] as? PdfValue.Text)?.bytes ?: NOTHING

    private companion object {
        val NOTHING = ByteArray(0)
        val SALT_NONE = NOTHING
        val SALT_AES = "sAlT".toByteArray(Charsets.ISO_8859_1)
        val DIGESTS = arrayOf("SHA-256", "SHA-384", "SHA-512")

        /** What a short password is filled up with. */
        val PADDING = intArrayOf(
            0x28, 0xBF, 0x4E, 0x5E, 0x4E, 0x75, 0x8A, 0x41, 0x64, 0x00, 0x4E, 0x56, 0xFF, 0xFA, 0x01, 0x08,
            0x2E, 0x2E, 0x00, 0xB6, 0xD0, 0x68, 0x3E, 0x80, 0x2F, 0x0C, 0xA9, 0xFE, 0x64, 0x53, 0x69, 0x7A,
        ).let { values -> ByteArray(32) { values[it].toByte() } }
    }
}
