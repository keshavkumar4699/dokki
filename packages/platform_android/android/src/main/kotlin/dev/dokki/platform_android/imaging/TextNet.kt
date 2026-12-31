package dev.dokki.platform_android.imaging

import org.tensorflow.lite.Interpreter
import java.nio.ByteBuffer
import java.nio.ByteOrder

/**
 * The two networks that read a paper (2026-12-28): PP-OCRv6 by the
 * PaddleOCR authors (Apache-2.0), converted by `tool/models/text.py`. They
 * run on the phone's own processor and take pictures of any size.
 *
 * Opened for one paper and closed after it: [FINDER] needs up to 170 MB
 * while it runs, [READER] a tenth of that.
 */
internal class TextNet(name: String) : AutoCloseable {

    private val interpreter: Interpreter = ModelAsset.open(name, ModelAsset.manyThreads())
    private var width = 0
    private var height = 0
    private var input = ByteBuffer.allocateDirect(0)

    /** The network's answer to a [w] × [h] picture, [picture] holding three values a pixel. */
    fun run(picture: FloatArray, w: Int, h: Int): FloatArray {
        if (w != width || h != height) {
            interpreter.resizeInput(0, intArrayOf(1, h, w, 3))
            interpreter.allocateTensors()
            input = ByteBuffer.allocateDirect(picture.size * 4).order(ByteOrder.nativeOrder())
            width = w
            height = h
        }
        input.rewind()
        input.asFloatBuffer().put(picture)
        // How large the answer is comes from the picture's size.
        val answer = interpreter.getOutputTensor(0)
        val output = ByteBuffer.allocateDirect(answer.numBytes()).order(ByteOrder.nativeOrder())
        interpreter.run(input, output)
        output.rewind()
        return FloatArray(output.capacity() / 4).also { output.asFloatBuffer().get(it) }
    }

    override fun close() = interpreter.close()

    companion object {
        /** Where the lines are. */
        const val FINDER = "text_lines.tflite"

        /** What a line says. */
        const val READER = "text_signs.tflite"
    }
}
