package dev.dokki.platform_android.imaging

import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.sqrt

/**
 * Hand-written CV kernels for Phase 8 (§15.5 "hand-written kernels for
 * just the four operations we need"): homography solve + perspective warp,
 * bilateral denoise, and a document-quad detector.
 *
 * Everything here works on plain pixel arrays, NOT `android.graphics`
 * types, so the kernels are unit-testable on the JVM with zero Android
 * (§1.2). The `android.graphics.Bitmap` adapters live in `ImageOps`.
 */
object CvOps {

    // ── Homography (direct linear transform, 4 point pairs) ────────────────

    /**
     * Solves the 3x3 homography mapping src→dst for exactly 4 point pairs
     * (Gaussian elimination with partial pivoting). Returns row-major
     * [h11, h12, h13, h21, h22, h23, h31, h32, 1].
     */
    fun homography(src: FloatArray, dst: FloatArray): FloatArray {
        require(src.size == 8 && dst.size == 8) { "need exactly 4 point pairs" }
        if (!isProperQuad(src) || !isProperQuad(dst)) throw UnsupportedOpException("perspective:degenerate")
        // A h = b, one 2-row block per point pair.
        val a = Array(8) { DoubleArray(9) }
        for (i in 0 until 4) {
            val x = src[i * 2].toDouble()
            val y = src[i * 2 + 1].toDouble()
            val u = dst[i * 2].toDouble()
            val v = dst[i * 2 + 1].toDouble()
            a[i * 2] = doubleArrayOf(x, y, 1.0, 0.0, 0.0, 0.0, -u * x, -u * y, u)
            a[i * 2 + 1] = doubleArrayOf(0.0, 0.0, 0.0, x, y, 1.0, -v * x, -v * y, v)
        }
        // Solve the 8x8 system (column 8 is the RHS).
        for (col in 0 until 8) {
            var pivot = col
            for (row in col + 1 until 8) {
                if (abs(a[row][col]) > abs(a[pivot][col])) pivot = row
            }
            val tmp = a[col]; a[col] = a[pivot]; a[pivot] = tmp
            val div = a[col][col]
            check(abs(div) > 1e-12) { "degenerate point configuration" }
            for (j in col until 9) a[col][j] /= div
            for (row in 0 until 8) {
                if (row == col) continue
                val f = a[row][col]
                for (j in col until 9) a[row][j] -= f * a[col][j]
            }
        }
        return floatArrayOf(
            a[0][8].toFloat(), a[1][8].toFloat(), a[2][8].toFloat(),
            a[3][8].toFloat(), a[4][8].toFloat(), a[5][8].toFloat(),
            a[6][8].toFloat(), a[7][8].toFloat(), 1f,
        )
    }

    /**
     * A quad a warp can accept: convex, corners in the declared clockwise
     * (image-space) order, no three on a line, non-trivial area. Mirrors
     * the Dart `Quad.isProper` so an editor never sends what the solver
     * would reject.
     */
    fun isProperQuad(q: FloatArray): Boolean {
        var sign = 0
        for (i in 0 until 4) {
            val ax = q[i * 2]; val ay = q[i * 2 + 1]
            val bx = q[((i + 1) % 4) * 2]; val by = q[((i + 1) % 4) * 2 + 1]
            val cx = q[((i + 2) % 4) * 2]; val cy = q[((i + 2) % 4) * 2 + 1]
            val cross = (bx - ax) * (cy - by) - (by - ay) * (cx - bx)
            if (abs(cross) < 1e-6f) return false
            val s = if (cross > 0) 1 else -1
            if (sign == 0) sign = s else if (s != sign) return false
        }
        return sign > 0
    }

    /**
     * Warps [src] (w×h ARGB) into an outW×outH image by INVERSE-mapping
     * every output pixel through [hInv] (dst→src homography) and sampling
     * bilinearly. Out-of-frame samples are [background].
     */
    fun warpPerspective(
        src: IntArray, w: Int, h: Int,
        hInv: FloatArray,
        outW: Int, outH: Int,
        background: Int = -0x1, // opaque white
    ): IntArray {
        val out = IntArray(outW * outH)
        for (y in 0 until outH) {
            for (x in 0 until outW) {
                val dx = x + 0.5f
                val dy = y + 0.5f
                val denom = hInv[6] * dx + hInv[7] * dy + hInv[8]
                val sx = (hInv[0] * dx + hInv[1] * dy + hInv[2]) / denom
                val sy = (hInv[3] * dx + hInv[4] * dy + hInv[5]) / denom
                out[y * outW + x] = bilinear(src, w, h, sx - 0.5f, sy - 0.5f, background)
            }
        }
        return out
    }

    private fun bilinear(src: IntArray, w: Int, h: Int, fx: Float, fy: Float, background: Int): Int {
        val x0 = fx.toInt()
        val y0 = fy.toInt()
        if (x0 < -1 || y0 < -1 || x0 >= w || y0 >= h) return background
        val tx = fx - x0
        val ty = fy - y0
        fun px(x: Int, y: Int): Int =
            if (x in 0 until w && y in 0 until h) src[y * w + x] else background
        val c00 = px(x0, y0)
        val c10 = px(x0 + 1, y0)
        val c01 = px(x0, y0 + 1)
        val c11 = px(x0 + 1, y0 + 1)
        fun channel(shift: Int): Int {
            val v00 = (c00 ushr shift) and 0xFF
            val v10 = (c10 ushr shift) and 0xFF
            val v01 = (c01 ushr shift) and 0xFF
            val v11 = (c11 ushr shift) and 0xFF
            val top = v00 + (v10 - v00) * tx
            val bottom = v01 + (v11 - v01) * tx
            return (top + (bottom - top) * ty).roundToInt().coerceIn(0, 255)
        }
        return (channel(24) shl 24) or (channel(16) shl 16) or (channel(8) shl 8) or channel(0)
    }

    // ── Denoise (bilateral filter) ──────────────────────────────────────────

    /**
     * Bilateral filter (deterministic): spatial Gaussian × range Gaussian
     * over a small window. [radius] is 1 (light), 2 (medium) or 3 (strong)
     * — matching `DenoiseStrength`. The range term is keyed on the Rec.601
     * luminance difference (0..255) through a lookup table, so the inner
     * loop is multiply-adds — no `exp` per tap; a 12 MP frame at radius 3
     * is ~600 M taps and must stay cheap. Same formula as the Dart
     * reference `DartImageProcessor` (`sigmaS = radius`, `sigmaR = 0.12`).
     */
    fun denoise(src: IntArray, w: Int, h: Int, radius: Int): IntArray {
        if (radius <= 0) return src
        val sigmaS = radius.toDouble()
        val sigmaR = 0.12 // normalised luminance distance
        val spatial = DoubleArray(2 * radius + 1) { d ->
            Math.exp(-(d * d) / (2.0 * sigmaS * sigmaS))
        }
        val range = DoubleArray(256) { d ->
            val n = d / 255.0
            Math.exp(-(n * n) / (2 * sigmaR * sigmaR))
        }
        val lum = IntArray(w * h) { luminance(src[it]) }
        val out = IntArray(w * h)
        for (y in 0 until h) {
            for (x in 0 until w) {
                val center = y * w + x
                val centerLum = lum[center]
                var wSum = 0.0
                var r = 0.0
                var g = 0.0
                var b = 0.0
                for (dy in -radius..radius) {
                    val yy = (y + dy).coerceIn(0, h - 1)
                    val sy = spatial[abs(dy)]
                    val row = yy * w
                    for (dx in -radius..radius) {
                        val xx = (x + dx).coerceIn(0, w - 1)
                        val i = row + xx
                        val c = src[i]
                        val weight = spatial[abs(dx)] * sy * range[abs(lum[i] - centerLum)]
                        wSum += weight
                        r += ((c ushr 16) and 0xFF) * weight
                        g += ((c ushr 8) and 0xFF) * weight
                        b += (c and 0xFF) * weight
                    }
                }
                val alpha = (src[center] ushr 24) and 0xFF
                out[center] = (alpha shl 24) or
                    ((r / wSum).roundToInt().coerceIn(0, 255) shl 16) or
                    ((g / wSum).roundToInt().coerceIn(0, 255) shl 8) or
                    (b / wSum).roundToInt().coerceIn(0, 255)
            }
        }
        return out
    }

    /** Rec.601 luminance, rounded to 0..255. */
    private fun luminance(c: Int): Int =
        (0.299 * ((c ushr 16) and 0xFF) + 0.587 * ((c ushr 8) and 0xFF) + 0.114 * (c and 0xFF)).roundToInt()

    // ── Document quad detection ─────────────────────────────────────────────

    class Quad(val corners: FloatArray) {
        /** Clockwise from top-left, in pixels. */
        fun tl() = corners[0] to corners[1]
        fun tr() = corners[2] to corners[3]
        fun br() = corners[4] to corners[5]
        fun bl() = corners[6] to corners[7]
    }

    /**
     * Finds the dominant document in a frame — lighter than its
     * background (paper on a desk) or darker (a card on a white table).
     *
     * Pipeline: grayscale → 3×3 box blur (text and grain must not split
     * the page) → three Otsu thresholds (global, and one inside each of
     * its two classes: a white card on a beige desk with a dark photo
     * box splits as "dark vs light" globally, and only the light-side
     * threshold separates card from desk) → for each threshold and
     * polarity: largest 4-connected component → plausibility (coverage
     * in [minCoverage, 0.98], must not touch all four borders — that is
     * the background —, solidity ≥ 0.5) → convex hull of the
     * component's per-row extremes → reduce to 4 corners by dropping the
     * vertex that adds the least area → order TL, TR, BR, BL. Among the
     * candidates the largest solid one wins (coverage × solidity): a
     * document dominates its frame, a photo box inside it does not.
     *
     * Returns null when no plausible quad exists: the caller falls back
     * to manual corners, and never commits an identity warp as "fixed".
     */
    fun detectDocumentQuad(
        argb: IntArray, w: Int, h: Int,
        minCoverage: Float = 0.10f,
    ): Quad? {
        if (w < 8 || h < 8) return null
        val gray = boxBlur3(IntArray(w * h) { luminance(argb[it]) }, w, h)
        val global = otsu(gray)
        val thresholds = linkedSetOf(global)
        otsuWithin(gray) { it <= global }?.let { thresholds.add(it) }
        otsuWithin(gray) { it > global }?.let { thresholds.add(it) }
        var best: Candidate? = null
        for (threshold in thresholds) {
            for (bright in booleanArrayOf(true, false)) {
                val binary = BooleanArray(w * h) { if (bright) gray[it] > threshold else gray[it] <= threshold }
                val candidate = candidateIn(binary, gray, w, h, minCoverage) ?: continue
                if (best == null || candidate.score > best.score) best = candidate
            }
        }
        return best?.let { Quad(orderedCorners(it.quad)) }
    }

    /** Otsu over the pixels a class [keep]s; null when that class is (near) empty or flat. */
    internal fun otsuWithin(gray: IntArray, keep: (Int) -> Boolean): Int? {
        val subset = gray.filter(keep)
        if (subset.size < gray.size / 20) return null
        val t = otsu(subset.toIntArray())
        val lo = subset.min()
        val hi = subset.max()
        return if (hi - lo < 16 || t <= lo || t >= hi) null else t
    }

    internal class Candidate(
        val quad: List<Pair<Int, Int>>,
        val coverage: Float,
        val solidity: Float,
        /** The weakest edge's mean luminance step (0..255). */
        val contrast: Float,
    ) {
        val score get() = coverage * solidity
    }

    /** An edge with a smaller step than this is a threshold artefact, not a sheet's outline. */
    internal const val MIN_EDGE_CONTRAST = 20f

    internal fun candidateIn(binary: BooleanArray, gray: IntArray, w: Int, h: Int, minCoverage: Float): Candidate? {
        val component = largestComponent(binary, w, h) ?: return null
        val coverage = component.size.toFloat() / (w * h)
        if (coverage < minCoverage || coverage > 0.98f) return null
        if (component.touchesAllBorders) return null
        val hull = convexHull(component.extremes, w) ?: return null
        if (hull.size < 4) return null
        val solidity = component.size / polygonArea(hull).coerceAtLeast(1.0)
        if (solidity < 0.5) return null // ragged blob, not a sheet
        val quad = reduceToQuad(hull)
        val contrast = edgeContrast(gray, w, h, orderedCorners(quad))
        // A threshold that falls inside a lighting gradient carves a
        // "blob" whose outline is no edge at all (the page plus the
        // brighter half of the desk): a real sheet has a step all round.
        if (contrast < MIN_EDGE_CONTRAST) return null
        return Candidate(quad, coverage, solidity.toFloat(), contrast)
    }

    /**
     * The weakest edge of the quad: for each of its four edges, the
     * |inside − outside| luminance step sampled a few pixels either side
     * along its length, summarised by its lower quartile (a sheet's edge
     * is a step *everywhere* along it; a hull edge that only partly
     * follows the page is not), and the minimum over the edges. Edges
     * lying on the frame border have no outside and do not count; a
     * quad with no measurable edge scores 0.
     */
    internal fun edgeContrast(gray: IntArray, w: Int, h: Int, quad: FloatArray, depth: Float = 4f, samples: Int = 32): Float {
        var weakest = Float.MAX_VALUE
        var measured = 0
        for (i in 0 until 4) {
            val ax = quad[i * 2]; val ay = quad[i * 2 + 1]
            val bx = quad[((i + 1) % 4) * 2]; val by = quad[((i + 1) % 4) * 2 + 1]
            val dx = bx - ax; val dy = by - ay
            val len = sqrt(dx * dx + dy * dy)
            if (len < 1f) continue
            // Outward normal of a clockwise (image-space) edge.
            val nx = dy / len; val ny = -dx / len
            val steps = ArrayList<Int>(samples)
            for (k in 1 until samples) {
                val t = k.toFloat() / samples
                val px = ax + dx * t; val py = ay + dy * t
                val ox = (px + nx * depth).roundToInt(); val oy = (py + ny * depth).roundToInt()
                val ix = (px - nx * depth).roundToInt(); val iy = (py - ny * depth).roundToInt()
                if (ox !in 0 until w || oy !in 0 until h || ix !in 0 until w || iy !in 0 until h) continue
                steps.add(abs(gray[iy * w + ix] - gray[oy * w + ox]))
            }
            if (steps.size < samples / 4) continue // (almost) entirely on the border
            steps.sort()
            measured++
            weakest = min(weakest, steps[steps.size / 4].toFloat())
        }
        return if (measured == 0) 0f else weakest
    }

    /** 3×3 box blur on a 0..255 plane, edges clamped. */
    internal fun boxBlur3(plane: IntArray, w: Int, h: Int): IntArray {
        val out = IntArray(w * h)
        for (y in 0 until h) {
            val y0 = max(0, y - 1) * w
            val y1 = y * w
            val y2 = min(h - 1, y + 1) * w
            for (x in 0 until w) {
                val x0 = max(0, x - 1)
                val x2 = min(w - 1, x + 1)
                out[y1 + x] = (plane[y0 + x0] + plane[y0 + x] + plane[y0 + x2] +
                    plane[y1 + x0] + plane[y1 + x] + plane[y1 + x2] +
                    plane[y2 + x0] + plane[y2 + x] + plane[y2 + x2]) / 9
            }
        }
        return out
    }

    /** Otsu's between-class variance threshold on a 256-bin histogram. */
    internal fun otsu(gray: IntArray): Int {
        val hist = IntArray(256)
        for (g in gray) hist[g.coerceIn(0, 255)]++
        val total = gray.size
        var sum = 0.0
        for (i in 0 until 256) sum += i * hist[i]
        var sumB = 0.0
        var wB = 0L
        var best = 0.0
        var bestT = 127
        for (t in 0 until 256) {
            wB += hist[t]
            if (wB == 0L) continue
            val wF = total - wB
            if (wF == 0L) break
            sumB += t * hist[t]
            val mB = sumB / wB
            val mF = (sum - sumB) / wF
            val between = wB.toDouble() * wF * (mB - mF) * (mB - mF)
            if (between > best) {
                best = between
                bestT = t
            }
        }
        return bestT
    }

    /**
     * The largest 4-connected component, described by what the hull
     * needs: its size, its leftmost and rightmost pixel per row (the
     * convex hull of a set equals the hull of its per-row extremes), and
     * which frame borders it touches. No per-pixel point list — a 1 MP
     * frame must not become a million boxed integers.
     */
    class Component(
        val size: Int,
        /** Packed `y * w + x` points: per-row leftmost and rightmost pixels. */
        val extremes: List<Int>,
        val touchesAllBorders: Boolean,
    )

    internal fun largestComponent(binary: BooleanArray, w: Int, h: Int): Component? {
        val label = IntArray(w * h) // 0 = unlabelled
        val stack = IntArray(w * h)
        var next = 0
        var bestLabel = 0
        var bestSize = 0
        for (start in 0 until w * h) {
            if (!binary[start] || label[start] != 0) continue
            next++
            var size = 0
            var top = 0
            stack[top++] = start
            label[start] = next
            while (top > 0) {
                val p = stack[--top]
                size++
                val x = p % w
                val y = p / w
                if (x > 0 && binary[p - 1] && label[p - 1] == 0) { label[p - 1] = next; stack[top++] = p - 1 }
                if (x < w - 1 && binary[p + 1] && label[p + 1] == 0) { label[p + 1] = next; stack[top++] = p + 1 }
                if (y > 0 && binary[p - w] && label[p - w] == 0) { label[p - w] = next; stack[top++] = p - w }
                if (y < h - 1 && binary[p + w] && label[p + w] == 0) { label[p + w] = next; stack[top++] = p + w }
            }
            if (size > bestSize) {
                bestSize = size
                bestLabel = next
            }
        }
        if (bestLabel == 0) return null
        val extremes = ArrayList<Int>(2 * h)
        var left = false
        var right = false
        var topEdge = false
        var bottom = false
        for (y in 0 until h) {
            var first = -1
            var last = -1
            val row = y * w
            for (x in 0 until w) {
                if (label[row + x] == bestLabel) {
                    if (first < 0) first = x
                    last = x
                }
            }
            if (first < 0) continue
            extremes.add(row + first)
            if (last != first) extremes.add(row + last)
            if (first == 0) left = true
            if (last == w - 1) right = true
            if (y == 0) topEdge = true
            if (y == h - 1) bottom = true
        }
        return Component(bestSize, extremes, left && right && topEdge && bottom)
    }

    /** Andrew's monotone chain convex hull. Points are packed (y * w + x). */
    internal fun convexHull(points: List<Int>, w: Int): List<Pair<Int, Int>>? {
        if (points.size < 3) return null
        val sorted = points.map { it % w to it / w }
            .sortedWith(compareBy({ it.first }, { it.second }))
        fun cross(o: Pair<Int, Int>, a: Pair<Int, Int>, b: Pair<Int, Int>) =
            (a.first - o.first).toLong() * (b.second - o.second) -
                (a.second - o.second).toLong() * (b.first - o.first)
        val lower = ArrayList<Pair<Int, Int>>()
        for (p in sorted) {
            while (lower.size >= 2 && cross(lower[lower.size - 2], lower[lower.size - 1], p) <= 0) lower.removeAt(lower.size - 1)
            lower.add(p)
        }
        val upper = ArrayList<Pair<Int, Int>>()
        for (p in sorted.asReversed()) {
            while (upper.size >= 2 && cross(upper[upper.size - 2], upper[upper.size - 1], p) <= 0) upper.removeAt(upper.size - 1)
            upper.add(p)
        }
        if (lower.size + upper.size <= 2) return null
        return lower.subList(0, lower.size - 1) + upper.subList(0, upper.size - 1)
    }

    /** Shoelace area of a simple polygon in pixel units. */
    internal fun polygonArea(poly: List<Pair<Int, Int>>): Double {
        var sum = 0L
        for (i in poly.indices) {
            val a = poly[i]
            val b = poly[(i + 1) % poly.size]
            sum += a.first.toLong() * b.second - b.first.toLong() * a.second
        }
        return abs(sum) / 2.0
    }

    /**
     * Reduces a convex hull to exactly 4 corners: the four hull vertices
     * (in hull order, so the result is convex) that enclose the largest
     * area. A blurred, thresholded page has bevelled corners — two or
     * three hull vertices a pixel apart where the corner is — and the
     * classic "drop the vertex with the smallest triangle" decimation
     * throws the true corner away first in exactly that case, leaving a
     * chord that runs a few pixels inside the page. The largest quad
     * keeps the outermost vertex at each corner. Hulls with more than
     * [MAX_HULL_FOR_SEARCH] vertices are decimated to that many first.
     */
    internal fun reduceToQuad(hull: List<Pair<Int, Int>>): List<Pair<Int, Int>> {
        val pts = if (hull.size > MAX_HULL_FOR_SEARCH) decimate(hull, MAX_HULL_FOR_SEARCH) else hull
        if (pts.size <= 4) return pts
        val n = pts.size
        var best = -1L
        var bi = 0; var bj = 1; var bk = 2; var bl = 3
        for (i in 0 until n - 3) for (j in i + 1 until n - 2) for (k in j + 1 until n - 1) for (l in k + 1 until n) {
            val area = twiceArea(pts[i], pts[j], pts[k], pts[l])
            if (area > best) { best = area; bi = i; bj = j; bk = k; bl = l }
        }
        return listOf(pts[bi], pts[bj], pts[bk], pts[bl])
    }

    private const val MAX_HULL_FOR_SEARCH = 48

    /** |shoelace| × 2 of a convex quad given in order. */
    private fun twiceArea(a: Pair<Int, Int>, b: Pair<Int, Int>, c: Pair<Int, Int>, d: Pair<Int, Int>): Long {
        val sum = a.first.toLong() * b.second - b.first.toLong() * a.second +
            b.first.toLong() * c.second - c.first.toLong() * b.second +
            c.first.toLong() * d.second - d.first.toLong() * c.second +
            d.first.toLong() * a.second - a.first.toLong() * d.second
        return abs(sum)
    }

    /** Visvalingam decimation down to [target] vertices (drops the smallest triangle first). */
    internal fun decimate(hull: List<Pair<Int, Int>>, target: Int): List<Pair<Int, Int>> {
        val pts = hull.toMutableList()
        fun triangleArea(a: Pair<Int, Int>, b: Pair<Int, Int>, c: Pair<Int, Int>): Double {
            return abs(
                (b.first - a.first).toLong() * (c.second - a.second) -
                    (c.first - a.first).toLong() * (b.second - a.second),
            ) / 2.0
        }
        while (pts.size > target) {
            var bestIdx = 0
            var bestArea = Double.MAX_VALUE
            for (i in pts.indices) {
                val prev = pts[(i + pts.size - 1) % pts.size]
                val next = pts[(i + 1) % pts.size]
                val area = triangleArea(prev, pts[i], next)
                if (area < bestArea) {
                    bestArea = area
                    bestIdx = i
                }
            }
            pts.removeAt(bestIdx)
        }
        return pts
    }

    /**
     * Orders 4 corners as TL, TR, BR, BL (clockwise from top-left) using
     * the diagonal sums, which is robust to strongly rotated documents:
     * TL = min(x+y), BR = max(x+y), TR = max(x−y), BL = min(x−y).
     */
    internal fun orderedCorners(quad: List<Pair<Int, Int>>): FloatArray {
        require(quad.size == 4) { "need exactly 4 corners" }
        val bySum = quad.sortedBy { it.first + it.second }
        val byDiff = quad.sortedBy { it.first - it.second }
        val tl = bySum.first()
        val br = bySum.last()
        val tr = byDiff.last()
        val bl = byDiff.first()
        return floatArrayOf(
            tl.first.toFloat(), tl.second.toFloat(),
            tr.first.toFloat(), tr.second.toFloat(),
            br.first.toFloat(), br.second.toFloat(),
            bl.first.toFloat(), bl.second.toFloat(),
        )
    }

    // ── Background replacement (border flood fill) ──────────────────────────

    /**
     * 255 where a 4-connected region grown inward from the frame's border
     * reached, 0 elsewhere. The seed is the integer mean of the border
     * pixels; a pixel joins while its squared RGB distance to that seed is
     * within `3 * t²`, `t = round(tolerance * 255)`. Same integer
     * arithmetic as the Dart reference `dart_cv.backgroundMask`, so a
     * version made on either pipeline re-materializes on the other.
     */
    fun backgroundMask(src: IntArray, w: Int, h: Int, tolerance: Double): ByteArray {
        var sumR = 0
        var sumG = 0
        var sumB = 0
        var count = 0
        fun sample(i: Int) {
            val c = src[i]
            sumR += (c shr 16) and 0xFF
            sumG += (c shr 8) and 0xFF
            sumB += c and 0xFF
            count++
        }
        for (x in 0 until w) {
            sample(x)
            sample((h - 1) * w + x)
        }
        for (y in 1 until h - 1) {
            sample(y * w)
            sample(y * w + w - 1)
        }
        val seedR = sumR / count
        val seedG = sumG / count
        val seedB = sumB / count
        val t = (tolerance.coerceIn(0.0, 1.0) * 255).roundToInt()
        val maxSq = 3 * t * t

        val mask = ByteArray(w * h)
        val queue = IntArray(w * h)
        var head = 0
        var tail = 0
        fun push(i: Int) {
            if (mask[i].toInt() != 0) return
            val c = src[i]
            val dr = ((c shr 16) and 0xFF) - seedR
            val dg = ((c shr 8) and 0xFF) - seedG
            val db = (c and 0xFF) - seedB
            if (dr * dr + dg * dg + db * db > maxSq) return
            mask[i] = 255.toByte()
            queue[tail++] = i
        }
        for (x in 0 until w) {
            push(x)
            push((h - 1) * w + x)
        }
        for (y in 1 until h - 1) {
            push(y * w)
            push(y * w + w - 1)
        }
        while (head < tail) {
            val i = queue[head++]
            val x = i % w
            val y = i / w
            if (x > 0) push(i - 1)
            if (x < w - 1) push(i + 1)
            if (y > 0) push(i - w)
            if (y < h - 1) push(i + w)
        }
        return mask
    }

    /** Separable box blur over a 0..255 mask, integer means (truncated). */
    fun boxBlurMask(mask: ByteArray, w: Int, h: Int, radius: Int): ByteArray {
        if (radius <= 0) return mask
        val r = radius.coerceIn(1, 16)
        val pass = ByteArray(w * h)
        for (y in 0 until h) {
            for (x in 0 until w) {
                var sum = 0
                var n = 0
                for (dx in -r..r) {
                    val xx = (x + dx).coerceIn(0, w - 1)
                    sum += mask[y * w + xx].toInt() and 0xFF
                    n++
                }
                pass[y * w + x] = (sum / n).toByte()
            }
        }
        val out = ByteArray(w * h)
        for (y in 0 until h) {
            for (x in 0 until w) {
                var sum = 0
                var n = 0
                for (dy in -r..r) {
                    val yy = (y + dy).coerceIn(0, h - 1)
                    sum += pass[yy * w + x].toInt() and 0xFF
                    n++
                }
                out[y * w + x] = (sum / n).toByte()
            }
        }
        return out
    }

    /**
     * Mixes every pixel toward [color] by the blurred border mask:
     * `(orig * (255 - a) + colour * a) / 255`, truncated — the same
     * expression as the Dart reference, so both land on the same byte.
     */
    fun replaceBackground(
        src: IntArray,
        w: Int,
        h: Int,
        color: Int,
        tolerance: Double,
        blurRadius: Int,
    ): IntArray {
        if (w < 2 || h < 2) return src.copyOf()
        val mask = boxBlurMask(backgroundMask(src, w, h, tolerance), w, h, blurRadius)
        return blendOverColor(src, mask, color)
    }

    /**
     * Turns a foreground-confidence matte into the background alpha the
     * blender wants: `a = 255 - confidence`, sampled up to the image's
     * size, then feathered by [featherRadius].
     *
     * The matte is the model's 320-square, and a phone photo is thousands of
     * pixels a side: nearest-neighbour would cut the hairline into 10 px
     * stairs. Bilinear interpolation between matte cells, with pixel centres
     * aligned, gives a continuous edge; the feather that follows is the same
     * box blur the flood-fill path uses.
     */
    fun matteToBackgroundAlpha(
        matte: FloatArray,
        matteW: Int,
        matteH: Int,
        w: Int,
        h: Int,
        featherRadius: Int,
    ): ByteArray {
        require(matteW > 0 && matteH > 0) { "empty matte" }
        val raw = ByteArray(w * h)
        val scaleX = matteW.toFloat() / w
        val scaleY = matteH.toFloat() / h
        for (y in 0 until h) {
            val sy = ((y + 0.5f) * scaleY - 0.5f).coerceIn(0f, (matteH - 1).toFloat())
            val y0 = sy.toInt()
            val y1 = min(y0 + 1, matteH - 1)
            val fy = sy - y0
            for (x in 0 until w) {
                val sx = ((x + 0.5f) * scaleX - 0.5f).coerceIn(0f, (matteW - 1).toFloat())
                val x0 = sx.toInt()
                val x1 = min(x0 + 1, matteW - 1)
                val fx = sx - x0
                val top = matte[y0 * matteW + x0] * (1 - fx) + matte[y0 * matteW + x1] * fx
                val bottom = matte[y1 * matteW + x0] * (1 - fx) + matte[y1 * matteW + x1] * fx
                val fg = (top * (1 - fy) + bottom * fy).coerceIn(0f, 1f)
                raw[y * w + x] = (255 - (fg * 255f).roundToInt()).toByte()
            }
        }
        return boxBlurMask(raw, w, h, featherRadius)
    }

    /**
     * Paints [color] behind the subject: the same blend as
     * [replaceBackground], over a mask that came from a matte rather than
     * from a border flood fill. Pure arithmetic, so it is unit-testable
     * without a device even though what feeds it is not.
     */
    fun compositeOverColor(
        src: IntArray,
        w: Int,
        h: Int,
        matte: FloatArray,
        matteW: Int,
        matteH: Int,
        color: Int,
        featherRadius: Int,
    ): IntArray {
        if (w < 1 || h < 1) return src.copyOf()
        val mask = matteToBackgroundAlpha(matte, matteW, matteH, w, h, featherRadius)
        return blendOverColor(src, mask, color)
    }

    /** `(orig * (255 - a) + colour * a) / 255` for every pixel. */
    private fun blendOverColor(src: IntArray, mask: ByteArray, color: Int): IntArray {
        val cr = (color shr 16) and 0xFF
        val cg = (color shr 8) and 0xFF
        val cb = color and 0xFF
        val out = IntArray(src.size)
        for (i in out.indices) {
            val a = mask[i].toInt() and 0xFF
            val c = src[i]
            val r = (((c shr 16) and 0xFF) * (255 - a) + cr * a) / 255
            val g = (((c shr 8) and 0xFF) * (255 - a) + cg * a) / 255
            val b = ((c and 0xFF) * (255 - a) + cb * a) / 255
            out[i] = (c and 0xFF000000.toInt()) or (r shl 16) or (g shl 8) or b
        }
        return out
    }

    // ── rembg's portrait matte (u2net_human_seg) ────────────────────────────

    private val U2NET_MEAN = floatArrayOf(0.485f, 0.456f, 0.406f)
    private val U2NET_STD = floatArrayOf(0.229f, 0.224f, 0.225f)

    /**
     * rembg's `normalize` for U²-Net, NHWC: every channel divided by the
     * brightest channel value in the image (not by 255 — rembg's own
     * quirk, kept so the model sees what it was run on), then ImageNet
     * mean/std.
     */
    fun u2netInput(px: IntArray): FloatArray {
        var top = 1
        for (c in px) {
            top = max(top, max((c shr 16) and 0xFF, max((c shr 8) and 0xFF, c and 0xFF)))
        }
        val scale = 1f / top
        val out = FloatArray(px.size * 3)
        for (i in px.indices) {
            val c = px[i]
            out[i * 3] = (((c shr 16) and 0xFF) * scale - U2NET_MEAN[0]) / U2NET_STD[0]
            out[i * 3 + 1] = (((c shr 8) and 0xFF) * scale - U2NET_MEAN[1]) / U2NET_STD[1]
            out[i * 3 + 2] = ((c and 0xFF) * scale - U2NET_MEAN[2]) / U2NET_STD[2]
        }
        return out
    }

    /** rembg's post-processing: the prediction stretched to fill 0..1. */
    fun minMaxNormalize(values: FloatArray) {
        var lo = Float.MAX_VALUE
        var hi = -Float.MAX_VALUE
        for (v in values) {
            if (v < lo) lo = v
            if (v > hi) hi = v
        }
        val span = hi - lo
        for (i in values.indices) {
            values[i] = if (span <= 1e-6f) 0f else ((values[i] - lo) / span).coerceIn(0f, 1f)
        }
    }

    /**
     * The model's low-resolution matte, cleaned and refined against the
     * photo itself — what rembg's alpha matting is for — in four steps:
     *
     * 1. [cleanMatte]: blobs the model half-believed in away from the
     *    person (a chair, a poster) are dropped and pinholes filled.
     * 2. A colour guided filter (He & Sun 2015, the RGB form) pulls the
     *    edge onto the photo's real edge of hair, skin and shoulders. Its
     *    coefficients are solved at a reduced size (≈ 512 px on the short
     *    side) and applied at full resolution, so a 9 MP photo needs no
     *    full-size float buffers. Colour, not luminance: tan skin against
     *    a beige wall has the same brightness and only differs in hue.
     * 3. The refinement only decides inside a band around the coarse edge
     *    (≈ 2 % of the short side); outside it the cleaned matte decides
     *    outright. A guided filter left to itself copies strong background
     *    texture — a bookshelf, a flag's stripes — into the matte, and that
     *    is the faint "left-over" ghosting a busy room used to show.
     * 4. A soft contrast curve removes what is still faint (< 15 %).
     *
     * Returns the *background* alpha (255 = paint the colour), feathered by
     * [featherRadius] like the flood fill's.
     */
    fun refinedBackgroundAlpha(
        src: IntArray,
        w: Int,
        h: Int,
        matte: FloatArray,
        matteW: Int,
        matteH: Int,
        featherRadius: Int,
    ): ByteArray {
        require(matteW > 0 && matteH > 0) { "empty matte" }
        val clean = cleanMatte(matte, matteW, matteH)
        val s = max(1, min(w, h) / 512)
        val lw = (w + s - 1) / s
        val lh = (h + s - 1) / s
        val n = lw * lh
        // The guide (RGB 0..1, block-averaged) and the matte sampled at
        // the reduced size.
        val gr = FloatArray(n)
        val gg = FloatArray(n)
        val gb = FloatArray(n)
        val p = FloatArray(n)
        for (ly in 0 until lh) {
            val y0 = ly * s
            val y1 = min(h, y0 + s)
            for (lx in 0 until lw) {
                val x0 = lx * s
                val x1 = min(w, x0 + s)
                var sr = 0
                var sg = 0
                var sb = 0
                for (y in y0 until y1) for (x in x0 until x1) {
                    val c = src[y * w + x]
                    sr += (c ushr 16) and 0xFF
                    sg += (c ushr 8) and 0xFF
                    sb += c and 0xFF
                }
                val k = 255f * (y1 - y0) * (x1 - x0)
                val i = ly * lw + lx
                gr[i] = sr / k
                gg[i] = sg / k
                gb[i] = sb / k
                p[i] = sampleMatte(clean, matteW, matteH, (lx + 0.5f) / lw, (ly + 0.5f) / lh)
            }
        }
        val r = max(2, min(lw, lh) / 64)
        val eps = 1e-3f
        val mR = boxMean(gr, lw, lh, r)
        val mG = boxMean(gg, lw, lh, r)
        val mB = boxMean(gb, lw, lh, r)
        val mP = boxMean(p, lw, lh, r)
        fun corr(a: FloatArray, b: FloatArray) = boxMean(FloatArray(n) { a[it] * b[it] }, lw, lh, r)
        val rr = corr(gr, gr)
        val rg = corr(gr, gg)
        val rb = corr(gr, gb)
        val ggc = corr(gg, gg)
        val gbc = corr(gg, gb)
        val bb = corr(gb, gb)
        val rp = corr(gr, p)
        val gp = corr(gg, p)
        val bp = corr(gb, p)
        val aR = FloatArray(n)
        val aG = FloatArray(n)
        val aB = FloatArray(n)
        val b = FloatArray(n)
        for (i in 0 until n) {
            // Σ + εI, symmetric 3 × 3, inverted by cofactors.
            val s00 = rr[i] - mR[i] * mR[i] + eps
            val s01 = rg[i] - mR[i] * mG[i]
            val s02 = rb[i] - mR[i] * mB[i]
            val s11 = ggc[i] - mG[i] * mG[i] + eps
            val s12 = gbc[i] - mG[i] * mB[i]
            val s22 = bb[i] - mB[i] * mB[i] + eps
            val c00 = s11 * s22 - s12 * s12
            val c01 = s02 * s12 - s01 * s22
            val c02 = s01 * s12 - s02 * s11
            val c11 = s00 * s22 - s02 * s02
            val c12 = s01 * s02 - s00 * s12
            val c22 = s00 * s11 - s01 * s01
            val det = s00 * c00 + s01 * c01 + s02 * c02
            val vr = rp[i] - mR[i] * mP[i]
            val vg = gp[i] - mG[i] * mP[i]
            val vb = bp[i] - mB[i] * mP[i]
            if (abs(det) < 1e-12f) {
                aR[i] = 0f
                aG[i] = 0f
                aB[i] = 0f
                b[i] = mP[i]
                continue
            }
            aR[i] = (c00 * vr + c01 * vg + c02 * vb) / det
            aG[i] = (c01 * vr + c11 * vg + c12 * vb) / det
            aB[i] = (c02 * vr + c12 * vg + c22 * vb) / det
            b[i] = mP[i] - aR[i] * mR[i] - aG[i] * mG[i] - aB[i] * mB[i]
        }
        val maR = boxMean(aR, lw, lh, r)
        val maG = boxMean(aG, lw, lh, r)
        val maB = boxMean(aB, lw, lh, r)
        val mb = boxMean(b, lw, lh, r)

        // The band: sure foreground (eroded) and sure background (outside
        // the dilation), as 0/1 maps sampled smoothly at full size.
        val sure = BooleanArray(n) { p[it] > 0.5f }
        val band = max(1, (min(lw, lh) * 0.01f).roundToInt())
        val sureFg = dilate(BooleanArray(n) { !sure[it] }, lw, lh, band)
            .let { grown -> FloatArray(n) { if (grown[it]) 0f else 1f } }
        val sureBg = dilate(sure, lw, lh, band)
            .let { grown -> FloatArray(n) { if (grown[it]) 0f else 1f } }

        val alpha = ByteArray(w * h)
        for (y in 0 until h) {
            val v = (y + 0.5f) / h
            for (x in 0 until w) {
                val u = (x + 0.5f) / w
                val c = src[y * w + x]
                val q0 = sampleMatte(maR, lw, lh, u, v) * (((c ushr 16) and 0xFF) / 255f) +
                    sampleMatte(maG, lw, lh, u, v) * (((c ushr 8) and 0xFF) / 255f) +
                    sampleMatte(maB, lw, lh, u, v) * ((c and 0xFF) / 255f) +
                    sampleMatte(mb, lw, lh, u, v)
                val tf = sampleMatte(sureFg, lw, lh, u, v)
                val tb = sampleMatte(sureBg, lw, lh, u, v)
                val q1 = (tf + (1f - tf - tb).coerceAtLeast(0f) * q0.coerceIn(0f, 1f)).coerceIn(0f, 1f)
                val t = ((q1 - 0.15f) / 0.7f).coerceIn(0f, 1f)
                val q = t * t * (3f - 2f * t)
                alpha[y * w + x] = (255 - (q * 255f).roundToInt()).toByte()
            }
        }
        return boxBlurMask(alpha, w, h, featherRadius)
    }

    /**
     * Tidies the model's matte at its own resolution before anything else
     * sees it: of the regions it calls "person" (> 0.5, 8-connected), only
     * those at least 15 % the size of the largest stay — a stray blob on a
     * shelf goes, a second person beside the first stays — and enclosed
     * gaps smaller than 0.2 % of the frame (a pinhole in a shirt) are
     * filled. Soft values fade only near what was kept.
     */
    internal fun cleanMatte(m: FloatArray, w: Int, h: Int): FloatArray {
        val n = w * h
        val person = BooleanArray(n) { m[it] > 0.5f }
        val (labels, areas) = components(person, w, h, eight = true)
        if (areas.isEmpty()) return m.copyOf()
        val biggest = areas.max()
        val keep = BooleanArray(n) { labels[it] >= 0 && areas[labels[it]] >= 0.15f * biggest }
        // Holes: background regions (4-connected) that never reach the
        // frame's edge and are small.
        val (holeLabels, holeAreas) = components(BooleanArray(n) { !keep[it] }, w, h, eight = false)
        val touches = BooleanArray(holeAreas.size)
        for (x in 0 until w) {
            if (holeLabels[x] >= 0) touches[holeLabels[x]] = true
            val bottom = holeLabels[(h - 1) * w + x]
            if (bottom >= 0) touches[bottom] = true
        }
        for (y in 0 until h) {
            if (holeLabels[y * w] >= 0) touches[holeLabels[y * w]] = true
            val right = holeLabels[y * w + w - 1]
            if (right >= 0) touches[right] = true
        }
        for (i in 0 until n) {
            val l = holeLabels[i]
            if (l >= 0 && !touches[l] && holeAreas[l] < 0.002f * n) keep[i] = true
        }
        val reach = dilate(keep, w, h, 3)
        return FloatArray(n) { i ->
            when {
                keep[i] -> max(m[i], 0.5f)
                reach[i] -> m[i]
                else -> 0f
            }
        }
    }

    /** Connected regions of [mask]: a label per pixel (−1 outside) and each region's area. */
    private fun components(mask: BooleanArray, w: Int, h: Int, eight: Boolean): Pair<IntArray, IntArray> {
        val labels = IntArray(w * h) { -1 }
        val areas = ArrayList<Int>()
        val queue = IntArray(w * h)
        for (start in mask.indices) {
            if (!mask[start] || labels[start] >= 0) continue
            val id = areas.size
            var head = 0
            var tail = 0
            queue[tail++] = start
            labels[start] = id
            while (head < tail) {
                val i = queue[head++]
                val x = i % w
                val y = i / w
                for (dy in -1..1) for (dx in -1..1) {
                    if (dx == 0 && dy == 0) continue
                    if (!eight && dx != 0 && dy != 0) continue
                    val nx = x + dx
                    val ny = y + dy
                    if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue
                    val j = ny * w + nx
                    if (mask[j] && labels[j] < 0) {
                        labels[j] = id
                        queue[tail++] = j
                    }
                }
            }
            areas.add(tail)
        }
        return labels to areas.toIntArray()
    }

    /** [mask] grown by a (2r+1)² square — two separable passes. */
    private fun dilate(mask: BooleanArray, w: Int, h: Int, r: Int): BooleanArray {
        val tmp = BooleanArray(mask.size)
        for (y in 0 until h) {
            val row = y * w
            for (x in 0 until w) {
                var on = false
                for (k in max(0, x - r)..min(w - 1, x + r)) {
                    if (mask[row + k]) {
                        on = true
                        break
                    }
                }
                tmp[row + x] = on
            }
        }
        val out = BooleanArray(mask.size)
        for (x in 0 until w) {
            for (y in 0 until h) {
                var on = false
                for (k in max(0, y - r)..min(h - 1, y + r)) {
                    if (tmp[k * w + x]) {
                        on = true
                        break
                    }
                }
                out[y * w + x] = on
            }
        }
        return out
    }

    /** [refinedBackgroundAlpha], then the usual blend over [color]. */
    fun compositeRefined(
        src: IntArray,
        w: Int,
        h: Int,
        matte: FloatArray,
        matteW: Int,
        matteH: Int,
        color: Int,
        featherRadius: Int,
    ): IntArray {
        if (w < 1 || h < 1) return src.copyOf()
        val mask = refinedBackgroundAlpha(src, w, h, matte, matteW, matteH, featherRadius)
        return blendOverColor(src, mask, color)
    }

    /** Bilinear sample of a [mw] × [mh] grid at normalised (u, v), centres aligned. */
    private fun sampleMatte(m: FloatArray, mw: Int, mh: Int, u: Float, v: Float): Float {
        val sx = (u * mw - 0.5f).coerceIn(0f, (mw - 1).toFloat())
        val sy = (v * mh - 0.5f).coerceIn(0f, (mh - 1).toFloat())
        val x0 = sx.toInt()
        val y0 = sy.toInt()
        val x1 = min(x0 + 1, mw - 1)
        val y1 = min(y0 + 1, mh - 1)
        val fx = sx - x0
        val fy = sy - y0
        val top = m[y0 * mw + x0] * (1 - fx) + m[y0 * mw + x1] * fx
        val bottom = m[y1 * mw + x0] * (1 - fx) + m[y1 * mw + x1] * fx
        return top * (1 - fy) + bottom * fy
    }

    /** Mean over a (2r+1)² window, edges clamped — two running-sum passes. */
    private fun boxMean(src: FloatArray, w: Int, h: Int, r: Int): FloatArray {
        val tmp = FloatArray(src.size)
        val out = FloatArray(src.size)
        val span = 2 * r + 1
        for (y in 0 until h) {
            val row = y * w
            var sum = 0f
            for (k in -r..r) sum += src[row + min(w - 1, max(0, k))]
            for (x in 0 until w) {
                tmp[row + x] = sum / span
                sum += src[row + min(w - 1, x + r + 1)] - src[row + max(0, x - r)]
            }
        }
        for (x in 0 until w) {
            var sum = 0f
            for (k in -r..r) sum += tmp[min(h - 1, max(0, k)) * w + x]
            for (y in 0 until h) {
                out[y * w + x] = sum / span
                sum += tmp[min(h - 1, y + r + 1) * w + x] - tmp[max(0, y - r) * w + x]
            }
        }
        return out
    }

    // ── Perspective op plumbing ─────────────────────────────────────────────

    /**
     * The output size for a warp: the quad's average horizontal/vertical
     * edge lengths, so a recipe recorded at any decode scale produces a
     * proportional, uncropped rectangle.
     */
    fun warpOutputSize(quadPx: FloatArray, aspect: Double? = null): Pair<Int, Int> {
        fun dist(i: Int, j: Int): Double {
            val dx = (quadPx[j * 2] - quadPx[i * 2]).toDouble()
            val dy = (quadPx[j * 2 + 1] - quadPx[i * 2 + 1]).toDouble()
            return sqrt(dx * dx + dy * dy)
        }
        var width = (dist(0, 1) + dist(3, 2)) / 2.0
        var height = (dist(0, 3) + dist(1, 2)) / 2.0
        if (aspect != null && aspect > 0) {
            if (width < height * aspect) width = height * aspect else height = width / aspect
        }
        return max(1, width.roundToInt()) to max(1, height.roundToInt())
    }

    /** Pixels plus their size, for kernels that change the size. */
    class Sized(val pixels: IntArray, val width: Int, val height: Int)

    /**
     * The "Sharpen" filter for a thumb impression (`FilterOp('thumb')`): a
     * photo of an inked thumb pressed on paper becomes crisp ridges on pure
     * white, in the ink's own colour, cropped to a square around the print.
     * Pure integer arithmetic, mirrored line for line by `thumbImpression`
     * in the Dart reference (`dart_cv.dart`).
     *
     *  1. Luminance, Rec.601 in thousandths.
     *  2. The paper's own brightness, per block of [blockFor] px: the
     *     block's maximum (ink ridges are dark, the paper between them is
     *     not), smoothed twice with a 3×3 box over the block grid, read
     *     back bilinearly. Dividing by it flattens shadows and uneven light.
     *  3. The paper's tint: per-channel gains (1/1024ths, 0.5–2×) that
     *     make the pixels already at paper level neutral, so warm or blue
     *     light does not tint the white.
     *  4. Stretch, per channel with one curve: the darkest 2 % of the
     *     luminance → 0, ≥ [PAPER] → 255, linear in between — ridges keep
     *     their gradation and blue ink stays blue.
     *  5. Crop: the bounding box of rows/columns with enough ink, grown to
     *     a square 1.3× its larger side, centred, white where it leaves the
     *     photo. No ink found → no crop.
     */
    fun thumbImpression(px: IntArray, w: Int, h: Int): Sized {
        val n = w * h
        val lum = IntArray(n)
        for (i in 0 until n) {
            val c = px[i]
            lum[i] = (299 * ((c shr 16) and 0xFF) + 587 * ((c shr 8) and 0xFF) + 114 * (c and 0xFF)) / 1000
        }
        // 2. paper estimate on a block grid
        val b = blockFor(w, h)
        val gw = (w + b - 1) / b
        val gh = (h + b - 1) / b
        var grid = IntArray(gw * gh)
        for (y in 0 until h) {
            val gy = y / b
            for (x in 0 until w) {
                val gi = gy * gw + x / b
                val v = lum[y * w + x]
                if (v > grid[gi]) grid[gi] = v
            }
        }
        repeat(2) { grid = boxBlurGrid(grid, gw, gh) }
        val norm = IntArray(n)
        val hist = IntArray(256)
        var sumR = 0L
        var sumG = 0L
        var sumB = 0L
        var sumL = 0L
        for (y in 0 until h) {
            var fy = ((y * 2 - b + 1) * 128) / b
            if (fy < 0) fy = 0
            var iy = fy shr 8
            val ty = fy and 255
            if (iy > gh - 1) iy = gh - 1
            val iy1 = min(iy + 1, gh - 1)
            for (x in 0 until w) {
                var fx = ((x * 2 - b + 1) * 128) / b
                if (fx < 0) fx = 0
                var ix = fx shr 8
                val tx = fx and 255
                if (ix > gw - 1) ix = gw - 1
                val ix1 = min(ix + 1, gw - 1)
                val top = grid[iy * gw + ix] * (256 - tx) + grid[iy * gw + ix1] * tx
                val bottom = grid[iy1 * gw + ix] * (256 - tx) + grid[iy1 * gw + ix1] * tx
                val paper = max(1, (top * (256 - ty) + bottom * ty) shr 16)
                val i = y * w + x
                val v = min(255, lum[i] * 255 / paper)
                norm[i] = v
                hist[v]++
                if (v >= PAPER) {
                    val c = px[i]
                    sumR += (c shr 16) and 0xFF
                    sumG += (c shr 8) and 0xFF
                    sumB += c and 0xFF
                    sumL += lum[i]
                }
                // The luminance is spent; keep the paper level for step 4.
                lum[i] = paper
            }
        }
        // 3. stretch
        val cut = n * 2 / 100
        var lo = 0
        var seen = 0
        while (lo < 255 && seen + hist[lo] <= cut) {
            seen += hist[lo]
            lo++
        }
        if (lo > PAPER - 20) lo = PAPER - 20
        val gainR = paperGain(sumL, sumR)
        val gainG = paperGain(sumL, sumG)
        val gainB = paperGain(sumL, sumB)
        val out = IntArray(n)
        val inkRows = IntArray(h)
        val inkCols = IntArray(w)
        for (i in 0 until n) {
            val c = px[i]
            val paper = lum[i]
            val r = stretch(min(255, (((c shr 16) and 0xFF) * gainR shr 10) * 255 / paper), lo)
            val g = stretch(min(255, (((c shr 8) and 0xFF) * gainG shr 10) * 255 / paper), lo)
            val bl = stretch(min(255, ((c and 0xFF) * gainB shr 10) * 255 / paper), lo)
            out[i] = (0xFF shl 24) or (r shl 16) or (g shl 8) or bl
            if (stretch(norm[i], lo) < INK) {
                inkRows[i / w]++
                inkCols[i % w]++
            }
        }
        // 4. crop to a square around the print
        val rowNeed = max(2, w / 200)
        val colNeed = max(2, h / 200)
        val top = inkRows.indexOfFirst { it >= rowNeed }
        val left = inkCols.indexOfFirst { it >= colNeed }
        if (top < 0 || left < 0) return Sized(out, w, h)
        val bottom = inkRows.indexOfLast { it >= rowNeed }
        val right = inkCols.indexOfLast { it >= colNeed }
        val side = max(32, max(right - left + 1, bottom - top + 1) * 13 / 10)
        val cx = (left + right) / 2
        val cy = (top + bottom) / 2
        val x0 = cx - side / 2
        val y0 = cy - side / 2
        val square = IntArray(side * side) { WHITE }
        for (y in 0 until side) {
            val sy = y0 + y
            if (sy < 0 || sy >= h) continue
            for (x in 0 until side) {
                val sx = x0 + x
                if (sx < 0 || sx >= w) continue
                square[y * side + x] = out[sy * w + sx]
            }
        }
        return Sized(square, side, side)
    }

    /** [lo] → 0, ≥ [PAPER] → 255, linear between (step 4). */
    private fun stretch(v: Int, lo: Int): Int =
        if (v >= PAPER) 255 else if (v <= lo) 0 else (v - lo) * 255 / (PAPER - lo)

    /**
     * The gain (1/1024ths) that brings a channel whose paper pixels sum
     * to [channel] level with their luminance sum [lum]; 1× with no
     * paper seen, and never past 0.5–2×.
     */
    private fun paperGain(lum: Long, channel: Long): Int =
        if (channel <= 0L || lum <= 0L) 1024 else (lum * 1024 / channel).toInt().coerceIn(512, 2048)

    /** Paper level at or above this is pure white. */
    const val PAPER = 230

    /** Output darker than this counts as ink for the crop. */
    const val INK = 160

    private const val WHITE = -0x1 // 0xFFFFFFFF

    /** The paper-estimate block: about 1/48 of the shorter side, ≥ 8 px. */
    fun blockFor(w: Int, h: Int): Int = max(8, min(w, h) / 48)

    /** 3×3 box mean over a grid, edges clamped. */
    private fun boxBlurGrid(g: IntArray, gw: Int, gh: Int): IntArray {
        val out = IntArray(g.size)
        for (y in 0 until gh) {
            for (x in 0 until gw) {
                var sum = 0
                for (dy in -1..1) {
                    val yy = min(gh - 1, max(0, y + dy))
                    for (dx in -1..1) {
                        val xx = min(gw - 1, max(0, x + dx))
                        sum += g[yy * gw + xx]
                    }
                }
                out[y * gw + x] = sum / 9
            }
        }
        return out
    }
}
