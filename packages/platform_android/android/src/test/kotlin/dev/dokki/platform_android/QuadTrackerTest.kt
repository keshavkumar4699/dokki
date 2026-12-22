package dev.dokki.platform_android

import dev.dokki.platform_android.imaging.QuadTracker
import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

/** The live outline: confirmed before shown, held through misses, steady. */
class QuadTrackerTest {
    private val page = floatArrayOf(0.2f, 0.2f, 0.8f, 0.22f, 0.78f, 0.8f, 0.22f, 0.78f)
    private val photoBox = floatArrayOf(0.3f, 0.35f, 0.5f, 0.35f, 0.5f, 0.6f, 0.3f, 0.6f)

    private fun jitter(q: FloatArray, r: Random, amount: Float) =
        FloatArray(8) { i -> q[i] + (r.nextFloat() - 0.5f) * 2 * amount }

    @Test
    fun `a one-frame find never shows`() {
        val t = QuadTracker()
        assertNull(t.update(page))
        assertNull(t.update(null))
        assertNull(t.update(page))
        assertNotNull(t.update(page))
    }

    @Test
    fun `a page survives a few missed frames, then goes`() {
        val t = QuadTracker()
        t.update(page)
        t.update(page)
        repeat(6) { assertNotNull(t.update(null), "held on miss ${it + 1}") }
        assertNull(t.update(null))
    }

    @Test
    fun `one odd frame cannot steal the outline`() {
        val t = QuadTracker()
        t.update(page)
        t.update(page)
        t.update(photoBox)
        t.update(page)
        t.update(photoBox)
        val shown = assertNotNull(t.update(page))
        assertTrue(QuadTracker.distance(shown, page) < 0.01f)
        // Three frames running of the other one, and it takes over.
        repeat(3) { t.update(photoBox) }
        assertTrue(QuadTracker.distance(t.shown!!, photoBox) < 0.02f)
    }

    @Test
    fun `detector noise is smoothed and the held page turns steady`() {
        val t = QuadTracker()
        val r = Random(7)
        var worst = 0f
        var previous: FloatArray? = null
        repeat(30) {
            val shown = t.update(jitter(page, r, 0.01f)) ?: return@repeat
            previous?.let { worst = maxOf(worst, QuadTracker.distance(it, shown)) }
            previous = shown
        }
        // Raw frames move up to ~1.4 % per corner; the drawn line far less.
        assertTrue(worst < 0.008f, "frame-to-frame motion $worst")
        assertTrue(t.steady)
    }

    @Test
    fun `a moving phone is never steady`() {
        val t = QuadTracker()
        repeat(12) { i ->
            val shift = i * 0.03f
            t.update(FloatArray(8) { j -> page[j] + if (j % 2 == 0) shift else 0f })
        }
        assertFalse(t.steady)
        t.reset()
        assertNull(t.shown)
        assertEquals(false, t.steady)
    }
}
