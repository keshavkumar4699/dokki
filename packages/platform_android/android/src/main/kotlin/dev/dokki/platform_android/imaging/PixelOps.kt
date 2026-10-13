package dev.dokki.platform_android.imaging

import kotlin.math.max
import kotlin.math.min
import kotlin.math.pow
import kotlin.math.roundToInt

/**
 * The pixel kernels of the deterministic op set on plain ARGB arrays —
 * no Android types, so they run under JVM tests against the reference
 * formulas of `DartImageProcessor` (§13, Phase 4 "each ImageOp against
 * the deterministic reference"):
 *
 *  - brightness: multiply by `1 + delta`
 *  - contrast:   `0.5·(1−f) + c·f`, f clamped to 0..2
 *  - exposure:   multiply by `2^ev`
 *  - sharpen:    3×3 `[0,−a,0; −a,1+4a,−a; 0,−a,0]`, edges clamped
 *  - grayscale / sepia: Rec.601 luminance `0.299R + 0.587G + 0.114B`
 *  - invert:     `1 − c`
 *  - bw:         `0.3R + 0.59G + 0.11B < 0.5 → black else white`
 *
 * Alpha is carried through untouched. All maths in normalised doubles,
 * rounded once at the end, as the reference does.
 */
object PixelOps {
    fun brightness(pixels: IntArray, delta: Double): IntArray =
        map(pixels) { r, g, b -> scale(r, g, b, 1.0 + delta) }

    fun contrast(pixels: IntArray, factor: Double): IntArray {
        val f = factor.coerceIn(0.0, 2.0)
        val inv = 1.0 - f
        return map(pixels) { r, g, b -> Triple(0.5 * inv + r * f, 0.5 * inv + g * f, 0.5 * inv + b * f) }
    }

    fun exposure(pixels: IntArray, ev: Double): IntArray {
        val k = 2.0.pow(ev.coerceIn(0.0, 1000.0))
        return map(pixels) { r, g, b -> scale(r, g, b, k) }
    }

    fun grayscale(pixels: IntArray): IntArray =
        map(pixels) { r, g, b -> val y = luminance(r, g, b); Triple(y, y, y) }

    fun sepia(pixels: IntArray): IntArray =
        map(pixels) { r, g, b -> val y = luminance(r, g, b); Triple(y + 0.15, y + 0.07, y - 0.12) }

    fun invert(pixels: IntArray): IntArray = map(pixels) { r, g, b -> Triple(1 - r, 1 - g, 1 - b) }

    fun blackAndWhite(pixels: IntArray): IntArray = map(pixels) { r, g, b ->
        val y = 0.3 * r + 0.59 * g + 0.11 * b
        val v = if (y < 0.5) 0.0 else 1.0
        Triple(v, v, v)
    }

    fun sharpen(src: IntArray, width: Int, height: Int, amount: Double): IntArray {
        if (amount <= 0) return src.copyOf()
        val dst = IntArray(width * height)
        val centre = 1 + 4 * amount
        for (y in 0 until height) {
            val up = max(y - 1, 0) * width
            val row = y * width
            val down = min(y + 1, height - 1) * width
            for (x in 0 until width) {
                val left = max(x - 1, 0)
                val right = min(x + 1, width - 1)
                val c = src[row + x]
                val n = src[up + x]
                val s = src[down + x]
                val e = src[row + right]
                val w = src[row + left]
                val r = red(c) * centre - amount * (red(n) + red(s) + red(e) + red(w))
                val g = green(c) * centre - amount * (green(n) + green(s) + green(e) + green(w))
                val b = blue(c) * centre - amount * (blue(n) + blue(s) + blue(e) + blue(w))
                dst[row + x] = argb(alpha(c), clamp255(r), clamp255(g), clamp255(b))
            }
        }
        return dst
    }

    /** Composites over an opaque [background] (ARGB) — for JPEG, which has no alpha. */
    fun flatten(pixels: IntArray, background: Int): IntArray {
        val br = red(background)
        val bg = green(background)
        val bb = blue(background)
        val out = IntArray(pixels.size)
        for (i in pixels.indices) {
            val c = pixels[i]
            val a = alpha(c)
            if (a == 255) {
                out[i] = c
                continue
            }
            val t = a / 255.0
            out[i] = argb(
                255,
                (red(c) * t + br * (1 - t)).roundToInt(),
                (green(c) * t + bg * (1 - t)).roundToInt(),
                (blue(c) * t + bb * (1 - t)).roundToInt(),
            )
        }
        return out
    }

    fun luminance(r: Double, g: Double, b: Double): Double = 0.299 * r + 0.587 * g + 0.114 * b

    private fun scale(r: Double, g: Double, b: Double, k: Double) = Triple(r * k, g * k, b * k)

    private inline fun map(pixels: IntArray, f: (Double, Double, Double) -> Triple<Double, Double, Double>): IntArray {
        val out = IntArray(pixels.size)
        for (i in pixels.indices) {
            val c = pixels[i]
            val (r, g, b) = f(red(c) / 255.0, green(c) / 255.0, blue(c) / 255.0)
            out[i] = argb(alpha(c), to255(r), to255(g), to255(b))
        }
        return out
    }

    private fun to255(v: Double): Int = (v.coerceIn(0.0, 1.0) * 255.0).roundToInt()

    private fun clamp255(v: Double): Int = v.roundToInt().coerceIn(0, 255)

    fun alpha(c: Int): Int = (c ushr 24) and 0xFF
    fun red(c: Int): Int = (c shr 16) and 0xFF
    fun green(c: Int): Int = (c shr 8) and 0xFF
    fun blue(c: Int): Int = c and 0xFF
    fun argb(a: Int, r: Int, g: Int, b: Int): Int = (a shl 24) or (r shl 16) or (g shl 8) or b
}
