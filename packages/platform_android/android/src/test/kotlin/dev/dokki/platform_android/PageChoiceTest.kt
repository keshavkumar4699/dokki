package dev.dokki.platform_android

import dev.dokki.platform_android.imaging.PageChoice
import dev.dokki.platform_android.imaging.PageEdges
import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertNotNull
import kotlin.test.assertTrue

/** Which of many outlines is the page. */
class PageChoiceTest {
    private val page = DeskScene.page

    private fun edges(scene: DeskScene) = PageEdges(scene.lab, scene.w, scene.h)

    private fun off(q: FloatArray) = PageEdges.worstMove(q, page)

    @Test
    fun `the network says roughly where, the edges say exactly where`() {
        val e = edges(DeskScene().planks(37).fill(page, 225, noise = 4))
        val rough = floatArrayOf(90f, 99f, 281f, 92f, 275f, 400f, 80f, 372f)
        val found = assertNotNull(PageChoice.choose(e, emptyList(), listOf(PageChoice.Hint(rough, 0.95f))))
        assertTrue(found.isPage)
        assertTrue(off(found.quad) < 3f, "off by ${off(found.quad)} px")
    }

    @Test
    fun `without the network the page still beats a plank`() {
        val e = edges(DeskScene().planks(74).fill(page, 225, noise = 4))
        val plank = floatArrayOf(0f, 74f, 359f, 74f, 359f, 148f, 0f, 148f)
        val found = assertNotNull(PageChoice.choose(e, listOf(plank, page), emptyList()))
        assertTrue(off(found.quad) < 3f, "off by ${off(found.quad)} px")
        assertTrue(found.isPage, "score ${found.score}, evidence ${found.evidence}")
    }

    @Test
    fun `an outline with the network against it needs better edges`() {
        // Two sheets, one on the other; the network means the smaller.
        val under = DeskScene.grown(page, 45f)
        val e = edges(DeskScene().fill(null, 90).fill(under, 200, 128, 170).fill(page, 235))
        val found = assertNotNull(PageChoice.choose(e, listOf(under, page), listOf(PageChoice.Hint(page, 1f))))
        assertTrue(off(found.quad) < 3f)
    }

    @Test
    fun `a certificate is cut at the paper, not at its printed frame`() {
        val frame = DeskScene.grown(page, -13f)
        val e = edges(DeskScene().fill(null, 110, noise = 5).fill(page, 225, noise = 3).frame(frame, 60, 3f))
        val found = assertNotNull(PageChoice.choose(e, listOf(frame), listOf(PageChoice.Hint(frame, 1f))))
        assertTrue(off(found.quad) < 3f, "off by ${off(found.quad)} px")
    }

    @Test
    fun `bare planks are no page`() {
        val e = edges(DeskScene().planks(120))
        val plank = floatArrayOf(2f, 120f, 357f, 120f, 357f, 240f, 2f, 240f)
        val found = PageChoice.choose(e, listOf(plank), listOf(PageChoice.Hint(floatArrayOf(60f, 90f, 250f, 130f, 260f, 300f, 40f, 330f), 0.02f)))
        assertFalse(found?.isPage ?: false, "score ${found?.score}")
    }

    @Test
    fun `between two like outlines the last one stays`() {
        val left = floatArrayOf(20f, 90f, 165f, 90f, 165f, 390f, 20f, 390f)
        val right = floatArrayOf(195f, 90f, 340f, 90f, 340f, 390f, 195f, 390f)
        val e = edges(DeskScene().fill(null, 100).fill(left, 225).fill(right, 225))
        for (held in listOf(left, right)) {
            val found = assertNotNull(PageChoice.choose(e, listOf(left, right), emptyList(), prefer = held))
            assertTrue(PageEdges.worstMove(found.quad, held) < 3f)
        }
    }
}
