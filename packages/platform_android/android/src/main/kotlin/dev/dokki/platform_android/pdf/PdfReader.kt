package dev.dokki.platform_android.pdf

/** A value written in a PDF, and where in the file it is written. */
internal sealed class PdfValue(val from: Int, val to: Int) {
    class Number(from: Int, to: Int, val value: Double) : PdfValue(from, to) {
        val int: Int get() = value.toInt()
    }

    class Name(from: Int, to: Int, val name: String) : PdfValue(from, to)

    /** A string, `(…)` or `<…>`, as the bytes it stands for. */
    class Text(from: Int, to: Int, val bytes: ByteArray) : PdfValue(from, to)

    /** `12 0 R`: the value is that object's. */
    class Reference(from: Int, to: Int, val number: Int) : PdfValue(from, to)

    class Array(from: Int, to: Int, val items: List<PdfValue>) : PdfValue(from, to)

    class Dictionary(from: Int, to: Int, val entries: Map<String, Entry>) : PdfValue(from, to) {
        operator fun get(key: String): PdfValue? = entries[key]?.value
    }

    /** `true`, `false`, `null`, or something no PDF should hold. */
    class Word(from: Int, to: Int, val word: String) : PdfValue(from, to)
}

/** What a dictionary holds under a key that is written at [keyFrom]. */
internal class Entry(val keyFrom: Int, val value: PdfValue)

/** This is no PDF, or one too damaged to go on with. */
internal class PdfUnreadable(what: String) : Exception(what)

/**
 * Reads the values a PDF is written in, from [at] on (ISO 32000-1, 7.2 and
 * 7.3). It knows nothing of what they mean. The file comes from anywhere:
 * whatever it holds, reading ends, and never outside of it.
 */
internal class PdfReader(private val file: ByteArray, var at: Int = 0) {
    val atEnd: Boolean get() = at >= file.size

    /** Every string read since it was last emptied. */
    val texts = mutableListOf<PdfValue.Text>()

    fun peek(ahead: Int = 0): Int = if (at + ahead < file.size) file[at + ahead].toInt() and 0xFF else -1

    fun skipSpace() {
        while (at < file.size) {
            val c = peek()
            if (c == '%'.code) {
                while (at < file.size && peek() != CR && peek() != LF) at++
            } else if (isSpace(c)) {
                at++
            } else {
                return
            }
        }
    }

    /** Whether [word] stands here, as a word of its own. */
    fun isAt(word: String): Boolean {
        if (at + word.length > file.size) return false
        for (i in word.indices) if (file[at + i].toInt() != word[i].code) return false
        return !isRegular(peek(word.length))
    }

    /** Goes past [word] if it stands here. */
    fun take(word: String): Boolean = isAt(word).also { if (it) at += word.length }

    /** A whole number without a sign, or `null` with nothing read. */
    fun takeCount(): Int? {
        val from = at
        var value = 0L
        while (peek() in DIGITS && at - from < 10) value = value * 10 + (file[at++] - '0'.code.toByte())
        if (at == from || isRegular(peek()) || value > Int.MAX_VALUE) {
            at = from
            return null
        }
        return value.toInt()
    }

    /** On to where another word may start. */
    fun skipWord() {
        at++
        while (at < file.size && isRegular(peek())) at++
    }

    fun value(depth: Int = 0): PdfValue {
        if (depth > MAX_DEPTH) throw PdfUnreadable("too deep")
        skipSpace()
        val from = at
        return when (val c = peek()) {
            -1 -> throw PdfUnreadable("ends in a value")
            '/'.code -> name()
            '('.code -> literal()
            '['.code -> array(depth)
            '<'.code -> if (peek(1) == '<'.code) dictionary(depth) else hex()
            in DIGITS, '+'.code, '-'.code, '.'.code -> numberOrReference()
            else -> {
                if (isRegular(c)) while (isRegular(peek())) at++ else at++
                PdfValue.Word(from, at, String(file, from, minOf(at - from, 16), Charsets.ISO_8859_1))
            }
        }
    }

    private fun name(): PdfValue.Name {
        val from = at++
        val out = StringBuilder()
        while (isRegular(peek())) {
            val c = file[at++].toInt() and 0xFF
            val high = digit(peek())
            val low = digit(peek(1))
            if (c == '#'.code && high >= 0 && low >= 0) {
                out.append((high * 16 + low).toChar())
                at += 2
            } else {
                out.append(c.toChar())
            }
        }
        return PdfValue.Name(from, at, out.toString())
    }

    private fun numberOrReference(): PdfValue {
        val from = at
        val number = takeCount()
        if (number != null) {
            val end = at
            skipSpace()
            if (takeCount() != null) {
                skipSpace()
                if (take("R")) return PdfValue.Reference(from, at, number)
            }
            at = end
            return PdfValue.Number(from, end, number.toDouble())
        }
        while (peek() in DIGITS || peek() == '+'.code || peek() == '-'.code || peek() == '.'.code) at++
        val text = String(file, from, minOf(at - from, 32), Charsets.ISO_8859_1)
        return PdfValue.Number(from, at, text.toDoubleOrNull() ?: 0.0)
    }

    private fun array(depth: Int): PdfValue.Array {
        val from = at++
        val items = mutableListOf<PdfValue>()
        while (true) {
            skipSpace()
            if (peek() == ']'.code) {
                at++
                return PdfValue.Array(from, at, items)
            }
            // A closing that is missing: the rest is not this array's.
            if (isAt("endobj") || isAt("stream")) return PdfValue.Array(from, at, items)
            items += value(depth + 1)
        }
    }

    private fun dictionary(depth: Int): PdfValue.Dictionary {
        val from = at
        at += 2
        val entries = LinkedHashMap<String, Entry>()
        while (true) {
            skipSpace()
            if (peek() == '>'.code && peek(1) == '>'.code) {
                at += 2
                return PdfValue.Dictionary(from, at, entries)
            }
            if (atEnd || isAt("endobj") || isAt("stream")) return PdfValue.Dictionary(from, at, entries)
            if (peek() != '/'.code) {
                // Something without a key: not anybody's.
                value(depth + 1)
                continue
            }
            val key = name()
            skipSpace()
            if (peek() == '>'.code && peek(1) == '>'.code) continue
            entries[key.name] = Entry(key.from, value(depth + 1))
        }
    }

    private fun literal(): PdfValue.Text {
        val from = at++
        val out = Bytes()
        var open = 1
        while (at < file.size) {
            val c = file[at++].toInt() and 0xFF
            when (c) {
                '('.code -> open++
                ')'.code -> if (--open == 0) return text(from, out)
                '\\'.code -> {
                    escaped(out)
                    continue
                }
            }
            out.add(c)
        }
        throw PdfUnreadable("ends in a string")
    }

    private fun escaped(out: Bytes) {
        val c = peek()
        at++
        when (c) {
            'n'.code -> out.add(LF)
            'r'.code -> out.add(CR)
            't'.code -> out.add(9)
            'b'.code -> out.add(8)
            'f'.code -> out.add(12)
            // A line that goes on in the next.
            CR -> if (peek() == LF) at++
            LF -> Unit
            in '0'.code..'7'.code -> {
                var value = c - '0'.code
                for (i in 0 until 2) if (peek() in '0'.code..'7'.code) value = value * 8 + (file[at++] - '0'.code.toByte())
                out.add(value and 0xFF)
            }
            else -> if (c >= 0) out.add(c)
        }
    }

    private fun hex(): PdfValue.Text {
        val from = at++
        val out = Bytes()
        var high = -1
        while (at < file.size) {
            val c = file[at++].toInt() and 0xFF
            if (c == '>'.code) {
                if (high >= 0) out.add(high * 16)
                return text(from, out)
            }
            val value = digit(c)
            if (value < 0) continue
            if (high < 0) {
                high = value
            } else {
                out.add(high * 16 + value)
                high = -1
            }
        }
        throw PdfUnreadable("ends in a string")
    }

    private fun text(from: Int, bytes: Bytes) = PdfValue.Text(from, at, bytes.toByteArray()).also { texts += it }

    companion object {
        private const val MAX_DEPTH = 100
        private val DIGITS = '0'.code..'9'.code
        const val LF = 10
        const val CR = 13

        fun isSpace(c: Int): Boolean = c == 32 || c == LF || c == CR || c == 9 || c == 12 || c == 0

        /** Part of a word: neither space, nor one of the signs that end one. */
        fun isRegular(c: Int): Boolean = c >= 0 && !isSpace(c) && c != '/'.code && c != '('.code && c != ')'.code &&
            c != '<'.code && c != '>'.code && c != '['.code && c != ']'.code && c != '{'.code && c != '}'.code &&
            c != '%'.code

        private fun digit(c: Int): Int = when (c) {
            in '0'.code..'9'.code -> c - '0'.code
            in 'a'.code..'f'.code -> c - 'a'.code + 10
            in 'A'.code..'F'.code -> c - 'A'.code + 10
            else -> -1
        }
    }
}

/** Bytes, one after the other. */
internal class Bytes {
    private var held = ByteArray(32)
    private var size = 0

    fun add(byte: Int) {
        if (size == held.size) held = held.copyOf(size * 2)
        held[size++] = byte.toByte()
    }

    fun toByteArray(): ByteArray = held.copyOf(size)
}
