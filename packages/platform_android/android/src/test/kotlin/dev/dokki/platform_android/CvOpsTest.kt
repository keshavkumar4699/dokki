package dev.dokki.platform_android

import dev.dokki.platform_android.imaging.CvOps
import dev.dokki.platform_android.imaging.UnsupportedOpException
import kotlin.math.abs
import kotlin.math.roundToInt
import kotlin.math.sqrt
import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

/**
 * JVM tests for the hand-written CV kernels (§13, Phase 8): homography,
 * perspective warp, bilateral denoise, and the document-quad detector —
 * including the labelled fixture set the phase asks for (≥ 90 % IoU on
 * well-lit documents). All kernels work on plain pixel arrays — no
 * Android types involved.
 */
class CvOpsTest {

    private fun argb(r: Int, g: Int, b: Int) =
        (0xFF shl 24) or (r.coerceIn(0, 255) shl 16) or (g.coerceIn(0, 255) shl 8) or b.coerceIn(0, 255)

    private fun grey(v: Int) = argb(v, v, v)

    // ── Homography ─────────────────────────────────────────────────────────

    @Test
    fun `homography of an identity mapping is the identity`() {
        val pts = floatArrayOf(0f, 0f, 100f, 0f, 100f, 50f, 0f, 50f)
        val h = CvOps.homography(pts, pts)
        for (x in 0 until 100 step 17) {
            for (y in 0 until 50 step 11) {
                val dx = x + 0.5f
                val dy = y + 0.5f
                val denom = h[6] * dx + h[7] * dy + h[8]
                val sx = (h[0] * dx + h[1] * dy + h[2]) / denom
                val sy = (h[3] * dx + h[4] * dy + h[5]) / denom
                assertEquals(dx, sx, 0.01f, "x=$x y=$y")
                assertEquals(dy, sy, 0.01f, "x=$x y=$y")
            }
        }
    }

    @Test
    fun `homography maps a rotated square onto the frame`() {
        // A diamond (rotated square) → the full 100×100 frame.
        val src = floatArrayOf(50f, 0f, 100f, 50f, 50f, 100f, 0f, 50f)
        val dst = floatArrayOf(0f, 0f, 100f, 0f, 100f, 100f, 0f, 100f)
        val h = CvOps.homography(dst, src)
        // Frame centre maps to the diamond centre.
        val cx = 50f
        val cy = 50f
        val denom = h[6] * cx + h[7] * cy + h[8]
        val sx = (h[0] * cx + h[1] * cy + h[2]) / denom
        val sy = (h[3] * cx + h[4] * cy + h[5]) / denom
        assertEquals(50f, sx, 1f)
        assertEquals(50f, sy, 1f)
    }

    @Test
    fun `a degenerate quad is a typed op error, not a solver crash`() {
        val frame = floatArrayOf(0f, 0f, 100f, 0f, 100f, 100f, 0f, 100f)
        // Three corners on a line.
        val collinear = floatArrayOf(0f, 0f, 50f, 0f, 100f, 0f, 0f, 100f)
        assertFailsWith<UnsupportedOpException> { CvOps.homography(frame, collinear) }
        // A bow-tie (corners cross over).
        val bowTie = floatArrayOf(0f, 0f, 100f, 100f, 100f, 0f, 0f, 100f)
        assertFailsWith<UnsupportedOpException> { CvOps.homography(frame, bowTie) }
        // Counter-clockwise: the editor never produces it, the warp never accepts it.
        val ccw = floatArrayOf(0f, 0f, 0f, 100f, 100f, 100f, 100f, 0f)
        assertFailsWith<UnsupportedOpException> { CvOps.homography(frame, ccw) }
        assertTrue(CvOps.isProperQuad(frame))
    }

    // ── Warp ───────────────────────────────────────────────────────────────

    @Test
    fun `warp of a white square inside a dark frame fills the output`() {
        // 20×20 image: a white 10×10 square at (5,5); warp it to 10×10.
        val w = 20
        val h = 20
        val img = IntArray(w * h) { i ->
            val x = i % w
            val y = i / w
            if (x in 5..14 && y in 5..14) argb(255, 255, 255) else argb(0, 0, 0)
        }
        val src = floatArrayOf(5f, 5f, 15f, 5f, 15f, 15f, 5f, 15f)
        val dst = floatArrayOf(0f, 0f, 10f, 0f, 10f, 10f, 0f, 10f)
        val hInv = CvOps.homography(dst, src)
        val out = CvOps.warpPerspective(img, w, h, hInv, 10, 10)
        // Interior pixels are white (edges may blend into the border).
        for (y in 2 until 8) {
            for (x in 2 until 8) {
                val c = out[y * 10 + x]
                assertEquals(0xFF, (c ushr 16) and 0xFF, "red at $x,$y")
            }
        }
    }

    // ── Denoise ────────────────────────────────────────────────────────────

    @Test
    fun `denoise is a no-op on a flat image`() {
        val img = IntArray(64) { argb(120, 80, 40) }
        val out = CvOps.denoise(img, 8, 8, 2)
        for (i in img.indices) {
            assertEquals(img[i], out[i], "pixel $i")
        }
    }

    @Test
    fun `denoise smooths grain noise and preserves a step edge`() {
        // Grain: a 100-field with ±25 deterministic noise. Bilateral
        // filtering pulls every pixel back toward the field mean.
        var seed = 7
        val noisy = IntArray(100) {
            seed = (seed * 1103515245 + 12345) and 0x7FFFFFFF
            val delta = (seed % 51) - 25
            argb(100 + delta, 100 + delta, 100 + delta)
        }
        fun variance(pixels: IntArray): Double {
            val mean = pixels.map { (it ushr 16) and 0xFF }.average()
            return pixels.map {
                val d = ((it ushr 16) and 0xFF) - mean
                d * d
            }.average()
        }
        val smoothed = CvOps.denoise(noisy, 10, 10, 1)
        assertTrue(
            variance(smoothed) < variance(noisy) * 0.8,
            "grain variance shrinks (was ${variance(noisy)}, now ${variance(smoothed)})",
        )

        // A step edge must stay sharp: bilateral filtering is edge-aware.
        // Columns 0–4 are dark, 5–9 bright; sample away from the boundary.
        val edge = IntArray(100) { i -> if (i % 10 < 5) argb(40, 40, 40) else argb(220, 220, 220) }
        val edged = CvOps.denoise(edge, 10, 10, 1)
        val darkSide = (edged[42] ushr 16) and 0xFF
        val brightSide = (edged[47] ushr 16) and 0xFF
        assertTrue(darkSide < 100, "dark side stays dark (got $darkSide)")
        assertTrue(brightSide > 160, "bright side stays bright (got $brightSide)")
    }

    @Test
    fun `denoise carries alpha through and never clips`() {
        val img = IntArray(36) { i -> (0x80 shl 24) or (if (i % 2 == 0) 0xFFFFFF else 0x000000) }
        val out = CvOps.denoise(img, 6, 6, 3)
        for (c in out) {
            assertEquals(0x80, (c ushr 24) and 0xFF)
            for (shift in intArrayOf(16, 8, 0)) {
                val v = (c ushr shift) and 0xFF
                assertTrue(v in 0..255)
            }
        }
    }

    // ── Detector ───────────────────────────────────────────────────────────

    @Test
    fun `detector finds a white document on a dark background`() {
        val w = 100
        val h = 80
        val img = IntArray(w * h) { argb(20, 20, 25) }
        // Document: white quad from (15,10) to (85,70), slightly skewed.
        val quad = floatArrayOf(15f, 10f, 85f, 12f, 83f, 70f, 17f, 68f)
        for (y in 10 until 70) {
            for (x in 15 until 85) {
                img[y * w + x] = argb(230, 230, 225)
            }
        }
        val found = CvOps.detectDocumentQuad(img, w, h)
        assertNotNull(found, "a clean document must be found")
        // Every detected corner is within ~10 px of the true corner.
        for (i in 0 until 4) {
            val dx = found.corners[i * 2] - quad[i * 2]
            val dy = found.corners[i * 2 + 1] - quad[i * 2 + 1]
            val dist = sqrt(dx * dx + dy * dy)
            assertTrue(dist < 10f, "corner $i off by $dist px")
        }
    }

    @Test
    fun `detector finds a dark card on a white table`() {
        // The bright side is the table and touches every border: it is
        // the background, not a document. The dark polarity holds the card.
        val w = 120
        val h = 90
        val img = IntArray(w * h) { grey(235) }
        val card = floatArrayOf(20f, 15f, 100f, 18f, 98f, 75f, 22f, 72f)
        paintQuad(img, w, h, card) { x, y -> if ((y - 15) % 10 < 3 && x in 28..92) grey(200) else grey(55) }
        val found = assertNotNull(CvOps.detectDocumentQuad(img, w, h), "the card must be found")
        assertTrue(iou(found.corners, card, w, h) > 0.9, "IoU ${iou(found.corners, card, w, h)}")
    }

    @Test
    fun `a white card on a beige desk with a dark photo box is the card, not the box`() {
        // Low contrast between card and desk; a big dark rectangle inside
        // the card. Global Otsu splits dark vs light and the box wins the
        // dark side — the light-side threshold is what finds the card.
        val w = 160
        val h = 100
        val img = IntArray(w * h) { argb(226, 220, 205) }
        val card = floatArrayOf(20f, 20f, 140f, 20f, 140f, 80f, 20f, 80f)
        paintQuad(img, w, h, card) { x, y ->
            when {
                x in 30..60 && y in 30..70 -> argb(60, 80, 140) // photo box
                y in 30..66 && (y - 30) % 9 < 3 && x in 70..125 -> grey(70) // text lines
                else -> grey(250)
            }
        }
        val found = assertNotNull(CvOps.detectDocumentQuad(img, w, h), "the card must be found")
        assertTrue(iou(found.corners, card, w, h) > 0.9, "IoU ${iou(found.corners, card, w, h)}")
    }

    @Test
    fun `a background that touches every border is never reported as a document`() {
        // A bright frame with a dark blob in the middle used to yield the
        // frame's own corners — an identity warp presented as "fixed".
        val w = 64
        val h = 64
        val img = IntArray(w * h) { grey(240) }
        for (y in 28 until 36) for (x in 28 until 36) img[y * w + x] = grey(10)
        // The blob is far too small (< 10 %) to be a document, so nothing
        // plausible remains in either polarity.
        assertNull(CvOps.detectDocumentQuad(img, w, h))
    }

    @Test
    fun `detector rejects a full-frame blob and pure noise`() {
        val w = 64
        val h = 64
        val full = IntArray(w * h) { argb(240, 240, 240) }
        assertNull(CvOps.detectDocumentQuad(full, w, h), "no doc in a full frame")
        var seed = 42
        val noise = IntArray(w * h) {
            seed = (seed * 1103515245 + 12345) and 0x7FFFFFFF
            if (seed % 2 == 0) argb(10, 10, 10) else argb(245, 245, 245)
        }
        // Noise either finds nothing or a blob far outside a document's shape.
        val found = CvOps.detectDocumentQuad(noise, w, h, minCoverage = 0.30f)
        assertNull(found, "speckle noise is not a document")
    }

    /**
     * The labelled fixture set: 24 synthetic "photos" of a well-lit page
     * — perspective-skewed, with a lighting gradient across the paper,
     * text lines, sensor grain and a textured desk — each with its
     * ground-truth corners. Phase 8 asks for ≥ 90 % IoU on well-lit
     * documents; the mean must clear it and no fixture may fall far.
     */
    @Test
    fun `labelled fixture set - mean IoU at least 0_90 on well-lit documents`() {
        val w = 320
        val h = 240
        val scores = ArrayList<Double>()
        for (fixture in 0 until 24) {
            val rng = Lcg(1000 + fixture * 7919)
            val (img, truth) = documentPhoto(w, h, rng, darkOnLight = fixture % 4 == 3)
            val found = CvOps.detectDocumentQuad(img, w, h)
            assertNotNull(found, "fixture $fixture: nothing found")
            val score = iou(found.corners, truth, w, h)
            scores.add(score)
            assertTrue(score >= 0.90, "fixture $fixture: IoU $score")
        }
        val mean = scores.average()
        println("fixture IoU: mean=${"%.3f".format(mean)} min=${"%.3f".format(scores.min())}")
        assertTrue(mean >= 0.90, "mean IoU $mean over ${scores.size} fixtures: $scores")
    }

    @Test
    fun `detected corners are ordered TL TR BR BL whatever the skew`() {
        val w = 200
        val h = 160
        val rng = Lcg(99)
        val (img, truth) = documentPhoto(w, h, rng, darkOnLight = false)
        val found = assertNotNull(CvOps.detectDocumentQuad(img, w, h))
        for (i in 0 until 4) {
            val dx = found.corners[i * 2] - truth[i * 2]
            val dy = found.corners[i * 2 + 1] - truth[i * 2 + 1]
            assertTrue(sqrt(dx * dx + dy * dy) < 8f, "corner $i off by ${sqrt(dx * dx + dy * dy)} px")
        }
    }

    // ── Output sizing ──────────────────────────────────────────────────────

    @Test
    fun `warp output follows the quad edge lengths`() {
        val quad = floatArrayOf(0f, 0f, 40f, 0f, 40f, 30f, 0f, 30f)
        val (w, h) = CvOps.warpOutputSize(quad)
        assertEquals(40, w)
        assertEquals(30, h)
        // In the sheet's true shape the edge too short for it grows.
        assertEquals(60 to 30, CvOps.warpOutputSize(quad, 2.0))
        assertEquals(40 to 40, CvOps.warpOutputSize(quad, 1.0))
    }

    // ── Fixture helpers ────────────────────────────────────────────────────

    private class Lcg(seed: Int) {
        private var state = seed.toLong() and 0x7FFFFFFF
        fun next(): Int {
            state = (state * 1103515245L + 12345L) and 0x7FFFFFFF
            return state.toInt()
        }
        fun range(lo: Int, hi: Int): Int = lo + (next() % (hi - lo + 1))
    }

    /** Inside test for a convex quad given clockwise, in pixel coordinates. */
    private fun inside(q: FloatArray, px: Float, py: Float): Boolean {
        var sign = 0
        for (i in 0 until 4) {
            val ax = q[i * 2]; val ay = q[i * 2 + 1]
            val bx = q[((i + 1) % 4) * 2]; val by = q[((i + 1) % 4) * 2 + 1]
            val cross = (bx - ax) * (py - ay) - (by - ay) * (px - ax)
            if (abs(cross) < 1e-6f) continue
            val s = if (cross > 0) 1 else -1
            if (sign == 0) sign = s else if (s != sign) return false
        }
        return true
    }

    private fun paintQuad(img: IntArray, w: Int, h: Int, quad: FloatArray, colour: (Int, Int) -> Int) {
        for (y in 0 until h) for (x in 0 until w) {
            if (inside(quad, x + 0.5f, y + 0.5f)) img[y * w + x] = colour(x, y)
        }
    }

    /** Intersection over union of two quads, rasterised on the frame grid. */
    private fun iou(a: FloatArray, b: FloatArray, w: Int, h: Int): Double {
        var inter = 0
        var union = 0
        for (y in 0 until h) for (x in 0 until w) {
            val inA = inside(a, x + 0.5f, y + 0.5f)
            val inB = inside(b, x + 0.5f, y + 0.5f)
            if (inA && inB) inter++
            if (inA || inB) union++
        }
        return if (union == 0) 0.0 else inter.toDouble() / union
    }

    /**
     * One labelled fixture: a page under a lighting gradient, with text
     * lines and grain, on a textured desk, at a random perspective.
     */
    private fun documentPhoto(w: Int, h: Int, rng: Lcg, darkOnLight: Boolean): Pair<IntArray, FloatArray> {
        val truth = floatArrayOf(
            rng.range(w / 10, w / 4).toFloat(), rng.range(h / 10, h / 4).toFloat(),
            rng.range(3 * w / 4, 9 * w / 10).toFloat(), rng.range(h / 10, h / 4).toFloat(),
            rng.range(3 * w / 4, 9 * w / 10).toFloat(), rng.range(3 * h / 4, 9 * h / 10).toFloat(),
            rng.range(w / 10, w / 4).toFloat(), rng.range(3 * h / 4, 9 * h / 10).toFloat(),
        )
        val paper = if (darkOnLight) 70 else 225
        val desk = if (darkOnLight) 225 else 60
        val ink = if (darkOnLight) 200 else 45
        val gradientX = rng.range(-30, 30)
        val gradientY = rng.range(-20, 20)
        val img = IntArray(w * h) { i ->
            val x = i % w
            val y = i / w
            val texture = (rng.next() % 21) - 10
            val shade = desk + texture + (x * 25 / w) - (y * 15 / h)
            grey(shade)
        }
        val lineEvery = rng.range(9, 14)
        paintQuad(img, w, h, truth) { x, y ->
            val gx = (x - truth[0]) / (truth[2] - truth[0]).coerceAtLeast(1f)
            val gy = (y - truth[1]) / (truth[7] - truth[1]).coerceAtLeast(1f)
            val grain = (rng.next() % 13) - 6
            val margin = 0.12f
            val onText = gx in margin..(1 - margin) && gy in margin..(1 - margin) &&
                ((y - truth[1].roundToInt()) % lineEvery) < 3
            val base = if (onText) ink else paper
            grey(base + (gradientX * gx).roundToInt() + (gradientY * gy).roundToInt() + grain)
        }
        return img to truth
    }

    // ── Background replacement (border flood fill) ──────────────────────────

    /** A [w] × [h] frame of [bg] with a [fg] rectangle inset by [inset]. */
    private fun subjectOnPlain(
        w: Int,
        h: Int,
        bg: Int,
        fg: Int,
        inset: Int,
    ): IntArray = IntArray(w * h) { i ->
        val x = i % w
        val y = i / w
        val inside = x >= inset && x < w - inset && y >= inset && y < h - inset
        if (inside) fg else bg
    }

    @Test
    fun `the mask is the plain border, never the subject`() {
        val w = 24
        val h = 20
        val bg = 0xFFEFEFEF.toInt()
        val fg = 0xFF203040.toInt()
        val mask = CvOps.backgroundMask(subjectOnPlain(w, h, bg, fg, 5), w, h, 0.18)
        // Corners are background; the middle is the subject.
        assertEquals(255, mask[0].toInt() and 0xFF)
        assertEquals(255, mask[w - 1].toInt() and 0xFF)
        assertEquals(255, mask[(h - 1) * w].toInt() and 0xFF)
        assertEquals(0, mask[(h / 2) * w + w / 2].toInt() and 0xFF)
        // Every pixel is one or the other, and the subject's area is what
        // the rectangle covers.
        val kept = mask.count { (it.toInt() and 0xFF) == 0 }
        assertEquals((w - 10) * (h - 10), kept)
    }

    @Test
    fun `replacement repaints only the background, and is deterministic`() {
        val w = 16
        val h = 16
        val bg = 0xFF202020.toInt()
        val fg = 0xFFEE1122.toInt()
        val blue = 0xFFADD8E6.toInt()
        val src = subjectOnPlain(w, h, bg, fg, 4)
        val out = CvOps.replaceBackground(src, w, h, blue, 0.18, 0)
        assertEquals(blue, out[0])
        assertEquals(blue, out[w - 1])
        assertEquals(fg, out[(h / 2) * w + w / 2])
        // Same input, same bytes — that is what makes the op
        // re-materializable (§10.3).
        assertTrue(CvOps.replaceBackground(src, w, h, blue, 0.18, 0).contentEquals(out))
    }

    @Test
    fun `a blurred edge is a ramp, not a staircase`() {
        val w = 20
        val h = 20
        val src = subjectOnPlain(w, h, 0xFFF0F0F0.toInt(), 0xFF101010.toInt(), 6)
        val mask = CvOps.boxBlurMask(CvOps.backgroundMask(src, w, h, 0.18), w, h, 2)
        // Across the boundary the mask no longer jumps 0 → 255.
        val row = (h / 2) * w
        val values = (4..9).map { mask[row + it].toInt() and 0xFF }
        assertTrue(values.any { it in 1..254 }, "expected a ramp, got $values")
        // Deep inside the subject nothing bleeds in.
        assertEquals(0, mask[row + w / 2].toInt() and 0xFF)
    }

    // ── The matte path (BackgroundMethod.segment) ───────────────────────────
    //
    // The model itself needs a device, so these cover the half that does
    // not: turning a confidence matte into a blended image.

    @Test
    fun `a matte paints the background and leaves the subject alone`() {
        val w = 8
        val h = 8
        val fg = 0xFF203040.toInt()
        val clutter = 0xFF8844AA.toInt()
        val blue = 0xFFADD8E6.toInt()
        // A busy background — the very case the flood fill could not do.
        val src = IntArray(w * h) { if (it % 3 == 0) clutter else 0xFF227711.toInt() }
        val matte = FloatArray(w * h)
        for (y in 2 until 6) {
            for (x in 2 until 6) {
                src[y * w + x] = fg
                matte[y * w + x] = 1f
            }
        }
        val out = CvOps.compositeOverColor(src, w, h, matte, w, h, blue, 0)
        assertEquals(blue, out[0], "a corner is background")
        assertEquals(blue, out[w - 1], "clutter is background too")
        assertEquals(fg, out[3 * w + 3], "the subject is untouched")
    }

    @Test
    fun `a matte smaller than the image is sampled up`() {
        val w = 8
        val h = 8
        val red = 0xFFFF0000.toInt()
        val src = IntArray(w * h) { 0xFF000000.toInt() }
        // 2x2 matte: the right-hand half is subject.
        val matte = floatArrayOf(0f, 1f, 0f, 1f)
        val out = CvOps.compositeOverColor(src, w, h, matte, 2, 2, red, 0)
        assertEquals(red, out[0], "left edge takes the colour")
        assertEquals(0xFF000000.toInt(), out[w - 1], "right edge is kept")
        // Bilinear, not nearest-neighbour: the boundary is a gradient,
        // centred on the middle and symmetric about it.
        val row = 3 * w
        val reds = (0 until w).map { (out[row + it] shr 16) and 0xFF }
        assertTrue(reds.zipWithNext().all { (a, b) -> a >= b }, "monotonic: $reds")
        assertTrue(reds[3] in 1..254 && reds[4] in 1..254, "a soft edge: $reds")
        assertEquals(255, reds[3] + reds[4], "symmetric about the centre: $reds")
    }

    @Test
    fun `a matte the size of the image is used as-is`() {
        val w = 4
        val h = 1
        val src = IntArray(w * h) { 0xFF000000.toInt() }
        val matte = floatArrayOf(0f, 0.5f, 1f, 1f)
        val alpha = CvOps.matteToBackgroundAlpha(matte, w, h, w, h, 0).map { it.toInt() and 0xFF }
        // No interpolation between cells when there is nothing to stretch.
        assertEquals(listOf(255, 127, 0, 0), alpha)
    }

    @Test
    fun `feathering a matte gives a ramp at the edge`() {
        val w = 20
        val h = 20
        val matte = FloatArray(w * h)
        for (y in 0 until h) {
            for (x in 6 until 14) {
                matte[y * w + x] = 1f
            }
        }
        val hard = CvOps.matteToBackgroundAlpha(matte, w, h, w, h, 0)
        val soft = CvOps.matteToBackgroundAlpha(matte, w, h, w, h, 2)
        val row = (h / 2) * w
        assertTrue(
            (4..8).map { hard[row + it].toInt() and 0xFF }.all { it == 0 || it == 255 },
            "unfeathered should be a step",
        )
        assertTrue(
            (4..8).map { soft[row + it].toInt() and 0xFF }.any { it in 1..254 },
            "feathered should ramp",
        )
        assertEquals(0, soft[row + w / 2].toInt() and 0xFF, "centre stays subject")
    }

    @Test
    fun `an all-background matte repaints everything`() {
        val w = 4
        val h = 4
        val green = 0xFF00FF00.toInt()
        val src = IntArray(w * h) { 0xFF123456.toInt() }
        val out = CvOps.compositeOverColor(src, w, h, FloatArray(w * h), w, h, green, 0)
        assertTrue(out.all { it == green or 0xFF000000.toInt() })
    }

    @Test
    fun `a frame with no plain border keeps its pixels`() {
        val w = 8
        val h = 8
        // Every border pixel far from the border's own mean: nothing to
        // grow from, so the fill reaches nothing.
        val src = IntArray(w * h) { i -> if (i % 2 == 0) 0xFF000000.toInt() else 0xFFFFFFFF.toInt() }
        val out = CvOps.replaceBackground(src, w, h, 0xFF00FF00.toInt(), 0.02, 0)
        assertTrue(out.contentEquals(src))
    }

    // ── Thumb impression cleanup ───────────────────────────────────────────

    /**
     * A photographed impression: paper lit unevenly (bright on the left,
     * a shadow falling to the right), with concentric ink ridges centred
     * at ([cx], [cy]) out to [r].
     */
    private fun inkedPhoto(w: Int, h: Int, cx: Int, cy: Int, r: Int): IntArray =
        IntArray(w * h) { i ->
            val x = i % w
            val y = i / w
            val paper = 240 - 90 * x / w
            val d = sqrt(((x - cx) * (x - cx) + (y - cy) * (y - cy)).toDouble())
            val ridge = d < r && (d.roundToInt() / 4) % 2 == 0
            if (ridge) grey(paper * 30 / 100) else grey(paper)
        }

    @Test
    fun `a thumb photo becomes a white square around the print`() {
        val w = 400
        val h = 300
        val out = CvOps.thumbImpression(inkedPhoto(w, h, 250, 150, 60), w, h)
        assertEquals(out.width, out.height, "square")
        // 1.3 × the print's ~120 px diameter, within a ridge or two.
        assertTrue(out.width in 140..170, "side ${out.width}")
        val s = out.width
        fun lum(x: Int, y: Int) = out.pixels[y * s + x] and 0xFF
        // Corners are paper: pure white, the shadow flattened away.
        for ((x, y) in listOf(0 to 0, s - 1 to 0, 0 to s - 1, s - 1 to s - 1)) {
            assertEquals(255, lum(x, y), "corner $x,$y")
        }
        // The middle of the print is dark ink.
        var dark = 0
        for (y in s / 2 - 10 until s / 2 + 10) for (x in s / 2 - 10 until s / 2 + 10) if (lum(x, y) < 100) dark++
        assertTrue(dark > 60, "dark pixels at the centre: $dark")
        // Grey: R = G = B everywhere.
        assertTrue(out.pixels.all { ((it shr 16) and 0xFF) == (it and 0xFF) })
    }

    @Test
    fun `blue ink on warm paper stays blue and the paper turns white`() {
        val w = 300
        val h = 300
        // Warm paper (a yellowish lamp), blue ballpoint-ink ridges.
        val photo = IntArray(w * h) { i ->
            val x = i % w
            val y = i / w
            val d = sqrt(((x - 150) * (x - 150) + (y - 150) * (y - 150)).toDouble())
            val ridge = d < 60 && (d.roundToInt() / 4) % 2 == 0
            if (ridge) rgb(40, 50, 120) else rgb(235, 225, 190)
        }
        val out = CvOps.thumbImpression(photo, w, h)
        val s = out.width
        val corner = out.pixels[0]
        assertEquals(rgb(255, 255, 255), corner, "paper white, tint gone")
        // Somewhere near the middle is a ridge, and it is blue.
        val ridge = (s / 2 - 12 until s / 2 + 12).flatMap { y -> (s / 2 - 12 until s / 2 + 12).map { x -> out.pixels[y * s + x] } }
            .minBy { (it shr 16 and 0xFF) + (it shr 8 and 0xFF) + (it and 0xFF) }
        val r = ridge shr 16 and 0xFF
        val b = ridge and 0xFF
        assertTrue(b > r + 30, "ink keeps its blue: r=$r b=$b")
    }

    @Test
    fun `shadowed paper with no ink stays its size and turns white`() {
        val w = 200
        val h = 120
        val blank = IntArray(w * h) { i -> grey(240 - 100 * (i % w) / w) }
        val out = CvOps.thumbImpression(blank, w, h)
        assertEquals(w, out.width)
        assertEquals(h, out.height)
        assertTrue(out.pixels.all { (it and 0xFF) >= 250 }, "flattened to white")
    }

    @Test
    fun `a print near the edge is padded with white, not cut`() {
        val w = 300
        val h = 300
        val out = CvOps.thumbImpression(inkedPhoto(w, h, 40, 150, 50), w, h)
        assertEquals(out.width, out.height)
        // The square reaches past the photo's left edge: that part is white.
        assertEquals(255, out.pixels[(out.height / 2) * out.width] and 0xFF)
    }

    private fun rgb(r: Int, g: Int, b: Int): Int = (0xFF shl 24) or (r shl 16) or (g shl 8) or b

    // ── rembg's portrait matte: pre/post-processing and edge refinement ────

    @Test
    fun `u2net input is rembg's normalisation, NHWC`() {
        val red = CvOps.u2netInput(intArrayOf(rgb(255, 0, 0)))
        assertEquals((1f - 0.485f) / 0.229f, red[0], 1e-5f)
        assertEquals((0f - 0.456f) / 0.224f, red[1], 1e-5f)
        assertEquals((0f - 0.406f) / 0.225f, red[2], 1e-5f)
        // rembg divides by the image's brightest channel, not by 255.
        val dim = CvOps.u2netInput(intArrayOf(rgb(128, 64, 0)))
        assertEquals((1f - 0.485f) / 0.229f, dim[0], 1e-5f)
        assertEquals((0.5f - 0.456f) / 0.224f, dim[1], 1e-5f)
    }

    @Test
    fun `the prediction is stretched to fill 0 to 1`() {
        val values = floatArrayOf(2f, 4f, 6f)
        CvOps.minMaxNormalize(values)
        assertContentEquals(floatArrayOf(0f, 0.5f, 1f), values)
        val flat = floatArrayOf(3f, 3f)
        CvOps.minMaxNormalize(flat)
        assertContentEquals(floatArrayOf(0f, 0f), flat)
    }

    @Test
    fun `refinement pulls a soft matte edge onto the photo's own edge`() {
        val w = 640
        val h = 64
        // A dark subject on the left, a bright wall on the right, the edge
        // at x = 330 — not where the coarse matte puts it (x = 320).
        val src = IntArray(w * h) { i -> if (i % w < 330) grey(40) else grey(220) }
        // The model's view: 64 cells across, a ramp over two cells.
        val mw = 64
        val matte = FloatArray(mw * 4) { i ->
            when (val cx = i % mw) {
                in 0..30 -> 1f
                31 -> 0.66f
                32 -> 0.33f
                else -> if (cx > 32) 0f else 1f
            }
        }
        val naive = CvOps.matteToBackgroundAlpha(matte, mw, 4, w, h, 0)
        val refined = CvOps.refinedBackgroundAlpha(src, w, h, matte, mw, 4, 0)
        fun soft(mask: ByteArray) = (0 until w).count {
            val a = mask[(h / 2) * w + it].toInt() and 0xFF
            a in 26..229
        }
        assertTrue(soft(refined) < soft(naive), "soft px: refined ${soft(refined)} vs naive ${soft(naive)}")
        // The subject stays, the wall goes.
        assertTrue((refined[(h / 2) * w + 10].toInt() and 0xFF) < 20)
        assertTrue((refined[(h / 2) * w + w - 10].toInt() and 0xFF) > 235)
    }

    @Test
    fun `the matte loses a stray blob and a pinhole, keeps the person`() {
        val w = 40
        val h = 40
        val m = FloatArray(w * h)
        // The person: a 20 × 30 block with a one-cell hole in it.
        for (y in 10 until 40) for (x in 10 until 30) m[y * w + x] = 0.95f
        m[20 * w + 20] = 0.1f
        // A blob on the shelf, far from them and much smaller.
        for (y in 2 until 5) for (x in 33 until 36) m[y * w + x] = 0.8f
        val clean = CvOps.cleanMatte(m, w, h)
        assertEquals(0f, clean[3 * w + 34], "blob dropped")
        assertTrue(clean[20 * w + 20] >= 0.5f, "pinhole filled")
        assertTrue(clean[25 * w + 15] > 0.9f, "person kept")
    }

    @Test
    fun `a busy background far from the person leaves no ghost`() {
        val w = 400
        val h = 300
        // A person on the left; on the right a bookshelf of hard,
        // high-contrast stripes — what the guided filter used to copy
        // into the matte as faint shapes.
        val src = IntArray(w * h) { i ->
            val x = i % w
            when {
                x < 150 -> rgb(200, 150, 120)
                (x / 12) % 2 == 0 -> rgb(20, 20, 140)
                else -> rgb(240, 230, 60)
            }
        }
        val mw = 40
        val mh = 30
        // The model is confident, but its edge is coarse.
        val matte = FloatArray(mw * mh) { i -> if (i % mw < 15) 1f else 0f }
        val alpha = CvOps.refinedBackgroundAlpha(src, w, h, matte, mw, mh, 0)
        // Well past the edge band every pixel is painted over completely.
        val residue = (0 until h).sumOf { y ->
            (200 until w).count { x -> (alpha[y * w + x].toInt() and 0xFF) < 250 }
        }
        assertEquals(0, residue)
        assertTrue((alpha[150 * w + 60].toInt() and 0xFF) < 5, "person stays")
    }

    @Test
    fun `a refined composite paints only the background`() {
        val w = 64
        val h = 64
        val src = IntArray(w * h) { i -> if (i % w < 32) grey(30) else grey(230) }
        val matte = FloatArray(16 * 16) { i -> if (i % 16 < 8) 1f else 0f }
        val out = CvOps.compositeRefined(src, w, h, matte, 16, 16, rgb(0, 0, 255), 0)
        assertEquals(grey(30), out[32 * w + 2])
        assertEquals(rgb(0, 0, 255), out[32 * w + w - 3])
    }
}
