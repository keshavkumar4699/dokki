package dev.dokki.platform_android.imaging

import org.opencv.core.Core
import org.opencv.core.CvType
import org.opencv.core.Mat
import org.opencv.core.MatOfPoint
import org.opencv.core.MatOfPoint2f
import org.opencv.core.Point
import org.opencv.core.Rect
import org.opencv.core.Scalar
import org.opencv.imgproc.Imgproc
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.sin
import kotlin.math.sqrt

/**
 * Where on a paper the writing is (2026-12-28). The finding network says of
 * every pixel how likely it is the middle of a line of writing; from that
 * come the lines, each with its four corners.
 */
internal object TextFinder {

    /** The longest edge the network looks at: small print on a full page is still there. */
    private const val LONGEST = 1280

    /** And the most pixels: with these it needs 170 MB, and a square picture is no reason for more. */
    private const val MOST = 1280.0 * 960

    /** From here on a pixel belongs to a line, and a patch of them is one. */
    private const val PIXEL = 0.3f
    private const val PATCH = 0.6

    /** The network marks a line's middle; so much of its breadth is put back round it. */
    private const val GROWS = 1.5

    /**
     * The size at which the network looks at a [w] × [h] picture: a small
     * one up to twice as large, a large one no longer than [LONGEST] and no
     * larger than [MOST]. Both edges are multiples of 32, as the network
     * needs them.
     */
    fun lookSize(w: Int, h: Int): Pair<Int, Int> {
        val scale = minOf(2.0, LONGEST.toDouble() / max(w, h), sqrt(MOST / (w.toDouble() * h)))
        fun edge(px: Int) = max(1, (px * scale / 32).roundToInt()) * 32
        return edge(w) to edge(h)
    }

    /**
     * The lines in the network's [map] ([mw] × [mh]) of a [w] × [h] picture:
     * corners in the picture's pixels, top left first, then clockwise.
     */
    fun lines(map: FloatArray, mw: Int, mh: Int, w: Int, h: Int): List<FloatArray> {
        val likely = Mat(mh, mw, CvType.CV_32F)
        val writing = Mat()
        val nesting = Mat()
        val outlines = ArrayList<MatOfPoint>()
        try {
            likely.put(0, 0, map)
            Core.compare(likely, Scalar(PIXEL.toDouble()), writing, Core.CMP_GT)
            Imgproc.findContours(writing, outlines, nesting, Imgproc.RETR_LIST, Imgproc.CHAIN_APPROX_SIMPLE)
            return outlines.mapNotNull { outline ->
                box(outline, likely)?.also { box ->
                    for (i in 0 until 4) {
                        box[i * 2] = box[i * 2] * w / mw
                        box[i * 2 + 1] = box[i * 2 + 1] * h / mh
                    }
                }
            }
        } finally {
            outlines.forEach(Mat::release)
            nesting.release()
            writing.release()
            likely.release()
        }
    }

    /** The upright-most rectangle round one patch, grown to the line's full height; null if it is none. */
    private fun box(outline: MatOfPoint, likely: Mat): FloatArray? {
        val points = MatOfPoint2f()
        outline.convertTo(points, CvType.CV_32F)
        val tight = Imgproc.minAreaRect(points)
        points.release()
        val along = tight.size.width
        val across = tight.size.height
        if (min(along, across) < 3) return null
        val turn = Math.toRadians(tight.angle)
        if (likelihood(corners(tight.center, along, across, turn), likely) < PATCH) return null
        val more = GROWS * along * across / (along + across)
        return corners(tight.center, along + more, across + more, turn)
    }

    /** The corners of a turned rectangle, named by where they are and not by how it was turned. */
    private fun corners(middle: Point, along: Double, across: Double, turn: Double): FloatArray {
        // The side that runs more from left to right is the top.
        val level = abs(cos(turn)) >= abs(sin(turn))
        var x = if (level) cos(turn) else -sin(turn)
        var y = if (level) sin(turn) else cos(turn)
        if (x < 0) {
            x = -x
            y = -y
        }
        val wide = (if (level) along else across) / 2
        val high = (if (level) across else along) / 2
        // Down is a quarter turn on from "to the right".
        fun corner(right: Int, down: Int) = floatArrayOf(
            (middle.x + right * wide * x - down * high * y).toFloat(),
            (middle.y + right * wide * y + down * high * x).toFloat(),
        )
        return corner(-1, -1) + corner(1, -1) + corner(1, 1) + corner(-1, 1)
    }

    /** How likely the network finds writing inside [quad], on the whole. */
    private fun likelihood(quad: FloatArray, likely: Mat): Double {
        val xs = (0 until 4).map { quad[it * 2] }
        val ys = (0 until 4).map { quad[it * 2 + 1] }
        val left = xs.min().toInt().coerceIn(0, likely.cols() - 1)
        val top = ys.min().toInt().coerceIn(0, likely.rows() - 1)
        val right = (xs.max().toInt() + 1).coerceIn(left + 1, likely.cols())
        val bottom = (ys.max().toInt() + 1).coerceIn(top + 1, likely.rows())
        val inside = Mat.zeros(bottom - top, right - left, CvType.CV_8U)
        val shape = MatOfPoint(*Array(4) { Point((xs[it] - left).toDouble(), (ys[it] - top).toDouble()) })
        val part = likely.submat(Rect(left, top, right - left, bottom - top))
        try {
            Imgproc.fillPoly(inside, listOf(shape), Scalar(1.0))
            return Core.mean(part, inside).`val`[0]
        } finally {
            part.release()
            shape.release()
            inside.release()
        }
    }
}
