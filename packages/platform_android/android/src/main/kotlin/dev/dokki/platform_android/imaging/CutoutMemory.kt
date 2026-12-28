package dev.dokki.platform_android.imaging

import kotlin.math.abs

/**
 * The masks of the last few pictures (2026-12-28).
 *
 * Cutting someone out takes a phone a second or more; choosing another
 * colour, painting a stroke with the brush and saving must not take that
 * again. Nor may Save cut anew for a better reason: the user has *seen*
 * the mask, on the preview, and the full-size picture has to get that one,
 * not what the networks make of slightly different pixels.
 *
 * So a picture is recognised by its looks: 64 × 64 mean colours, which are
 * the same for a photo and its preview to within a level or two, and
 * differ as soon as it is cropped by half a percent.
 *
 * Masks show the outline of a person. They live in memory only and go
 * with the keys ([forget], on lock).
 */
internal class CutoutMemory {

    /** A mask as it is painted with: 255 is the person. */
    class Held(val alpha: ByteArray, val width: Int, val height: Int)

    private class Entry(
        val print: FloatArray,
        val aspect: Float,
        val strokes: List<CutoutBrush.Stroke>,
        val held: Held,
    )

    /** Cut by the networks, and those painted on since: newest last. */
    private val cuts = ArrayList<Entry>()
    private val brushed = ArrayList<Entry>()

    /** Counts [forget]: what was begun before it is not kept after it. */
    private var round = 0

    /**
     * The mask of the [w] × [h] picture [px] with [strokes] on it. [cut] is
     * asked only for a picture that is not remembered — and outside the
     * lock, since the vault closing must not wait for a network.
     */
    fun of(px: IntArray, w: Int, h: Int, strokes: List<CutoutBrush.Stroke>, cut: () -> Held): Held {
        val print = print(px, w, h)
        val aspect = w.toFloat() / h
        val began = synchronized(this) { round }
        val base = synchronized(this) { nearest(print, aspect, strokes) }
            ?: Entry(print, aspect, emptyList(), cut()).also { keep(cuts, it, CUTS, began) }
        val left = strokes.subList(base.strokes.size, strokes.size)
        if (left.isEmpty()) return base.held
        var alpha = base.held.alpha
        for (stroke in left) alpha = CutoutBrush.paint(alpha, base.held.width, base.held.height, stroke)
        val held = Held(alpha, base.held.width, base.held.height)
        keep(brushed, Entry(print, aspect, strokes.toList(), held), BRUSHED, began)
        return held
    }

    /**
     * This picture with the longest beginning of [strokes] that was painted
     * before: all of them after a new colour, all but the last after a
     * stroke; at least the bare cut.
     */
    private fun nearest(print: FloatArray, aspect: Float, strokes: List<CutoutBrush.Stroke>): Entry? {
        val same = (cuts + brushed).filter { isSame(it, print, aspect) }
        return (strokes.size downTo 0).firstNotNullOfOrNull { n ->
            same.lastOrNull { it.strokes == strokes.subList(0, n) }
        }
    }

    @Synchronized
    private fun keep(list: ArrayList<Entry>, entry: Entry, room: Int, began: Int) {
        if (began != round) return
        list.add(entry)
        while (list.size > room) list.removeAt(0)
    }

    @Synchronized
    fun forget() {
        round++
        for (entry in cuts + brushed) {
            entry.held.alpha.fill(0)
            entry.print.fill(0f)
        }
        cuts.clear()
        brushed.clear()
    }

    companion object {
        /** An item has one photo; a few, for somebody going back and forth. */
        private const val CUTS = 4

        /** As far as Undo stays instant. A mask is under a megabyte. */
        private const val BRUSHED = 10

        private const val SIDE = 64

        /** Two prints of one picture differ by less than this, on average and nearly everywhere. */
        private const val MEAN = 1.0f / 255
        private const val MOST = 6f / 255

        private fun print(px: IntArray, w: Int, h: Int): FloatArray =
            Cutout.look(px, w, h, Cutout.Window(0f, 0f, w.toFloat(), h.toFloat()), SIDE, scaled = false)

        private fun isSame(entry: Entry, print: FloatArray, aspect: Float): Boolean {
            if (abs(entry.aspect / aspect - 1) > 0.01f) return false
            var sum = 0f
            var far = 0
            for (i in print.indices) {
                val d = abs(print[i] - entry.print[i])
                sum += d
                if (d > MOST) far++
            }
            return sum <= MEAN * print.size && far <= print.size / 200
        }
    }
}
