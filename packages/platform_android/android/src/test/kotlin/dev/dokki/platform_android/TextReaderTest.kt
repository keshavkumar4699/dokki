package dev.dokki.platform_android

import dev.dokki.platform_android.imaging.TextFinder
import dev.dokki.platform_android.imaging.TextReader
import dev.dokki.platform_android.imaging.TextSigns
import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/**
 * Reading a paper (2026-12-28), the parts that need neither OpenCV nor the
 * networks: signs out of the network's answer, the order of the lines, the
 * size the finder looks at.
 */
class TextReaderTest {

    private val names = TextSigns.KNOWN.length + 1

    /** An answer of one step per sign of [steps]; '_' is "no sign here". */
    private fun answer(steps: String, sure: (Int) -> Float = { 0.9f }): FloatArray {
        val out = FloatArray(steps.length * names)
        steps.forEachIndexed { step, sign ->
            val name = if (sign == '_') 0 else TextSigns.KNOWN.indexOf(sign) + 1
            for (other in 0 until names) out[step * names + other] = (1 - sure(step)) / (names - 1)
            out[step * names + name] = sure(step)
        }
        return out
    }

    @Test
    fun `the network's names are where the converter left them`() {
        // tool/models/text.py keeps 112 signs; one more is "none".
        assertEquals(112, TextSigns.KNOWN.length)
        assertEquals('!', TextSigns.KNOWN.first())
        assertEquals('0', TextSigns.KNOWN[32])
        assertEquals('A', TextSigns.KNOWN[42])
        assertEquals('a', TextSigns.KNOWN[68])
        assertEquals('₹', TextSigns.KNOWN[110])
        assertEquals(' ', TextSigns.KNOWN.last())
    }

    @Test
    fun `a sign that several steps name is there once, a doubled one twice`() {
        assertEquals("BOOK 7", TextSigns.read(answer("_BB_OO_O_KK__ 77_"), 17f).text)
        assertEquals("", TextSigns.read(answer("____"), 4f).text)
        assertEquals("", TextSigns.read(FloatArray(0), 1f).text)
    }

    @Test
    fun `each sign is as sure as its surest step, and lies where it was seen`() {
        val signs = TextSigns.read(answer("_AA__B____") { if (it == 1) 0.5f else 0.75f }, 8f)

        assertEquals("AB", signs.text)
        assertContentEquals(floatArrayOf(0.75f, 0.75f), signs.sure)
        // Two steps from the first on, of eight that the line fills.
        assertEquals(2f / 8, signs.at[0])
        assertEquals(5.5f / 8, signs.at[1])
    }

    @Test
    fun `a sign's second choice comes along, taken where the first is surest`() {
        val answer = answer("OO_7") { if (it == 0) 0.5f else 0.6f }
        fun put(step: Int, sign: Char, sure: Float) {
            answer[step * names + TextSigns.KNOWN.indexOf(sign) + 1] = sure
        }
        put(0, 'Q', 0.4f)
        put(1, '0', 0.35f)
        put(3, '!', 0.1f)

        val signs = TextSigns.read(answer, 4f)

        assertEquals("O7", signs.text)
        assertEquals("0!", signs.rivals)
        assertContentEquals(floatArrayOf(0.35f, 0.1f), signs.rivalSure)
    }

    @Test
    fun `a sign seen past the line's end stays on the line`() {
        assertEquals(1f, TextSigns.read(answer("A____B"), 4f).at[1])
    }

    private fun box(left: Int, top: Int, right: Int, bottom: Int) = floatArrayOf(
        left.toFloat(), top.toFloat(), right.toFloat(), top.toFloat(),
        right.toFloat(), bottom.toFloat(), left.toFloat(), bottom.toFloat(),
    )

    @Test
    fun `lines are read from the top down, and from left to right side by side`() {
        val name = box(20, 100, 200, 130)
        val value = box(300, 104, 500, 136) // a little lower: the paper was held at an angle
        val title = box(100, 20, 400, 60)
        val last = box(20, 160, 400, 190)

        val order = TextReader.ordered(listOf(last, value, name, title))

        assertEquals(listOf(title, name, value, last), order)
    }

    @Test
    fun `a paper lying on its side is read along its own lines`() {
        /** [quad] turned a quarter clockwise with the paper, whose height was [h]. */
        fun side(quad: FloatArray, h: Int) = FloatArray(8) {
            if (it % 2 == 0) h - quad[it + 1] else quad[it - 1]
        }
        val upright = listOf(box(100, 20, 400, 60), box(20, 100, 200, 130), box(300, 104, 500, 136), box(20, 160, 400, 190))
        val lying = upright.map { side(it, 400) }

        assertEquals(lying, TextReader.ordered(lying.reversed()))
        val head = lying.map { side(it, 600) }
        assertEquals(head, TextReader.ordered(head.shuffled(java.util.Random(4))))
    }

    @Test
    fun `the finder looks at multiples of 32, and never at too much`() {
        for ((w, h) in listOf(2000 to 1500, 3000 to 3000, 300 to 200, 4000 to 500, 40 to 30, 1500 to 2600, 1 to 9000)) {
            val (lw, lh) = TextFinder.lookSize(w, h)
            assertEquals(0, lw % 32)
            assertEquals(0, lh % 32)
            assertTrue(lw >= 32 && lh >= 32)
            assertTrue(maxOf(lw, lh) <= 1280, "$w x $h is looked at as $lw x $lh")
            // Rounding to whole tiles may add half of one on each side.
            assertTrue(lw * lh <= (1280 + 32) * (960 + 32), "$w x $h is looked at as $lw x $lh")
        }
        assertEquals(1280 to 960, TextFinder.lookSize(4000, 3000))
        assertEquals(608 to 416, TextFinder.lookSize(300, 200))
    }
}
