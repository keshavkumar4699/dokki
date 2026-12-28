package dev.dokki.platform_android.imaging

import org.opencv.core.Core
import org.opencv.core.Mat
import org.opencv.core.Size
import org.opencv.imgproc.Imgproc
import kotlin.math.max
import kotlin.math.roundToInt

/**
 * The live scanner's watch over the page (2026-12-27): every camera frame
 * goes through [frame], which moves the outline with the picture; every
 * now and then one of them is taken aside ([aside]) and searched on
 * another thread ([PageFinder]), and the [answer] comes back a few frames
 * later.
 *
 * One thread calls everything here; only an [Aside] is handed to another.
 */
internal class PageWatch {

    /** A frame set aside for the finder: upright, small, its own copy. */
    class Aside(val id: Long, val bgr: Mat, val prefer: FloatArray?)

    /** The outline to draw, normalised to the upright picture; null for none. */
    class Outline(val points: FloatArray?, val steady: Boolean)

    private val motion = FrameMotion()
    private var tracker = PageTracker(1f, 1f)
    private var width = 0
    private var height = 0
    private var id = 0L

    private val small = Mat()
    private val upright = Mat()
    private val grey = Mat()
    private val half = Mat()

    /** A camera frame in the sensor's orientation, [rotation]° clockwise from upright. */
    fun frame(rgba: Mat, rotation: Int, time: Double): Outline {
        val scale = PageFinder.EDGE.toDouble() / max(rgba.cols(), rgba.rows())
        Imgproc.resize(
            rgba,
            small,
            Size((rgba.cols() * scale).roundToInt().toDouble(), (rgba.rows() * scale).roundToInt().toDouble()),
            0.0,
            0.0,
            Imgproc.INTER_AREA,
        )
        when (((rotation % 360) + 360) % 360) {
            90 -> Core.rotate(small, upright, Core.ROTATE_90_CLOCKWISE)
            180 -> Core.rotate(small, upright, Core.ROTATE_180)
            270 -> Core.rotate(small, upright, Core.ROTATE_90_COUNTERCLOCKWISE)
            else -> small.copyTo(upright)
        }
        if (upright.cols() != width || upright.rows() != height) {
            width = upright.cols()
            height = upright.rows()
            tracker = PageTracker(width.toFloat(), height.toFloat())
            motion.reset()
        }
        Imgproc.cvtColor(upright, grey, Imgproc.COLOR_RGBA2GRAY)
        Imgproc.resize(grey, half, Size((width * FLOW).toDouble(), (height * FLOW).toDouble()), 0.0, 0.0, Imgproc.INTER_AREA)
        id++
        tracker.frame(id, time, motion.step(half, half.cols().toFloat() / width, tracker.shown)?.h)
        return outline()
    }

    /** The last frame, for the finder. Its picture is the finder's to release. */
    fun aside(): Aside {
        val bgr = Mat()
        Imgproc.cvtColor(upright, bgr, Imgproc.COLOR_RGBA2BGR)
        return Aside(id, bgr, tracker.shown)
    }

    /** What the finder saw in the frame [of]. */
    fun answer(of: Long, found: PageChoice.Found?): Outline {
        val page = found?.takeIf { it.isPage }
        tracker.answer(of, page?.quad, page?.let(PageChoice::weight) ?: 0f)
        return outline()
    }

    fun reset() {
        tracker.reset()
        motion.reset()
    }

    /** Gives back OpenCV's memory; the watch is over. */
    fun release() {
        motion.release()
        for (m in listOf(small, upright, grey, half)) m.release()
    }

    private fun outline(): Outline {
        val q = tracker.shown ?: return Outline(null, false)
        return Outline(
            FloatArray(8) { (q[it] / (if (it % 2 == 0) width else height)).coerceIn(0f, 1f) },
            tracker.steady,
        )
    }

    private companion object {
        /** The movement is followed on a copy this much smaller still. */
        const val FLOW = 2f / 3f
    }
}
