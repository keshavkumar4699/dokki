package dev.dokki.platform_android.imaging

import org.opencv.core.Core
import org.opencv.core.CvType
import org.opencv.core.Mat
import org.opencv.core.Size
import org.opencv.imgproc.Imgproc
import org.tensorflow.lite.Interpreter
import java.nio.ByteBuffer
import java.nio.ByteOrder
import kotlin.math.exp
import kotlin.math.max
import kotlin.math.min

/**
 * The page-corner network (2026-12-27): DocCornerNet "lean" from the
 * scanic-ml project (MIT), converted to LiteRT — 1.8 MB, 224 × 224 in,
 * four corners and one "is there a page at all" out. A few milliseconds a
 * look.
 *
 * It knows what a page *is*, where edges only know what a line is; but it
 * is a few per cent off and unsure of dark covers. [PageChoice] weighs it
 * against the edges.
 */
internal object PageNet {

    const val MODEL_ASSET = "doc_corners.tflite"
    private const val SIDE = 224
    private val MEAN = floatArrayOf(0.485f, 0.456f, 0.406f)
    private val STD = floatArrayOf(0.229f, 0.224f, 0.225f)

    private var interpreter: Interpreter? = null

    /** Loading failed once: not tried again at every frame. */
    private var broken = false
    private val input = ByteBuffer.allocateDirect(SIDE * SIDE * 3 * 4).order(ByteOrder.nativeOrder())
    private val corners = ByteBuffer.allocateDirect(8 * 4).order(ByteOrder.nativeOrder())
    private val sure = ByteBuffer.allocateDirect(4).order(ByteOrder.nativeOrder())
    private val pixels = ByteArray(SIDE * SIDE * 3)

    /**
     * Three looks at an upright BGR picture: all of it, then twice closer,
     * round the page the first look saw. Empty where the network cannot
     * run; the edges then decide alone.
     */
    @Synchronized
    fun looks(bgr: Mat): List<PageChoice.Hint> {
        if (broken) return emptyList()
        return try {
            val first = look(bgr, 0f, 0f, bgr.cols().toFloat(), bgr.rows().toFloat())
            listOf(first, look(bgr, first.quad, 0.25f), look(bgr, first.quad, 0.15f))
        } catch (_: Throwable) {
            broken = true
            emptyList()
        }
    }

    private fun look(bgr: Mat, q: FloatArray, margin: Float): PageChoice.Hint {
        val x0 = min(min(q[0], q[2]), min(q[4], q[6]))
        val x1 = max(max(q[0], q[2]), max(q[4], q[6]))
        val y0 = min(min(q[1], q[3]), min(q[5], q[7]))
        val y1 = max(max(q[1], q[3]), max(q[5], q[7]))
        val m = margin * max(x1 - x0, (y1 - y0) * 0.75f)
        return look(bgr, x0 - m, y0 - m, x1 + m, y1 + m)
    }

    /** One look at a window of the picture; beyond the rim its last pixels go on. */
    private fun look(bgr: Mat, x0: Float, y0: Float, x1: Float, y1: Float): PageChoice.Hint {
        val w = max(8f, x1 - x0)
        val h = max(8f, y1 - y0)
        val shift = Mat(2, 3, CvType.CV_64F)
        val window = Mat()
        val small = Mat()
        try {
            val whole = x0 == 0f && y0 == 0f && w == bgr.cols().toFloat() && h == bgr.rows().toFloat()
            if (!whole) {
                shift.put(0, 0, 1.0, 0.0, -x0.toDouble(), 0.0, 1.0, -y0.toDouble())
                Imgproc.warpAffine(bgr, window, shift, Size(w.toInt().toDouble(), h.toInt().toDouble()), Imgproc.INTER_LINEAR, Core.BORDER_REPLICATE)
            }
            val from = if (whole) bgr else window
            val shrinks = from.cols() > SIDE && from.rows() > SIDE
            Imgproc.resize(from, small, Size(SIDE.toDouble(), SIDE.toDouble()), 0.0, 0.0, if (shrinks) Imgproc.INTER_AREA else Imgproc.INTER_LINEAR)
            small.get(0, 0, pixels)
            input.rewind()
            for (i in 0 until SIDE * SIDE) {
                // BGR in the picture, RGB for the network.
                for (c in 0 until 3) {
                    val v = (pixels[i * 3 + 2 - c].toInt() and 0xFF) / 255f
                    input.putFloat((v - MEAN[c]) / STD[c])
                }
            }
            input.rewind()
            corners.rewind()
            sure.rewind()
            val net = interpreter ?: ModelAsset.open(MODEL_ASSET, 2).also { interpreter = it }
            val out = HashMap<Int, Any>()
            for (i in 0 until net.outputTensorCount) {
                out[i] = if (net.getOutputTensor(i).numElements() == 8) corners else sure
            }
            net.runForMultipleInputsOutputs(arrayOf<Any>(input), out)
            corners.rewind()
            sure.rewind()
            val quad = FloatArray(8) { corners.float * (if (it % 2 == 0) w else h) + (if (it % 2 == 0) x0 else y0) }
            return PageChoice.Hint(quad, 1f / (1f + exp(-sure.float)))
        } finally {
            shift.release()
            window.release()
            small.release()
        }
    }
}
