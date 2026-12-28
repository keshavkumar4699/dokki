package dev.dokki.platform_android

import dev.dokki.platform_android.imaging.FrameMotion
import dev.dokki.platform_android.imaging.PageEdges
import dev.dokki.platform_android.imaging.PageTracker
import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

/** The live outline: it moves with the page, and the finder's answers vote. */
class PageTrackerTest {
    private val page = DeskScene.page
    private val box = floatArrayOf(120f, 150f, 200f, 150f, 200f, 240f, 120f, 240f)
    private val rest = shift(0f, 0f)
    private val frameTime = 1 / 30.0

    private fun shift(x: Float, y: Float) = floatArrayOf(1f, 0f, x, 0f, 1f, y, 0f, 0f, 1f)

    /** A tracker and its clock: frames at 30 a second. */
    private inner class Run {
        val t = PageTracker(360f, 480f)
        var id = 0L

        fun frames(n: Int, move: FloatArray? = rest) = repeat(n) { t.frame(++id, id * frameTime, move) }

        fun held(times: Int, quad: FloatArray? = page, weight: Float = 0.6f) = repeat(times) {
            frames(4)
            t.answer(id, quad, weight)
        }
    }

    private fun off(a: FloatArray?, b: FloatArray) = PageEdges.worstMove(assertNotNull(a), b)

    @Test
    fun `two answers that agree show the page, one that is sure does too`() {
        val r = Run()
        r.held(1)
        assertNull(r.t.shown)
        r.held(1)
        assertNotNull(r.t.shown)
        val sure = Run()
        sure.held(1, weight = 0.9f)
        assertNotNull(sure.t.shown)
    }

    @Test
    fun `the outline moves exactly as the picture does`() {
        val r = Run()
        r.held(4)
        val before = assertNotNull(r.t.shown).copyOf()
        r.frames(5, shift(3f, -2f))
        val now = assertNotNull(r.t.shown)
        for (i in 0 until 8) assertEquals(before[i] + if (i % 2 == 0) 15f else -10f, now[i], 0.05f)
    }

    @Test
    fun `an answer about an earlier frame is carried forward`() {
        val r = Run()
        r.held(3)
        val asked = r.id
        r.frames(6, shift(4f, 0f))
        // The finder says: at frame `asked` the page was where it was.
        r.t.answer(asked, page, 0.8f)
        r.frames(1)
        val moved = FloatArray(8) { page[it] + if (it % 2 == 0) 24f else 0f }
        assertTrue(off(r.t.shown, moved) < 1f, "off by ${off(r.t.shown, moved)}")
    }

    @Test
    fun `odd answers in between do not move it`() {
        val r = Run()
        r.held(5)
        val random = Random(3)
        repeat(6) {
            r.held(1, quad = FloatArray(8) { i -> box[i] + random.nextInt(-30, 30) }, weight = 0.8f)
            assertTrue(off(r.t.shown, page) < 1f)
            r.held(1)
        }
    }

    @Test
    fun `another page takes over once the answers agree on it`() {
        val r = Run()
        r.held(5)
        r.held(12, quad = box)
        r.frames(20)
        assertTrue(off(r.t.shown, box) < 1.5f, "off by ${off(r.t.shown, box)}")
    }

    @Test
    fun `answers that scatter leave a line that holds still`() {
        val r = Run()
        val random = Random(7)
        r.held(8)
        var last = assertNotNull(r.t.shown).copyOf()
        var worst = 0f
        repeat(20) {
            r.t.answer(r.id, FloatArray(8) { i -> page[i] + (random.nextFloat() - 0.5f) * 8f }, 0.7f)
            repeat(4) {
                r.frames(1)
                worst = maxOf(worst, off(r.t.shown, last))
                last = assertNotNull(r.t.shown).copyOf()
            }
        }
        // The answers jump by up to 5 px; the line creeps.
        assertTrue(worst < 0.6f, "moved $worst px at a time")
        assertTrue(off(last, page) < 1.5f, "off by ${off(last, page)} px")
    }

    @Test
    fun `held still and agreed upon is steady, a moving page is not`() {
        val r = Run()
        r.held(2)
        assertFalse(r.t.steady)
        r.held(6)
        assertTrue(r.t.steady)
        r.frames(8, shift(3f, 0f))
        assertFalse(r.t.steady)
    }

    @Test
    fun `a page that runs out of the picture is never steady`() {
        val r = Run()
        r.held(8, quad = floatArrayOf(-4f, 90f, 290f, 100f, 282f, 392f, -6f, 380f))
        assertNotNull(r.t.shown)
        assertFalse(r.t.steady)
    }

    @Test
    fun `gone from the picture is gone from the screen`() {
        val r = Run()
        r.held(6)
        // The finder says no page, again and again.
        r.held(9, quad = null, weight = 0f)
        assertNull(r.t.shown)
    }

    @Test
    fun `a page seen only every other time stays on the screen`() {
        val r = Run()
        r.held(4)
        repeat(20) {
            r.held(1, quad = null, weight = 0f)
            assertNotNull(r.t.shown)
            r.held(1, weight = 0.4f)
            assertNotNull(r.t.shown)
        }
    }

    @Test
    fun `a jerk that cannot be followed drops the old answers`() {
        val r = Run()
        r.held(6)
        r.frames(1, null)
        assertNotNull(r.t.shown)
        // The camera points at another page now: two answers are enough.
        r.held(2, quad = box)
        r.frames(12)
        assertTrue(off(r.t.shown, box) < 12f, "off by ${off(r.t.shown, box)} px")
        r.frames(12)
        assertTrue(off(r.t.shown, box) < 2f, "off by ${off(r.t.shown, box)} px")
        // An answer from before the jerk says nothing about now.
        val old = Run()
        old.held(1)
        val asked = old.id
        old.frames(1, null)
        old.t.answer(asked, page, 1f)
        assertNull(old.t.shown)
    }

    @Test
    fun `a movement carries corners, perspective and all`() {
        val h = floatArrayOf(1.1f, 0.02f, 5f, -0.01f, 0.95f, -3f, 0.0001f, 0.0002f, 1f)
        val out = FrameMotion.carry(h, floatArrayOf(100f, 200f, 0f, 0f, 10f, 0f, 0f, 10f))
        val w = 0.0001f * 100 + 0.0002f * 200 + 1
        assertEquals((1.1f * 100 + 0.02f * 200 + 5) / w, out[0], 1e-3f)
        assertEquals((-0.01f * 100 + 0.95f * 200 - 3) / w, out[1], 1e-3f)
        assertEquals(5f, out[2], 1e-4f)
        assertEquals(-3f, out[3], 1e-4f)
    }
}
