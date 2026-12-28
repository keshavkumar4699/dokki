package dev.dokki.platform_android

import dev.dokki.platform_android.pdf.PdfLockUnknown
import dev.dokki.platform_android.pdf.PdfReader
import dev.dokki.platform_android.pdf.PdfUnlocker
import dev.dokki.platform_android.pdf.PdfUnreadable
import dev.dokki.platform_android.pdf.PdfValue
import java.util.Random
import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

/**
 * Locked PDFs, opened: the papers of `tool/make_locked_pdfs.py`, one for
 * each kind of lock there is. What cannot be tested on this JVM, that the
 * phone's own reader then draws them, was compared page by page with the
 * same reader on a computer (PDFium): 176 papers locked by qpdf and 45
 * from other programs came out the same to the pixel.
 */
class PdfUnlockerTest {
    private val kinds = listOf("r2", "r3-tight", "r3-tight-streams", "r4", "r5", "r6")

    private fun paper(kind: String): ByteArray = javaClass.getResourceAsStream("/pdf/$kind.pdf")!!.readBytes()

    private fun ByteArray.text() = String(this, Charsets.ISO_8859_1)

    /** Every string in [file] outside of its streams, wherever it is. */
    private fun strings(file: ByteArray): List<ByteArray> {
        val reader = PdfReader(file)
        while (true) {
            reader.skipSpace()
            if (reader.atEnd) return reader.texts.map { it.bytes }
            if (reader.take("stream")) {
                reader.at = file.text().indexOf("endstream", reader.at)
            } else if (reader.peek() == '<'.code || reader.peek() == '('.code || reader.peek() == '['.code) {
                try {
                    reader.value()
                } catch (_: PdfUnreadable) {
                    return reader.texts.map { it.bytes }
                }
            } else {
                reader.skipWord()
            }
        }
    }

    private val colours = ByteArray(48) { byteArrayOf(0x28, 0x29, 0x5C, 0x0D, 0x0A, 0x28)[it % 6] }

    private fun assertOpen(kind: String, file: ByteArray?) {
        assertNotNull(file, kind)
        assertTrue("(SPECIMEN PAPER) Tj" in file.text(), "$kind: the words on the page")
        assertFalse("/Encrypt" in file.text(), "$kind: nothing says it is locked")
        val strings = strings(file)
        assertTrue(strings.any { it.contentEquals(colours) }, "$kind: the picture's colours")
        // With other objects in a stream of its own, there it is not written out.
        val packed = "/ObjStm" in file.text()
        assertTrue(packed || strings.any { it.text() == "Marks (2024) \\ copy" }, "$kind: the title")
        assertFalse(PdfUnlocker(file.copyOf()).locked, "$kind: it opens by itself")
    }

    @Test
    fun `every kind of lock opens with the paper's password`() {
        for (kind in kinds) {
            val unlocker = PdfUnlocker(paper(kind))
            assertTrue(unlocker.locked, kind)
            assertOpen(kind, unlocker.unlock("RAVI1990"))
        }
    }

    @Test
    fun `the owner's password opens it as well`() {
        for (kind in kinds) assertOpen(kind, PdfUnlocker(paper(kind)).unlock("owner-7"))
    }

    @Test
    fun `small letters and a space too many do not keep anyone out`() {
        for (kind in kinds) assertOpen(kind, PdfUnlocker(paper(kind)).unlock(" ravi1990 "))
    }

    @Test
    fun `another password opens nothing and changes nothing`() {
        for (kind in kinds) {
            val file = paper(kind)
            for (password in listOf("", "RAVI1991", "ravi", "रवि1990", "x".repeat(200))) {
                assertNull(PdfUnlocker(file).unlock(password), "$kind: $password")
            }
            assertContentEquals(paper(kind), file, kind)
        }
    }

    @Test
    fun `the file's index still points at every object`() {
        for (kind in kinds) {
            val file = PdfUnlocker(paper(kind)).unlock("RAVI1990")!!
            val reader = PdfReader(file)
            fun number(at: Int): Int {
                reader.at = at
                reader.skipSpace()
                return reader.takeCount()!!
            }
            val index = number(file.text().lastIndexOf("startxref") + 9)
            reader.at = index
            if (reader.take("xref")) {
                var rows = 0
                while (true) {
                    reader.skipSpace()
                    val first = reader.takeCount() ?: break
                    reader.skipSpace()
                    val count = reader.takeCount()!!
                    for (i in 0 until count) {
                        val place = number(reader.at)
                        number(reader.at)
                        reader.skipSpace()
                        val row = reader.at
                        if (reader.take("n")) {
                            assertEquals(first + i, number(place), "$kind: object ${first + i}")
                            rows++
                        }
                        reader.at = row + 1
                    }
                }
                assertTrue(rows > 0, kind)
            } else {
                // As a stream: at its own place, in its own words.
                val number = number(index)
                assertTrue(file.text().startsWith("$number 0 obj", index), kind)
            }
        }
    }

    @Test
    fun `what comes before and after the file does not matter`() {
        for (kind in kinds) {
            val file = "HTTP/1.1 200 OK\r\n\r\n".toByteArray() + paper(kind) + "\r\n<html>".toByteArray()
            assertOpen(kind, PdfUnlocker(file).unlock("RAVI1990"))
        }
    }

    @Test
    fun `a lock that is not opened by a password is said to be another`() {
        val file = "%PDF-1.7\n1 0 obj\n<< /Filter /Adobe.PubSec /V 4 >>\nendobj\ntrailer << /Encrypt 1 0 R >>\n"
        assertFailsWith<PdfLockUnknown> { PdfUnlocker(file.toByteArray()) }
    }

    @Test
    fun `a paper without a lock stays as it is`() {
        val file = "%PDF-1.7\n1 0 obj\n<< /Type /Catalog >>\nendobj\ntrailer << /Root 1 0 R >>\n".toByteArray()
        val unlocker = PdfUnlocker(file)
        assertFalse(unlocker.locked)
        assertContentEquals(file.copyOf(), unlocker.unlock(""))
    }

    @Test
    fun `a broken file is an answer, never a crash`() {
        val random = Random(11)
        val words = listOf("(", "<<", "[", "obj", "stream\n", ">>", "1 0 obj ", "endstream", " R", "\\", "%", "<")
        repeat(600) { round ->
            var file = paper(kinds[round % kinds.size])
            repeat(1 + random.nextInt(12)) {
                val at = 1 + random.nextInt(file.size - 1)
                file = when (random.nextInt(4)) {
                    0, 1 -> file.also { it[at] = random.nextInt(256).toByte() }
                    2 -> file.copyOf(at) + file.copyOfRange(minOf(file.size, at + random.nextInt(40)), file.size)
                    else -> file.copyOf(at) + words[random.nextInt(words.size)].toByteArray() +
                        file.copyOfRange(at, file.size)
                }
            }
            try {
                PdfUnlocker(file).unlock("RAVI1990")
            } catch (_: PdfUnreadable) {
            } catch (_: PdfLockUnknown) {
            }
        }
    }

    @Test
    fun `values are read as they are written`() {
        fun value(text: String) = PdfReader(text.toByteArray(Charsets.ISO_8859_1)).value()
        fun string(text: String) = (value(text) as PdfValue.Text).bytes.text()
        assertEquals("a(b)c", string("(a(b)c)"))
        assertEquals("(\\)\r\n\t", string("(\\(\\\\\\)\\r\\n\\t)"))
        assertEquals("A1", string("(\\1011)"))
        assertEquals("onetwo", string("(one\\\r\ntwo)"))
        assertEquals("Hi0", string("<48 69 3>"))
        assertEquals("A B", (value("/A#20B") as PdfValue.Name).name)
        assertEquals(-4.5, (value("-4.5 ") as PdfValue.Number).value)
        val dictionary = value("<< /A 12 0 R /B [1 2 0 R (x)] /C << /D null >> % why\n /E 7>>") as PdfValue.Dictionary
        assertEquals(12, (dictionary["A"] as PdfValue.Reference).number)
        assertEquals(3, (dictionary["B"] as PdfValue.Array).items.size)
        assertEquals("null", ((dictionary["C"] as PdfValue.Dictionary)["D"] as PdfValue.Word).word)
        assertEquals(7, (dictionary["E"] as PdfValue.Number).int)
    }
}
