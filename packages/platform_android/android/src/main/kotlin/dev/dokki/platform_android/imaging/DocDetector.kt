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
 * Finds a document's four corners in a photo with OpenCV (2026-10-16):
 * the page dokki straightens on its own when a document is scanned, and
 * the outline the scanner traces live.
 *
 * Several ways of seeing the page, because no single one survives every
 * desk: edges on a closed (text-erased) grey image at three
 * sensitivities — a white page on a pale table differs by a dozen grey
 * levels, a page on wood by a hundred; edges on saturation (colour, not
 * brightness, separates a page from a beige table); Otsu both ways round
 * (a light page on a dark desk, a dark card on a light one); an adaptive
 * threshold for uneven light; and straight lines crossed into quads (a
 * sheet touching another sheet, a page that nearly fills the frame).
 * Every candidate outline is then judged by [DocGeometry.choose].
 *
 * Detection is not part of any recipe — only the corners it finds are,
 * and the warp itself stays dokki's own deterministic code — so OpenCV
 * never decides a version's pixels.
 */
internal object DocDetector {

    /** The working size: long edge, px. */
    private const val EDGE = 480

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
     * The page's corners in [w] × [h] pixels: OpenCV's detector, or the
     * hand-written one where OpenCV is missing (a device whose ABI the
     * library does not ship for).
     */
    fun findQuad(argb: IntArray, w: Int, h: Int): CvOps.Quad? =
        if (available()) {
            detect(argb, w, h)?.let { CvOps.Quad(it) }
        } else {
            CvOps.detectDocumentQuad(argb, w, h)
        }

    /**
     * Corners in [w] × [h] pixel coordinates (TL, TR, BR, BL), or null
     * when no confident page is there. [argb] may be grey (the scanner's
     * luma): the colour tests then simply see none.
     */
    fun detect(argb: IntArray, w: Int, h: Int): FloatArray? {
        if (!available() || w < 32 || h < 32) return null
        val bytes = ByteArray(w * h * 4)
        for (i in argb.indices) {
            val c = argb[i]
            bytes[i * 4] = (c shr 16).toByte()
            bytes[i * 4 + 1] = (c shr 8).toByte()
            bytes[i * 4 + 2] = c.toByte()
            bytes[i * 4 + 3] = -1
        }
        return detectRgba(bytes, w, h)
    }

    /**
     * [detect] on a tightly packed RGBA frame (the live scanner's colour
     * analysis frames), with the page found a moment ago as [prefer]
     * (pixels of this frame) so the choice holds from frame to frame.
     */
    fun detectRgba(bytes: ByteArray, w: Int, h: Int, prefer: FloatArray? = null): FloatArray? {
        if (!available() || w < 32 || h < 32) return null
        val mats = ArrayList<Mat>()
        fun <T : Mat> keep(m: T): T = m.also { mats.add(it) }
        try {
            val rgba = keep(Mat(h, w, CvType.CV_8UC4))
            rgba.put(0, 0, bytes)
            val bgrFull = keep(Mat())
            Imgproc.cvtColor(rgba, bgrFull, Imgproc.COLOR_RGBA2BGR)
            val scale = min(1.0, EDGE.toDouble() / max(w, h))
            val sw = max(1, (w * scale).roundToInt())
            val sh = max(1, (h * scale).roundToInt())
            val small = if (scale < 1.0) {
                keep(Mat()).also { Imgproc.resize(bgrFull, it, Size(sw.toDouble(), sh.toDouble()), 0.0, 0.0, Imgproc.INTER_AREA) }
            } else {
                bgrFull
            }
            val sx = sw.toFloat() / w
            val sy = sh.toFloat() / h
            val preferSmall = prefer?.let { q -> FloatArray(8) { i -> q[i] * (if (i % 2 == 0) sx else sy) } }
            val quad = find(small, sw, sh, mats, preferSmall) ?: return null
            // Back to the caller's pixels.
            return FloatArray(8) { i -> (quad[i] / (if (i % 2 == 0) sw.toFloat() / w else sh.toFloat() / h)) }
        } finally {
            for (m in mats) m.release()
        }
    }

    private fun find(small: Mat, w: Int, h: Int, mats: MutableList<Mat>, prefer: FloatArray?): FloatArray? {
        fun <T : Mat> keep(m: T): T = m.also { mats.add(it) }
        // Kernels scale with the working size (the live scanner works
        // smaller than a still).
        val k = (max(5, (9.0 * max(w, h) / EDGE).roundToInt())) or 1
        val closeKernel = keep(Imgproc.getStructuringElement(Imgproc.MORPH_RECT, Size(k.toDouble(), k.toDouble())))
        val k3 = keep(Mat.ones(3, 3, CvType.CV_8U))
        val k5 = keep(Mat.ones(5, 5, CvType.CV_8U))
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

        if (candidates.isEmpty()) return null
        // Where the real edges are, a little thickened: a side of the true
        // page runs along them nearly all the way; a side made up by a
        // merge or a shadow does not.
        val near = keep(Mat())
        Imgproc.Canny(blur, near, 10.0, 30.0)
        Core.bitwise_or(near, union, near)
        Imgproc.dilate(near, near, k5)
        val nearBytes = ByteArray(w * h)
        near.get(0, 0, nearBytes)
        val lab = keep(Mat())
        Imgproc.cvtColor(small, lab, Imgproc.COLOR_BGR2Lab)
        Imgproc.GaussianBlur(lab, lab, Size(5.0, 5.0), 0.0)
        val labBytes = ByteArray(w * h * 3)
        lab.get(0, 0, labBytes)
        return DocGeometry.choose(candidates, w, h, nearBytes, labBytes, 3, prefer)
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
