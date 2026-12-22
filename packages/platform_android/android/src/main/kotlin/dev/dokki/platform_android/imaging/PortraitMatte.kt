package dev.dokki.platform_android.imaging

import android.content.res.AssetManager
import android.graphics.Bitmap
import org.tensorflow.lite.Interpreter
import java.io.FileInputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.channels.FileChannel
import kotlin.math.max

/**
 * The person matte behind `BackgroundMethod.segment` (§5.3): rembg's
 * `u2net_human_seg` — U²-Net trained on people — converted from rembg's
 * own ONNX release (md5 `c09ddc2e0104f800e3e1bb4652583d1f`) to a LiteRT
 * model with int8 weights (dynamic-range quantisation, 44 MB). Checked
 * against rembg's ONNX pipeline before shipping: mask IoU ≥ 0.998.
 *
 * It answers the question a border fill cannot — which pixels are the
 * *person* — however busy the room behind them is, and runs entirely on
 * the phone: no ML Kit (which reports diagnostics to Google), no network.
 * Pre- and post-processing are rembg's, in [CvOps.u2netInput] and
 * [CvOps.minMaxNormalize]; the edge is then refined against the photo
 * ([CvOps.refinedBackgroundAlpha]), the job rembg's alpha matting does.
 *
 * A learned matte is not arithmetic: another CPU or runtime build can give
 * slightly different floats, which is why `BackgroundOp.deterministic` is
 * false for this method and a version carrying it is never evicted.
 */
internal object PortraitMatte {

    /** Foreground confidences in [0,1], row-major, [width] × [height]. */
    internal class Matte(val values: FloatArray, val width: Int, val height: Int)

    const val MODEL_ASSET = "u2net_human_seg.tflite"

    /** The model's square input and output edge. */
    const val SIDE = 320

    @Volatile
    private var assets: AssetManager? = null

    /** Built on first use and kept: loading costs more than inference. */
    private var interpreter: Interpreter? = null

    /** Called once when the imaging channel attaches. */
    fun install(assets: AssetManager) {
        this.assets = assets
    }

    /**
     * Runs the model on [bitmap] and returns its foreground mask at the
     * model's own resolution. Blocking: imaging ops already run on the
     * plugin's single worker thread. The photo is stretched to the square
     * input, as rembg does, and the mask is stretched back the same way.
     */
    @Synchronized
    fun mask(bitmap: Bitmap): Matte {
        val model = interpreter ?: open().also { interpreter = it }
        val scaled = downscale(bitmap)
        val pixels = IntArray(SIDE * SIDE)
        scaled.getPixels(pixels, 0, SIDE, 0, 0, SIDE, SIDE)
        if (scaled !== bitmap) scaled.recycle()

        val input = ByteBuffer.allocateDirect(SIDE * SIDE * 3 * 4).order(ByteOrder.nativeOrder())
        input.asFloatBuffer().put(CvOps.u2netInput(pixels))
        val output = ByteBuffer.allocateDirect(SIDE * SIDE * 4).order(ByteOrder.nativeOrder())
        model.run(input, output)

        val values = FloatArray(SIDE * SIDE)
        output.rewind()
        output.asFloatBuffer().get(values)
        CvOps.minMaxNormalize(values)
        return Matte(values, SIDE, SIDE)
    }

    /**
     * To the model's square in halving steps: a single bilinear jump from
     * a 3500 px photo would sample a few pixels in a hundred and alias
     * the very edges the matte is about.
     */
    private fun downscale(bitmap: Bitmap): Bitmap {
        var current = bitmap
        while (max(current.width, current.height) > SIDE * 2) {
            val next = Bitmap.createScaledBitmap(
                current,
                max(SIDE, current.width / 2),
                max(SIDE, current.height / 2),
                true,
            )
            if (current !== bitmap) current.recycle()
            current = next
        }
        val square = Bitmap.createScaledBitmap(current, SIDE, SIDE, true)
        if (current !== bitmap && current !== square) current.recycle()
        return square
    }

    private fun open(): Interpreter {
        val manager = assets ?: error("PortraitMatte.install was not called")
        val threads = Runtime.getRuntime().availableProcessors().coerceIn(2, 4)
        return Interpreter(load(manager), Interpreter.Options().setNumThreads(threads))
    }

    /**
     * Memory-mapped straight from the APK when the asset is stored
     * uncompressed (the app packages `.tflite` that way), so 44 MB of
     * weights never pass through the Java heap; read into a direct buffer
     * otherwise.
     */
    private fun load(manager: AssetManager): ByteBuffer = try {
        manager.openFd(MODEL_ASSET).use { fd ->
            FileInputStream(fd.fileDescriptor).channel.use { channel ->
                channel.map(FileChannel.MapMode.READ_ONLY, fd.startOffset, fd.declaredLength)
            }
        }
    } catch (_: java.io.IOException) {
        val bytes = manager.open(MODEL_ASSET).use { it.readBytes() }
        ByteBuffer.allocateDirect(bytes.size).order(ByteOrder.nativeOrder()).put(bytes).also { it.rewind() }
    }
}
