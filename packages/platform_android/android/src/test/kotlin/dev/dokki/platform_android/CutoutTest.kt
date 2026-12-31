package dev.dokki.platform_android

import dev.dokki.platform_android.imaging.BrushStroke
import dev.dokki.platform_android.imaging.CutPlaces
import dev.dokki.platform_android.imaging.CutPlaces.Step
import dev.dokki.platform_android.imaging.Cutout
import dev.dokki.platform_android.imaging.Cutout.CUTTER_SIDE
import dev.dokki.platform_android.imaging.Cutout.FINDER_SIDE
import dev.dokki.platform_android.imaging.CutoutBrush
import dev.dokki.platform_android.imaging.CutoutMemory
import kotlin.math.abs
import kotlin.math.roundToInt
import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

/**
 * Who is cut out, and where (2026-12-28). The networks need a phone; what
 * is made of their answers does not, so they are played here by simple
 * rules about a drawn scene: a person in red, other things in green.
 */
class CutoutTest {

    private val red = 0xFFC83232.toInt()
    private val green = 0xFF32A050.toInt()
    private val wall = 0xFF9696B4.toInt()

    /** A wall with [people] and [things] on it, each `x0, y0, x1, y1`. */
    private fun scene(w: Int, h: Int, people: List<IntArray>, things: List<IntArray> = emptyList()): IntArray {
        fun IntArray.has(x: Int, y: Int) = x >= this[0] && y >= this[1] && x < this[2] && y < this[3]
        return IntArray(w * h) { i ->
            when {
                people.any { it.has(i % w, i / w) } -> red
                things.any { it.has(i % w, i / w) } -> green
                else -> wall
            }
        }
    }

    /** The finder of this drawn world: red is a person. */
    private fun findRed(picture: FloatArray) = FloatArray(FINDER_SIDE * FINDER_SIDE) {
        ((picture[it * 3] - picture[it * 3 + 1]) / 0.588f).coerceIn(0f, 1f)
    }

    /** Back from ImageNet's scale. */
    private fun raw(picture: FloatArray, i: Int) = Triple(
        picture[i * 3] * 0.229f + 0.485f,
        picture[i * 3 + 1] * 0.224f + 0.456f,
        picture[i * 3 + 2] * 0.225f + 0.406f,
    )

    /** The cutter: whatever is not wall, person or not. */
    private fun cutAll(picture: FloatArray) = FloatArray(CUTTER_SIDE * CUTTER_SIDE) {
        val (r, g, b) = raw(picture, it)
        val far = abs(r - 0.588f) + abs(g - 0.588f) + abs(b - 0.706f)
        (far * 3 - 0.3f).coerceIn(0f, 1f)
    }

    private fun Cutout.Mask.at(x: Float, y: Float) = alpha[(y * height).toInt() * width + (x * width).toInt()]

    @Test
    fun `the person is cut out where they are, in a big picture and a small one`() {
        for (scale in listOf(1, 5)) {
            val w = 400 * scale
            val h = 300 * scale
            val px = scene(w, h, listOf(intArrayOf(80 * scale, 90 * scale, 180 * scale, 300 * scale)))
            val mask = assertNotNull(Cutout.mask(px, w, h, ::findRed, ::cutAll))
            assertTrue(mask.width == minOf(w, 1024), "the mask is as fine as it is useful: ${mask.width}")
            for (y in 0 until mask.height) for (x in 0 until mask.width) {
                val px0 = (x + 0.5f) / mask.width * 400
                val py0 = (y + 0.5f) / mask.height * 300
                val inside = px0 > 82 && px0 < 178 && py0 > 92
                val outside = px0 < 78 || px0 > 182 || py0 < 88
                val a = mask.alpha[y * mask.width + x]
                if (inside) assertTrue(a > 0.95f, "$px0, $py0: $a")
                if (outside) assertTrue(a < 0.05f, "$px0, $py0: $a")
            }
        }
    }

    @Test
    fun `what hangs on to nobody goes, what is beside the person stays`() {
        // A lamp off to the side, and a bag on the shoulder.
        val px = scene(
            400,
            400,
            people = listOf(intArrayOf(120, 80, 260, 400)),
            things = listOf(intArrayOf(290, 60, 320, 200), intArrayOf(100, 220, 125, 330)),
        )
        val mask = Cutout.mask(px, 400, 400, ::findRed, ::cutAll)!!
        assertTrue(mask.at(0.4f, 0.6f) > 0.95f)
        assertTrue(mask.at(0.76f, 0.3f) < 0.02f, "the lamp")
        assertTrue(mask.at(0.27f, 0.7f) > 0.95f, "the bag")
    }

    @Test
    fun `two people stay two people, a face on a poster does not count`() {
        val px = scene(
            600,
            400,
            listOf(intArrayOf(60, 100, 220, 400), intArrayOf(300, 120, 440, 400), intArrayOf(520, 40, 545, 70)),
        )
        val seen = findRed(Cutout.look(px, 600, 400, Cutout.Window(0f, 0f, 600f, 400f), FINDER_SIDE, scaled = false))
        val people = assertNotNull(Cutout.people(seen))
        fun at(x: Int, y: Int) = people[y * FINDER_SIDE / 400 * FINDER_SIDE + x * FINDER_SIDE / 600]
        assertTrue(at(140, 250))
        assertTrue(at(370, 250))
        assertTrue(!at(532, 55))
    }

    @Test
    fun `a cutter that saw nothing is asked again, unsqueezed`() {
        val px = scene(300, 600, listOf(intArrayOf(100, 150, 220, 600)))
        var calls = 0
        val mask = Cutout.mask(px, 300, 600, ::findRed) {
            calls++
            // Squeezed, this one is blind: the person's box is much taller than wide.
            if (calls == 1) FloatArray(CUTTER_SIDE * CUTTER_SIDE) else cutAll(it)
        }!!
        assertEquals(3, calls)
        assertTrue(mask.at(0.5f, 0.6f) > 0.95f)
        assertTrue(mask.at(0.1f, 0.6f) < 0.05f)
    }

    @Test
    fun `a cutter that never sees them leaves it to the finder`() {
        val px = scene(300, 400, listOf(intArrayOf(80, 100, 220, 400)))
        val mask = Cutout.mask(px, 300, 400, ::findRed) { FloatArray(CUTTER_SIDE * CUTTER_SIDE) }!!
        assertTrue(mask.at(0.5f, 0.6f) > 0.9f)
        assertTrue(mask.at(0.05f, 0.6f) < 0.1f)
        assertTrue(mask.at(0.5f, 0.05f) < 0.1f)
    }

    @Test
    fun `a phone without the memory for the cutter still gets a mask`() {
        val px = scene(300, 400, listOf(intArrayOf(80, 100, 220, 400)))
        val mask = Cutout.mask(px, 300, 400, ::findRed, null)!!
        assertTrue(mask.at(0.5f, 0.6f) > 0.9f)
        assertTrue(mask.at(0.95f, 0.5f) < 0.1f)
    }

    @Test
    fun `without a person what stands out is cut out, and an empty wall is nothing`() {
        val pot = scene(400, 300, emptyList(), listOf(intArrayOf(150, 100, 260, 260)))
        val mask = Cutout.mask(pot, 400, 300, ::findRed, ::cutAll)!!
        assertTrue(mask.at(0.5f, 0.6f) > 0.95f)
        assertTrue(mask.at(0.1f, 0.1f) < 0.05f)
        assertNull(Cutout.mask(scene(400, 300, emptyList()), 400, 300, ::findRed, ::cutAll))
        assertNull(Cutout.mask(pot, 400, 300, ::findRed, null))
    }

    @Test
    fun `a look averages what it covers, and sees grey past the rim`() {
        val rnd = Random(3)
        val w = 37
        val h = 23
        val px = IntArray(w * h) { 0xFF000000.toInt() or rnd.nextInt(0x1000000) }
        val whole = Cutout.look(px, w, h, Cutout.Window(0f, 0f, w.toFloat(), h.toFloat()), 5, scaled = false)
        // The mean of the whole is kept, however the cells fall on the pixels.
        val mean = px.sumOf { (it ushr 16) and 0xFF } / 255.0 / px.size
        assertEquals(mean, (0 until 25).sumOf { whole[it * 3].toDouble() } / 25, 1e-4)
        // Twice as fine as the picture: between its neighbours.
        val step = intArrayOf(0xFF000000.toInt(), 0xFFFFFFFF.toInt())
        val fine = Cutout.look(step, 2, 1, Cutout.Window(0f, 0f, 2f, 1f), 4, scaled = false)
        assertTrue(fine[3] in 0.2f..0.3f && fine[6] in 0.7f..0.8f, "${fine[3]} ${fine[6]}")
        // Past the rim it is what the cutter takes for nothing: zero on its scale.
        val past = Cutout.look(px, w, h, Cutout.Window(-37f, 0f, 0f, 23f), 8, scaled = true)
        assertTrue(past.all { abs(it) < 1e-5f })
    }

    // ── The brush ───────────────────────────────────────────────────────────

    private fun share(mask: ByteArray, on: (Int) -> Boolean) =
        mask.indices.filter(on).map { (mask[it].toInt() and 0xFF) / 255f }.average()

    @Test
    fun `the brush wipes and restores along its line, and nowhere else`() {
        val w = 200
        val h = 100
        val full = ByteArray(w * h) { -1 }
        val line = floatArrayOf(0.2f, 0.5f, 0.8f, 0.5f)
        val wiped = CutoutBrush.paint(full, w, h, BrushStroke(keep = false, radius = 0.05f, points = line))
        // 0.05 of the longer edge: 10 pixels to each side.
        assertEquals(0.0, share(wiped) { it / w in 43..56 && it % w in 40..159 }, 0.01)
        assertEquals(1.0, share(wiped) { it / w !in 37..62 }, 0.0)
        assertEquals(1.0, share(wiped) { it % w !in 27..172 }, 0.0)
        assertTrue((0 until h).any { (wiped[it * w + 100].toInt() and 0xFF) in 60..200 }, "a soft rim")
        val back = CutoutBrush.paint(wiped, w, h, BrushStroke(keep = true, radius = 0.08f, points = line))
        assertContentEquals(full, back)
        assertEquals(1.0, share(full) { true }, 0.0, "the mask before is left as it was")
    }

    @Test
    fun `a tap is a dot, and a stroke may leave the picture`() {
        val empty = ByteArray(100 * 100)
        val dot = CutoutBrush.paint(empty, 100, 100, BrushStroke(true, 0.1f, floatArrayOf(0.5f, 0.5f)))
        val area = share(dot) { true } * 100 * 100
        assertEquals(Math.PI * 100, area, 20.0)
        val out = CutoutBrush.paint(empty, 100, 100, BrushStroke(true, 0.1f, floatArrayOf(0.9f, 0.5f, 1.4f, 0.5f)))
        assertEquals(1.0, share(out) { it % 100 > 90 && it / 100 in 45..54 }, 0.0)
        assertContentEquals(empty, CutoutBrush.paint(empty, 100, 100, BrushStroke(true, 0.1f, floatArrayOf())))
    }

    @Test
    fun `a stroke covers the same of the preview and of the full picture`() {
        val stroke = BrushStroke(true, 0.03f, floatArrayOf(0.1f, 0.2f, 0.4f, 0.7f, 0.9f, 0.3f))
        val small = CutoutBrush.paint(ByteArray(256 * 192), 256, 192, stroke)
        val large = CutoutBrush.paint(ByteArray(1024 * 768), 1024, 768, stroke)
        assertEquals(share(large) { true }, share(small) { true }, 0.002)
    }

    // ── The memory ──────────────────────────────────────────────────────────

    private fun textured(w: Int, h: Int, seed: Int): IntArray {
        val rnd = Random(seed)
        val spots = List(12) { Triple(rnd.nextFloat(), rnd.nextFloat(), rnd.nextInt(0x1000000)) }
        return IntArray(w * h) { i ->
            val x = (i % w + 0.5f) / w
            val y = (i / w + 0.5f) / h
            0xFF000000.toInt() or spots.minBy { (sx, sy, _) -> (sx - x) * (sx - x) + (sy - y) * (sy - y) }.third
        }
    }

    private var cuts = 0

    private fun held(): CutoutMemory.Held {
        cuts++
        return CutoutMemory.Held(ByteArray(64 * 48) { if (it % 64 < 32) -1 else 0 }, 64, 48)
    }

    @Test
    fun `a picture seen on the preview is not cut again at full size`() {
        val memory = CutoutMemory()
        val preview = memory.of(textured(400, 300, 1), 400, 300, emptyList(), ::held)
        val noisy = textured(1200, 900, 1).also { px ->
            val rnd = Random(9)
            for (i in px.indices) {
                val d = rnd.nextInt(-6, 7)
                fun c(shift: Int) = (((px[i] ushr shift) and 0xFF) + d).coerceIn(0, 255) shl shift
                px[i] = 0xFF000000.toInt() or c(16) or c(8) or c(0)
            }
        }
        assertTrue(preview === memory.of(noisy, 1200, 900, emptyList(), ::held))
        assertEquals(1, cuts)
        // Another picture, and this one cropped by a hundredth, are new.
        memory.of(textured(400, 300, 2), 400, 300, emptyList(), ::held)
        assertEquals(2, cuts)
        val px = textured(1200, 900, 1)
        memory.of(IntArray(1188 * 891) { px[it / 1188 * 1200 + it % 1188 + 12] }, 1188, 891, emptyList(), ::held)
        assertEquals(3, cuts)
    }

    @Test
    fun `strokes go on from the mask they were painted on, and Undo goes back`() {
        val memory = CutoutMemory()
        val px = textured(400, 300, 5)
        val a = BrushStroke(false, 0.05f, floatArrayOf(0.2f, 0.2f, 0.4f, 0.4f))
        val b = BrushStroke(true, 0.05f, floatArrayOf(0.7f, 0.2f, 0.9f, 0.4f))
        fun of(vararg strokes: BrushStroke) = memory.of(px, 400, 300, strokes.toList(), ::held)
        val bare = of()
        val one = of(a)
        val two = of(a, b)
        assertEquals(1, cuts)
        assertContentEquals(CutoutBrush.paint(CutoutBrush.paint(bare.alpha, 64, 48, a), 64, 48, b), two.alpha)
        assertTrue(one === of(a), "undone: the mask from before")
        assertTrue(bare === of())
        assertContentEquals(CutoutBrush.paint(bare.alpha, 64, 48, b), of(b).alpha)
        // A long afternoon with the brush pushes out old strokes, never the cut.
        repeat(30) { of(a, b, BrushStroke(true, 0.01f + it / 1000f, floatArrayOf(0.5f, 0.5f))) }
        assertTrue(bare === of())
        assertEquals(1, cuts)
    }

    @Test
    fun `the lock wipes every mask, and one begun before it is not kept`() {
        val memory = CutoutMemory()
        val px = textured(400, 300, 5)
        val mask = memory.of(px, 400, 300, emptyList(), ::held)
        memory.forget()
        assertTrue(mask.alpha.all { it == 0.toByte() })
        memory.of(px, 400, 300, emptyList()) { held().also { memory.forget() } }
        assertEquals(2, cuts)
        memory.of(px, 400, 300, emptyList(), ::held)
        assertEquals(3, cuts)
    }

    // ── The recipe ──────────────────────────────────────────────────────────

    @Test
    fun `the mask is taken before the looks and after everything that moves pixels`() {
        val cut = Step("background", "segment")
        assertEquals(mapOf(0 to 0), CutPlaces.of(listOf(cut)))
        assertEquals(
            mapOf(2 to 5),
            CutPlaces.of(
                listOf(Step("rotate"), Step("crop"), Step("filter", "vivid"), Step("brightness"), Step("adjust"), cut),
            ),
        )
        assertEquals(mapOf(1 to 2), CutPlaces.of(listOf(Step("filter", "thumb"), Step("adjust"), cut, Step("crop"))))
        // Nor is the eraser a look, though it is written down as a filter: what it wiped is gone from the picture.
        assertEquals(mapOf(1 to 2), CutPlaces.of(listOf(Step("filter", "erase"), Step("filter", "photo.auto"), cut)))
        // Each on its own; one painted by arithmetic takes no mask.
        assertEquals(mapOf(0 to 0, 1 to 2), CutPlaces.of(listOf(cut, Step("contrast"), cut)))
        assertEquals(emptyMap(), CutPlaces.of(listOf(Step("background", "floodFill"), Step("adjust"))))
    }
}
