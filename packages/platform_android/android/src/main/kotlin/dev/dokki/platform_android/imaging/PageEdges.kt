package dev.dokki.platform_android.imaging

import kotlin.math.abs
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.sqrt

/**
 * What lies under the sides of a page outline (2026-12-27).
 *
 * The old test asked "is there an edge under this line?" — and on a
 * patterned bedsheet, a rug or planks there is an edge under every line.
 * The question here is stricter: *does the colour change the same way all
 * along the side?* Paper against cloth is lighter (or darker, or bluer) on
 * the inside from corner to corner; the pattern itself changes one way
 * here and the other way there, and averages out.
 *
 * From the same measure an outline that is only roughly right — the corner
 * network's answer, a hull with a shadow in it — is pulled onto the true
 * sides nearby ([settle]).
 *
 * Plain arithmetic on a blurred Lab copy of the frame ([lab], 3 bytes a
 * pixel, [w] × [h]), so the JVM tests reach it. Quads are 8 floats in its
 * pixels: top-left, top-right, bottom-right, bottom-left.
 */
internal class PageEdges(private val lab: ByteArray, val w: Int, val h: Int) {

    /** One side: see [contrast] and [aligned]; [inside] is the page's own colour along it. */
    class Side(
        /** How far the colour inside is from the colour outside, on average along the side. */
        val contrast: Float,
        /** The share of the side along which it changes that same way. */
        val aligned: Float,
        val inside: FloatArray,
        /** The side runs along the picture's rim: nothing to see beyond it. */
        val atRim: Boolean,
        /**
         * The same difference a little farther out on both sides. A line
         * *printed* on a page has paper on either side of it, so here it
         * comes to nearly nothing; the paper's own edge does not.
         */
        val deep: Float = contrast,
    ) {
        /** How much of an edge this is, 0..1. */
        val worth: Float get() = aligned * aligned * strength(min(contrast, deep * PRINT))
    }

    /** A larger outline than the one asked about; [framed]: that one was print, with paper on both sides of it. */
    class Sheet(val quad: FloatArray, val framed: Boolean)

    /**
     * One line a side could lie on: offsets of its two ends, outwards
     * positive; the share of it that is an edge, how strong, and both in
     * one figure.
     */
    private class Line(val a: Float, val b: Float, val share: Float, val contrast: Float, val worth: Float)

    fun side(q: FloatArray, i: Int, gap: Float = 2.5f): Side {
        val j = (i + 1) % 4
        val (nx, ny) = outward(q, i)
        return measure(q[i * 2], q[i * 2 + 1], q[j * 2], q[j * 2 + 1], nx, ny, gap)
    }

    private fun measure(ax: Float, ay: Float, bx: Float, by: Float, nx: Float, ny: Float, gap: Float): Side {
        val diff = FloatArray(SAMPLES * 3)
        val inside = FloatArray(3)
        val sum = FloatArray(3)
        var n = 0
        for (s in 0 until SAMPLES) {
            val t = 0.05f + 0.9f * s / (SAMPLES - 1)
            val x = ax + (bx - ax) * t
            val y = ay + (by - ay) * t
            val ix = (x - nx * gap).roundToInt()
            val iy = (y - ny * gap).roundToInt()
            val ox = (x + nx * gap).roundToInt()
            val oy = (y + ny * gap).roundToInt()
            if (ix !in 0 until w || iy !in 0 until h || ox !in 0 until w || oy !in 0 until h) continue
            val pi = (iy * w + ix) * 3
            val po = (oy * w + ox) * 3
            for (c in 0 until 3) {
                val v = (lab[pi + c].toInt() and 0xFF).toFloat()
                val d = v - (lab[po + c].toInt() and 0xFF)
                diff[n * 3 + c] = d
                sum[c] += d
                inside[c] += v
            }
            n++
        }
        if (n < SAMPLES / 4) return Side(RIM_CONTRAST, RIM_ALIGNED, FloatArray(3), true)
        for (c in 0 until 3) {
            sum[c] /= n
            inside[c] /= n
        }
        val contrast = sqrt(sum[0] * sum[0] + sum[1] * sum[1] + sum[2] * sum[2])
        if (contrast < 1e-3f) return Side(0f, 0f, inside, false)
        val need = max(2f, contrast * 0.35f)
        val hits = BooleanArray(n) { s ->
            (diff[s * 3] * sum[0] + diff[s * 3 + 1] * sum[1] + diff[s * 3 + 2] * sum[2]) / contrast >= need
        }
        return Side(contrast, share(hits, n), inside, n < SAMPLES * 3 / 4, deep(ax, ay, bx, by, nx, ny))
    }

    private fun deep(ax: Float, ay: Float, bx: Float, by: Float, nx: Float, ny: Float): Float {
        val sum = FloatArray(3)
        var n = 0
        for (s in 0 until SAMPLES) {
            val t = 0.05f + 0.9f * s / (SAMPLES - 1)
            val x = ax + (bx - ax) * t
            val y = ay + (by - ay) * t
            val ix = (x - nx * DEEP).roundToInt()
            val iy = (y - ny * DEEP).roundToInt()
            val ox = (x + nx * DEEP).roundToInt()
            val oy = (y + ny * DEEP).roundToInt()
            if (ix !in 0 until w || iy !in 0 until h || ox !in 0 until w || oy !in 0 until h) continue
            for (c in 0 until 3) {
                sum[c] += ((lab[(iy * w + ix) * 3 + c].toInt() and 0xFF) - (lab[(oy * w + ox) * 3 + c].toInt() and 0xFF)).toFloat()
            }
            n++
        }
        if (n < SAMPLES / 4) return RIM_CONTRAST
        return sqrt(sum[0] * sum[0] + sum[1] * sum[1] + sum[2] * sum[2]) / n
    }

    /**
     * The sides of [q] moved onto the best lines within [reach] pixels, as
     * a few whole outlines, most convincing first. Each side keeps its
     * best three lines; which belong together is judged on the four of
     * them at once ([evidence]).
     */
    fun settle(q: FloatArray, reach: Int, keep: Int = 3): List<FloatArray> {
        val sides = Array(4) { i -> linesNear(q, i, reach, keep) }
        val found = ArrayList<Pair<FloatArray, Float>>()
        for (l0 in sides[0]) for (l1 in sides[1]) for (l2 in sides[2]) for (l3 in sides[3]) {
            val c = quad(q, arrayOf(l0, l1, l2, l3)) ?: continue
            // A corner may leave the sides' reach where two of them tilt
            // against each other, but not by much.
            if (worstMove(q, c) > reach * 1.8f) continue
            found.add(c to evidence(c))
        }
        found.sortByDescending { it.second }
        return found.take(keep + 1).map { it.first }
    }

    /** How much the colour just inside differs from side to side. */
    fun ringSpread(s: Array<Side>): Float {
        var n = 0
        val mean = FloatArray(3)
        for (x in s) if (!x.atRim) {
            for (c in 0 until 3) mean[c] += x.inside[c]
            n++
        }
        if (n < 2) return 0f
        for (c in 0 until 3) mean[c] /= n
        var sum = 0f
        for (x in s) if (!x.atRim) {
            val a = x.inside[0] - mean[0]
            val b = x.inside[1] - mean[1]
            val d = x.inside[2] - mean[2]
            // Lightness counts half: a page is lit unevenly.
            sum += sqrt(a * a * 0.25f + b * b + d * d)
        }
        return sum / n
    }

    /**
     * The picture along side [i] of [q], straightened out: [SEARCH] places
     * along the side, and at each the colours from [lo] to [hi] pixels
     * outwards (a little more at both ends).
     */
    private inner class Strip(q: FloatArray, i: Int, private val lo: Int, private val hi: Int) {
        private val from = lo - DEEP.toInt()
        private val width = hi - lo + 2 * DEEP.toInt() + 1
        private val band = FloatArray(SEARCH * width * 3)
        private val there = BooleanArray(SEARCH * width)
        private val ts = FloatArray(SEARCH) { 0.06f + 0.88f * it / (SEARCH - 1) }
        private val d = FloatArray(SEARCH * 3)
        private val hits = BooleanArray(SEARCH)

        init {
            val j = (i + 1) % 4
            val (nx, ny) = outward(q, i)
            for (s in 0 until SEARCH) {
                val x0 = q[i * 2] + (q[j * 2] - q[i * 2]) * ts[s]
                val y0 = q[i * 2 + 1] + (q[j * 2 + 1] - q[i * 2 + 1]) * ts[s]
                for (o in 0 until width) {
                    val x = (x0 + nx * (o + from)).roundToInt()
                    val y = (y0 + ny * (o + from)).roundToInt()
                    if (x !in 0 until w || y !in 0 until h) continue
                    there[s * width + o] = true
                    val p = (y * w + x) * 3
                    val at = (s * width + o) * 3
                    band[at] = (lab[p].toInt() and 0xFF).toFloat()
                    band[at + 1] = (lab[p + 1].toInt() and 0xFF).toFloat()
                    band[at + 2] = (lab[p + 2].toInt() and 0xFF).toFloat()
                }
            }
        }

        fun line(a: Float, b: Float): Line? {
            val near = across(a, b, 2, d)
            val n = count
            if (n < SEARCH / 3) return null
            val s0 = sum[0]
            val s1 = sum[1]
            val s2 = sum[2]
            if (near < 1f) return null
            val beyond = across(a, b, DEEP.toInt(), null)
            val deep = if (count < SEARCH / 4) RIM_CONTRAST else beyond
            val need = max(2f, near * 0.35f)
            for (s in 0 until n) hits[s] = (d[s * 3] * s0 + d[s * 3 + 1] * s1 + d[s * 3 + 2] * s2) / near >= need
            val share = share(hits, n)
            val contrast = min(near, deep * PRINT)
            return Line(a, b, share, contrast, share * share * strength(contrast))
        }

        private val sum = FloatArray(3)
        private var count = 0

        /** The mean difference [gap] px in against [gap] px out along a line; each place's into [each]. */
        private fun across(a: Float, b: Float, gap: Int, each: FloatArray?): Float {
            sum.fill(0f)
            count = 0
            for (s in 0 until SEARCH) {
                val o = (a + (b - a) * ts[s]).roundToInt() - from
                val inn = s * width + o - gap
                val out = s * width + o + gap
                if (o - gap < 0 || o + gap >= width || !there[inn] || !there[out]) continue
                for (c in 0 until 3) {
                    val v = band[inn * 3 + c] - band[out * 3 + c]
                    if (each != null) each[count * 3 + c] = v
                    sum[c] += v
                }
                count++
            }
            if (count == 0) return 0f
            for (c in 0 until 3) sum[c] /= count
            return sqrt(sum[0] * sum[0] + sum[1] * sum[1] + sum[2] * sum[2])
        }

        /** Every second line between offsets [least] and [most], its ends at most [turn] apart. */
        fun lines(least: Int, most: Int, turn: Float): MutableList<Line> {
            val out = ArrayList<Line>()
            var a = least
            while (a <= most) {
                var b = least
                while (b <= most) {
                    if (abs(a - b) <= turn) line(a.toFloat(), b.toFloat())?.let(out::add)
                    b += 2
                }
                a += 2
            }
            return out
        }

        /** The best of the lines round [l], a pixel either way. */
        fun sharpen(l: Line, least: Int, most: Int, rate: (Line) -> Float): Line {
            var top = l
            for (da in -1..1) for (db in -1..1) {
                val a = (l.a + da).coerceIn(least.toFloat(), most.toFloat())
                val b = (l.b + db).coerceIn(least.toFloat(), most.toFloat())
                val m = line(a, b) ?: continue
                if (rate(m) > rate(top)) top = m
            }
            return top
        }

        /** The usual colour along the line [part] of the way out to [l] plus [more] px, and how much of it is that colour. */
        private fun colour(l: Line, part: Float, more: Float): Pair<FloatArray, Float>? {
            val at = IntArray(SEARCH)
            var n = 0
            for (s in 0 until SEARCH) {
                val o = ((l.a + (l.b - l.a) * ts[s]) * part + more).roundToInt() - from
                if (o < 0 || o >= width || !there[s * width + o]) continue
                at[n++] = (s * width + o) * 3
            }
            if (n < SEARCH / 3) return null
            val mid = FloatArray(3) { c -> FloatArray(n) { band[at[it] + c] }.also { it.sort() }[n / 2] }
            var same = 0
            for (k in 0 until n) if (apart(mid, floatArrayOf(band[at[k]], band[at[k] + 1], band[at[k] + 2])) < 9f) same++
            return mid to same.toFloat() / n
        }

        /**
         * What lies between the side and [l]: `true` for more of the same
         * paper, `false` for a band of one other colour, null for neither
         * — a shadow, a pattern, the table.
         */
        fun paper(l: Line): Boolean? {
            val inside = colour(l, 0f, -DEEP + 1)?.first ?: return null
            val wide = (l.a + l.b) / 2
            val rows = if (wide < 9f) floatArrayOf(0.5f) else floatArrayOf(0.35f, 0.7f)
            var paper = true
            for (part in rows) {
                val (colour, same) = colour(l, part, 0f) ?: return null
                if (same < 0.6f) return null
                if (apart(colour, inside) > 10f) paper = false
            }
            if (paper) return true
            if (l.contrast < 12f || l.share < 0.75f) return null
            val (band, _) = colour(l, 0.5f, 0f) ?: return null
            val (outside, _) = colour(l, 1f, 4f) ?: return null
            // The same hue as the table and darker: the page's own shadow.
            val hue = hypot(band[1] - outside[1], band[2] - outside[2])
            return if (hue < 5f && band[0] < outside[0]) null else false
        }
    }

    private fun apart(a: FloatArray, b: FloatArray): Float {
        // Lightness counts half: a page is lit unevenly.
        val l = (a[0] - b[0]) / 2
        return sqrt(l * l + (a[1] - b[1]) * (a[1] - b[1]) + (a[2] - b[2]) * (a[2] - b[2]))
    }

    /** The best lines near side [i], at most [keep], each a different one. */
    private fun linesNear(q: FloatArray, i: Int, reach: Int, keep: Int): List<Line> {
        val strip = Strip(q, i, -reach, reach)
        val rate = { l: Line -> l.worth - DISTANCE * (abs(l.a) + abs(l.b)) / (2f * reach) }
        // First every second pixel, then the pixels round the best ones.
        // The side may turn, not swing across the page.
        val lines = strip.lines(-reach, reach, reach * 1.2f)
        lines.sortByDescending(rate)
        val best = ArrayList<Line>()
        for (l in lines) {
            if (best.any { (abs(it.a - l.a) + abs(it.b - l.b)) / 2 < 4f }) continue
            best.add(strip.sharpen(l, -reach, reach, rate))
            if (best.size == keep) break
        }
        if (best.isEmpty()) best.add(Line(0f, 0f, 0f, 0f, 0f))
        return best
    }

    /**
     * The sheet [q] is printed on, if [q] is a frame *on* a page — round a
     * certificate, a mark sheet, under a card's coloured band — and the
     * paper goes on for up to [reach] pixels beyond it. Null when [q] is
     * the paper's own edge.
     */
    fun sheetAround(q: FloatArray, reach: Int): Sheet? {
        val stay = Line(0f, 0f, 0f, 0f, 0f)
        val more = Array(4) { ArrayList<Boolean>() }
        val options = Array(4) { i ->
            val strip = Strip(q, i, 0, reach)
            val lines = strip.lines(3, reach, 12f)
            lines.removeAll { it.share < SHEET_SHARE || it.contrast < SHEET_CONTRAST }
            lines.sortByDescending { it.worth }
            val best = arrayListOf(stay)
            more[i].add(false)
            for (l in lines) {
                if (best.any { it !== stay && (abs(it.a - l.a) + abs(it.b - l.b)) / 2 < 4f }) continue
                val top = strip.sharpen(l, 3, reach) { it.worth }
                val paper = strip.paper(top) ?: continue
                best.add(top)
                more[i].add(paper)
                if (best.size == 4) break
            }
            best
        }
        if (options.all { it.size == 1 }) return null
        val sides = Array(4) { side(q, it) }
        val own = evidence(sides)
        var best: Sheet? = null
        var top = 0f
        for (a in options[0].indices) for (b in options[1].indices) for (c in options[2].indices) for (d in options[3].indices) {
            val pick = intArrayOf(a, b, c, d)
            val moved = pick.count { it > 0 }
            if (moved == 0) continue
            val paper = (0 until 4).count { pick[it] > 0 && more[it][pick[it]] }
            if (moved - paper > 2) continue
            val out = quad(q, Array(4) { options[it][pick[it]] }) ?: continue
            // Paper on both sides of three or four of its lines: a printed
            // frame, and the sheet need not be as sharp as the print.
            // Otherwise a band of another colour: the sides that stay are
            // judged where they were, for along the band the change is
            // another one — that there is one, [continues] sees to.
            val e = if (paper >= 3) evidence(out) else evidence(Array(4) { if (pick[it] > 0) side(out, it) else sides[it] })
            if (e < own * (if (paper >= 3) FRAMED else BANDED) || e < LEAST) continue
            if (paper < 3 && !continues(out, q, worn = paper == moved)) continue
            val v = e + 0.03f * moved
            if (v > top) {
                top = v
                best = Sheet(out, paper >= 3)
            }
        }
        return best
    }

    /** [q] with each side moved onto its line; null when that is no page. */
    private fun quad(q: FloatArray, l: Array<Line>): FloatArray? {
        val s = Array(4) { i ->
            val j = (i + 1) % 4
            val (nx, ny) = outward(q, i)
            floatArrayOf(
                q[i * 2] + nx * l[i].a,
                q[i * 2 + 1] + ny * l[i].a,
                q[j * 2] + nx * l[i].b,
                q[j * 2 + 1] + ny * l[i].b,
            )
        }
        val tl = DocGeometry.intersect(s[0], s[3]) ?: return null
        val tr = DocGeometry.intersect(s[0], s[1]) ?: return null
        val br = DocGeometry.intersect(s[2], s[1]) ?: return null
        val bl = DocGeometry.intersect(s[2], s[3]) ?: return null
        val c = floatArrayOf(tl.first, tl.second, tr.first, tr.second, br.first, br.second, bl.first, bl.second)
        return if (DocGeometry.isConvex(c)) c else null
    }

    /**
     * How surely all four sides lie on the edge of something, 0..1: the
     * average side counts most, the weakest one too.
     */
    fun evidence(q: FloatArray): Float = evidence(Array(4) { side(q, it) })

    private fun evidence(s: Array<Side>): Float {
        var sum = 0f
        var least = 1f
        for (x in s) {
            val e = x.worth
            sum += e
            least = min(least, e)
        }
        // A page has one colour round its rim, more or less; an outline
        // made of a plank here and a shadow there has not.
        return (1 - WEAKEST) * sum / 4 + WEAKEST * least - RING * min(1f, ringSpread(s) / 60f)
    }

    /**
     * Whether what lies between [inner] and the larger [outer] is part of
     * the same sheet: where a side of [outer] runs on past the corner of
     * [inner], there must be an edge there too. A coloured band on a card
     * passes; the next plank of the table does not. A [worn] sheet, torn
     * or round at its corners, needs less of one.
     */
    fun continues(outer: FloatArray, inner: FloatArray, worn: Boolean = false): Boolean {
        for (i in 0 until 4) {
            val j = (i + 1) % 4
            val ax = outer[i * 2]
            val ay = outer[i * 2 + 1]
            val dx = outer[j * 2] - ax
            val dy = outer[j * 2 + 1] - ay
            val len2 = dx * dx + dy * dy + 1e-6f
            val len = sqrt(len2)
            val ta = ((inner[i * 2] - ax) * dx + (inner[i * 2 + 1] - ay) * dy) / len2
            val tb = ((inner[j * 2] - ax) * dx + (inner[j * 2 + 1] - ay) * dy) / len2
            // Not right at the corner of [inner]: that has an edge anyway.
            if (ta * len > 4f && !edgeAlong(outer, i, 1.5f / len, max(ta * 0.4f, ta - 3f / len), worn)) return false
            if ((1 - tb) * len > 4f && !edgeAlong(outer, i, 1f - max((1 - tb) * 0.4f, 1 - tb - 3f / len), 1f - 1.5f / len, worn)) return false
        }
        return true
    }

    private fun edgeAlong(q: FloatArray, i: Int, from: Float, to: Float, worn: Boolean): Boolean {
        val j = (i + 1) % 4
        val (nx, ny) = outward(q, i)
        val sum = FloatArray(3)
        val d = FloatArray(30)
        var n = 0
        for (s in 0 until 10) {
            val t = from + (to - from) * s / 9
            val x = q[i * 2] + (q[j * 2] - q[i * 2]) * t
            val y = q[i * 2 + 1] + (q[j * 2 + 1] - q[i * 2 + 1]) * t
            val ix = (x - nx * 2.5f).roundToInt()
            val iy = (y - ny * 2.5f).roundToInt()
            val ox = (x + nx * 2.5f).roundToInt()
            val oy = (y + ny * 2.5f).roundToInt()
            if (ix !in 0 until w || iy !in 0 until h || ox !in 0 until w || oy !in 0 until h) continue
            for (c in 0 until 3) {
                val v = ((lab[(iy * w + ix) * 3 + c].toInt() and 0xFF) - (lab[(oy * w + ox) * 3 + c].toInt() and 0xFF)).toFloat()
                d[n * 3 + c] = v
                sum[c] += v
            }
            n++
        }
        if (n < 4) return true
        val size = sqrt(sum[0] * sum[0] + sum[1] * sum[1] + sum[2] * sum[2])
        if (size / n < (if (worn) WORN else ALONG)) return false
        // A good part of the stretch, not one bright spot on it; all of it
        // would leave out the torn corner of a worn sheet.
        var along = 0
        for (s in 0 until n) if ((d[s * 3] * sum[0] + d[s * 3 + 1] * sum[1] + d[s * 3 + 2] * sum[2]) / size >= 3f) along++
        return along >= n * (if (worn) WORN_SHARE else ALONG_SHARE)
    }

    companion object {
        private const val SAMPLES = 40
        private const val SEARCH = 32

        /** Far enough from a side to be past a printed line, px. */
        private const val DEEP = 8f

        /** A printed line's [Side.deep] is a fraction of its [Side.contrast]; this many times it is what counts. */
        private const val PRINT = 1.5f

        /** What a side's distance from where it was looked for costs. */
        private const val DISTANCE = 0.2f

        /** How much the weakest side alone decides, and sides of different colours cost. */
        private const val WEAKEST = 0.4f
        private const val RING = 0.14f

        /** The least a sheet's own edge must show, round a frame printed on it. */
        private const val SHEET_SHARE = 0.6f
        private const val SHEET_CONTRAST = 5f

        /** How surely the sheet must be seen, against the frame on it. */
        private const val FRAMED = 0.45f
        private const val BANDED = 0.8f
        private const val LEAST = 0.1f

        /** What a sheet's side must show where it runs on: mean difference, and share of the stretch. */
        private const val ALONG = 6f
        private const val ALONG_SHARE = 0.6f
        private const val WORN = 3f
        private const val WORN_SHARE = 0.3f

        /** Nothing is seen beyond the rim: neither for nor against. */
        private const val RIM_CONTRAST = 12f
        private const val RIM_ALIGNED = 0.8f

        /**
         * The share of hits, forgiving one unbroken stretch without them
         * (a thumb on the page, a pen across it) at a small price.
         */
        fun share(hits: BooleanArray, n: Int): Float {
            var hit = 0
            var run = 0
            var longest = 0
            for (s in 0 until n) {
                if (hits[s]) {
                    hit++
                    run = 0
                } else {
                    run++
                    longest = max(longest, run)
                }
            }
            val plain = hit.toFloat() / n
            if (longest * 5 > n * 2) return plain
            return max(plain, hit.toFloat() / (n - longest) - 0.06f - 0.5f * longest / n)
        }

        /** 0 for no contrast, half at 12 grey levels, towards 1 above 40. */
        fun strength(contrast: Float): Float = contrast / (contrast + 12f)

        /** The outward normal of side [i]. */
        fun outward(q: FloatArray, i: Int): Pair<Float, Float> {
            val j = (i + 1) % 4
            val dx = q[j * 2] - q[i * 2]
            val dy = q[j * 2 + 1] - q[i * 2 + 1]
            val len = hypot(dx, dy) + 1e-6f
            var nx = dy / len
            var ny = -dx / len
            val cx = (q[0] + q[2] + q[4] + q[6]) / 4
            val cy = (q[1] + q[3] + q[5] + q[7]) / 4
            if ((q[i * 2] + dx / 2 - cx) * nx + (q[i * 2 + 1] + dy / 2 - cy) * ny < 0) {
                nx = -nx
                ny = -ny
            }
            return nx to ny
        }

        /** The farthest any corner is from its counterpart. */
        fun worstMove(a: FloatArray, b: FloatArray): Float {
            var worst = 0f
            for (i in 0 until 4) worst = max(worst, hypot(a[i * 2] - b[i * 2], a[i * 2 + 1] - b[i * 2 + 1]))
            return worst
        }
    }
}
