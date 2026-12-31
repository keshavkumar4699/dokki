package dev.dokki.platform_android

import dev.dokki.platform_android.imaging.DocGeometry
import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

/** Four corners in plain arithmetic. */
class DocGeometryTest {
    private val w = 200
    private val h = 160

    private fun rect(x0: Int, y0: Int, x1: Int, y1: Int) =
        floatArrayOf(x0.toFloat(), y0.toFloat(), x1.toFloat(), y0.toFloat(), x1.toFloat(), y1.toFloat(), x0.toFloat(), y1.toFloat())

    @Test
    fun `corners come out in reading order`() {
        val shuffled = floatArrayOf(150f, 140f, 20f, 15f, 30f, 150f, 170f, 10f)
        assertContentEquals(floatArrayOf(20f, 15f, 170f, 10f, 150f, 140f, 30f, 150f), DocGeometry.order(shuffled))
    }

    @Test
    fun `four straight edges cross into the page`() {
        val segments = listOf(
            floatArrayOf(25f, 20f, 175f, 22f), // top
            floatArrayOf(22f, 140f, 178f, 138f), // bottom
            floatArrayOf(20f, 25f, 24f, 135f), // left
            floatArrayOf(180f, 24f, 176f, 136f), // right
        )
        val quads = DocGeometry.lineQuads(segments, w, h, 1000f)
        assertEquals(1, quads.size)
        val q = quads.single()
        assertEquals(20.1f, q[0], 1f)
        assertEquals(179.8f, q[2], 1f)
    }

    @Test
    fun `one outline inside another`() {
        assertTrue(DocGeometry.encloses(rect(10, 10, 190, 150), rect(40, 30, 140, 130)))
        assertFalse(DocGeometry.encloses(rect(40, 30, 140, 130), rect(10, 10, 190, 150)))
    }

    @Test
    fun `area, angles and convexity`() {
        val r = rect(20, 10, 120, 60)
        assertEquals(5000f, DocGeometry.area(r), 0.1f)
        assertEquals(0f, DocGeometry.worstCos(r), 1e-4f)
        assertTrue(DocGeometry.isConvex(r))
        assertFalse(DocGeometry.isConvex(floatArrayOf(0f, 0f, 100f, 0f, 20f, 20f, 0f, 100f)))
    }
}
