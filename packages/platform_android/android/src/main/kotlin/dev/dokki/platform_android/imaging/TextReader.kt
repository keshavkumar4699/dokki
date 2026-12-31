package dev.dokki.platform_android.imaging

import org.opencv.core.Core
import org.opencv.core.Mat
import org.opencv.core.MatOfPoint2f
import org.opencv.core.Point
import org.opencv.core.Size
import org.opencv.imgproc.Imgproc
import kotlin.math.abs
import kotlin.math.ceil
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/** One line of writing on a paper. */
class ReadLine internal constructor(
    val text: String,
    /** How sure the reader is of each sign, 0..1. */
    val sure: FloatArray,
    /** Its second choice for each sign, and how sure it is of that. */
    val rivals: String,
    val rivalSure: FloatArray,
    /** Where the middle of each sign lies along the line, 0..1. */
    val at: FloatArray,
    /**
     * The line's corners as shares of the picture, in the direction it is
     * read: where it begins at the top, where it ends, and back below.
     */
    val place: FloatArray,
)

/**
 * Reads what is printed on a paper (2026-12-28): English letters and
 * numbers, which is what forms ask for. [TextFinder] says where the lines
 * are; each is laid straight as a strip and read on its own.
 *
 * Other scripts come out as nonsense the reader is not sure of. It says how
 * sure it is of every sign; what to make of that is decided in Dart.
 */
internal object TextReader {

    /** A strip's height: what the reader was made for. */
    private const val HIGH = 48

    /** A strip is filled up to a multiple of this, so few different sizes come up. */
    private const val STEP = 160
    private const val SHORTEST = 320

    /** The network answers once for every eight pixels along the strip. */
    private const val PIXELS_A_STEP = 8

    /** Narrower than high by this much, a line runs up or down the paper. */
    private const val UPRIGHT = 1.5f

    /** So many lines are read both ways round to tell which is right; the most one of them can say about it. */
    private const val TELLING = 7
    private const val ONE_LINE = 3f

    /** Longer than this, seen from its height, a line tells no more. */
    private const val LONG = 14f

    /**
     * All lines of [picture] (BGR), in the order they are read. [checkpoint]
     * throws when nobody waits for them any more.
     */
    fun read(picture: Mat, checkpoint: () -> Unit): List<ReadLine> {
        val boxes = TextNet(TextNet.FINDER).use { net -> find(picture, net) }
        if (boxes.isEmpty()) return emptyList()
        checkpoint()
        return TextNet(TextNet.READER).use { net ->
            val (tall, wide) = boxes.partition { across(it) > along(it) * UPRIGHT }
            val ways = turned(picture, net, wide, checkpoint) + turned(picture, net, tall.map { turn(it, 1) }, checkpoint)
            ordered(ways).mapNotNull { quad ->
                checkpoint()
                val signs = line(picture, quad, net)
                if (signs.text.isBlank()) return@mapNotNull null
                val place = FloatArray(8) {
                    (quad[it] / (if (it % 2 == 0) picture.cols() else picture.rows())).coerceIn(0f, 1f)
                }
                ReadLine(signs.text, signs.sure, signs.rivals, signs.rivalSure, signs.at, place)
            }
        }
    }

    private fun find(picture: Mat, net: TextNet): List<FloatArray> {
        val (w, h) = TextFinder.lookSize(picture.cols(), picture.rows())
        val map = net.run(values(picture, w, h, FINDER_MEAN, FINDER_SPREAD), w, h)
        return TextFinder.lines(map, w, h, picture.cols(), picture.rows())
    }

    /**
     * [quads] the way their writing runs: as they are, or all the other way
     * round if the paper lies on its head. Some lines, numbers above all,
     * read nearly as well upside down; the longest few together tell.
     */
    private fun turned(picture: Mat, net: TextNet, quads: List<FloatArray>, checkpoint: () -> Unit): List<FloatArray> {
        var asIs = 0f
        val telling = quads.sortedByDescending { min(along(it) / max(1f, across(it)), LONG) }.take(TELLING)
        for ((n, quad) in telling.withIndex()) {
            checkpoint()
            val more = weight(line(picture, quad, net)) - weight(line(picture, turn(quad, 2), net))
            // No line decides it alone: the one at a passport's foot is all "<<<".
            asIs += more.coerceIn(-ONE_LINE, ONE_LINE)
            if (n >= 2 && abs(asIs) >= 2 * ONE_LINE) break
        }
        return if (asIs < 0) quads.map { turn(it, 2) } else quads
    }

    /** How much a line speaks for having been read the right way round: letters, and how sure they are. */
    private fun weight(signs: Signs): Float =
        signs.text.indices.sumOf { if (signs.text[it].isLetter()) (signs.sure[it] - 0.5) else 0.0 }.toFloat()

    /** Reads the line inside [quad]. */
    private fun line(picture: Mat, quad: FloatArray, net: TextNet): Signs {
        val wide = max(HIGH / 3, ceil(HIGH * along(quad) / max(1f, across(quad))).toInt())
        val filled = max(SHORTEST, (wide + STEP - 1) / STEP * STEP)
        val strip = straight(picture, quad, wide)
        try {
            val answer = net.run(values(strip, wide, HIGH, READER_MEAN, READER_SPREAD, filled), filled, HIGH)
            return TextSigns.read(answer, wide.toFloat() / PIXELS_A_STEP)
        } finally {
            strip.release()
        }
    }

    /**
     * The line inside [quad] laid straight, [wide] × [HIGH]. A large one is
     * first laid out at a multiple of that and then shrunk, as single pixels
     * picked from far apart would miss thin strokes.
     */
    private fun straight(picture: Mat, quad: FloatArray, wide: Int): Mat {
        val times = max(1, (across(quad) / HIGH).roundToInt())
        val w = (wide * times).toDouble()
        val h = (HIGH * times).toDouble()
        val from = MatOfPoint2f(*Array(4) { Point(quad[it * 2].toDouble(), quad[it * 2 + 1].toDouble()) })
        val to = MatOfPoint2f(Point(0.0, 0.0), Point(w, 0.0), Point(w, h), Point(0.0, h))
        val how = Imgproc.getPerspectiveTransform(from, to)
        val large = Mat()
        try {
            Imgproc.warpPerspective(picture, large, how, Size(w, h), Imgproc.INTER_CUBIC, Core.BORDER_REPLICATE)
            if (times == 1) return large
            val small = Mat()
            Imgproc.resize(large, small, Size(wide.toDouble(), HIGH.toDouble()), 0.0, 0.0, Imgproc.INTER_AREA)
            large.release()
            return small
        } finally {
            how.release()
            to.release()
            from.release()
        }
    }

    /**
     * [picture] as the networks take it: [w] × [h], every value less [mean]
     * and over [spread]; past its right edge, up to [filled], nothing.
     */
    private fun values(
        picture: Mat,
        w: Int,
        h: Int,
        mean: FloatArray,
        spread: FloatArray,
        filled: Int = w,
    ): FloatArray {
        val fits = picture.cols() == w && picture.rows() == h
        val sized = if (fits) picture else Mat().also {
            val shrinks = picture.cols() > w && picture.rows() > h
            Imgproc.resize(
                picture, it, Size(w.toDouble(), h.toDouble()), 0.0, 0.0,
                if (shrinks) Imgproc.INTER_AREA else Imgproc.INTER_LINEAR,
            )
        }
        val pixels = ByteArray(w * h * 3)
        sized.get(0, 0, pixels)
        if (!fits) sized.release()
        val out = FloatArray(filled * h * 3)
        for (y in 0 until h) {
            var to = y * filled * 3
            var at = y * w * 3
            for (x in 0 until w) {
                for (c in 0 until 3) {
                    val value = (pixels[at++].toInt() and 0xFF) / 255f
                    out[to++] = (value - mean[c]) / spread[c]
                }
            }
        }
        return out
    }

    /**
     * [quads] from top to bottom, and from left to right where several
     * stand side by side — as seen when the writing is upright.
     */
    internal fun ordered(quads: List<FloatArray>): List<FloatArray> {
        class Box(val quad: FloatArray) {
            // Along the line and down from it, whichever way it runs.
            val turned = abs(quad[2] - quad[0]) < abs(quad[3] - quad[1])
            val sign = if (turned) (if (quad[3] > quad[1]) 1 else -1) else (if (quad[2] > quad[0]) 1 else -1)
            val x = (0 until 4).map { quad[it * 2] }.average().toFloat()
            val y = (0 until 4).map { quad[it * 2 + 1] }.average().toFloat()
            val along = sign * (if (turned) y else x)
            val down = sign * (if (turned) -x else y)
            val high = across(quad)
        }

        val rows = ArrayList<ArrayList<Box>>()
        for (box in quads.map(::Box).sortedWith(compareBy({ it.turned }, { it.sign }, { it.down }))) {
            val row = rows.lastOrNull()?.takeIf { row ->
                val first = row.first()
                first.turned == box.turned && first.sign == box.sign &&
                    abs(box.down - row.last().down) < min(box.high, row.last().high) / 2
            }
            if (row == null) rows.add(arrayListOf(box)) else row.add(box)
        }
        return rows.flatMap { row -> row.sortedBy { it.along }.map { it.quad } }
    }

    /** [quad] read from [quarters] corners further on. */
    private fun turn(quad: FloatArray, quarters: Int) = FloatArray(8) { quad[(it + quarters * 2) % 8] }

    private fun along(quad: FloatArray) = max(length(quad, 0, 1), length(quad, 3, 2))

    private fun across(quad: FloatArray) = max(length(quad, 0, 3), length(quad, 1, 2))

    private fun length(quad: FloatArray, i: Int, j: Int) =
        hypot(quad[j * 2] - quad[i * 2], quad[j * 2 + 1] - quad[i * 2 + 1])

    private val FINDER_MEAN = floatArrayOf(0.485f, 0.456f, 0.406f)
    private val FINDER_SPREAD = floatArrayOf(0.229f, 0.224f, 0.225f)
    private val READER_MEAN = floatArrayOf(0.5f, 0.5f, 0.5f)
    private val READER_SPREAD = floatArrayOf(0.5f, 0.5f, 0.5f)
}
