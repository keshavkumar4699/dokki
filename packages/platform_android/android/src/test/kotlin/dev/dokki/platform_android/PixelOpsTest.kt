package dev.dokki.platform_android

import dev.dokki.platform_android.imaging.NativeImaging
import dev.dokki.platform_android.imaging.PixelOps
import kotlin.math.pow
import kotlin.math.roundToInt
import kotlin.test.Test
import kotlin.test.assertContentEquals
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

/**
 * The pixel kernels against the reference formulas of `DartImageProcessor`
 * (§13, Phase 4 "each ImageOp against the deterministic reference"), and
 * the decode-size arithmetic behind R2.
 */
class PixelOpsTest {
    private fun px(r: Int, g: Int, b: Int, a: Int = 255) = PixelOps.argb(a, r, g, b)

    private fun ref(v: Double) = (v.coerceIn(0.0, 1.0) * 255).roundToInt()

    private val samples = intArrayOf(px(0, 0, 0), px(255, 255, 255), px(200, 100, 50), px(17, 250, 3), px(128, 128, 128, 40))

    @Test
    fun `brightness multiplies by 1 + delta and clamps`() {
        val out = PixelOps.brightness(samples, 0.25)
        for (i in samples.indices) {
            val c = samples[i]
            assertEquals(ref(PixelOps.red(c) / 255.0 * 1.25), PixelOps.red(out[i]), "r $i")
            assertEquals(ref(PixelOps.green(c) / 255.0 * 1.25), PixelOps.green(out[i]), "g $i")
            assertEquals(ref(PixelOps.blue(c) / 255.0 * 1.25), PixelOps.blue(out[i]), "b $i")
            assertEquals(PixelOps.alpha(c), PixelOps.alpha(out[i]), "alpha untouched $i")
        }
    }

    @Test
    fun `contrast pivots around mid grey with the factor clamped to 0 to 2`() {
        val out = PixelOps.contrast(samples, 1.5)
        for (i in samples.indices) {
            val r = PixelOps.red(samples[i]) / 255.0
            assertEquals(ref(0.5 * (1 - 1.5) + r * 1.5), PixelOps.red(out[i]), "r $i")
        }
        // Factor 0 collapses everything to mid grey; 5 is clamped to 2.
        assertEquals(ref(0.5), PixelOps.red(PixelOps.contrast(intArrayOf(px(10, 20, 30)), 0.0)[0]))
        assertContentEquals(PixelOps.contrast(samples, 2.0), PixelOps.contrast(samples, 5.0))
    }

    @Test
    fun `exposure scales by two to the ev`() {
        val out = PixelOps.exposure(samples, 0.5)
        for (i in samples.indices) {
            assertEquals(ref(PixelOps.green(samples[i]) / 255.0 * 2.0.pow(0.5)), PixelOps.green(out[i]), "g $i")
        }
    }

    @Test
    fun `grayscale and sepia use Rec 601 luminance`() {
        val c = px(200, 100, 50)
        val y = 0.299 * 200 / 255 + 0.587 * 100 / 255 + 0.114 * 50 / 255
        val grey = PixelOps.grayscale(intArrayOf(c))[0]
        assertEquals(ref(y), PixelOps.red(grey))
        assertEquals(PixelOps.red(grey), PixelOps.green(grey))
        assertEquals(PixelOps.red(grey), PixelOps.blue(grey))
        val sepia = PixelOps.sepia(intArrayOf(c))[0]
        assertEquals(ref(y + 0.15), PixelOps.red(sepia))
        assertEquals(ref(y + 0.07), PixelOps.green(sepia))
        assertEquals(ref(y - 0.12), PixelOps.blue(sepia))
    }

    @Test
    fun `invert and black-and-white`() {
        assertEquals(px(55, 155, 205), PixelOps.invert(intArrayOf(px(200, 100, 50)))[0])
        // 0.3·r + 0.59·g + 0.11·b, threshold 0.5.
        assertEquals(px(0, 0, 0), PixelOps.blackAndWhite(intArrayOf(px(120, 120, 120)))[0])
        assertEquals(px(255, 255, 255), PixelOps.blackAndWhite(intArrayOf(px(130, 130, 130)))[0])
        assertEquals(px(255, 255, 255), PixelOps.blackAndWhite(intArrayOf(px(0, 255, 0)))[0])
    }

    @Test
    fun `sharpen applies the 3x3 kernel with clamped edges and is identity at zero`() {
        // 3×3 grey image with a bright centre.
        val w = 3
        val h = 3
        val img = IntArray(9) { px(100, 100, 100) }.also { it[4] = px(200, 200, 200) }
        assertContentEquals(img, PixelOps.sharpen(img, w, h, 0.0))
        val out = PixelOps.sharpen(img, w, h, 1.0)
        // centre: 200·5 − (100·4) = 600 → clamped 255
        assertEquals(255, PixelOps.red(out[4]))
        // edge midpoint (1,0): neighbours n=self(clamped) 100, s=centre 200, e 100, w 100 → 100·5 − 500 = 0
        assertEquals(0, PixelOps.red(out[1]))
        // corner (0,0): n=self, w=self, e=(1,0)=100, s=(0,1)=100 → 500 − 400 = 100
        assertEquals(100, PixelOps.red(out[0]))
    }

    @Test
    fun `flatten composites translucent pixels over the background`() {
        val out = PixelOps.flatten(intArrayOf(px(255, 0, 0, 0), px(255, 0, 0, 128), px(255, 0, 0)), PixelOps.argb(255, 0, 0, 255))
        assertEquals(px(0, 0, 255), out[0])
        assertEquals(255, PixelOps.alpha(out[1]))
        assertEquals((255 * 128 / 255.0 + 0).roundToInt(), PixelOps.red(out[1]))
        assertEquals((255 * (1 - 128 / 255.0)).roundToInt(), PixelOps.blue(out[1]))
        assertEquals(px(255, 0, 0), out[2])
    }

    // ── Decode arithmetic (R2) ──────────────────────────────────────────────

    @Test
    fun `sampleSizeFor keeps at least the target pixels`() {
        // 4000×3000: a 1024 px preview needs ≥ 1.5 MP → 1/2 (3 MP); 1/4 is 750 K.
        assertEquals(2, NativeImaging.sampleSizeFor(4000, 3000, 1572864))
        // 128 px thumbnail: 24.5 K → 1/16 (250×187 = 46 K); 1/32 is 11 K.
        assertEquals(16, NativeImaging.sampleSizeFor(4000, 3000, 24576))
        // Full resolution wanted: 1.
        assertEquals(1, NativeImaging.sampleSizeFor(4000, 3000, 40L * 1024 * 1024))
        // A source smaller than the target decodes at 1.
        assertEquals(1, NativeImaging.sampleSizeFor(300, 200, 1572864))
        // A degenerate target never loops forever and stays a power of two.
        val degenerate = NativeImaging.sampleSizeFor(4000, 3000, 0)!!
        assertTrue(degenerate in 1..(1 shl 15) && degenerate and (degenerate - 1) == 0)
    }

    @Test
    fun `sampleSizeFor halves until the decode fits under the ceiling`() {
        // 108 MP capture, 40 MP asked, 40 MP ceiling → 1/2 = 27 MP, not a refusal.
        assertEquals(2, NativeImaging.sampleSizeFor(12000, 9000, 40L * 1024 * 1024, 40L * 1024 * 1024))
        // A low-RAM ceiling of 8 MP → 1/4 = 6.75 MP.
        assertEquals(4, NativeImaging.sampleSizeFor(12000, 9000, 40L * 1024 * 1024, 8L * 1024 * 1024))
        // Only a source no subsample can bring under the ceiling is refused.
        assertNull(NativeImaging.sampleSizeFor(Int.MAX_VALUE, Int.MAX_VALUE, 1, 1))
    }

    @Test
    fun `memoryCeilingFor budgets two ARGB bitmaps within a third of free RAM`() {
        // 1.2 GB free → 400 MB for bitmaps → 50 MP total → 25 MP each... as pixels: /3/4/2.
        assertEquals(1200L * 1024 * 1024 / 3 / 4 / 2, NativeImaging.memoryCeilingFor(1200L * 1024 * 1024))
        // Never below 4 MP, so a momentarily starved device still edits.
        assertEquals(4L * 1024 * 1024, NativeImaging.memoryCeilingFor(1024))
    }

    // ── AdjustOp ───────────────────────────────────────────────────────────

    private fun adjust1(c: Int, a: PixelOps.Adjust) = PixelOps.adjust(intArrayOf(c), 1, 1, a)[0]

    @Test
    fun `untouched sliders leave every pixel as it was`() {
        val src = intArrayOf(px(0, 0, 0), px(12, 200, 99), px(255, 255, 255), px(128, 128, 128, 40))
        assertContentEquals(src, PixelOps.adjust(src, 2, 2, PixelOps.Adjust()))
    }

    @Test
    fun `exposure is stops and brightness keeps black and white`() {
        // +1 stop doubles a quarter grey.
        assertEquals(px(128, 128, 128), adjust1(px(64, 64, 64), PixelOps.Adjust(exposure = 1.0)))
        val bright = PixelOps.Adjust(brightness = 1.0)
        assertEquals(px(0, 0, 0), adjust1(px(0, 0, 0), bright))
        assertEquals(px(255, 255, 255), adjust1(px(255, 255, 255), bright))
        assertTrue(PixelOps.red(adjust1(px(100, 100, 100), bright)) > 140)
    }

    @Test
    fun `shadows lift the dark end, highlights the bright end`() {
        val lift = PixelOps.Adjust(shadows = 1.0)
        assertTrue(PixelOps.red(adjust1(px(30, 30, 30), lift)) - 30 > 40)
        assertEquals(230, PixelOps.red(adjust1(px(230, 230, 230), lift)))
        val pull = PixelOps.Adjust(highlights = -1.0)
        assertTrue(230 - PixelOps.red(adjust1(px(230, 230, 230), pull)) > 30)
        assertEquals(30, PixelOps.red(adjust1(px(30, 30, 30), pull)))
    }

    @Test
    fun `saturation down to grey, warmth moves red against blue`() {
        val grey = adjust1(px(200, 60, 40), PixelOps.Adjust(saturation = -1.0))
        assertEquals(PixelOps.red(grey), PixelOps.green(grey))
        assertEquals(PixelOps.green(grey), PixelOps.blue(grey))
        val warm = adjust1(px(128, 128, 128), PixelOps.Adjust(warmth = 1.0))
        assertEquals(ref(128 / 255.0 + 0.1), PixelOps.red(warm))
        assertEquals(128, PixelOps.green(warm))
        assertEquals(ref(128 / 255.0 - 0.1), PixelOps.blue(warm))
    }

    @Test
    fun `sharpness runs the sharpen kernel after the tone`() {
        val w = 5
        val h = 5
        val src = IntArray(w * h) { if (it == 12) px(200, 200, 200) else px(100, 100, 100) }
        assertContentEquals(
            PixelOps.sharpen(src, w, h, 0.5),
            PixelOps.adjust(src, w, h, PixelOps.Adjust(sharpness = 0.5)),
        )
    }
}
