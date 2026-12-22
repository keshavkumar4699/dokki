package dev.dokki.platform_android

import dev.dokki.platform_android.imaging.DocGeometry
import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertNotNull
import kotlin.test.assertTrue

/** The judging half of the OpenCV document detector. */
class DocGeometryTest {
    private val w = 200
    private val h = 160

    /** A frame with [q]'s outline drawn as edges, 3 px thick. */
    private fun edgesOf(vararg quads: FloatArray): ByteArray {
        val e = ByteArray(w * h)
        for (q in quads) {
            for (i in 0 until 4) {
                val j = (i + 1) % 4
                for (s in 0..400) {
                    val t = s / 400f
                    val x = (q[i * 2] + (q[j * 2] - q[i * 2]) * t).toInt()
                    val y = (q[i * 2 + 1] + (q[j * 2 + 1] - q[i * 2 + 1]) * t).toInt()
                    for (dy in -1..1) for (dx in -1..1) {
                        val xx = x + dx
                        val yy = y + dy
                        if (xx in 0 until w && yy in 0 until h) e[yy * w + xx] = -1
                    }
                }
            }
        }
        return e
    }

    /** One channel: [inside] within the axis-aligned box, [outside] around it. */
    private fun colour(box: IntArray, inside: Int, outside: Int): ByteArray =
        ByteArray(w * h) { i ->
            val x = i % w
            val y = i / w
            (if (x in box[0]..box[2] && y in box[1]..box[3]) inside else outside).toByte()
        }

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
    fun `a side with no contrast across it is not the page`() {
        val page = rect(40, 30, 140, 130)
        // A bigger outline whose right side runs through the desk: edges
        // there too (grain), but desk on both sides of it.
        val wider = rect(40, 30, 175, 130)
        val edges = edgesOf(page, wider)
        val desk = colour(intArrayOf(40, 30, 140, 130), 230, 90)
        val chosen = assertNotNull(DocGeometry.choose(listOf(wider, page), w, h, edges, desk, 1))
        assertContentEquals(page, chosen)
    }

    @Test
    fun `a faint outline round a strong printed box is the document`() {
        val card = rect(30, 30, 170, 130)
        val photo = rect(40, 45, 100, 115)
        val edges = edgesOf(card, photo)
        // The card is barely lighter than the table; the photo box inside
        // it is dark and sharp.
        val px = ByteArray(w * h) { i ->
            val x = i % w
            val y = i / w
            when {
                x in 40..100 && y in 45..115 -> 40
                x in 30..170 && y in 30..130 -> 222
                else -> 214
            }.toByte()
        }
        val chosen = assertNotNull(DocGeometry.choose(listOf(photo, card), w, h, edges, px, 1))
        assertContentEquals(card, chosen)
    }

    @Test
    fun `the whole frame is never the page`() {
        val frame = rect(0, 0, w - 1, h - 1)
        val chosen = DocGeometry.choose(listOf(frame), w, h, edgesOf(frame), ByteArray(w * h) { 100 }, 1)
        assertEquals(null, chosen)
        assertTrue(DocGeometry.encloses(rect(10, 10, 190, 150), rect(40, 30, 140, 130)))
    }
}
