package dev.dokki.platform_android.imaging

import kotlin.math.abs
import kotlin.math.atan2
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.sin

/**
 * Four corners and what can be said of them in plain arithmetic: their
 * order, area, angles, whether one outline lies in another, and quads
 * from straight lines. The JVM tests reach all of it.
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
}
