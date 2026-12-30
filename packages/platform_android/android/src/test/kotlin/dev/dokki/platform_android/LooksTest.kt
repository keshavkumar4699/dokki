package dev.dokki.platform_android

import dev.dokki.platform_android.imaging.Looks
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

/**
 * The looks (`FilterOp('page.…')` and the others) on a drawn page. The same
 * page and the same checksums stand in `looks_test.dart` of vault_imaging:
 * a version evicted on the phone may be made again by either side.
 */
class LooksTest {
    private val w = 512
    private val h = 640

    /**
     * Warm white paper, less and less light to the right, a shadow over the
     * lower left corner: lines of print, a red stamp's ring, a photo.
     */
    private fun sheet(): IntArray {
        val px = IntArray(w * h)
        for (y in 0 until h) {
            for (x in 0 until w) {
                var r = 236
                var g = 228
                var b = 206
                if (isPrint(x, y)) {
                    r = 52
                    g = 50
                    b = 58
                }
                val d = (x - 130) * (x - 130) + (y - 520) * (y - 520)
                if (d in 3000..4200) {
                    r = 190
                    g = 40
                    b = 60
                }
                if (isPhoto(x, y)) {
                    r = 200 - (y - 440) / 2 + (x - 330) / 4
                    g = 130 - (y - 440) / 3 + (x * y) % 9
                    b = 90 + (x - 330) / 3
                }
                var light = 256 - x * 50 / w
                if (isShaded(x, y)) light = light * 5 / 9
                val noise = (x * 7919 + y * 104729) % 7 - 3
                px[y * w + x] = (0xFF shl 24) or (level(r, light, noise) shl 16) or (level(g, light, noise) shl 8) or level(b, light, noise)
            }
        }
        return px
    }

    private fun isPrint(x: Int, y: Int) = x in 50..461 && y in 60..379 && y % 32 < 12 && (x / 7 + y / 32 * 3) % 4 != 0 && (x + y) % 5 != 0
    private fun isPhoto(x: Int, y: Int) = x in 330..449 && y in 440..589
    private fun isShaded(x: Int, y: Int) = y * 2 > x * 3 + 700
    private fun level(c: Int, light: Int, noise: Int) = min(255, max(0, c * light / 256 + noise))

    private fun red(c: Int) = (c shr 16) and 0xFF
    private fun green(c: Int) = (c shr 8) and 0xFF
    private fun blue(c: Int) = c and 0xFF

    private fun look(id: String, px: IntArray = sheet()) = Looks.apply(px, w, h, id)!!

    private fun checksum(px: IntArray): Long {
        var sum = 17L
        for (c in px) sum = (sum * 31 + (c.toLong() and 0xFFFFFFFFL)) and 0xFFFFFFFFL
        return sum
    }

    @Test
    fun `every look gives the pixels the Dart side gives`() {
        val sums = IDS.associateWith { checksum(look(it)) }
        assertEquals(SUMS, sums)
    }

    @Test
    fun `a shadow is gone and the paper is white, whatever the look`() {
        for (id in listOf("page.magic", "page.grey", "page.bw", "page.bold", "page.eco", "ink.own", "ink.black")) {
            val px = look(id)
            for ((x, y) in listOf(20 to 30, 490 to 30, 490 to 620, 20 to 420, 20 to 620, 60 to 600, 250 to 600)) {
                val c = px[y * w + x]
                assertTrue(min(red(c), min(green(c), blue(c))) >= 235, "$id at $x,$y: ${red(c)},${green(c)},${blue(c)}")
            }
        }
    }

    @Test
    fun `print is dark in the light and in the shadow`() {
        for (id in listOf("page.magic", "page.grey", "page.bw", "ink.own", "ink.black")) {
            val px = look(id)
            var dark = 0
            var all = 0
            for (y in 60..379) {
                for (x in 50..461) {
                    if (!isPrint(x, y)) continue
                    all++
                    if (red(px[y * w + x]) < 110) dark++
                }
            }
            assertTrue(dark * 10 >= all * 9, "$id: $dark of $all")
        }
    }

    @Test
    fun `a faint rule is as dark in a shadow as beside it, and the paper there is clean`() {
        fun shaded(x: Int, y: Int) = x * 4 + y > 1500
        fun isRule(y: Int) = y % 40 in 20..21
        var seed = 7
        val page = IntArray(w * h) {
            val x = it % w
            val y = it / w
            seed = seed * 1103515245 + 12345
            val noise = ((seed ushr 16) and 7) + ((seed ushr 20) and 7) - 7
            val v = min(255, max(0, (if (shaded(x, y)) 84 else 212) * (if (isRule(y)) 78 else 100) / 100 + noise))
            (0xFF shl 24) or (v shl 16) or (v * 98 / 100 shl 8) or (v * 90 / 100)
        }
        for ((id, most) in listOf("page.magic" to 100, "page.bw" to 5)) {
            val px = look(id, page.copyOf())
            val rule = IntArray(2)
            val rules = IntArray(2)
            val spots = IntArray(2)
            val paper = IntArray(2)
            for (y in 40 until h - 40) {
                for (x in 20 until w - 20) {
                    if (abs(x * 4 + y - 1500) < 80) continue
                    val side = if (shaded(x, y)) 1 else 0
                    val v = red(px[y * w + x])
                    if (isRule(y)) {
                        rule[side] += 255 - v
                        rules[side]++
                    } else if (y % 40 !in 16..25) {
                        if (v < 235) spots[side]++
                        paper[side]++
                    }
                }
            }
            val lit = rule[0] / rules[0]
            val dim = rule[1] / rules[1]
            assertTrue(lit > 150 && abs(lit - dim) <= 12, "$id: the rule $lit in the light, $dim in the shadow")
            assertTrue(spots[0] * 1000 <= paper[0], "$id: ${spots[0]} spots in the light")
            assertTrue(spots[1] * 1000 <= paper[1] * most, "$id: ${spots[1]} spots of ${paper[1]} in the shadow")
        }
    }

    @Test
    fun `a faint rule goes on beside bold print`() {
        val page = IntArray(w * h) {
            val x = it % w
            val y = it / w
            val v = if (x in 100..300 && y % 40 in 2..6) 40 else if (y % 40 in 20..21) 170 else 215
            (0xFF shl 24) or (v * 0x010101)
        }
        for (id in listOf("page.bw", "page.magic")) {
            val px = look(id, page.copyOf())
            var beside = 0
            var alone = 0
            for (x in 150 until 250) {
                beside += 255 - red(px[260 * w + x])
                alone += 255 - red(px[260 * w + x + 200])
            }
            assertTrue(alone > 12000 && beside * 10 > alone * 9, "$id: ${beside / 100} beside bold print, ${alone / 100} alone")
        }
    }

    @Test
    fun `a page in poor light is saved as clean as its preview shows it`() {
        val times = 3
        val bw = w * times
        val bh = h * times
        fun isLine(x: Int, y: Int) = x in 60..450 && y % 40 in 20..23 && x / 9 % 5 != 0
        var seed = 11
        val full = IntArray(bw * bh) {
            val x = it % bw / times
            val y = it / bw / times
            seed = seed * 1103515245 + 12345
            val noise = ((seed ushr 16) and 15) + ((seed ushr 20) and 15) + ((seed ushr 24) and 15) - 22
            val v = min(255, max(0, (if (x * 2 + y > 830) 92 else 170) * (if (isLine(x, y)) 45 else 100) / 100 + noise))
            (0xFF shl 24) or (v * 0x010101)
        }
        val small = IntArray(w * h) {
            var sum = 0
            for (y in 0 until times) for (x in 0 until times) sum += red(full[(it / w * times + y) * bw + it % w * times + x])
            (0xFF shl 24) or (sum / (times * times) * 0x010101)
        }
        for (id in listOf("page.magic", "page.grey", "page.bw", "ink.black")) {
            val saved = Looks.apply(full.copyOf(), bw, bh, id)!!
            val shown = look(id, small.copyOf())
            val grey = IntArray(2)
            var paper = 0
            var ink = 0
            var print = 0
            for (y in 24 until h - 24) {
                for (x in 24 until w - 24) {
                    if (abs(x * 2 + y - 830) < 40) continue
                    val c = red(saved[(y * times + 1) * bw + x * times + 1])
                    if (isLine(x, y)) {
                        print++
                        if (c < 128) ink++
                    } else if (y % 40 !in 14..29) {
                        paper++
                        if (c < 235) grey[0]++
                        if (red(shown[y * w + x]) < 235) grey[1]++
                    }
                }
            }
            assertTrue(grey[0] * 200 <= paper && grey[1] * 200 <= paper, "$id: ${grey[0]} grey spots saved, ${grey[1]} shown, of $paper")
            assertTrue(ink * 10 >= print * 9, "$id: $ink of $print dark")
        }
    }

    @Test
    fun `a pale field stays as even as it was printed`() {
        val page = IntArray(w * h) {
            val v = if (it % w in 40..470 && it / w % 160 in 60..140) 188 else 220
            (0xFF shl 24) or (v * 0x010101)
        }
        for (id in listOf("page.magic", "page.grey", "page.bw", "page.clear")) {
            val px = look(id, page.copyOf())
            val inside = (0 until w * h).filter { it % w in 52..458 && it / w % 160 in 72..128 }.map { red(px[it]) }
            assertTrue(inside.max() - inside.min() <= 12, "$id: from ${inside.min()} to ${inside.max()}")
        }
    }

    @Test
    fun `a photo on the page keeps its tones`() {
        val before = sheet()
        for (id in listOf("page.magic", "page.clear")) {
            val px = look(id)
            var off = 0L
            var count = 0
            for (y in 460..570) {
                for (x in 350..430) {
                    val i = y * w + x
                    // The lamp's own share is taken out: a fifth or so brighter, never white.
                    off += abs(green(px[i]) - green(before[i]) * 256 / (256 - x * 50 / w))
                    count++
                }
            }
            assertTrue(off / count < 24, "$id: ${off / count}")
        }
        val bw = look("page.bw")
        val shades = HashSet<Int>()
        for (y in 460..570) for (x in 350..430) shades.add(red(bw[y * w + x]))
        assertTrue(shades.size > 40, "a face is not a blot: ${shades.size} shades")
    }

    @Test
    fun `a stamp stays red in magic color, ink takes the colour asked for`() {
        val ring = 460 * w + 130
        val magic = look("page.magic")[ring]
        assertTrue(red(magic) > green(magic) + 90, "${red(magic)},${green(magic)}")
        val blue = look("ink.blue")[ring]
        assertTrue(blue(blue) > red(blue) + 90, "${red(blue)},${blue(blue)}")
        val black = look("ink.black")[ring]
        assertTrue(max(red(black), blue(black)) < 60, "${red(black)},${blue(black)}")
    }

    @Test
    fun `a photo under a yellow lamp loses the yellow, a good one is left alone`() {
        val n = 100 * 100
        val lamp = IntArray(n) {
            val v = 60 + it % 100 * 3 / 2
            (0xFF shl 24) or (v shl 16) or (v * 9 / 10 shl 8) or (v * 7 / 10)
        }
        val out = Looks.apply(lamp, 100, 100, "photo.auto")!!
        val c = out[99]
        assertTrue(abs(red(c) - blue(c)) < 24, "${red(c)},${green(c)},${blue(c)}")
        assertTrue(red(c) > 240)

        val good = IntArray(n) {
            val v = it % 100 * 255 / 99
            (0xFF shl 24) or (v * 0x010101)
        }
        val same = Looks.apply(good.copyOf(), 100, 100, "photo.auto")!!
        for (i in 0 until n) assertTrue(abs(red(same[i]) - red(good[i])) <= 8, "${red(good[i])} became ${red(same[i])}")
    }

    @Test
    fun `tiny pictures and single colours are no trouble`() {
        for (id in IDS) {
            for ((tw, th) in listOf(1 to 1, 3 to 2, 1 to 400, 40 to 40)) {
                for (c in listOf(0xFF000000.toInt(), 0xFFFFFFFF.toInt(), 0xFF7F1020.toInt())) {
                    val px = Looks.apply(IntArray(tw * th) { c }, tw, th, id)!!
                    assertTrue(px.all { it ushr 24 == 0xFF }, "$id $tw × $th")
                }
            }
        }
    }

    @Test
    fun `an unknown look is refused`() {
        assertNull(Looks.apply(IntArray(4), 2, 2, "page.sparkle"))
    }

    private companion object {
        /** The same numbers as in `looks_test.dart`; one that changes breaks every recipe saved with that look. */
        val SUMS = mapOf(
            "page.magic" to 1931928886L,
            "card.magic" to 1057016437L,
            "page.clear" to 4024923316L,
            "page.grey" to 1905924472L,
            "page.bw" to 957048648L,
            "page.bold" to 2618054821L,
            "page.eco" to 991441680L,
            "ink.own" to 2868810432L,
            "ink.black" to 3899588363L,
            "ink.blue" to 3878558170L,
            "photo.auto" to 184998831L,
        )
        val IDS = SUMS.keys
    }
}
