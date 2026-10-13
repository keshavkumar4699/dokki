package dev.dokki.platform_android

import dev.dokki.platform_android.crypto.EnvelopeFormat
import dev.dokki.platform_android.crypto.EnvelopeFormatException
import dev.dokki.platform_android.crypto.EnvelopeHeader
import dev.dokki.platform_android.crypto.EnvelopePurposeMismatch
import dev.dokki.platform_android.crypto.EnvelopeReader
import dev.dokki.platform_android.crypto.EnvelopeWriter
import dev.dokki.platform_android.crypto.TagVerificationFailed
import dev.dokki.platform_android.keystore.KeySession
import dev.dokki.platform_android.keystore.LockedException
import java.io.ByteArrayOutputStream
import java.security.MessageDigest
import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNotEquals
import kotlin.test.assertTrue

/**
 * JVM tests for the Kotlin Envelope-v1 framing (§7.2, §13.4): round trip,
 * the tamper matrix, truncation, reorder, purpose binding, and the
 * cross-language known-answer file sealed by the Dart `EnvelopeCipher`
 * (`packages/vault_crypto/test/envelope_kat_generator_test.dart`).
 */
class EnvelopeTest {
    private val masterKey = ByteArray(32) { it.toByte() }

    private fun session(): KeySession = KeySession().also { it.bindMasterKey(1, masterKey.copyOf(), active = true) }

    private fun pattern(n: Int) = ByteArray(n) { (it * 7 % 251).toByte() }

    private fun seal(plaintext: ByteArray, purpose: Int = 1, session: KeySession = session()): ByteArray {
        val out = ByteArrayOutputStream()
        EnvelopeWriter(session).seal(out, plaintext, 1, purpose)
        return out.toByteArray()
    }

    // ── Round trips ────────────────────────────────────────────────────────

    @Test
    fun `seals and opens an empty payload, a one-chunk payload and a multi-chunk payload`() {
        for (size in listOf(0, 1, 1000, EnvelopeFormat.CHUNK_SIZE - 1, EnvelopeFormat.CHUNK_SIZE, EnvelopeFormat.CHUNK_SIZE + 1, 3 * EnvelopeFormat.CHUNK_SIZE + 17)) {
            val plaintext = pattern(size)
            val sealed = seal(plaintext)
            val chunks = size / EnvelopeFormat.CHUNK_SIZE + 1
            assertEquals(107 + size + 16 * chunks, sealed.size, "size $size")
            assertContentEquals(plaintext, EnvelopeReader(session()).readAll(sealed, 1), "size $size")
        }
    }

    @Test
    fun `the header is what Dart writes and parses back`() {
        val sealed = seal(pattern(10))
        assertContentEquals("PVLT1".toByteArray(), sealed.copyOfRange(0, 5))
        val header = EnvelopeHeader.parse(sealed)
        assertEquals(1, header.keyEpoch)
        assertEquals(1, header.purpose)
        assertEquals(60, header.wrappedDek.size) // nonce 12 + dek 32 + tag 16
        assertEquals(16, header.streamSalt.size)
        assertEquals(107, header.encodedLength)
        assertContentEquals(sealed.copyOfRange(0, 107), header.toBytes())
    }

    @Test
    fun `seal info hashes the plaintext and the envelope BODY, and counts bytes exactly`() {
        val plaintext = pattern(70000)
        val out = ByteArrayOutputStream()
        val info = EnvelopeWriter(session()).seal(out, plaintext, 1, 2)
        val sha = MessageDigest.getInstance("SHA-256")
        assertEquals(sha.digest(plaintext).joinToString("") { "%02x".format(it) }, info.plaintextSha256)
        // The header is what key rotation rewrites (§8.6): the digest
        // starts after it, so a rewrapped file keeps its ciphertext_sha256.
        val sealed = out.toByteArray()
        val headerLength = EnvelopeHeader.parse(sealed).encodedLength
        assertEquals(
            sha.digest(sealed.copyOfRange(headerLength, sealed.size)).joinToString("") { "%02x".format(it) },
            info.ciphertextSha256,
        )
        assertEquals(70000L, info.plaintextSize)
        assertEquals(out.size().toLong(), info.ciphertextSize)
        assertEquals(1, info.keyEpoch)
    }

    @Test
    fun `rewrapDek moves a sealed file's DEK to a new epoch, any purpose`() {
        // §8.6 step 4 on the JVM: seal under epoch 1 (purpose 2 = a
        // thumbnail, purpose 1 = an asset), bind a second master key as
        // epoch 2, rewrap the header's DEK 1 → 2, and open the body with
        // the rewrapped DEK under epoch 2.
        for (purpose in intArrayOf(1, 2, 3)) {
            val s = session()
            val sealed = seal(pattern(5000), purpose = purpose, session = s)
            val header = EnvelopeHeader.parse(sealed)
            s.bindMasterKey(2, ByteArray(32) { (it * 13 + 1).toByte() }, active = true)
            val rewrapped = s.rewrapDek(header.wrappedDek, 1, 2, purpose)
            assertNotEquals(header.wrappedDek.toList(), rewrapped.toList())
            // The same DEK: binding under epoch 2 decrypts what epoch 1 sealed.
            val keyId = s.bindWrapped(rewrapped, 2, purpose)
            val old = s.bindWrapped(header.wrappedDek, 1, purpose)
            val chunkNonce = EnvelopeFormat.chunkNonce(header.streamSalt, 0, 1)
            val body = sealed.copyOfRange(header.encodedLength, sealed.size)
            val viaOld = s.decryptChunk(old, header.streamSalt, chunkNonce, header.chunkAad(0, 1), body)
            val viaNew = s.decryptChunk(keyId, header.streamSalt, chunkNonce, header.chunkAad(0, 1), body)
            assertContentEquals(viaOld, viaNew)
            assertContentEquals(pattern(5000), viaNew)
        }
    }

    @Test
    fun `no plaintext byte survives in the sealed form`() {
        val plaintext = "PASSPORT-NUMBER-X1234567 ".repeat(200).toByteArray()
        val sealed = seal(plaintext)
        val window = "PASSPORT".toByteArray()
        for (i in 0..sealed.size - window.size) {
            assertTrue(!sealed.copyOfRange(i, i + window.size).contentEquals(window), "plaintext at $i")
        }
    }

    // ── Cross-language KAT ─────────────────────────────────────────────────

    @Test
    fun `opens the envelope the Dart EnvelopeCipher sealed`() {
        val sealed = javaClass.getResourceAsStream("/envelope_kat.bin")!!.readBytes()
        assertEquals(300139, sealed.size)
        assertEquals(EnvelopeFormat.ALG_ID_CURRENT, sealed[6].toInt())
        assertContentEquals(pattern(300000), EnvelopeReader(session()).readAll(sealed, 1))
    }

    @Test
    fun `opens a legacy alg-1 envelope from before Phase 9`() {
        val sealed = javaClass.getResourceAsStream("/envelope_kat_legacy.bin")!!.readBytes()
        assertEquals(EnvelopeFormat.ALG_ID_LEGACY, sealed[6].toInt())
        val header = EnvelopeHeader.parse(sealed)
        assertContentEquals(header.headerTag, header.chunkAadAnchor)
        assertContentEquals(pattern(300000), EnvelopeReader(session()).readAll(sealed, 1))
    }

    @Test
    fun `writes the current format and still round-trips a legacy seal`() {
        val plaintext = pattern(EnvelopeFormat.CHUNK_SIZE + 9)
        assertEquals(EnvelopeFormat.ALG_ID_CURRENT, seal(plaintext)[6].toInt())
        val out = ByteArrayOutputStream()
        EnvelopeWriter(session()).seal(out, plaintext, 1, 1, EnvelopeFormat.ALG_ID_LEGACY)
        val legacy = out.toByteArray()
        assertEquals(EnvelopeFormat.ALG_ID_LEGACY, legacy[6].toInt())
        assertContentEquals(plaintext, EnvelopeReader(session()).readAll(legacy, 1))
        // The alg byte is under the header tag on both versions.
        for (bytes in listOf(seal(plaintext), legacy)) {
            val flipped = bytes.copyOf().also { it[6] = (if (it[6].toInt() == 1) 2 else 1).toByte() }
            assertFailsWith<TagVerificationFailed> { EnvelopeReader(session()).readAll(flipped, 1) }
        }
        val unknown = seal(plaintext).copyOf().also { it[6] = 3 }
        assertFailsWith<EnvelopeFormatException> { EnvelopeReader(session()).readAll(unknown, 1) }
    }

    // ── Tamper matrix ──────────────────────────────────────────────────────

    @Test
    fun `a flipped bit anywhere in the body fails the tag`() {
        val sealed = seal(pattern(EnvelopeFormat.CHUNK_SIZE + 500))
        for (offset in listOf(107, 107 + 1000, 107 + EnvelopeFormat.CHUNK_SIZE + 3, sealed.size - 1)) {
            val tampered = sealed.copyOf().also { it[offset] = (it[offset].toInt() xor 0x01).toByte() }
            assertFailsWith<TagVerificationFailed>("offset $offset") { EnvelopeReader(session()).readAll(tampered, 1) }
        }
    }

    @Test
    fun `a flipped bit in the header fails the header tag before any chunk`() {
        val sealed = seal(pattern(100))
        for (offset in listOf(7, 8, 11, 12, 20, 80, 106)) {
            val tampered = sealed.copyOf().also { it[offset] = (it[offset].toInt() xor 0x80).toByte() }
            val failure = runCatching { EnvelopeReader(session()).readAll(tampered, 1) }.exceptionOrNull()
            assertTrue(
                failure is TagVerificationFailed || failure is EnvelopeFormatException ||
                    failure is EnvelopePurposeMismatch || failure is LockedException,
                "offset $offset: $failure",
            )
        }
    }

    @Test
    fun `truncation is detected, not silently accepted`() {
        val sealed = seal(pattern(2 * EnvelopeFormat.CHUNK_SIZE + 10))
        // Cut inside the final chunk.
        assertFailsWith<TagVerificationFailed> { EnvelopeReader(session()).readAll(sealed.copyOfRange(0, sealed.size - 5), 1) }
        // Cut exactly after a non-final chunk: the final chunk is missing.
        val afterFirst = 107 + EnvelopeFormat.CHUNK_SIZE + 16
        assertFailsWith<EnvelopeFormatException> { EnvelopeReader(session()).readAll(sealed.copyOfRange(0, afterFirst), 1) }
        // Cut inside the header.
        assertFailsWith<EnvelopeFormatException> { EnvelopeReader(session()).readAll(sealed.copyOfRange(0, 50), 1) }
    }

    @Test
    fun `reordered chunks fail because the counter is in the nonce and aad`() {
        val sealed = seal(pattern(2 * EnvelopeFormat.CHUNK_SIZE + 10))
        val chunk = EnvelopeFormat.CHUNK_SIZE + 16
        val a = sealed.copyOfRange(107, 107 + chunk)
        val b = sealed.copyOfRange(107 + chunk, 107 + 2 * chunk)
        val swapped = sealed.copyOfRange(0, 107) + b + a + sealed.copyOfRange(107 + 2 * chunk, sealed.size)
        assertFailsWith<TagVerificationFailed> { EnvelopeReader(session()).readAll(swapped, 1) }
    }

    @Test
    fun `data after the final chunk is rejected`() {
        val sealed = seal(pattern(100))
        assertFailsWith<TagVerificationFailed> { EnvelopeReader(session()).readAll(sealed + ByteArray(20), 1) }
    }

    @Test
    fun `the purpose is bound, a thumbnail envelope will not open as an asset`() {
        val sealed = seal(pattern(100), purpose = 2)
        assertFailsWith<EnvelopePurposeMismatch> { EnvelopeReader(session()).readAll(sealed, 1) }
        assertContentEquals(pattern(100), EnvelopeReader(session()).readAll(sealed, 2))
    }

    @Test
    fun `a different master key cannot unwrap the dek`() {
        val sealed = seal(pattern(100))
        val other = KeySession().also { it.bindMasterKey(1, ByteArray(32) { (it + 1).toByte() }, active = true) }
        assertFailsWith<TagVerificationFailed> { EnvelopeReader(other).readAll(sealed, 1) }
    }

    @Test
    fun `a locked session cannot open anything`() {
        val sealed = seal(pattern(100))
        assertFailsWith<LockedException> { EnvelopeReader(KeySession()).readAll(sealed, 1) }
    }

    @Test
    fun `every seal uses a fresh dek and salt`() {
        val a = seal(pattern(100))
        val b = seal(pattern(100))
        assertNotEquals(EnvelopeHeader.parse(a).wrappedDek.toList(), EnvelopeHeader.parse(b).wrappedDek.toList())
        assertNotEquals(EnvelopeHeader.parse(a).streamSalt.toList(), EnvelopeHeader.parse(b).streamSalt.toList())
        assertNotEquals(a.copyOfRange(107, a.size).toList(), b.copyOfRange(107, b.size).toList())
    }
}
