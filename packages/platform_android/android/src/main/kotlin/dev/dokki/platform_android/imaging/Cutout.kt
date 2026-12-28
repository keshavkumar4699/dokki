package dev.dokki.platform_android.imaging

import kotlin.math.abs
import kotlin.math.ceil
import kotlin.math.floor
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/**
 * Who is in the photo, and where they end (2026-12-28): the answers of two
 * networks made into one mask for the whole picture.
 *
 * - The *finder* (MediaPipe's selfie segmenter, 0.25 MB) knows people and
 *   nothing else, but only roughly where they end.
 * - The *cutter* (BiRefNet Lite, 48 MB) places an edge down to single
 *   strands of hair, but round whatever stands out — which may be the car
 *   behind the person, or, once in a while, nothing at all.
 *
 * So the finder says where to look, the cutter looks there, and the finder
 * then checks what came back. Plain arithmetic apart from the two calls,
 * so all of it is tested without a phone; [CutoutNet] opens the networks.
 */
internal object Cutout {

    /** The person's share of every pixel, 0..1, row by row. */
    class Mask(val alpha: FloatArray, val width: Int, val height: Int) {
        fun bytes() = ByteArray(alpha.size) { (alpha[it].coerceIn(0f, 1f) * 255f).roundToInt().toByte() }
    }

    /** Both networks see a square; anything else is squeezed into it. */
    const val FINDER_SIDE = 256
    const val CUTTER_SIDE = 512

    /** The finished mask's longer edge. The cutter sees no finer than this. */
    const val MASK_EDGE = 1024

    /** Where the finder says "person". */
    private const val FOUND = 0.5f

    /** Where it says so without any doubt. */
    private const val SURE = 0.8f

    /** Less than this much of the picture is nobody. */
    private const val SOMEBODY = 0.005f

    /** A second person counts from this share of the largest one. */
    private const val SECOND = 0.15f

    /** Room left round the person for the cutter, as a share of their longer side. */
    private const val MARGIN = 0.12f

    /**
     * The cutter has to give back this much of what is surely person. Low:
     * where it misses someone it misses all of them, and at a half the
     * finder is the one who is wrong.
     */
    private const val RECALL = 0.25f

    /** Half of it is as good as all of it: the finder takes in more than the person. */
    private const val ENOUGH = 0.5f

    /** Below this the cutter is guessing: whole areas neither person nor not. */
    private const val DECIDED = 0.91f

    /** A loose part has to be person to this degree, or it goes. */
    private const val SUPPORT = 0.3f

    /** What counts as part of the cut-out at all when parts are told apart. */
    private const val PART = 0.1f

    private val MEAN = floatArrayOf(0.485f, 0.456f, 0.406f)
    private val STD = floatArrayOf(0.229f, 0.224f, 0.225f)

    /** Beyond the picture's rim: the colour the cutter takes for nothing. */
    private val NOTHING = floatArrayOf(0.485f, 0.456f, 0.406f)

    /** A part of the picture in its own pixels; it may reach past the rim. */
    class Window(val x0: Float, val y0: Float, val x1: Float, val y1: Float) {
        val width get() = x1 - x0
        val height get() = y1 - y0
    }

    /**
     * The mask of a [w] × [h] picture, or `null` when neither network finds
     * anyone or anything. [find] and [cut] take a square picture (RGB, row
     * by row: 0..1 for the finder, ImageNet's scale for the cutter) and
     * give one value for each of its pixels. Without [cut] — a phone with no memory to
     * spare — the finder's rough answer has to do, its edge drawn along the
     * photo's own.
     */
    fun mask(
        px: IntArray,
        w: Int,
        h: Int,
        find: (FloatArray) -> FloatArray,
        cut: ((FloatArray) -> FloatArray)?,
    ): Mask? {
        val whole = Window(0f, 0f, w.toFloat(), h.toFloat())
        val seen = find(look(px, w, h, whole, FINDER_SIDE, scaled = false))
        val people = people(seen)
        if (people == null) {
            // Nobody the finder knows: what stands out, if anything does.
            val alpha = cut?.invoke(look(px, w, h, whole, CUTTER_SIDE, scaled = true)) ?: return null
            return if (alpha.count { it > 0.5f } < SOMEBODY * alpha.size) null else paste(alpha, whole, w, h)
        }
        if (cut == null) return rough(px, w, h, seen)

        var best = Answer.of(cut, px, w, h, around(people, w, h, MARGIN), seen)
        if (best.recall < RECALL || best.decided < DECIDED) {
            // It saw something else, or is not sure what it saw. In other
            // proportions — not squeezed — it usually knows after all.
            for (other in listOf(squared(around(people, w, h, 0f)), squared(whole))) {
                val again = Answer.of(cut, px, w, h, other, seen)
                if (again.worth > best.worth) best = again
            }
            if (best.recall < RECALL) return rough(px, w, h, seen)
        }
        return withoutLooseParts(paste(best.alpha, best.window, w, h), seen)
    }

    /** What the cutter made of one [window], and how far to trust it. */
    private class Answer(val alpha: FloatArray, val window: Window, val recall: Float) {
        /** 1: every pixel is in or out. 0: every pixel is half and half. */
        val decided: Float

        init {
            var sum = 0f
            var count = 0
            for (a in alpha) {
                if (a <= 0.05f) continue
                sum += abs(2 * a - 1)
                count++
            }
            decided = if (count == 0) 0f else sum / count
        }

        val worth get() = decided * min(1f, recall / ENOUGH)

        companion object {
            fun of(cut: (FloatArray) -> FloatArray, px: IntArray, w: Int, h: Int, window: Window, seen: FloatArray): Answer {
                val alpha = cut(look(px, w, h, window, CUTTER_SIDE, scaled = true))
                return Answer(alpha, window, recall(alpha, window, seen, w, h))
            }
        }
    }

    // ── What the networks see ───────────────────────────────────────────────

    /**
     * [window] of the picture as a [side] × [side] square, each cell the mean
     * of the pixels it covers (or between its neighbours, where the picture
     * has fewer).
     */
    fun look(px: IntArray, w: Int, h: Int, window: Window, side: Int, scaled: Boolean): FloatArray {
        val across = Reach.of(window.x0, window.width, side, w)
        val down = Reach.of(window.y0, window.height, side, h)
        val out = FloatArray(side * side * 3)
        val row = FloatArray(side * 3)
        var ready = Int.MIN_VALUE
        for (j in 0 until side) {
            for (k in 0 until down.count[j]) {
                val y = down.first[j] + k
                if (y != ready) {
                    squeezeRow(px, w, h, y, across, side, row)
                    ready = y
                }
                val share = down.weight[j * down.most + k]
                val at = j * side * 3
                for (i in 0 until side * 3) out[at + i] += share * row[i]
            }
        }
        if (scaled) {
            for (i in out.indices) out[i] = (out[i] - MEAN[i % 3]) / STD[i % 3]
        }
        return out
    }

    private fun squeezeRow(px: IntArray, w: Int, h: Int, y: Int, across: Reach, side: Int, row: FloatArray) {
        val inside = y in 0 until h
        for (i in 0 until side) {
            var r = 0f
            var g = 0f
            var b = 0f
            for (k in 0 until across.count[i]) {
                val x = across.first[i] + k
                val share = across.weight[i * across.most + k]
                if (inside && x in 0 until w) {
                    val c = px[y * w + x]
                    r += share * ((c ushr 16) and 0xFF)
                    g += share * ((c ushr 8) and 0xFF)
                    b += share * (c and 0xFF)
                } else {
                    r += share * NOTHING[0] * 255f
                    g += share * NOTHING[1] * 255f
                    b += share * NOTHING[2] * 255f
                }
            }
            row[i * 3] = r / 255f
            row[i * 3 + 1] = g / 255f
            row[i * 3 + 2] = b / 255f
        }
    }

    /** Which pixels make up each cell along one side, and how much of each. */
    private class Reach(val first: IntArray, val count: IntArray, val weight: FloatArray, val most: Int) {
        companion object {
            fun of(start: Float, length: Float, cells: Int, pixels: Int): Reach {
                val step = length / cells
                val most = max(2, ceil(step).toInt() + 1)
                val first = IntArray(cells)
                val count = IntArray(cells)
                val weight = FloatArray(cells * most)
                for (i in 0 until cells) {
                    if (step > 1f) {
                        val a = start + i * step
                        val b = a + step
                        first[i] = floor(a).toInt()
                        val last = max(first[i], ceil(b).toInt() - 1)
                        count[i] = min(most, last - first[i] + 1)
                        for (k in 0 until count[i]) {
                            val x = first[i] + k
                            weight[i * most + k] = max(0f, min(b, x + 1f) - max(a, x.toFloat())) / step
                        }
                    } else {
                        var at = start + (i + 0.5f) * step - 0.5f
                        // Between the last pixel's middle and the rim there
                        // is only that pixel.
                        if (at > -0.5f && at < pixels - 0.5f) at = at.coerceIn(0f, pixels - 1f)
                        first[i] = floor(at).toInt()
                        weight[i * most + 1] = at - first[i]
                        weight[i * most] = 1f - weight[i * most + 1]
                        count[i] = if (weight[i * most + 1] > 0f) 2 else 1
                    }
                }
                return Reach(first, count, weight, most)
            }
        }
    }

    // ── Where the person is ─────────────────────────────────────────────────

    /** Everyone in the finder's answer who is not a speck beside the largest; `null`: nobody. */
    fun people(seen: FloatArray): BooleanArray? {
        val (labels, areas) = CvOps.components(BooleanArray(seen.size) { seen[it] > FOUND }, FINDER_SIDE, FINDER_SIDE, eight = true)
        val largest = areas.maxOrNull() ?: return null
        if (largest < SOMEBODY * seen.size) return null
        return BooleanArray(seen.size) { labels[it] >= 0 && areas[labels[it]] >= SECOND * largest }
    }

    /** The box round [people] with [margin] on every side, inside the picture. */
    private fun around(people: BooleanArray, w: Int, h: Int, margin: Float): Window {
        var x0 = FINDER_SIDE
        var y0 = FINDER_SIDE
        var x1 = 0
        var y1 = 0
        for (i in people.indices) {
            if (!people[i]) continue
            x0 = min(x0, i % FINDER_SIDE)
            x1 = max(x1, i % FINDER_SIDE + 1)
            y0 = min(y0, i / FINDER_SIDE)
            y1 = max(y1, i / FINDER_SIDE + 1)
        }
        val sx = w.toFloat() / FINDER_SIDE
        val sy = h.toFloat() / FINDER_SIDE
        val room = margin * max((x1 - x0) * sx, (y1 - y0) * sy)
        return Window(
            max(0f, x0 * sx - room),
            max(0f, y0 * sy - room),
            min(w.toFloat(), x1 * sx + room),
            min(h.toFloat(), y1 * sy + room),
        )
    }

    /** [window] made a square round its own middle: nothing in it is squeezed. */
    private fun squared(window: Window): Window {
        val side = max(window.width, window.height)
        val x = (window.x0 + window.x1 - side) / 2
        val y = (window.y0 + window.y1 - side) / 2
        return Window(x, y, x + side, y + side)
    }

    /** How much of what is surely person [alpha] kept. */
    private fun recall(alpha: FloatArray, window: Window, seen: FloatArray, w: Int, h: Int): Float {
        var sure = 0
        var kept = 0f
        for (i in seen.indices) {
            if (seen[i] <= SURE) continue
            sure++
            val x = (i % FINDER_SIDE + 0.5f) / FINDER_SIDE * w
            val y = (i / FINDER_SIDE + 0.5f) / FINDER_SIDE * h
            kept += at(alpha, window, x, y)
        }
        return if (sure == 0) 1f else kept / sure
    }

    /** The cutter's answer at a place in the picture; nothing outside its window. */
    private fun at(alpha: FloatArray, window: Window, x: Float, y: Float): Float {
        val u = (x - window.x0) / window.width
        val v = (y - window.y0) / window.height
        if (u < 0f || v < 0f || u > 1f || v > 1f) return 0f
        return CvOps.sampleMatte(alpha, CUTTER_SIDE, CUTTER_SIDE, u, v)
    }

    // ── The finished mask ───────────────────────────────────────────────────

    /** Width and height of the mask of a [w] × [h] picture. */
    fun size(w: Int, h: Int): Pair<Int, Int> {
        val scale = min(1f, MASK_EDGE.toFloat() / max(w, h))
        return Pair(max(1, (w * scale).roundToInt()), max(1, (h * scale).roundToInt()))
    }

    private fun paste(alpha: FloatArray, window: Window, w: Int, h: Int): Mask {
        val (mw, mh) = size(w, h)
        val out = FloatArray(mw * mh)
        for (y in 0 until mh) for (x in 0 until mw) {
            out[y * mw + x] = at(alpha, window, (x + 0.5f) / mw * w, (y + 0.5f) / mh * h).coerceIn(0f, 1f)
        }
        return Mask(out, mw, mh)
    }

    /**
     * Drops the parts of [mask] that hang on to nobody: a chair further off,
     * a microphone's stand, a smear on the wall. What touches the person
     * stays, whatever it is — that is for the brush.
     */
    fun withoutLooseParts(mask: Mask, seen: FloatArray): Mask {
        val n = mask.alpha.size
        val (labels, areas) = CvOps.components(BooleanArray(n) { mask.alpha[it] > PART }, mask.width, mask.height, eight = true)
        if (areas.size < 2) return mask
        val weight = FloatArray(areas.size)
        val person = FloatArray(areas.size)
        for (i in 0 until n) {
            val l = labels[i]
            if (l < 0) continue
            val u = (i % mask.width + 0.5f) / mask.width
            val v = (i / mask.width + 0.5f) / mask.height
            weight[l] += mask.alpha[i]
            person[l] += mask.alpha[i] * CvOps.sampleMatte(seen, FINDER_SIDE, FINDER_SIDE, u, v)
        }
        val largest = areas.indices.maxBy { person[it] }
        val stays = BooleanArray(areas.size) { it == largest || person[it] >= SUPPORT * weight[it] }
        if (stays.all { it }) return mask
        // With a part goes the soft rim round it.
        val near = CvOps.dilate(BooleanArray(n) { labels[it] >= 0 && stays[labels[it]] }, mask.width, mask.height, 2)
        return Mask(FloatArray(n) { if (near[it]) mask.alpha[it] else 0f }, mask.width, mask.height)
    }

    /**
     * The finder's answer as a mask: cleaned, and its edge moved on to the
     * photo's own ([CvOps.refinedBackgroundAlpha]).
     */
    private fun rough(px: IntArray, w: Int, h: Int, seen: FloatArray): Mask {
        val (mw, mh) = size(w, h)
        val small = if (mw == w && mh == h) px else shrink(px, w, h, mw, mh)
        val back = CvOps.refinedBackgroundAlpha(small, mw, mh, seen, FINDER_SIDE, FINDER_SIDE, 1)
        return Mask(FloatArray(mw * mh) { 1f - (back[it].toInt() and 0xFF) / 255f }, mw, mh)
    }

    /** The picture at [mw] × [mh], each pixel the mean of those it covers. */
    fun shrink(px: IntArray, w: Int, h: Int, mw: Int, mh: Int): IntArray {
        val out = IntArray(mw * mh)
        for (y in 0 until mh) {
            val y0 = (y.toLong() * h / mh).toInt()
            val y1 = max(y0 + 1, ((y + 1).toLong() * h / mh).toInt())
            for (x in 0 until mw) {
                val x0 = (x.toLong() * w / mw).toInt()
                val x1 = max(x0 + 1, ((x + 1).toLong() * w / mw).toInt())
                var r = 0
                var g = 0
                var b = 0
                for (yy in y0 until y1) for (xx in x0 until x1) {
                    val c = px[yy * w + xx]
                    r += (c ushr 16) and 0xFF
                    g += (c ushr 8) and 0xFF
                    b += c and 0xFF
                }
                val n = (y1 - y0) * (x1 - x0)
                out[y * mw + x] = 0xFF000000.toInt() or ((r / n) shl 16) or ((g / n) shl 8) or (b / n)
            }
        }
        return out
    }
}
