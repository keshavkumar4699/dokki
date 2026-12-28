package dev.dokki.platform_android

import dev.dokki.platform_android.imaging.Backdrop
import kotlin.math.abs
import kotlin.math.hypot
import kotlin.math.roundToInt
import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** A new colour behind a person, with nothing of the old one left on them (2026-12-28). */
class BackdropTest {

    private fun rgb(r: Int, g: Int, b: Int) = (0xFF shl 24) or (r shl 16) or (g shl 8) or b

    private fun mix(over: Int, under: Int, a: Float): Int {
        fun c(shift: Int) = (((over ushr shift) and 0xFF) * a + ((under ushr shift) and 0xFF) * (1 - a)).roundToInt()
        return rgb(c(16), c(8), c(0))
    }

    private fun far(a: Int, b: Int) =
        listOf(16, 8, 0).maxOf { abs(((a ushr it) and 0xFF) - ((b ushr it) and 0xFF)) }

    private val hair = rgb(60, 40, 30)
    private val room = rgb(30, 70, 200)
    private val white = rgb(255, 255, 255)

    /** A head of [hair], its rim soft over [soft] pixels, in front of [behind]. */
    private fun head(w: Int, h: Int, soft: Float, behind: (Int, Int) -> Int): Pair<IntArray, ByteArray> {
        val alpha = FloatArray(w * h) { i ->
            val d = hypot(i % w - w / 2f, i / w - h * 0.6f) - h * 0.35f
            (0.5f - d / soft).coerceIn(0f, 1f)
        }
        val src = IntArray(w * h) { mix(hair, behind(it % w, it / w), alpha[it]) }
        return src to ByteArray(w * h) { (alpha[it] * 255).roundToInt().toByte() }
    }

    @Test
    fun `the person is untouched and the rest is the colour, exactly`() {
        val rnd = Random(1)
        val (_, mask) = head(300, 200, 8f) { _, _ -> room }
        val src = IntArray(300 * 200) { rgb(rnd.nextInt(256), rnd.nextInt(256), rnd.nextInt(256)) }
        val out = Backdrop.paint(src, 300, 200, mask, 300, 200, 0xFFADD8E6.toInt())
        for (i in out.indices) {
            when (mask[i].toInt() and 0xFF) {
                255 -> assertEquals(src[i], out[i])
                0 -> assertEquals(0xFFADD8E6.toInt(), out[i])
            }
        }
    }

    @Test
    fun `no rim of the old room is left on the person`() {
        for (soft in listOf(4f, 16f)) {
            val (src, mask) = head(600, 400, soft) { _, _ -> room }
            val out = Backdrop.paint(src, 600, 400, mask, 600, 400, white)
            val rim = out.indices.filter { (mask[it].toInt() and 0xFF) in 1..254 }
            // What it should be: only hair and white in it, no blue.
            val worst = rim.maxOf { far(out[it], mix(hair, white, (mask[it].toInt() and 0xFF) / 255f)) }
            assertTrue(worst <= 14, "soft $soft: off by $worst")
            // Painted over as it is, the old wall would show.
            val plain = rim.maxOf {
                val a = (mask[it].toInt() and 0xFF) / 255f
                far(mix(src[it], white, a), mix(hair, white, a))
            }
            assertTrue(plain > 3 * worst, "$plain against $worst")
        }
    }

    @Test
    fun `behind them may be anything`() {
        // Stripes of two colours: each rim pixel had its own.
        val (src, mask) = head(600, 400, 10f) { x, _ -> if (x / 40 % 2 == 0) room else rgb(230, 210, 60) }
        val out = Backdrop.paint(src, 600, 400, mask, 600, 400, white)
        val rim = out.indices.filter { (mask[it].toInt() and 0xFF) in 1..254 }
        val off = rim.map { far(out[it], mix(hair, white, (mask[it].toInt() and 0xFF) / 255f)) }
        assertTrue(off.average() < 12, "off by ${off.average()} on average")
    }

    @Test
    fun `a coarse mask gives a big picture a smooth edge`() {
        val w = 1500
        val h = 1000
        val (src, _) = head(w, h, 12f) { _, _ -> room }
        val (_, mask) = head(300, 200, 2.4f) { _, _ -> room }
        val out = Backdrop.paint(src, w, h, mask, 300, 200, white)
        // Down the middle, from above the head into it: never back to white, no stairs.
        val column = (100 until 500).map { (out[it * w + w / 2] ushr 8) and 0xFF }
        assertEquals(255, column.first())
        assertTrue(column.last() < 50)
        val steps = column.zipWithNext { a, b -> a - b }
        assertTrue(steps.all { it >= -3 }, "${steps.min()}")
        assertTrue(steps.max() < 70, "${steps.max()}")
    }

    @Test
    fun `everything or nothing`() {
        val src = IntArray(40 * 30) { rgb(it % 256, 80, 90) }
        val none = Backdrop.paint(src, 40, 30, ByteArray(40 * 30), 40, 30, white)
        assertTrue(none.all { it == white })
        val all = Backdrop.paint(src, 40, 30, ByteArray(10 * 10) { -1 }, 10, 10, white)
        assertTrue(all.contentEquals(src))
    }
}
