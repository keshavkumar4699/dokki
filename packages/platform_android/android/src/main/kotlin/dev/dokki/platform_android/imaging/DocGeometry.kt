package dev.dokki.platform_android.imaging

import kotlin.math.abs
import kotlin.math.atan2
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.sin
import kotlin.math.sqrt

/**
 * The plain-arithmetic half of the document detector ([DocDetector]):
 * quads from straight lines, and the tests a candidate page outline must
 * pass. OpenCV finds edges and contours; deciding which four-sided shape
 * is *the page* happens here, where the JVM tests can reach it.
 *
 * A quad is 8 floats, x/y of its corners in pixels: top-left, top-right,
 * bottom-right, bottom-left.
 */
internal object DocGeometry {

    /** Corners in reading order: TL, TR, BR, BL. */
    fun order(pts: FloatArray): FloatArray {
        val idx = (0 until 4)
        val tl = idx.minBy { pts[it * 2] + pts[it * 2 + 1] }
        val br = idx.maxBy { pts[it * 2] + pts[it * 2 + 1] }
        val tr = idx.minBy { pts[it * 2 + 1] - pts[it * 2] }
        val bl = idx.maxBy { pts[it * 2 + 1] - pts[it * 2] }
        return floatArrayOf(
            pts[tl * 2], pts[tl * 2 + 1], pts[tr * 2], pts[tr * 2 + 1],
            pts[br * 2], pts[br * 2 + 1], pts[bl * 2], pts[bl * 2 + 1],
        )
    }

    fun area(q: FloatArray): Float {
        var s = 0f
        for (i in 0 until 4) {
            val j = (i + 1) % 4
            s += q[i * 2] * q[j * 2 + 1] - q[j * 2] * q[i * 2 + 1]
        }
        return abs(s) / 2f
    }

    fun isConvex(q: FloatArray): Boolean {
        var sign = 0
        for (i in 0 until 4) {
            val a = i
            val b = (i + 1) % 4
            val c = (i + 2) % 4
            val cross = (q[b * 2] - q[a * 2]) * (q[c * 2 + 1] - q[b * 2 + 1]) -
                (q[b * 2 + 1] - q[a * 2 + 1]) * (q[c * 2] - q[b * 2])
            val s = if (cross > 0) 1 else if (cross < 0) -1 else 0
            if (s == 0) return false
            if (sign == 0) sign = s else if (s != sign) return false
        }
        return true
    }

    /** The worst corner: |cos| of its angle (0 = square). */
    fun worstCos(q: FloatArray): Float {
        var worst = 0f
        for (i in 0 until 4) {
            val p = (i + 3) % 4
            val n = (i + 1) % 4
            val v1x = q[p * 2] - q[i * 2]
            val v1y = q[p * 2 + 1] - q[i * 2 + 1]
            val v2x = q[n * 2] - q[i * 2]
            val v2y = q[n * 2 + 1] - q[i * 2 + 1]
            val c = abs(v1x * v2x + v1y * v2y) / (hypot(v1x, v1y) * hypot(v2x, v2y) + 1e-6f)
            worst = max(worst, c)
        }
        return worst
    }

    /** Where two infinite lines (x1, y1, x2, y2) cross, or null if parallel. */
    fun intersect(l1: FloatArray, l2: FloatArray): Pair<Float, Float>? {
        val (x1, y1, x2, y2) = l1
        val (x3, y3, x4, y4) = l2
        val den = (x1 - x2) * (y3 - y4) - (y1 - y2) * (x3 - x4)
        if (abs(den) < 1e-6f) return null
        val a = x1 * y2 - y1 * x2
        val b = x3 * y4 - y3 * x4
        return ((a * (x3 - x4) - (x1 - x2) * b) / den) to ((a * (y3 - y4) - (y1 - y2) * b) / den)
    }

    /**
     * Quads from straight line segments: two near-horizontal and two
     * near-vertical lines, crossed. Survives what contours do not — a
     * sheet touching another, a page that nearly fills the frame.
     */
    fun lineQuads(segments: List<FloatArray>, w: Int, h: Int, areaMin: Float): List<FloatArray> {
        val horiz = ArrayList<FloatArray>()
        val vert = ArrayList<FloatArray>()
        for (s in segments) {
            var ang = Math.toDegrees(atan2((s[3] - s[1]).toDouble(), (s[2] - s[0]).toDouble()))
            ang = ((ang % 180) + 180) % 180
            if (ang < 45 || ang > 135) horiz.add(s) else vert.add(s)
        }
        val hs = distinct(horiz) { (it[1] + it[3]) / 2 }
        val vs = distinct(vert) { (it[0] + it[2]) / 2 }
        val out = ArrayList<FloatArray>()
        for (i in hs.indices) for (j in i + 1 until hs.size) {
            val (top, bottom) = if (hs[i][1] + hs[i][3] <= hs[j][1] + hs[j][3]) hs[i] to hs[j] else hs[j] to hs[i]
            for (k in vs.indices) for (m in k + 1 until vs.size) {
                val (left, right) = if (vs[k][0] + vs[k][2] <= vs[m][0] + vs[m][2]) vs[k] to vs[m] else vs[m] to vs[k]
                val corners = listOf(
                    intersect(top, left), intersect(top, right),
                    intersect(bottom, right), intersect(bottom, left),
                )
                if (corners.any { it == null }) continue
                val q = FloatArray(8)
                corners.forEachIndexed { n, p -> q[n * 2] = p!!.first; q[n * 2 + 1] = p.second }
                var inFrame = true
                for (n in 0 until 4) {
                    val x = q[n * 2]
                    val y = q[n * 2 + 1]
                    if (x < -0.1f * w || x > 1.1f * w || y < -0.1f * h || y > 1.1f * h) inFrame = false
                }
                if (!inFrame || !isConvex(q) || area(q) < areaMin) continue
                out.add(q)
            }
        }
        return out
    }

    /** The longest lines first, dropping near-duplicates; at most ten. */
    private fun distinct(lines: List<FloatArray>, pos: (FloatArray) -> Float): List<FloatArray> {
        val out = ArrayList<FloatArray>()
        for (l in lines.sortedByDescending { hypot(it[2] - it[0], it[3] - it[1]) }) {
            val ang = atan2(l[3] - l[1], l[2] - l[0])
            val dup = out.any { o ->
                abs(pos(l) - pos(o)) <= 8 && abs(sin(ang - atan2(o[3] - o[1], o[2] - o[0]))) <= 0.09f
            }
            if (!dup) out.add(l)
            if (out.size == 10) break
        }
        return out
    }

    /**
     * Per side, the share of points along it that lie on an edge pixel
     * ([edges] non-zero, [w] × [h]); points off the frame count as hits —
     * a page may run out of the picture.
     */
    fun sideCoverage(edges: ByteArray, w: Int, h: Int, q: FloatArray): FloatArray {
        val out = FloatArray(4)
        for (i in 0 until 4) {
            val j = (i + 1) % 4
            var hit = 0
            val n = 48
            for (s in 0 until n) {
                val t = 0.05f + 0.9f * s / (n - 1)
                val x = (q[i * 2] + (q[j * 2] - q[i * 2]) * t).roundToInt()
                val y = (q[i * 2 + 1] + (q[j * 2 + 1] - q[i * 2 + 1]) * t).roundToInt()
                if (x !in 0 until w || y !in 0 until h || edges[y * w + x].toInt() != 0) hit++
            }
            out[i] = hit.toFloat() / n
        }
        return out
    }

    /**
     * Per side, how different the page is from what lies beyond it: the
     * colour [off] px inside minus [off] px outside, averaged along the
     * side *before* taking its size. A real page edge is lighter (or
     * darker, or bluer) on the same side all the way along; wood grain or
     * a cloth pattern averages out. [px] holds [channels] bytes a pixel.
     */
    fun sideContrast(px: ByteArray, channels: Int, w: Int, h: Int, q: FloatArray, off: Float = 4f): FloatArray {
        val cx = (q[0] + q[2] + q[4] + q[6]) / 4
        val cy = (q[1] + q[3] + q[5] + q[7]) / 4
        val out = FloatArray(4)
        for (i in 0 until 4) {
            val j = (i + 1) % 4
            val ax = q[i * 2]
            val ay = q[i * 2 + 1]
            val dx = q[j * 2] - ax
            val dy = q[j * 2 + 1] - ay
            val len = hypot(dx, dy) + 1e-6f
            var nx = dy / len
            var ny = -dx / len
            if ((ax + dx / 2 - cx) * nx + (ay + dy / 2 - cy) * ny < 0) {
                nx = -nx
                ny = -ny
            }
            val sum = DoubleArray(channels)
            var count = 0
            for (s in 0 until 32) {
                val t = 0.1f + 0.8f * s / 31
                val px0 = ax + dx * t
                val py0 = ay + dy * t
                val ix = (px0 - nx * off).toInt()
                val iy = (py0 - ny * off).toInt()
                val ox = (px0 + nx * off).toInt()
                val oy = (py0 + ny * off).toInt()
                if (ix !in 0 until w || iy !in 0 until h || ox !in 0 until w || oy !in 0 until h) continue
                for (c in 0 until channels) {
                    val inside = px[(iy * w + ix) * channels + c].toInt() and 0xFF
                    val outside = px[(oy * w + ox) * channels + c].toInt() and 0xFF
                    sum[c] += (inside - outside).toDouble()
                }
                count++
            }
            out[i] = if (count < 8) {
                255f
            } else {
                var norm = 0.0
                for (c in 0 until channels) norm += (sum[c] / count) * (sum[c] / count)
                sqrt(norm).toFloat()
            }
        }
        return out
    }

    /** Whether every corner of [inner] lies inside [outer] (within [tol] px). */
    fun encloses(outer: FloatArray, inner: FloatArray, tol: Float = 3f): Boolean {
        val ccw = run {
            var s = 0f
            for (i in 0 until 4) {
                val j = (i + 1) % 4
                s += outer[i * 2] * outer[j * 2 + 1] - outer[j * 2] * outer[i * 2 + 1]
            }
            s > 0
        }
        for (p in 0 until 4) {
            val px = inner[p * 2]
            val py = inner[p * 2 + 1]
            for (i in 0 until 4) {
                val j = (i + 1) % 4
                val ex = outer[j * 2] - outer[i * 2]
                val ey = outer[j * 2 + 1] - outer[i * 2 + 1]
                val cross = ex * (py - outer[i * 2 + 1]) - ey * (px - outer[i * 2])
                // Signed distance to the side, positive inside.
                val d = (if (ccw) cross else -cross) / (hypot(ex, ey) + 1e-6f)
                if (d < -tol) return false
            }
        }
        return true
    }

    /** One scored outline. */
    class Scored(val quad: FloatArray, val area: Float, val coverage: Float, val contrast: Float, val score: Float)

    /**
     * Picks the page among [candidates] (pixel quads in a [w] × [h]
     * frame): sides on real edges all round ([edges]), real contrast on
     * every side ([color], [channels] bytes a pixel), corners near square,
     * then the biggest — and a faint outline that fully encloses the
     * winner beats a strong rectangle printed inside the document.
     *
     * [prefer] (pixels, live scanning only) is the page found a moment
     * ago: a valid candidate close to it gets a head start, so from one
     * frame to the next the choice does not flip between two plausible
     * rectangles.
     */
    fun choose(
        candidates: List<FloatArray>,
        w: Int,
        h: Int,
        edges: ByteArray,
        color: ByteArray,
        channels: Int,
        prefer: FloatArray? = null,
    ): FloatArray? {
        val frame = w.toFloat() * h
        val valid = ArrayList<Scored>()
        for (q in candidates) {
            val area = area(q) / frame
            var hugs = 0
            val xs = floatArrayOf(q[0], q[2], q[4], q[6])
            val ys = floatArrayOf(q[1], q[3], q[5], q[7])
            if (xs.min() < 3) hugs++
            if (ys.min() < 3) hugs++
            if (xs.max() > w - 4) hugs++
            if (ys.max() > h - 4) hugs++
            // The whole frame is the frame, not a page.
            if (hugs >= 3 || area > 0.98f) continue
            // Too small to be what the user is scanning.
            if (area < 0.10f) continue
            val cos = worstCos(q)
            if (cos > 0.5f) continue
            // A real page sits on edges nearly all the way round (≥ 94 % on
            // every side in the test photos); outlines a busy room makes up
            // out of a shelf and a rug do not (≤ 85 %).
            val coverage = sideCoverage(edges, w, h, q).min()
            if (coverage < 0.9f) continue
            val contrast = sideContrast(color, channels, w, h, q).min()
            if (contrast < 3f) continue
            var score = area * coverage * min(1f, contrast / 30f) * (1 - 0.5f * cos)
            if (prefer != null && QuadTracker.distance(q, prefer) < 0.07f * max(w, h)) {
                score *= 1.5f
            }
            valid.add(Scored(q, area, coverage, contrast, score))
        }
        val best = valid.maxByOrNull { it.score } ?: return null
        val enclosing = valid
            .filter { it.area > best.area * 1.02f && it.area <= best.area * 6f }
            .filter { it.coverage >= 0.95f && it.contrast >= 6f }
            .sortedByDescending { it.area }
            .firstOrNull { encloses(it.quad, best.quad) }
        return (enclosing ?: best).quad
    }
}
