package dev.dokki.platform_android.imaging

import android.content.res.AssetManager
import android.graphics.Bitmap
import org.tensorflow.lite.Interpreter
import java.nio.ByteBuffer
import java.nio.ByteOrder

/**
 * The person matte behind `BackgroundMethod.segment` (§5.3).
 *
 * The MediaPipe selfie segmentation model (`selfie_segmenter.tflite`,
 * bundled as an asset) run on LiteRT, the open-source TensorFlow Lite
 * runtime. It answers the one question the flood fill could not — which
 * pixels are the *subject* — regardless of how busy the room behind them is.
 *
 * Why not ML Kit, which wraps the very same network
 * (`selfiesegmentation_mlkit-256x256-2021_01_19-v1215`, per the model's own
 * metadata)? ML Kit reports device, app and per-install diagnostics to Google
 * with no opt-out, which breaks the vault's promise that nothing leaves the
 * phone unless sync is on. LiteRT has no telemetry dependency at all, and its
 * runtime is about 4 MiB smaller.
 *
 * A learned matte is not arithmetic: the same input can give slightly
 * different floats on another CPU or runtime build, which is why
 * `BackgroundOp.deterministic` is false for this method and a version
 * carrying it is never evicted (see `VersionRetentionPolicy`).
 */
internal object SelfieMatte {

    /** Foreground confidences in [0,1], row-major, [width] × [height]. */
    internal class Matte(val values: FloatArray, val width: Int, val height: Int)

    const val MODEL_ASSET = "selfie_segmenter.tflite"

    /** The model's square input and output edge (from its tensor shapes). */
    const val SIDE = 256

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
     * model's own resolution; the compositor samples it up to the image.
     *
     * Blocking, and deliberately so: imaging ops already run on the plugin's
     * single worker thread, and the op pipeline is a straight line of bitmap
     * transforms. The image is stretched to the square input rather than
     * letterboxed — the mask is stretched back the same way, which is how
     * MediaPipe feeds this model too.
     */
    @Synchronized
    fun mask(bitmap: Bitmap): Matte {
        val model = interpreter ?: open().also { interpreter = it }
        val scaled = Bitmap.createScaledBitmap(bitmap, SIDE, SIDE, true)
        val pixels = IntArray(SIDE * SIDE)
        scaled.getPixels(pixels, 0, SIDE, 0, 0, SIDE, SIDE)
        if (scaled !== bitmap) scaled.recycle()

        val input = ByteBuffer.allocateDirect(SIDE * SIDE * 3 * 4).order(ByteOrder.nativeOrder())
        input.asFloatBuffer().put(CvOps.toUnitRgb(pixels))
        val output = ByteBuffer.allocateDirect(SIDE * SIDE * 4).order(ByteOrder.nativeOrder())
        model.run(input, output)

        val values = FloatArray(SIDE * SIDE)
        output.rewind()
        output.asFloatBuffer().get(values)
        return Matte(values, SIDE, SIDE)
    }

    private fun open(): Interpreter {
        val manager = assets ?: error("SelfieMatte.install was not called")
        val bytes = manager.open(MODEL_ASSET).use { it.readBytes() }
        // The interpreter needs a direct buffer that outlives it; this one is
        // owned by the cached interpreter for the life of the process.
        val buffer = ByteBuffer.allocateDirect(bytes.size).order(ByteOrder.nativeOrder())
        buffer.put(bytes).rewind()
        return Interpreter(buffer, Interpreter.Options().setNumThreads(2))
    }
}
