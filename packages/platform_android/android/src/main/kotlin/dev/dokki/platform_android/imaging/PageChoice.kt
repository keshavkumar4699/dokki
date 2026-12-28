package dev.dokki.platform_android.imaging

import kotlin.math.exp
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sqrt

/**
 * Which of many four-sided outlines is the page (2026-12-27).
 *
 * Two witnesses with different weaknesses. The picture itself
 * ([PageEdges]): exact to the pixel, but it cannot tell a page from any
 * other rectangle. The corner network ([PageNet]): knows what a page looks
 * like, but is a few per cent off, and blind to dark covers. So the
 * network says roughly where, and the edges say exactly where; where the
 * network is unsure or its answer lies on no edges, the edges decide
 * alone.
 *
 * Plain arithmetic: the JVM tests reach it.
 */
internal object PageChoice {

    /** What the network said on one look at the frame, in the frame's pixels. */
    class Hint(val quad: FloatArray, val sure: Float)

    /** [near]: how far the network agrees, 0..1. */
    class Found(val quad: FloatArray, val score: Float, val evidence: Float, val near: Float = 0f) {
        /** Good enough to be called a page; a frame without one stays below. */
        val isPage: Boolean get() = score >= PAGE
    }

    /**
     * The page among [outlines] and [hints]. [prefer] is where it was a
     * moment ago; its sides may since have moved by [nearby] diagonals.
     */
    fun choose(
        edges: PageEdges,
        outlines: List<FloatArray>,
        hints: List<Hint>,
        prefer: FloatArray? = null,
        nearby: Float = NEARBY,
    ): Found? {
        val w = edges.w
        val h = edges.h
        val diagonal = hypot(w.toFloat(), h.toFloat())
        val frame = w.toFloat() * h
        val pool = ArrayList<FloatArray>()
        fun offer(q: FloatArray) {
            if (!DocGeometry.isConvex(q)) return
            val area = DocGeometry.area(q) / frame
            if (area < MIN_AREA || area > 0.985f || DocGeometry.worstCos(q) > 0.6f) return
            if (pool.any { PageEdges.worstMove(it, q) < 1.5f }) return
            pool.add(q)
        }
        for (hint in hints) {
            offer(hint.quad)
            for (q in edges.settle(hint.quad, (diagonal * REACH).toInt())) offer(q)
        }
        for (q in outlines) offer(q)
        // Where the page was a moment ago is worth a look of its own: a
        // thumb over one side breaks every contour, not this.
        if (prefer != null) {
            offer(prefer)
            for (q in edges.settle(prefer, (diagonal * nearby).toInt())) offer(q)
        }
        if (pool.isEmpty()) return null

        fun rate(q: FloatArray): Found {
            val evidence = edges.evidence(q)
            var near = 0f
            for (hint in hints) {
                near += hint.sure * exp(-PageEdges.worstMove(q, hint.quad) / diagonal / CLOSE)
            }
            if (hints.isNotEmpty()) near /= hints.size
            val cos = DocGeometry.worstCos(q)
            var score = evidence + 0.85f * near + 0.46f * sqrt(DocGeometry.area(q) / frame) - cos * cos -
                0.15f * rims(q, w, h) - (if (covers(q, w / 2f, h / 2f)) 0f else 0.2f)
            // What was the page a moment ago probably still is.
            if (prefer != null && PageEdges.worstMove(q, prefer) < 0.05f * diagonal) score += 0.12f
            return Found(q, score, evidence, near)
        }
        val rated = pool.map(::rate).sortedByDescending { it.score }
        var best = rated.first()
        // A card's coloured band, a certificate's printed frame: the
        // outline just outside is the sheet's own.
        for (turn in 0 until 2) {
            val inner = best
            val size = DocGeometry.area(inner.quad)
            val outer = rated.filter {
                val area = DocGeometry.area(it.quad)
                area > size * 1.015f && area < size * 1.6f &&
                    it.evidence >= inner.evidence * 0.6f && it.evidence > 0.18f &&
                    it.score > inner.score - 0.3f &&
                    DocGeometry.encloses(it.quad, inner.quad, 2.5f) &&
                    edges.continues(it.quad, inner.quad)
            }.maxByOrNull { it.score } ?: break
            best = outer
        }
        // A certificate has two or three frames, one in the other.
        for (turn in 0 until 3) {
            val sheet = edges.sheetAround(best.quad, (diagonal * MARGIN).toInt()) ?: break
            val found = rate(sheet.quad)
            // It is as surely a page as the frame printed on it was.
            best = Found(sheet.quad, max(found.score, best.score), found.evidence, found.near)
            if (!sheet.framed) break
        }
        return best
    }

    /** How much a vote for [found] counts, 0..1 ([PageTracker]). */
    fun weight(found: Found): Float = ((found.score - WEAK) / (STRONG - WEAK)).coerceIn(0.1f, 1f)

    /** How many sides of [q] lie on the picture's rim. */
    private fun rims(q: FloatArray, w: Int, h: Int): Int {
        var n = 0
        for (i in 0 until 4) {
            val j = (i + 1) % 4
            val x0 = min(q[i * 2], q[j * 2])
            val x1 = max(q[i * 2], q[j * 2])
            val y0 = min(q[i * 2 + 1], q[j * 2 + 1])
            val y1 = max(q[i * 2 + 1], q[j * 2 + 1])
            if (x1 < 5 || y1 < 5 || x0 > w - 6 || y0 > h - 6) n++
        }
        return n
    }

    /** Whether the point lies inside [q] (corners in order, convex). */
    private fun covers(q: FloatArray, x: Float, y: Float): Boolean {
        var sign = 0
        for (i in 0 until 4) {
            val j = (i + 1) % 4
            val c = (q[j * 2] - q[i * 2]) * (y - q[i * 2 + 1]) - (q[j * 2 + 1] - q[i * 2 + 1]) * (x - q[i * 2])
            val s = if (c >= 0) 1 else -1
            if (sign == 0) sign = s else if (s != sign) return false
        }
        return true
    }

    private const val MIN_AREA = 0.06f

    /** How far from the network's answer a side is looked for, of the diagonal. */
    private const val REACH = 0.055f

    /** Closer than this to the network's answer is agreeing with it. */
    private const val CLOSE = 0.046f

    /** The widest margin round a frame printed on a page. */
    private const val MARGIN = 0.07f

    /** How far from the last outline its sides are looked for, of the diagonal. */
    const val NEARBY = 0.02f

    /**
     * Measured on 480 frames with a page and 160 without (2026-12-27):
     * keeps 96 of 100 right outlines and 1 of 100 empty scenes.
     */
    private const val PAGE = 0.8f
    private const val WEAK = 0.6f
    private const val STRONG = 1.4f
}
