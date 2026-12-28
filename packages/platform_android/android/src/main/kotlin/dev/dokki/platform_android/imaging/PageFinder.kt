package dev.dokki.platform_android.imaging

import org.opencv.core.CvType
import org.opencv.core.Mat
import org.opencv.core.Size
import org.opencv.imgproc.Imgproc
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/**
 * One look at one picture: where is the page? (2026-12-27)
 *
 * [DocDetector] offers every four-sided outline the picture's edges
 * allow, [PageNet] says roughly where a page is, [PageChoice] decides.
 * The live scanner asks a few times a second about a small copy
 * ([look]); a still is asked once, and then again up close, so the cut
 * runs along the paper's edge and not near it ([inStill]).
 */
internal object PageFinder {

    /** The long edge of the copy the page is searched in, px. */
    const val EDGE = 480

    /** The long edge of the copy a still's corners are placed in, px. */
    private const val FINE_EDGE = 1600

    /** How far the page may have moved between the outline and the shot. */
    private const val SINCE_SHOT = 0.04f

    /**
     * The page in an upright BGR picture (its long edge [EDGE]), or the
     * best guess with `isPage` false. [prefer] is where it was a moment
     * ago. [eyes] is the network; the tests bring their own.
     */
    fun look(
        bgr: Mat,
        prefer: FloatArray?,
        nearby: Float = PageChoice.NEARBY,
        eyes: (Mat) -> List<PageChoice.Hint> = PageNet::looks,
    ): PageChoice.Found? {
        val outlines = DocDetector.outlines(bgr)
        return PageChoice.choose(PageEdges(lab(bgr), bgr.cols(), bgr.rows()), outlines, eyes(bgr), prefer, nearby)
    }

    /**
     * The page's corners in a still of [w] × [h] pixels (TL, TR, BR, BL),
     * or null when there is no page to be sure of. [held] is the outline
     * the scanner was holding when the shot was taken, in the still's
     * pixels.
     */
    fun inStill(argb: IntArray, w: Int, h: Int, held: FloatArray? = null): FloatArray? {
        if (w < 32 || h < 32) return null
        if (!DocDetector.available()) return CvOps.detectDocumentQuad(argb, w, h)?.corners
        val whole = bgr(argb, w, h)
        try {
            return inStill(whole, held)
        } finally {
            whole.release()
        }
    }

    fun inStill(whole: Mat, held: FloatArray?, eyes: (Mat) -> List<PageChoice.Hint> = PageNet::looks): FloatArray? {
        val w = whole.cols()
        val h = whole.rows()
        val small = fitted(whole, EDGE)
        val fine = fitted(whole, FINE_EDGE)
        try {
            val toSmall = small.cols().toFloat() / w
            val before = held?.let { q -> FloatArray(8) { q[it] * toSmall } }
            val found = look(small, before, SINCE_SHOT, eyes) ?: return null
            // What the scanner traced for a second or more and what the
            // still shows agree: that is the page, however faint.
            val same = before != null &&
                PageEdges.worstMove(found.quad, before) < hypot(small.cols().toFloat(), small.rows().toFloat()) * 0.06f
            if (!found.isPage && !same) return null
            val up = fine.cols().toFloat() / small.cols()
            val rough = FloatArray(8) { found.quad[it] * up }
            val exact = if (up > 1.2f) closer(fine, rough) else rough
            val back = w.toFloat() / fine.cols()
            return FloatArray(8) { exact[it] * back }
        } finally {
            small.release()
            fine.release()
        }
    }

    /** [rough] moved onto the page's true sides, a few pixels away. */
    private fun closer(fine: Mat, rough: FloatArray): FloatArray {
        val edges = PageEdges(lab(fine), fine.cols(), fine.rows())
        val reach = (hypot(fine.cols().toFloat(), fine.rows().toFloat()) * 0.008f).roundToInt().coerceAtLeast(4)
        val best = edges.settle(rough, reach).firstOrNull() ?: return rough
        // Never on the word of one doubtful line.
        return if (edges.evidence(best) >= edges.evidence(rough)) best else rough
    }

    /** Blurred Lab bytes, what [PageEdges] reads. */
    fun lab(bgr: Mat): ByteArray {
        val lab = Mat()
        try {
            Imgproc.cvtColor(bgr, lab, Imgproc.COLOR_BGR2Lab)
            Imgproc.GaussianBlur(lab, lab, Size(5.0, 5.0), 0.0)
            return ByteArray(bgr.cols() * bgr.rows() * 3).also { lab.get(0, 0, it) }
        } finally {
            lab.release()
        }
    }

    private fun fitted(bgr: Mat, edge: Int): Mat {
        val scale = min(1.0, edge.toDouble() / max(bgr.cols(), bgr.rows()))
        val out = Mat()
        if (scale == 1.0) {
            bgr.copyTo(out)
        } else {
            Imgproc.resize(
                bgr,
                out,
                Size((bgr.cols() * scale).roundToInt().toDouble(), (bgr.rows() * scale).roundToInt().toDouble()),
                0.0,
                0.0,
                Imgproc.INTER_AREA,
            )
        }
        return out
    }

    private fun bgr(argb: IntArray, w: Int, h: Int): Mat {
        val bytes = ByteArray(w * h * 3)
        for (i in 0 until w * h) {
            val c = argb[i]
            bytes[i * 3] = c.toByte()
            bytes[i * 3 + 1] = (c shr 8).toByte()
            bytes[i * 3 + 2] = (c shr 16).toByte()
        }
        return Mat(h, w, CvType.CV_8UC3).also { it.put(0, 0, bytes) }
    }
}
