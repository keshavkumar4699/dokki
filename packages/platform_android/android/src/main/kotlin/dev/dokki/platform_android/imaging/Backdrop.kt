package dev.dokki.platform_android.imaging

import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/**
 * Paints a colour behind a person who has been cut out (2026-12-28).
 *
 * A pixel on the edge — a strand of hair, a blurred shoulder — shows the
 * person *and* the wall behind them. Mixing it with the new colour as it
 * is leaves a rim of the old room: blue round blond hair, black on a white
 * form photo. So the person's own colour is worked out first, after Forte
 * and Pitié's "Approximate Fast Foreground Colour Estimation" (2021): near
 * every such pixel there is enough of only-person and only-wall to tell
 * how much of each it holds.
 *
 * Those two neighbouring colours vary slowly and are worked out on a small
 * copy; the photo itself is gone over once, pixel by pixel. A 12-megapixel
 * photo needs no buffer of its own size besides the result.
 *
 * Integers and single-precision floats only, in one fixed order: the same
 * photo and mask give the same pixels on every phone.
 */
internal object Backdrop {

    /** The longer edge of the small copy the neighbouring colours come from. */
    private const val SMALL = 768

    /** How far to look for them, as a share of the longer edge: first widely, then close by. */
    private const val WIDE = 45f / 1024
    private const val CLOSE = 3f / 1024

    /** A mask this near to all or nothing is all or nothing. */
    private const val EDGE = 0.004f

    private const val TINY = 1e-5f

    /**
     * [src] with [color] behind what [mask] keeps. The mask holds a byte a
     * pixel, 255 for the person, in whatever size ([mw] × [mh]) it came.
     */
    fun paint(src: IntArray, w: Int, h: Int, mask: ByteArray, mw: Int, mh: Int, color: Int): IntArray {
        require(mask.size == mw * mh && mw > 0 && mh > 0) { "mask of ${mask.size} for $mw x $mh" }
        val near = neighbours(src, w, h, mask, mw, mh)
        val cr = ((color ushr 16) and 0xFF) / 255f
        val cg = ((color ushr 8) and 0xFF) / 255f
        val cb = (color and 0xFF) / 255f
        val solid = color or 0xFF000000.toInt()
        val out = IntArray(w * h)
        val sx = mw.toFloat() / w
        val sy = mh.toFloat() / h
        for (y in 0 until h) {
            val my = ((y + 0.5f) * sy - 0.5f).coerceIn(0f, mh - 1f)
            val y0 = my.toInt()
            val y1 = min(y0 + 1, mh - 1)
            val fy = my - y0
            for (x in 0 until w) {
                val mx = ((x + 0.5f) * sx - 0.5f).coerceIn(0f, mw - 1f)
                val x0 = mx.toInt()
                val x1 = min(x0 + 1, mw - 1)
                val a = mask[y0 * mw + x0].toInt() and 0xFF
                val b = mask[y0 * mw + x1].toInt() and 0xFF
                val c = mask[y1 * mw + x0].toInt() and 0xFF
                val d = mask[y1 * mw + x1].toInt() and 0xFF
                val i = y * w + x
                if (a == b && b == c && c == d) {
                    if (a == 255) {
                        out[i] = src[i] or 0xFF000000.toInt()
                        continue
                    }
                    if (a == 0) {
                        out[i] = solid
                        continue
                    }
                }
                val fx = mx - x0
                val top = a * (1 - fx) + b * fx
                val bottom = c * (1 - fx) + d * fx
                val alpha = (top * (1 - fy) + bottom * fy) / 255f
                if (alpha >= 1f - EDGE) {
                    out[i] = src[i] or 0xFF000000.toInt()
                    continue
                }
                if (alpha <= EDGE) {
                    out[i] = solid
                    continue
                }
                val u = (x + 0.5f) / w
                val v = (y + 0.5f) / h
                val p = src[i]
                val r = channel(((p ushr 16) and 0xFF) / 255f, alpha, near.person[0], near.wall[0], near, u, v, cr)
                val g = channel(((p ushr 8) and 0xFF) / 255f, alpha, near.person[1], near.wall[1], near, u, v, cg)
                val bl = channel((p and 0xFF) / 255f, alpha, near.person[2], near.wall[2], near, u, v, cb)
                out[i] = 0xFF000000.toInt() or (r shl 16) or (g shl 8) or bl
            }
        }
        return out
    }

    /** The person's own colour at a pixel of [value], then over the new one. */
    private fun channel(
        value: Float,
        alpha: Float,
        person: FloatArray,
        wall: FloatArray,
        near: Near,
        u: Float,
        v: Float,
        behind: Float,
    ): Int {
        val f = CvOps.sampleMatte(person, near.width, near.height, u, v)
        val b = CvOps.sampleMatte(wall, near.width, near.height, u, v)
        val own = (f + alpha * (value - alpha * f - (1 - alpha) * b)).coerceIn(0f, 1f)
        return ((own * alpha + behind * (1 - alpha)) * 255f).roundToInt().coerceIn(0, 255)
    }

    /** Red, green and blue of only-person and only-wall round every pixel of the small copy. */
    private class Near(val width: Int, val height: Int, val person: Array<FloatArray>, val wall: Array<FloatArray>)

    private fun neighbours(src: IntArray, w: Int, h: Int, mask: ByteArray, mw: Int, mh: Int): Near {
        val scale = min(1f, SMALL.toFloat() / max(w, h))
        val lw = max(1, (w * scale).roundToInt())
        val lh = max(1, (h * scale).roundToInt())
        val small = if (lw == w && lh == h) src else Cutout.shrink(src, w, h, lw, lh)
        val n = lw * lh
        val soft = FloatArray(mask.size) { (mask[it].toInt() and 0xFF) / 255f }
        val alpha = FloatArray(n) {
            CvOps.sampleMatte(soft, mw, mh, (it % lw + 0.5f) / lw, (it / lw + 0.5f) / lh)
        }
        val wide = max(2, (WIDE * max(lw, lh)).roundToInt())
        val close = max(1, (CLOSE * max(lw, lh)).roundToInt())
        val wideAlpha = CvOps.boxMean(alpha, lw, lh, wide)
        val closeAlpha = CvOps.boxMean(alpha, lw, lh, close)
        val person = ArrayList<FloatArray>(3)
        val wall = ArrayList<FloatArray>(3)
        for (shift in intArrayOf(16, 8, 0)) {
            val value = FloatArray(n) { ((small[it] ushr shift) and 0xFF) / 255f }
            // Widely: every pixel gets some of each, however broad the edge.
            val f1 = CvOps.boxMean(FloatArray(n) { value[it] * alpha[it] }, lw, lh, wide)
            val b1 = CvOps.boxMean(FloatArray(n) { value[it] * (1 - alpha[it]) }, lw, lh, wide)
            for (i in 0 until n) {
                f1[i] = f1[i] / (wideAlpha[i] + TINY)
                b1[i] = b1[i] / (1 - wideAlpha[i] + TINY)
                f1[i] = (f1[i] + alpha[i] * (value[i] - alpha[i] * f1[i] - (1 - alpha[i]) * b1[i])).coerceIn(0f, 1f)
            }
            // Then close by, from what the first pass made of them.
            val f2 = CvOps.boxMean(FloatArray(n) { f1[it] * alpha[it] }, lw, lh, close)
            val b2 = CvOps.boxMean(FloatArray(n) { b1[it] * (1 - alpha[it]) }, lw, lh, close)
            for (i in 0 until n) {
                f2[i] = f2[i] / (closeAlpha[i] + TINY)
                b2[i] = b2[i] / (1 - closeAlpha[i] + TINY)
            }
            person.add(f2)
            wall.add(b2)
        }
        return Near(lw, lh, person.toTypedArray(), wall.toTypedArray())
    }
}
