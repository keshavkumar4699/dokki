package dev.dokki.platform_android.imaging

import org.opencv.calib3d.Calib3d
import org.opencv.core.Core
import org.opencv.core.CvType
import org.opencv.core.Mat
import org.opencv.core.MatOfByte
import org.opencv.core.MatOfFloat
import org.opencv.core.MatOfPoint
import org.opencv.core.MatOfPoint2f
import org.opencv.core.Point
import org.opencv.core.Rect
import org.opencv.core.Size
import org.opencv.core.TermCriteria
import org.opencv.imgproc.Imgproc
import org.opencv.video.Video
import kotlin.math.abs
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min

/**
 * How the picture moved from one camera frame to the next (2026-12-27):
 * some hundred small spots — letters, corners, grain in the table — are
 * found again in the new frame, and the one tilt, turn and shift that
 * carries nearly all of them is the camera's own movement.
 *
 * With it the traced outline moves *with the page* on every single frame;
 * the slow page finder only has to say, a few times a second, whether it
 * still agrees.
 *
 * Works on a grey copy a quarter of a megapixel at most, on one thread;
 * not shared between threads.
 */
internal class FrameMotion {

    /** From the last frame to this one, as 3 × 3 row by row, in the frame's own pixels. */
    class Step(val h: FloatArray, val inliers: Int, val spots: Int)

    private var last = Mat()
    private var next = Mat()
    private val points = MatOfPoint2f()
    private var age = 0

    fun reset() {
        last.release()
        last = Mat()
        points.release()
        age = 0
    }

    /** Gives back OpenCV's memory; the object is done with. */
    fun release() {
        last.release()
        next.release()
        points.release()
    }

    /**
     * The step from the frame of the last call to [grey] (8-bit, any
     * size; [scale] = its pixels per frame pixel), or null when it cannot
     * be told: the first frame, a blank wall, a jerk. [page] (frame
     * pixels) is where the page is now: its own movement counts, not the
     * background's.
     */
    fun step(grey: Mat, scale: Float, page: FloatArray?): Step? {
        grey.copyTo(next)
        val previous = last
        val ok = !previous.empty() && previous.size() == next.size()
        var step: Step? = null
        if (ok) {
            if (points.rows() < FEW || age >= RENEW) find(previous, scale, page)
            if (points.rows() >= LEAST) step = follow(previous, scale)
        }
        val spare = last
        last = next
        next = spare
        age++
        return step
    }

    private fun find(img: Mat, scale: Float, page: FloatArray?) {
        // Spots spread evenly: the page's own when there is one.
        val mask = Mat()
        if (page != null) {
            mask.create(img.size(), CvType.CV_8U)
            mask.setTo(org.opencv.core.Scalar(0.0))
            val cx = (page[0] + page[2] + page[4] + page[6]) / 4
            val cy = (page[1] + page[3] + page[5] + page[7]) / 4
            // A little beyond its sides: the corners are the best spots.
            val poly = MatOfPoint(
                *Array(4) { i ->
                    Point(
                        ((cx + (page[i * 2] - cx) * 1.06f) * scale).toDouble(),
                        ((cy + (page[i * 2 + 1] - cy) * 1.06f) * scale).toDouble(),
                    )
                },
            )
            Imgproc.fillConvexPoly(mask, poly, org.opencv.core.Scalar(255.0))
            poly.release()
        }
        val found = MatOfPoint()
        Imgproc.goodFeaturesToTrack(img, found, MANY, 0.01, max(5.0, min(img.cols(), img.rows()) / 30.0), mask, 5, false, 0.04)
        if (page != null && found.rows() < FEW) {
            // A blank sheet: what lies around it has to do.
            Imgproc.goodFeaturesToTrack(img, found, MANY, 0.01, max(5.0, min(img.cols(), img.rows()) / 30.0), Mat(), 5, false, 0.04)
        }
        val list = found.toArray()
        points.fromArray(*list)
        found.release()
        mask.release()
        age = 0
    }

    private fun follow(previous: Mat, scale: Float): Step? {
        val there = MatOfPoint2f()
        val back = MatOfPoint2f()
        val status = MatOfByte()
        val status2 = MatOfByte()
        val err = MatOfFloat()
        val win = Size(WINDOW.toDouble(), WINDOW.toDouble())
        val stop = TermCriteria(TermCriteria.COUNT + TermCriteria.EPS, 20, 0.02)
        try {
            Video.calcOpticalFlowPyrLK(previous, next, points, there, status, err, win, LEVELS, stop, 0, 1e-4)
            Video.calcOpticalFlowPyrLK(next, previous, there, back, status2, err, win, LEVELS, stop, 0, 1e-4)
            val a = points.toArray()
            val b = there.toArray()
            val c = back.toArray()
            val s = status.toArray()
            val t = status2.toArray()
            val from = ArrayList<Point>(a.size)
            val to = ArrayList<Point>(a.size)
            for (i in a.indices) {
                // There and back again must lead to the same spot.
                if (s[i].toInt() == 0 || t[i].toInt() == 0) continue
                if (hypot(a[i].x - c[i].x, a[i].y - c[i].y) > 0.6) continue
                if (b[i].x < 1 || b[i].y < 1 || b[i].x > next.cols() - 2 || b[i].y > next.rows() - 2) continue
                from.add(a[i])
                to.add(b[i])
            }
            if (from.size < LEAST) {
                points.release()
                return null
            }
            val fit = fit(from, to)
            if (fit == null) {
                points.release()
                return null
            }
            val (h, kept) = fit
            points.fromArray(*Array(kept.size) { to[kept[it]] })
            // From the grey copy's pixels to the frame's.
            val k = scale.toDouble()
            val out = FloatArray(9)
            out[0] = h[0].toFloat()
            out[1] = h[1].toFloat()
            out[2] = (h[2] / k).toFloat()
            out[3] = h[3].toFloat()
            out[4] = h[4].toFloat()
            out[5] = (h[5] / k).toFloat()
            out[6] = (h[6] * k).toFloat()
            out[7] = (h[7] * k).toFloat()
            out[8] = 1f
            return Step(out, kept.size, a.size)
        } finally {
            there.release()
            back.release()
            status.release()
            status2.release()
            err.release()
        }
    }

    /** The movement most spots share, and which spots those are. */
    private fun fit(from: List<Point>, to: List<Point>): Pair<DoubleArray, IntArray>? {
        val src = MatOfPoint2f(*from.toTypedArray())
        val dst = MatOfPoint2f(*to.toTypedArray())
        val inl = Mat()
        try {
            val m = Calib3d.estimateAffine2D(src, dst, inl, Calib3d.RANSAC, 1.5, 300, 0.995, 10)
            if (m == null || m.empty()) return null
            val kept = IntArray(from.size) { it }.filter { inl.get(it, 0)[0] != 0.0 }.toIntArray()
            if (kept.size < LEAST || kept.size < from.size * 0.4) return null
            val h = DoubleArray(9)
            h[8] = 1.0
            for (r in 0 until m.rows()) for (c in 0 until 3) h[r * 3 + c] = m.get(r, c)[0]
            refine(h, from, to, kept)
            if (abs(h[0] - 1) > 0.35 || abs(h[4] - 1) > 0.35 || abs(h[1]) > 0.35 || abs(h[3]) > 0.35) return null
            return h to kept
        } finally {
            src.release()
            dst.release()
            inl.release()
        }
    }

    /**
     * From the best flat fit to one with perspective, by least squares
     * over [kept].
     */
    private fun refine(h: DoubleArray, from: List<Point>, to: List<Point>, kept: IntArray) {
        // Centred and scaled so all eight unknowns weigh alike.
        var cx = 0.0
        var cy = 0.0
        for (i in kept) {
            cx += from[i].x
            cy += from[i].y
        }
        cx /= kept.size
        cy /= kept.size
        val s = 100.0
        // h in the centred frame: x' = (a x + b y + c) / (g x + h y + 1)
        val p = doubleArrayOf(h[0] * s, h[1] * s, h[0] * cx + h[1] * cy + h[2], h[3] * s, h[4] * s, h[3] * cx + h[4] * cy + h[5], 0.0, 0.0)
        for (round in 0 until 3) {
            val a = Array(8) { DoubleArray(9) }
            for (i in kept) {
                val x = (from[i].x - cx) / s
                val y = (from[i].y - cy) / s
                val w = p[6] * x + p[7] * y + 1
                val px = (p[0] * x + p[1] * y + p[2]) / w
                val py = (p[3] * x + p[4] * y + p[5]) / w
                val ex = to[i].x - px
                val ey = to[i].y - py
                // Far-off spots count less (Huber).
                val e = hypot(ex, ey)
                val k = if (e < 0.35) 1.0 else 0.35 / e
                val jx = doubleArrayOf(x / w, y / w, 1 / w, 0.0, 0.0, 0.0, -px * x / w, -px * y / w)
                val jy = doubleArrayOf(0.0, 0.0, 0.0, x / w, y / w, 1 / w, -py * x / w, -py * y / w)
                for (r in 0 until 8) {
                    for (c in 0 until 8) a[r][c] += k * (jx[r] * jx[c] + jy[r] * jy[c])
                    a[r][8] += k * (jx[r] * ex + jy[r] * ey)
                }
            }
            val d = solve(a) ?: return
            for (r in 0 until 8) p[r] += d[r]
        }
        // Back to the picture's own coordinates.
        val g = p[6] / s
        val k = p[7] / s
        val w = 1 - g * cx - k * cy
        val a0 = p[0] / s
        val a1 = p[1] / s
        val b0 = p[3] / s
        val b1 = p[4] / s
        h[0] = a0 / w
        h[1] = a1 / w
        h[2] = (p[2] - a0 * cx - a1 * cy) / w
        h[3] = b0 / w
        h[4] = b1 / w
        h[5] = (p[5] - b0 * cx - b1 * cy) / w
        h[6] = g / w
        h[7] = k / w
        h[8] = 1.0
    }

    /** Gauss with pivoting on 8 × 9; null when it cannot be solved. */
    private fun solve(a: Array<DoubleArray>): DoubleArray? {
        val n = a.size
        for (c in 0 until n) {
            var p = c
            for (r in c + 1 until n) if (abs(a[r][c]) > abs(a[p][c])) p = r
            if (abs(a[p][c]) < 1e-9) return null
            val t = a[c]
            a[c] = a[p]
            a[p] = t
            for (r in c + 1 until n) {
                val f = a[r][c] / a[c][c]
                if (f == 0.0) continue
                for (k in c until n + 1) a[r][k] -= f * a[c][k]
            }
        }
        val x = DoubleArray(n)
        for (r in n - 1 downTo 0) {
            var v = a[r][n]
            for (c in r + 1 until n) v -= a[r][c] * x[c]
            x[r] = v / a[r][r]
        }
        return x
    }

    companion object {
        private const val MANY = 140
        private const val FEW = 70
        private const val LEAST = 12
        private const val RENEW = 12
        private const val WINDOW = 15
        private const val LEVELS = 3

        /** [q]'s corners carried by [h]. */
        fun carry(h: FloatArray, q: FloatArray): FloatArray {
            val out = FloatArray(8)
            for (i in 0 until 4) {
                val x = q[i * 2]
                val y = q[i * 2 + 1]
                val w = h[6] * x + h[7] * y + h[8]
                out[i * 2] = (h[0] * x + h[1] * y + h[2]) / w
                out[i * 2 + 1] = (h[3] * x + h[4] * y + h[5]) / w
            }
            return out
        }
    }
}
