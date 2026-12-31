package dev.dokki.platform_android.imaging

import android.content.res.AssetManager
import org.tensorflow.lite.Interpreter
import java.io.FileInputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.channels.FileChannel

/**
 * The networks dokki ships in its APK (assets, `.tflite`) and how they are
 * opened (2026-12-27). All of them run on the phone's own processor
 * through LiteRT; none of them can reach a network.
 */
internal object ModelAsset {

    @Volatile
    private var assets: AssetManager? = null

    /** Called when a channel that needs a network attaches. */
    fun install(assets: AssetManager) {
        this.assets = assets
    }

    fun open(name: String, threads: Int): Interpreter {
        val manager = assets ?: error("ModelAsset.install was not called")
        return Interpreter(load(manager, name), Interpreter.Options().setNumThreads(threads))
    }

    /**
     * Memory-mapped straight from the APK when the asset is stored
     * uncompressed (the app packages `.tflite` that way), so tens of
     * megabytes of weights never pass through the Java heap; read into a
     * direct buffer otherwise.
     */
    private fun load(manager: AssetManager, name: String): ByteBuffer = try {
        manager.openFd(name).use { fd ->
            FileInputStream(fd.fileDescriptor).channel.use { channel ->
                channel.map(FileChannel.MapMode.READ_ONLY, fd.startOffset, fd.declaredLength)
            }
        }
    } catch (_: java.io.IOException) {
        val bytes = manager.open(name).use { it.readBytes() }
        ByteBuffer.allocateDirect(bytes.size).order(ByteOrder.nativeOrder()).put(bytes).also { it.rewind() }
    }

    /** Threads for a heavy network: the big cores, not all of them. */
    fun manyThreads(): Int = Runtime.getRuntime().availableProcessors().coerceIn(2, 4)
}
