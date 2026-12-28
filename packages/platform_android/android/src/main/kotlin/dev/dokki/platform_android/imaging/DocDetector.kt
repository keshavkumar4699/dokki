package dev.dokki.platform_android.imaging

import org.opencv.android.OpenCVLoader
import org.opencv.core.Core
import org.opencv.core.CvType
import org.opencv.core.Mat
import org.opencv.core.MatOfInt
import org.opencv.core.MatOfPoint
import org.opencv.core.MatOfPoint2f
import org.opencv.core.Point
import org.opencv.core.Size
import org.opencv.imgproc.Imgproc
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/**
 * Every four-sided outline a picture's edges allow, with OpenCV: the raw
 * material the page is chosen from ([PageChoice]).
 *
 * Several ways of seeing the page, because no single one survives every
 * desk: edges on a closed (text-erased) grey image at three
 * sensitivities — a white page on a pale table differs by a dozen grey
 * levels, a page on wood by a hundred; edges on saturation (colour, not
 * brightness, separates a page from a beige table); Otsu both ways round
 * (a light page on a dark desk, a dark card on a light one); an adaptive
 * threshold for uneven light; and straight lines crossed into quads (a
 * sheet touching another sheet, a page that nearly fills the frame).
 *
 * Detection is not part of any recipe — only the corners it finds are,
 * and the warp itself stays dokki's own deterministic code — so OpenCV
 * never decides a version's pixels.
 */
internal object DocDetector {

    @Volatile
    private var ready: Boolean? = null

    /** Whether OpenCV's native library loaded (it ships in the APK). */
    fun available(): Boolean {
        ready?.let { return it }
        synchronized(this) {
            ready?.let { return it }
            val ok = try {
                OpenCVLoader.initLocal()
            } catch (_: Throwable) {
                false
            }
            ready = ok
            return ok
        }
    }

    /**
     * The outlines in an upright BGR picture of about [PageFinder.EDGE]
     * pixels, corners in its pixels (TL, TR, BR, BL), in no order.
     */
    fun outlines(bgr: Mat): List<FloatArray> {
        val mats = ArrayList<Mat>()
        try {
            return outlines(bgr, bgr.cols(), bgr.rows(), mats)
        } finally {
            for (m in mats) m.release()
        }
    }

    private fun outlines(small: Mat, w: Int, h: Int, mats: MutableList<Mat>): List<FloatArray> {
        fun <T : Mat> keep(m: T): T = m.also { mats.add(it) }
        // Kernels scale with the working size (the live scanner works
        // smaller than a still).
        val k = (max(5, (9.0 * max(w, h) / PageFinder.EDGE).roundToInt())) or 1
        val closeKernel = keep(Imgproc.getStructuringElement(Imgproc.MORPH_RECT, Size(k.toDouble(), k.toDouble())))
        val k3 = keep(Mat.ones(3, 3, CvType.CV_8U))
        val anchor = Point(-1.0, -1.0)
        val areaMin = 0.08f * w * h

        val gray = keep(Mat())
        Imgproc.cvtColor(small, gray, Imgproc.COLOR_BGR2GRAY)
        val blur = keep(Mat())
        Imgproc.GaussianBlur(gray, blur, Size(5.0, 5.0), 0.0)
        // Text and print would break the page's outline into pieces: a
        // closing pass turns a printed page into one blank sheet.
        val closed = keep(Mat())
        Imgproc.morphologyEx(blur, closed, Imgproc.MORPH_CLOSE, closeKernel, anchor, 2)

        val candidates = ArrayList<FloatArray>()
        val union = keep(Mat.zeros(h, w, CvType.CV_8U))
        val edges = keep(Mat())
        val grown = keep(Mat())
        for ((lo, hi) in listOf(8.0 to 24.0, 20.0 to 60.0, 45.0 to 135.0)) {
            Imgproc.Canny(closed, edges, lo, hi)
            Core.bitwise_or(union, edges, union)
            Imgproc.dilate(edges, grown, k3)
            candidates += quadsFrom(grown, areaMin)
        }
        val hsv = keep(Mat())
        Imgproc.cvtColor(small, hsv, Imgproc.COLOR_BGR2HSV)
        val sat = keep(Mat())
        Core.extractChannel(hsv, sat, 1)
        Imgproc.GaussianBlur(sat, sat, Size(5.0, 5.0), 0.0)
        Imgproc.morphologyEx(sat, sat, Imgproc.MORPH_CLOSE, closeKernel, anchor, 2)
        Imgproc.Canny(sat, edges, 20.0, 60.0)
        Core.bitwise_or(union, edges, union)
        Imgproc.dilate(edges, grown, k3)
        candidates += quadsFrom(grown, areaMin)

        val otsu = keep(Mat())
        Imgproc.threshold(closed, otsu, 0.0, 255.0, Imgproc.THRESH_BINARY + Imgproc.THRESH_OTSU)
        Imgproc.morphologyEx(otsu, otsu, Imgproc.MORPH_OPEN, k3, anchor, 2)
        candidates += quadsFrom(otsu, areaMin)
        val inverted = keep(Mat())
        Core.bitwise_not(otsu, inverted)
        candidates += quadsFrom(inverted, areaMin)

        val lines = keep(Mat())
        Imgproc.HoughLinesP(union, lines, 1.0, Math.PI / 180, 40, 0.12 * min(w, h), 14.0)
        val segments = ArrayList<FloatArray>(lines.rows())
        for (r in 0 until lines.rows()) {
            val l = lines.get(r, 0) ?: continue
            if (l.size >= 4) segments.add(floatArrayOf(l[0].toFloat(), l[1].toFloat(), l[2].toFloat(), l[3].toFloat()))
        }
        candidates += DocGeometry.lineQuads(segments, w, h, areaMin)

        val block = (min(51, (min(w, h) / 4) * 2 + 1)).coerceAtLeast(3)
        val adapt = keep(Mat())
        Imgproc.adaptiveThreshold(closed, adapt, 255.0, Imgproc.ADAPTIVE_THRESH_MEAN_C, Imgproc.THRESH_BINARY, block, 5.0)
        Imgproc.morphologyEx(adapt, adapt, Imgproc.MORPH_OPEN, k3, anchor, 2)
        candidates += quadsFrom(adapt, areaMin)

        return candidates
    }

    /** Four-sided outlines among the largest regions of [binary]. */
    private fun quadsFrom(binary: Mat, areaMin: Float): List<FloatArray> {
        val contours = ArrayList<MatOfPoint>()
        val hierarchy = Mat()
        val work = binary.clone()
        val out = ArrayList<FloatArray>()
        try {
            Imgproc.findContours(work, contours, hierarchy, Imgproc.RETR_LIST, Imgproc.CHAIN_APPROX_SIMPLE)
            val largest = contours.sortedByDescending { Imgproc.contourArea(it) }.take(8)
            for (contour in largest) {
                val hullIdx = MatOfInt()
                Imgproc.convexHull(contour, hullIdx)
                val pts = contour.toArray()
                val hull = MatOfPoint2f(*hullIdx.toArray().map { pts[it] }.toTypedArray())
                hullIdx.release()
                try {
                    val area = Imgproc.contourArea(hull)
                    if (area < areaMin) break
                    val peri = Imgproc.arcLength(hull, true)
                    var quad: FloatArray? = null
                    for (eps in doubleArrayOf(0.02, 0.03, 0.04, 0.06, 0.08)) {
                        val approx = MatOfPoint2f()
                        Imgproc.approxPolyDP(hull, approx, eps * peri, true)
                        val p = approx.toArray()
                        approx.release()
                        if (p.size == 4) {
                            val q = FloatArray(8) { i -> (if (i % 2 == 0) p[i / 2].x else p[i / 2].y).toFloat() }
                            if (DocGeometry.isConvex(DocGeometry.order(q))) {
                                quad = q
                                break
                            }
                        }
                    }
                    if (quad == null) {
                        val rect = Imgproc.minAreaRect(hull)
                        val box = arrayOfNulls<Point>(4)
                        rect.points(box)
                        val q = FloatArray(8) { i -> (if (i % 2 == 0) box[i / 2]!!.x else box[i / 2]!!.y).toFloat() }
                        if (area / max(1.0, rect.size.area()) > 0.9) quad = q
                    }
                    if (quad != null) out.add(DocGeometry.order(quad))
                } finally {
                    hull.release()
                }
            }
        } finally {
            for (c in contours) c.release()
            hierarchy.release()
            work.release()
        }
        return out
    }
}
