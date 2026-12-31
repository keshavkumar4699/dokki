package dev.dokki.platform_android

import dev.dokki.platform_android.imaging.PageEdges
import kotlin.test.Test
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

/** What lies under an outline's sides: paper against desk, or something else. */
class PageEdgesTest {
    private val page = DeskScene.page

    private fun edges(scene: DeskScene) = PageEdges(scene.lab, scene.w, scene.h)

    @Test
    fun `a page's sides are edges all the way, on planks too`() {
        val e = edges(DeskScene().planks(37).fill(page, 225))
        for (i in 0 until 4) assertTrue(e.side(page, i).worth > 0.6f, "side $i: ${e.side(page, i).worth}")
        assertTrue(e.evidence(page) > 0.5f)
    }

    @Test
    fun `a line across the planks is no edge, though edges lie under it`() {
        val e = edges(DeskScene().planks(37).fill(page, 225))
        // The right side runs down through the desk.
        val wide = page.copyOf().also {
            it[2] = 335f
            it[4] = 327f
        }
        assertTrue(e.side(wide, 1).worth < 0.1f, "${e.side(wide, 1).worth}")
        assertTrue(e.evidence(wide) < e.evidence(page) * 0.7f)
    }

    @Test
    fun `a line printed on the page is not its edge`() {
        val frame = DeskScene.grown(page, -14f)
        val e = edges(DeskScene().fill(null, 110).fill(page, 225).frame(frame, 60))
        // On its outer rim the change is as sharp as the paper's own.
        val rim = DeskScene.grown(frame, -1.5f)
        assertTrue(e.side(rim, 0).contrast > 60f)
        assertTrue(e.side(rim, 0).worth < e.side(page, 0).worth * 0.6f)
    }

    @Test
    fun `a rough outline settles on the page's sides`() {
        val e = edges(DeskScene().planks(41).fill(page, 225, noise = 6))
        val rough = floatArrayOf(86f, 84f, 283f, 109f, 290f, 385f, 66f, 388f)
        val best = e.settle(rough, 14).first()
        assertTrue(PageEdges.worstMove(best, page) < 2.5f, "off by ${PageEdges.worstMove(best, page)} px")
    }

    @Test
    fun `the sheet round a printed frame is found, and the sheet itself has none`() {
        val frame = DeskScene.grown(page, -14f)
        val e = edges(DeskScene().fill(null, 110, noise = 5).fill(page, 225, noise = 3).frame(frame, 60, 3f))
        val sheet = assertNotNull(e.sheetAround(frame, 40))
        assertTrue(sheet.framed)
        assertTrue(PageEdges.worstMove(sheet.quad, page) < 3f, "off by ${PageEdges.worstMove(sheet.quad, page)} px")
        assertNull(e.sheetAround(page, 40))
    }

    @Test
    fun `a coloured band is part of the card, the next plank is not`() {
        // A card: a dark band along its top, cream below.
        val card = floatArrayOf(80f, 90f, 290f, 90f, 290f, 230f, 80f, 230f)
        val cream = card.copyOf().also {
            it[1] = 116f
            it[3] = 116f
        }
        val onDesk = edges(DeskScene().fill(null, 170, 134, 146, noise = 4).fill(card, 90, 120, 90).fill(cream, 225))
        assertTrue(onDesk.continues(card, cream))
        val sheet = assertNotNull(onDesk.sheetAround(cream, 40))
        assertTrue(PageEdges.worstMove(sheet.quad, card) < 3f, "off by ${PageEdges.worstMove(sheet.quad, card)} px")
        // The joint of two planks just above a page looks just like that,
        // but the page's sides do not run on to it.
        val planks = edges(DeskScene().planks(74).fill(page, 225))
        assertNull(planks.sheetAround(page, 40))
    }

    @Test
    fun `a shadow beside the page is not more page`() {
        // The page's shadow falls to the right and below, soft in colour
        // but sharp at its rim.
        val shadow = FloatArray(8) { page[it] + 12f }
        val e = edges(DeskScene().fill(null, 150, 138, 150).fill(shadow, 110, 138, 150).fill(page, 225))
        assertNull(e.sheetAround(page, 40))
    }

    @Test
    fun `a thumb over a side costs little, gaps all along cost a lot`() {
        val n = 40
        val thumb = BooleanArray(n) { it !in 12..21 }
        val gaps = BooleanArray(n) { it % 4 != 0 }
        assertTrue(PageEdges.share(thumb, n) > 0.75f)
        assertTrue(PageEdges.share(thumb, n) > PageEdges.share(BooleanArray(n) { it % 4 != 0 && it != 1 }, n))
        assertTrue(PageEdges.share(gaps, n) < 0.8f)
    }
}
