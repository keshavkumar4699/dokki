package dev.dokki.platform_android.imaging

import org.tensorflow.lite.Interpreter
import java.nio.ByteBuffer
import java.nio.ByteOrder

/** Nobody and nothing stands out in the picture: there is no backdrop to paint. */
class NobodyException : Exception("nobody in the picture")

/**
 * The backdrop's two networks (2026-12-28; before that rembg's U²-Net),
 * both on the phone's own processor and without any network connection:
 *
 * - `selfie_segmenter.tflite` finds the person (MediaPipe, Google,
 *   Apache-2.0; 0.25 MB),
 * - `birefnet_lite.tflite` cuts them out (BiRefNet Lite by Peng Zheng and
 *   others, in Studio Ludens' version for 512 × 512, MIT; 48 MB with int8
 *   weights, converted by `tool/models/birefnet.py`).
 *
 * [Cutout] makes one mask of their answers, [CutoutMemory] keeps it. The
 * large network needs about half a gigabyte while it runs. It is opened
 * for one picture and closed at once, so the phone has that back before
 * the user has seen the result.
 *
 * Another processor or runtime can give slightly different floats, which
 * is why `BackgroundOp.deterministic` is false for this method and a
 * version carrying it is never evicted.
 */
internal class CutoutNet(
    /** Bytes the phone can spare right now. */
    private val spare: () -> Long,
) {
    private val memory = CutoutMemory()

    /**
     * The mask of a [w] × [h] picture with the user's [strokes] on it.
     * [checkpoint] throws when the job was cancelled; it is asked before
     * every step that takes long.
     */
    fun mask(
        px: IntArray,
        w: Int,
        h: Int,
        strokes: List<CutoutBrush.Stroke>,
        checkpoint: () -> Unit,
    ): CutoutMemory.Held = memory.of(px, w, h, strokes) { cut(px, w, h, checkpoint) }

    /** The masks show people: they go with the keys. */
    fun forget() = memory.forget()

    private fun cut(px: IntArray, w: Int, h: Int, checkpoint: () -> Unit): CutoutMemory.Held {
        val finder = Network(FINDER, Cutout.FINDER_SIDE, threads = 2)
        var cutter: Network? = null
        try {
            val cut: ((FloatArray) -> FloatArray)? = if (spare() < CUTTER_BYTES) null else { picture ->
                checkpoint()
                val open = cutter ?: Network(CUTTER, Cutout.CUTTER_SIDE, ModelAsset.manyThreads()).also { cutter = it }
                open.run(picture)
            }
            val mask = try {
                Cutout.mask(px, w, h, finder::run, cut)
            } catch (e: Throwable) {
                // Out of memory after all, in the runtime's own words. A
                // rough mask and the brush are better than an error.
                if (e is JobCancelledException || cut == null) throw e
                Cutout.mask(px, w, h, finder::run, null)
            } ?: throw NobodyException()
            return CutoutMemory.Held(mask.bytes(), mask.width, mask.height)
        } finally {
            cutter?.close()
            finder.close()
        }
    }

    /** One network: a square picture in, one value for each of its pixels out. */
    private class Network(name: String, private val side: Int, threads: Int) : AutoCloseable {
        private val interpreter: Interpreter = ModelAsset.open(name, threads)
        private val input = ByteBuffer.allocateDirect(side * side * 3 * 4).order(ByteOrder.nativeOrder())
        private val output = ByteBuffer.allocateDirect(side * side * 4).order(ByteOrder.nativeOrder())

        fun run(picture: FloatArray): FloatArray {
            input.rewind()
            input.asFloatBuffer().put(picture)
            output.rewind()
            interpreter.run(input, output)
            output.rewind()
            return FloatArray(side * side).also { output.asFloatBuffer().get(it) }
        }

        override fun close() = interpreter.close()
    }

    private companion object {
        const val FINDER = "selfie_segmenter.tflite"
        const val CUTTER = "birefnet_lite.tflite"

        /**
         * What the cutter takes while it runs (measured: 455 MB) — less
         * than that to spare and the phone would start closing apps, this
         * one among them.
         */
        const val CUTTER_BYTES = 420L * 1024 * 1024
    }
}
