package dev.dokki.platform_android

import dev.dokki.platform_android.imaging.BrushStroke
import dev.dokki.platform_android.imaging.Eraser
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min
import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/**
 * The eraser (`EraseOp`) on a drawn page with dirt on it. The same page and
 * the same checksums stand in `eraser_test.dart` of vault_imaging: a version
 * evicted on the phone may be made again by either side.
 */
class EraserTest {
    private val w = 512
    private val h = 640

    /**
     * Warm white paper, less and less light to the right, a blue band across
     * the top and lines of print; with [dirt], a thumb over the left edge, a
     * brown stain on the print and a stroke of the pen.
     */
    private fun sheet(dirt: Boolean = true, print: Boolean = true): IntArray {
        val px = IntArray(w * h)
        for (y in 0 until h) {
            for (x in 0 until w) {
                var r = 236
                var g = 228
                var b = 206
                if (y in 80..119) {
                    r = 60
                    g = 90
                    b = 170
                }
                if (print && isPrint(x, y)) {
                    r = 52
                    g = 50
                    b = 58
                }
                if (dirt && inStain(x, y)) {
                    r = r * 7 / 10
                    g = g * 6 / 10
                    b = b / 2
                }
                if (dirt && inThumb(x, y)) {
                    r = 205 - (x + y) % 9
                    g = 150 - x / 2
                    b = 120
                }
                if (dirt && inScribble(x, y)) {
                    r = 30
                    g = 60
                    b = 190
                }
                val light = 256 - x * 50 / w
                val noise = (x * 7919 + y * 104729) % 7 - 3
                px[y * w + x] = (0xFF shl 24) or (level(r, light, noise) shl 16) or (level(g, light, noise) shl 8) or level(b, light, noise)
            }
        }
        return px
    }

    private fun isPrint(x: Int, y: Int) = x in 120..461 && y in 160..609 && y % 32 < 12 && (x / 7 + y / 32 * 3) % 4 != 0 && (x + y) % 5 != 0
    private fun inThumb(x: Int, y: Int) = x * x + (y - 420) * (y - 420) * 4 < 90 * 90
    private fun inStain(x: Int, y: Int) = (x - 300) * (x - 300) + (y - 300) * (y - 300) < 46 * 46
    private fun inScribble(x: Int, y: Int) = x in 330..470 && abs(y - 620 - (x % 40 - 20) / 4) <= 2
    private fun level(c: Int, light: Int, noise: Int) = min(255, max(0, c * light / 256 + noise))

    private fun red(c: Int) = (c shr 16) and 0xFF
    private fun green(c: Int) = (c shr 8) and 0xFF
    private fun blue(c: Int) = c and 0xFF
    private fun apart(a: Int, b: Int) = max(abs(red(a) - red(b)), max(abs(green(a) - green(b)), abs(blue(a) - blue(b))))

    /** Down the edge of the page, over the thumb and past the picture's rim. */
    private val overThumb = BrushStroke(false, 0.09f, floatArrayOf(0.02f, 0.58f, 0.08f, 0.66f, 0.03f, 0.74f))
    private val overScribble = BrushStroke(false, 0.02f, floatArrayOf(0.63f, 0.97f, 0.94f, 0.97f))

    /** Along the band's lower edge. */
    private val overEdge = BrushStroke(false, 0.025f, floatArrayOf(0.35f, 0.186f, 0.65f, 0.186f))
    private val onStain = BrushStroke(true, 0.07f, floatArrayOf(0.54f, 0.43f, 0.63f, 0.43f, 0.63f, 0.5f, 0.54f, 0.5f))

    private fun wiped(vararg strokes: BrushStroke, px: IntArray = sheet()) = Eraser.wipe(px, w, h, strokes.toList())

    private fun checksum(px: IntArray): Long {
        var sum = 17L
        for (c in px) sum = (sum * 31 + (c.toLong() and 0xFFFFFFFFL)) and 0xFFFFFFFFL
        return sum
    }

    @Test
    fun `it gives the pixels the Dart side gives`() {
        assertEquals(
            listOf(615121575L, 881807620L, 564569700L),
            listOf(
                checksum(wiped(overThumb, overScribble, overEdge)),
                checksum(wiped(onStain)),
                checksum(wiped(overThumb, onStain, overEdge, BrushStroke(true, 0.03f, floatArrayOf(1.02f, -0.01f)))),
            ),
        )
    }

    @Test
    fun `a finger over the edge and a stray line are paper again, as light as it is there`() {
        val px = wiped(overThumb, overScribble)
        val paper = sheet(dirt = false, print = false)
        for (i in px.indices) {
            val x = i % w
            val y = i / w
            if (inThumb(x, y) || inScribble(x, y)) {
                assertTrue(apart(px[i], paper[i]) <= 9, "at $x,$y: ${px[i].toUInt().toString(16)}, not ${paper[i].toUInt().toString(16)}")
            }
        }
    }

    @Test
    fun `the edge of a coloured band runs on under the brush, and a band under all of it goes`() {
        val edge = wiped(overEdge)
        for (x in 200..310 step 10) {
            for (y in 106..112) assertTrue(blue(edge[y * w + x]) > red(edge[y * w + x]) + 60, "band at $x,$y")
            for (y in 127..133) assertTrue(red(edge[y * w + x]) > blue(edge[y * w + x]) + 15, "paper at $x,$y")
        }
        val across = wiped(BrushStroke(false, 0.05f, floatArrayOf(0.5f, 0.09f, 0.5f, 0.22f)))
        for (y in 60..140) assertTrue(red(across[y * w + w / 2]) > blue(across[y * w + w / 2]) + 15, "paper at $y")
    }

    @Test
    fun `a stain goes and what is written under it stays`() {
        val px = wiped(onStain)
        val clean = sheet(dirt = false)
        var paper = 0L
        var papers = 0
        var ink = 0L
        var inks = 0
        for (y in 262..338) {
            for (x in 262..338) {
                if (!inStain(x, y)) continue
                val i = y * w + x
                if (isPrint(x, y)) {
                    ink += green(px[i])
                    inks++
                } else if (!isPrint(x - 1, y) && !isPrint(x + 1, y) && !isPrint(x, y - 1) && !isPrint(x, y + 1)) {
                    paper += apart(px[i], clean[i])
                    papers++
                }
            }
        }
        assertTrue(paper / papers <= 4, "paper off by ${paper / papers}")
        assertTrue(ink / inks <= 90, "ink at ${ink / inks}")
    }

    @Test
    fun `a stained label on dark ground does not turn dark`() {
        // The brush goes past the label on all sides: nothing around it is paper.
        val page = sheet(print = false)
        for (y in 0 until h) for (x in 0 until w) {
            if (x !in 240..360 || y !in 240..360) page[y * w + x] = 0xFF221E1C.toInt()
        }
        val before = page.copyOf()
        val px = wiped(onStain, px = page)
        for (y in 262..338) for (x in 262..338) {
            if (!inStain(x, y)) continue
            val i = y * w + x
            assertTrue(green(px[i]) >= green(before[i]) - 8, "darker at $x,$y: ${green(px[i])}, was ${green(before[i])}")
        }
    }

    @Test
    fun `the paper inside a stamp's letters takes nothing of its colour`() {
        // There is more blue in the stamp than in the stained paper around it.
        val page = sheet(print = false)
        for (y in 280..320) for (x in 280..320) {
            if ((x - 300) * (x - 300) + (y - 300) * (y - 300) in 8 * 8..11 * 11) page[y * w + x] = 0xFF2A3C96.toInt()
        }
        val px = wiped(onStain, px = page)
        val clean = sheet(dirt = false, print = false)
        for (y in 296..304) for (x in 296..304) {
            val i = y * w + x
            assertTrue(apart(px[i], clean[i]) <= 12, "at $x,$y: ${px[i].toUInt().toString(16)}, not ${clean[i].toUInt().toString(16)}")
        }
        for (x in 290..291) assertTrue(blue(px[300 * w + x]) > red(px[300 * w + x]) + 50, "the stamp at $x")
    }

    /** [c] with coffee on it, [much] of 100: it takes most of the blue and hardly any of the red. */
    private fun coffee(c: Int, much: Int): Int {
        fun left(level: Int, takes: Int) = level * (10000 - much * takes) / 10000
        return (0xFF shl 24) or (left(red(c), 26) shl 16) or (left(green(c), 47) shl 8) or left(blue(c), 78)
    }

    /** A cup's ring around the row [cy], and a drop; at 310 its rim crosses the lines of print and runs along none. */
    private fun IntArray.spill(cy: Int = 310) {
        for (y in cy - 45..cy + 45) for (x in 240..360) {
            val far2 = (x - 300) * (x - 300) + (y - cy) * (y - cy)
            val drop = (x - 254) * (x - 254) + (y - 342) * (y - 342) < 5 * 5
            this[y * w + x] = coffee(this[y * w + x], if (far2 in 31 * 31..36 * 36) 85 else if (drop) 60 else if (far2 < 31 * 31) 25 else 0)
        }
    }

    @Test
    fun `coffee goes with its dark rim and its drops, and the print under it stays`() {
        val clean = sheet(dirt = false)
        val px = wiped(onStain, px = clean.copyOf().apply { spill() })
        for (y in 245..355) for (x in 245..355) {
            val i = y * w + x
            val beside = (-2..2).any { dy -> (-2..2).any { dx -> isPrint(x + dx, y + dy) } }
            if (!beside) assertTrue(apart(px[i], clean[i]) <= 12, "paper at $x,$y: ${px[i].toUInt().toString(16)}, not ${clean[i].toUInt().toString(16)}")
            if (isPrint(x, y)) assertTrue(green(px[i]) <= 95, "ink at $x,$y: ${px[i].toUInt().toString(16)}")
        }
    }

    @Test
    fun `a coloured heading and a golden frame keep their colour, also beside coffee`() {
        fun isHeading(y: Int) = y in 236..256
        fun isFrame(x: Int) = x in 356..357
        val page = sheet(dirt = false, print = false)
        for (y in 0 until h) for (x in 0 until w) {
            if (isHeading(y)) page[y * w + x] = 0xFFEE8E30.toInt()
            if (isFrame(x)) page[y * w + x] = 0xFF8A6B2E.toInt()
        }
        assertContentEquals(page.copyOf(), wiped(onStain, px = page.copyOf()))
        // A cup's ring below the heading, and one that touches it.
        for (cy in listOf(310, 275)) {
            val before = page.copyOf().apply { spill(cy) }
            val px = wiped(onStain, px = before.copyOf())
            for (y in 232..340) for (x in 230..370) {
                val i = y * w + x
                // All of the heading but the row of cells that meets the coffee below.
                if (y in 236..254 || isFrame(x)) {
                    assertTrue(apart(px[i], before[i]) <= 3, "print at $x,$y with the ring at $cy: ${px[i].toUInt().toString(16)}, not ${before[i].toUInt().toString(16)}")
                } else if (y > 262) {
                    assertTrue(apart(px[i], page[i]) <= 12, "paper at $x,$y with the ring at $cy: ${px[i].toUInt().toString(16)}, not ${page[i].toUInt().toString(16)}")
                }
            }
        }
    }

    @Test
    fun `where there is no stain the palest stroke of a pen stays as it is`() {
        val page = sheet(dirt = false)
        // Thin handwriting, hardly darker than the paper, with bold print beside it.
        for (y in 0 until h) for (x in 0 until w) {
            if (x in 240..350 && abs(y - 290 - (x % 24 - 12) / 2) <= 1) page[y * w + x] = 0xFFB4B4BE.toInt()
        }
        assertContentEquals(page.copyOf(), wiped(onStain, px = page))
    }

    @Test
    fun `nothing changes away from the brush, and taking all wins over keeping the writing`() {
        val before = sheet()
        val px = wiped(onStain, BrushStroke(false, 0.07f, onStain.points))
        val all = wiped(BrushStroke(false, 0.07f, onStain.points))
        for (y in 0 until h) for (x in 0 until w) {
            if (x !in 220..380 || y !in 215..385) assertEquals(before[y * w + x], px[y * w + x], "$x,$y")
        }
        // The brush's soft rim aside, where both have a say.
        for (y in 275..320) for (x in 276..322) assertEquals(all[y * w + x], px[y * w + x], "$x,$y")
    }

    @Test
    fun `strokes that meet nothing do nothing`() {
        for (strokes in listOf(
            emptyList(),
            listOf(BrushStroke(false, 0.05f, floatArrayOf())),
            listOf(BrushStroke(false, 0.05f, floatArrayOf(1.4f, 1.4f)), BrushStroke(true, 0.05f, floatArrayOf(-0.4f, 0.5f))),
        )) {
            assertContentEquals(sheet(), Eraser.wipe(sheet(), w, h, strokes))
        }
    }

    @Test
    fun `a page that is all brush turns white, and tiny pictures are no trouble`() {
        val dark = 0xFF7F1020.toInt()
        val pale = 0xFFD8CBA8.toInt()
        for ((pw, ph) in listOf(1 to 1, 3 to 2, 1 to 400, 40 to 40, 300 to 200)) {
            fun all(color: Int, keep: Boolean) =
                Eraser.wipe(IntArray(pw * ph) { color }, pw, ph, listOf(BrushStroke(keep, 2f, floatArrayOf(0f, 0f, 1f, 1f)))).toSet()
            assertEquals(setOf(-1), all(dark, keep = false), "$pw × $ph")
            assertEquals(setOf(-1), all(pale, keep = true), "$pw × $ph, only the stain")
            // As dark as ink, and no paper to be seen that says otherwise.
            assertEquals(setOf(dark), all(dark, keep = true), "$pw × $ph, only the stain, dark")
        }
    }
}
