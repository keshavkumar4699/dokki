package dev.dokki.platform_android.pdf

import java.io.ByteArrayOutputStream

/**
 * Takes the lock off a PDF, given its password. Android itself opens a
 * locked PDF only from Android 15 on, and the papers people need most come
 * locked: an e-Aadhaar, an e-PAN, a bank statement.
 *
 * Every string and stream is opened where it stands: none gets longer, so
 * the file's own index stays right and is left alone. The few strings that
 * would not fit any more are written again at the end, the way a PDF is
 * changed by any other program (an incremental update). Nothing is taken
 * apart, drawn or run here; that is the phone's own reader's work.
 *
 * [file] is changed by [unlock]; it must be a copy.
 */
internal class PdfUnlocker(private val file: ByteArray) {
    /** A stream's bytes. Its end is a guess where [exact] is not set: then it may be up to [most]. */
    private class Data(val from: Int, val to: Int, val most: Int = to, val exact: Boolean = false)

    /** An object of the file: its value from [valueFrom] on, and after it maybe a stream. */
    private class Found(val number: Int, val generation: Int, val valueFrom: Int, val to: Int, val data: Data?)

    private class Patch(val from: Int, val to: Int, val bytes: ByteArray) {
        val fits: Boolean get() = bytes.size <= to - from
    }

    private val objects = mutableListOf<Found>()

    /** The object of a number: the last one written, if there are several. */
    private val current = HashMap<Int, Found>()

    /** Where the file says what it is made of and how it is locked. */
    private val trailers = mutableListOf<PdfValue.Dictionary>()
    private val start = maxOf(0, find("%PDF-", 0, 1024))

    /** Where the file's index is, from [start]. */
    private var index = -1

    private val lock: PdfLock?
    private val lockNumber: Int

    init {
        scan()
        val entry = trailers.lastOrNull { it["Encrypt"] != null }
        val value = entry?.get("Encrypt")
        lockNumber = (value as? PdfValue.Reference)?.number ?: -1
        val dictionary = resolved(value) as? PdfValue.Dictionary
        lock = dictionary?.let {
            val ids = (entry?.get("ID") ?: trailers.firstNotNullOfOrNull { trailer -> trailer["ID"] })
            val first = ((resolved(ids) as? PdfValue.Array)?.items?.firstOrNull() as? PdfValue.Text)?.bytes
            PdfLock(it, first ?: ByteArray(0))
        }
        if (value != null && lock == null) throw PdfUnreadable("lock missing")
    }

    val locked: Boolean get() = lock != null

    /** The file without its lock, or `null` when [password] is not the one. */
    fun unlock(password: String): ByteArray? {
        val lock = lock ?: return file
        val key = lock.key(password) ?: return null
        val moved = mutableListOf<Pair<Found, ByteArray>>()
        for (found in objects) {
            if (found.number == lockNumber) continue
            val patches = opened(found, lock, key)
            if (patches.all { it.fits }) {
                patches.forEach(::write)
            } else if (current[found.number] === found) {
                moved += found to rewritten(found, patches)
            }
        }
        for (trailer in trailers) {
            trailer.entries["Encrypt"]?.let { write(Patch(it.keyFrom, it.value.to, ByteArray(0))) }
        }
        return if (moved.isEmpty()) file else file + update(moved)
    }

    // ── Finding everything ──────────────────────────────────────────────────

    /** Goes through the file once, from object to object, without trusting its index. */
    private fun scan() {
        val reader = PdfReader(file, start)
        while (true) {
            reader.skipSpace()
            if (reader.atEnd) return
            val number = reader.takeCount()
            if (number != null) {
                val next = reader.at
                if (!takeObject(reader, number)) reader.at = next
            } else if (reader.take("trailer")) {
                val at = reader.at
                (read(reader) as? PdfValue.Dictionary)?.let { trailers += it } ?: run { reader.at = at }
            } else if (reader.take("startxref")) {
                reader.skipSpace()
                reader.takeCount()?.let { index = it }
            } else {
                reader.skipWord()
            }
        }
    }

    /** `12 0 obj … endobj`, its number just read. */
    private fun takeObject(reader: PdfReader, number: Int): Boolean {
        reader.skipSpace()
        val generation = reader.takeCount() ?: return false
        reader.skipSpace()
        if (!reader.take("obj")) return false
        val valueFrom = reader.at
        val value = read(reader) ?: return false
        var to = reader.at
        reader.skipSpace()
        var data: Data? = null
        if (value is PdfValue.Dictionary && reader.take("stream")) {
            while (reader.peek() == ' '.code || reader.peek() == '\t'.code) reader.at++
            if (reader.peek() == PdfReader.CR) reader.at++
            if (reader.peek() == PdfReader.LF) reader.at++
            data = dataAt(reader.at, (value["Length"] as? PdfValue.Number)?.int)
            reader.at = data.most
            while (PdfReader.isSpace(reader.peek())) reader.at++
            to = if (reader.take("endstream")) reader.at else data.most
        } else {
            reader.at = to
        }
        if (value is PdfValue.Dictionary && value.isNamed("Type", "XRef")) {
            // The file's index as a stream; never locked, and a trailer too.
            trailers += value
            return true
        }
        if (objects.size >= MAX_OBJECTS) throw PdfUnreadable("too many objects")
        val found = Found(number, generation, valueFrom, to, data)
        objects += found
        current[number] = found
        return true
    }

    private fun read(reader: PdfReader): PdfValue? = try {
        reader.texts.clear()
        reader.value()
    } catch (_: PdfUnreadable) {
        null
    }

    /** The stream that starts at [from]: [length] bytes if its end is there, else up to its end. */
    private fun dataAt(from: Int, length: Int?): Data {
        if (length != null && length >= 0 && length <= file.size - from) {
            val reader = PdfReader(file, from + length)
            while (PdfReader.isSpace(reader.peek())) reader.at++
            if (reader.isAt("endstream")) return Data(from, from + length, exact = true)
        }
        var most = find("endstream", from)
        if (most < 0) most = find("endobj", from)
        if (most < 0) most = file.size
        // The line's end before the word is not part of it.
        var to = most
        if (to > from && file[to - 1].toInt() == PdfReader.LF) to--
        if (to > from && file[to - 1].toInt() == PdfReader.CR) to--
        return Data(from, to, most)
    }

    private fun find(word: String, from: Int, within: Int = Int.MAX_VALUE): Int {
        val last = minOf(file.size.toLong() - word.length, from.toLong() + within).toInt()
        for (at in from..last) {
            var i = 0
            while (i < word.length && file[at + i].toInt() == word[i].code) i++
            if (i == word.length) return at
        }
        return -1
    }

    /** What [value] stands for: itself, or the value of the object it points to. */
    private fun resolved(value: PdfValue?): PdfValue? {
        if (value !is PdfValue.Reference) return value
        val found = current[value.number] ?: return null
        return read(PdfReader(file, found.valueFrom)).takeIf { it !is PdfValue.Reference }
    }

    private fun PdfValue.Dictionary.isNamed(key: String, name: String) = (this[key] as? PdfValue.Name)?.name == name

    // ── Opening it ──────────────────────────────────────────────────────────

    /** What [found] is without the lock, as changes to what is in the file. */
    private fun opened(found: Found, lock: PdfLock, key: ByteArray): List<Patch> {
        val reader = PdfReader(file, found.valueFrom)
        val value = read(reader) ?: return emptyList()
        val patches = mutableListOf<Patch>()
        for (text in reader.texts) {
            val plain = lock.open(lock.strings, key, found.number, found.generation, text.bytes) ?: continue
            patches += Patch(text.from, text.to, literal(plain))
        }
        if (found.data == null || value !is PdfValue.Dictionary) return patches
        val kind = kindOf(value, lock)
        val length = value["Length"]
        var data: Data = found.data
        // A length that is written elsewhere may have come after the stream.
        if (length is PdfValue.Reference) data = dataAt(data.from, (resolved(length) as? PdfValue.Number)?.int)
        var to = data.to
        if (!data.exact && (kind == PdfLock.Kind.AES128 || kind == PdfLock.Kind.AES256)) {
            // These come in blocks: what looked like the line's end may be the last of one.
            to = (data.to..data.most).firstOrNull { (it - data.from) % 16 == 0 } ?: to
        }
        val plain = lock.open(kind, key, found.number, found.generation, file.copyOfRange(data.from, to))
            ?: return patches
        patches += Patch(data.from, to, plain)
        if (length != null && plain.size != to - data.from) lengthOf(length, plain.size)?.let { patches += it }
        return patches
    }

    private fun kindOf(stream: PdfValue.Dictionary, lock: PdfLock): PdfLock.Kind {
        if (!lock.metadata && stream.isNamed("Type", "Metadata")) return PdfLock.Kind.NONE
        // A stream may name a lock of its own, or none.
        val filters = stream["Filter"].let { (it as? PdfValue.Array)?.items ?: listOf(it) }
        val own = filters.indexOfFirst { (it as? PdfValue.Name)?.name == "Crypt" }
        if (own < 0) return lock.streams
        val parameters = stream["DecodeParms"].let { (it as? PdfValue.Array)?.items ?: listOf(it) }
        val name = (resolved(parameters.getOrNull(own)) as? PdfValue.Dictionary)?.get("Name") as? PdfValue.Name
        return lock.kindOf(name?.name)
    }

    /** A stream's new length in the place of [old]; of a reference too, where there is room for it. */
    private fun lengthOf(old: PdfValue, length: Int): Patch? {
        val bytes = length.toString().toByteArray(Charsets.ISO_8859_1)
        var to = old.to
        if (old is PdfValue.Reference) {
            while (to < file.size && PdfReader.isSpace(file[to].toInt())) to++
            if (to < file.size && PdfReader.isRegular(file[to].toInt() and 0xFF)) to = old.to
            // The bytes that are left over do no harm behind the stream.
            if (bytes.size > to - old.from) return null
        }
        return Patch(old.from, to, bytes)
    }

    /** [bytes] as a PDF writes a string. */
    private fun literal(bytes: ByteArray): ByteArray {
        val out = Bytes()
        out.add('('.code)
        for (byte in bytes) {
            val c = byte.toInt() and 0xFF
            if (c == '('.code || c == ')'.code || c == '\\'.code) out.add('\\'.code)
            if (c == PdfReader.CR) {
                out.add('\\'.code)
                out.add('r'.code)
            } else {
                out.add(c)
            }
        }
        out.add(')'.code)
        return out.toByteArray()
    }

    private fun write(patch: Patch) {
        patch.bytes.copyInto(file, patch.from)
        file.fill(' '.code.toByte(), patch.from + patch.bytes.size, patch.to)
    }

    // ── What did not fit ────────────────────────────────────────────────────

    /** [found] once more, with [patches] as long as they are. */
    private fun rewritten(found: Found, patches: List<Patch>): ByteArray {
        val out = ByteArrayOutputStream()
        out.text("${found.number} ${found.generation} obj")
        var at = found.valueFrom
        for (patch in patches.sortedBy { it.from }) {
            out.write(file, at, patch.from - at)
            out.write(patch.bytes, 0, patch.bytes.size)
            at = patch.to
        }
        out.write(file, at, maxOf(0, found.to - at))
        out.text("\nendobj\n")
        return out.toByteArray()
    }

    /** What goes behind the file: the [moved] objects, and where they are now. */
    private fun update(moved: List<Pair<Found, ByteArray>>): ByteArray {
        val out = ByteArrayOutputStream()
        fun here() = file.size - start + out.size()
        out.text("\n")
        val places = moved.sortedBy { it.first.number }.map { (found, bytes) ->
            val at = here()
            out.write(bytes, 0, bytes.size)
            found to at
        }
        val root = trailers.lastOrNull { it["Root"] != null }?.get("Root")
        // Without a word on where to start there is nothing to go on from;
        // a reader then looks for the objects itself, and finds these last.
        if (root == null || index < 0) return out.toByteArray()
        val size = maxOf(
            current.keys.maxOrNull() ?: 0,
            trailers.maxOf { ((it["Size"] as? PdfValue.Number)?.int ?: 0) - 1 },
        ) + 1
        val more = "/Root ${String(file, root.from, root.to - root.from, Charsets.ISO_8859_1)} /Prev $index"
        val at = here()
        if (PdfReader(file, start + index).also { it.skipSpace() }.isAt("xref")) {
            out.text("xref\n")
            for ((found, place) in places) {
                out.text("${found.number} 1\n")
                out.text("${place.padded(10)} ${found.generation.padded(5)} n \n")
            }
            out.text("trailer\n<< /Size $size $more >>\n")
        } else {
            val rows = Bytes()
            for ((generation, place) in places.map { it.first.generation to it.second } + (0 to at)) {
                rows.add(1)
                for (shift in 24 downTo 0 step 8) rows.add(place shr shift)
                rows.add(generation shr 8)
                rows.add(generation)
            }
            val which = (places.map { it.first.number } + size).joinToString(" ") { "$it 1" }
            val data = rows.toByteArray()
            out.text("$size 0 obj\n<< /Type /XRef /Size ${size + 1} $more /W [1 4 2] /Index [$which] ")
            out.text("/Length ${data.size} >>\nstream\n")
            out.write(data, 0, data.size)
            out.text("\nendstream\nendobj\n")
        }
        out.text("startxref\n$at\n%%EOF\n")
        return out.toByteArray()
    }

    private fun Int.padded(size: Int) = toString().padStart(size, '0')

    private fun ByteArrayOutputStream.text(text: String) = write(text.toByteArray(Charsets.ISO_8859_1), 0, text.length)

    private companion object {
        const val MAX_OBJECTS = 500_000
    }
}
