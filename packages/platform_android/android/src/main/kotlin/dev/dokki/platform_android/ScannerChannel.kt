package dev.dokki.platform_android

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Size
import android.view.Surface
import androidx.camera.core.Camera
import androidx.camera.core.CameraSelector
import androidx.camera.core.CameraState
import androidx.camera.core.ImageAnalysis
import androidx.camera.core.ImageCapture
import androidx.camera.core.ImageCaptureException
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.core.resolutionselector.AspectRatioStrategy
import androidx.camera.core.resolutionselector.ResolutionSelector
import androidx.camera.core.resolutionselector.ResolutionStrategy
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleOwner
import androidx.lifecycle.LifecycleRegistry
import androidx.lifecycle.Observer
import dev.dokki.platform_android.imaging.CvOps
import dev.dokki.platform_android.imaging.DocDetector
import dev.dokki.platform_android.imaging.QuadTracker
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import io.flutter.view.TextureRegistry
import java.io.File
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import kotlin.math.max

/**
 * `dokki/scanner` — dokki's own camera (2026-10-15). A CameraX preview
 * drawn into a Flutter texture, a low-resolution analysis stream that
 * runs the document detector ([DocDetector], OpenCV) on colour frames
 * every ~100 ms, steadies its answers ([QuadTracker]) and sends only the
 * four corners — and whether the page is holding still — to Dart
 * (`dokki/scanner/events`), and a full-resolution still written to
 * `cache/scan_tmp` for the vault to seal at once.
 *
 * Why not the system camera app: the shot would pass through another
 * app, which may keep its own copy in the gallery. Here the frames never
 * leave the process, and the only plaintext file is the one the Dart side
 * seals and deletes the moment it arrives (leftovers are swept on start).
 *
 * All camera calls happen on the main thread; analysis runs on its own.
 */
class ScannerChannel(
    private val context: Context,
    private val textures: TextureRegistry,
) : MethodChannel.MethodCallHandler,
    EventChannel.StreamHandler,
    PluginRegistry.RequestPermissionsResultListener {

    private val main = Handler(Looper.getMainLooper())
    private val mainExecutor = ContextCompat.getMainExecutor(context)
    private val analysisExecutor: ExecutorService = Executors.newSingleThreadExecutor()

    private var activity: Activity? = null
    private var binding: ActivityPluginBinding? = null
    private var events: EventChannel.EventSink? = null

    private var pendingStart: MethodChannel.Result? = null
    private var pendingDetect = false

    private var provider: ProcessCameraProvider? = null
    private var lifecycle: ScannerLifecycle? = null
    private var producer: TextureRegistry.SurfaceProducer? = null
    private var camera: Camera? = null
    private var imageCapture: ImageCapture? = null

    @Volatile private var detecting = false
    @Volatile private var lastDetectAt = 0L

    /** Analysis thread only. */
    private val tracker = QuadTracker()

    /** The last page found, in analysis-frame pixels; analysis thread only. */
    private var lastRaw: FloatArray? = null

    fun attach(binding: ActivityPluginBinding) {
        activity = binding.activity
        this.binding = binding
        binding.addRequestPermissionsResultListener(this)
    }

    fun detach() {
        binding?.removeRequestPermissionsResultListener(this)
        binding = null
        activity = null
        stop()
    }

    fun shutdown() {
        stop()
        analysisExecutor.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> start(call.argument<Boolean>("detect") ?: false, result)
            "capture" -> capture(result)
            "torch" -> {
                camera?.cameraControl?.enableTorch(call.argument<Boolean>("on") ?: false)
                result.success(null)
            }
            "stop" -> {
                stop()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    // ── EventChannel ─────────────────────────────────────────────────────────

    override fun onListen(arguments: Any?, sink: EventChannel.EventSink?) {
        events = sink
    }

    override fun onCancel(arguments: Any?) {
        events = null
    }

    // ── Starting ─────────────────────────────────────────────────────────────

    private fun start(detect: Boolean, result: MethodChannel.Result) {
        val current = activity
        if (current == null) {
            result.error("NO_ACTIVITY", null, null)
            return
        }
        sweepScans()
        if (ContextCompat.checkSelfPermission(context, Manifest.permission.CAMERA) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            bind(detect, result)
            return
        }
        if (pendingStart != null) {
            result.error("BUSY", null, null)
            return
        }
        pendingStart = result
        pendingDetect = detect
        ActivityCompat.requestPermissions(current, arrayOf(Manifest.permission.CAMERA), REQUEST_CODE)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != REQUEST_CODE) return false
        val result = pendingStart ?: return true
        pendingStart = null
        if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
            bind(pendingDetect, result)
        } else {
            result.error("PERMISSION_DENIED", null, null)
        }
        return true
    }

    private fun bind(detect: Boolean, result: MethodChannel.Result) {
        stop()
        val future = ProcessCameraProvider.getInstance(context)
        future.addListener({
            val provider = try {
                future.get()
            } catch (e: Exception) {
                result.error("NO_CAMERA", e.message, null)
                return@addListener
            }
            if (!provider.hasCamera(CameraSelector.DEFAULT_BACK_CAMERA)) {
                result.error("NO_CAMERA", null, null)
                return@addListener
            }
            this.provider = provider
            // One 4:3 field of view for all three streams, so the corners
            // found in an analysis frame land on the preview where they are.
            val fourByThree = AspectRatioStrategy.RATIO_4_3_FALLBACK_AUTO_STRATEGY
            val preview = Preview.Builder()
                .setResolutionSelector(ResolutionSelector.Builder().setAspectRatioStrategy(fourByThree).build())
                .build()
            val producer = textures.createSurfaceProducer()
            this.producer = producer
            preview.setSurfaceProvider(mainExecutor) { request ->
                producer.setSize(request.resolution.width, request.resolution.height)
                request.provideSurface(producer.surface, mainExecutor) { }
            }
            val still = ImageCapture.Builder()
                .setCaptureMode(ImageCapture.CAPTURE_MODE_MAXIMIZE_QUALITY)
                .setResolutionSelector(
                    ResolutionSelector.Builder()
                        .setAspectRatioStrategy(fourByThree)
                        .setResolutionStrategy(ResolutionStrategy.HIGHEST_AVAILABLE_STRATEGY)
                        .build(),
                )
                .setTargetRotation(displayRotation())
                .build()
            imageCapture = still
            val useCases = mutableListOf(preview, still)
            detecting = detect
            if (detect) {
                val analysis = ImageAnalysis.Builder()
                    .setResolutionSelector(
                        ResolutionSelector.Builder()
                            .setAspectRatioStrategy(fourByThree)
                            .setResolutionStrategy(
                                ResolutionStrategy(
                                    Size(640, 480),
                                    ResolutionStrategy.FALLBACK_RULE_CLOSEST_HIGHER_THEN_LOWER,
                                ),
                            )
                            .build(),
                    )
                    .setBackpressureStrategy(ImageAnalysis.STRATEGY_KEEP_ONLY_LATEST)
                    // Colour, not just luma: a white page on a beige table
                    // differs in hue more than in brightness.
                    .setOutputImageFormat(ImageAnalysis.OUTPUT_IMAGE_FORMAT_RGBA_8888)
                    .build()
                analysis.setAnalyzer(analysisExecutor) { image ->
                    try {
                        analyze(image)
                    } finally {
                        image.close()
                    }
                }
                useCases.add(analysis)
            }
            val owner = ScannerLifecycle()
            lifecycle = owner
            try {
                camera = provider.bindToLifecycle(
                    owner,
                    CameraSelector.DEFAULT_BACK_CAMERA,
                    *useCases.toTypedArray(),
                )
            } catch (e: Exception) {
                stop()
                result.error("NO_CAMERA", e.message, null)
                return@addListener
            }
            owner.resume()
            val info = preview.resolutionInfo
            result.success(
                mapOf(
                    "textureId" to producer.id(),
                    "width" to (info?.resolution?.width ?: 1440),
                    "height" to (info?.resolution?.height ?: 1080),
                    "rotation" to (info?.rotationDegrees ?: 90),
                    "handlesRotation" to producer.handlesCropAndRotation(),
                    "hasTorch" to (camera?.cameraInfo?.hasFlashUnit() ?: false),
                ),
            )
        }, mainExecutor)
    }

    /**
     * The detector on the colour analysis frame, its answer steadied by
     * the tracker: the outline Dart draws holds still, and `steady` says
     * when the page has stopped moving long enough to shoot.
     */
    private fun analyze(image: ImageProxy) {
        if (!detecting) return
        val now = SystemClock.uptimeMillis()
        if (now - lastDetectAt < DETECT_EVERY_MS) return
        lastDetectAt = now
        val plane = image.planes[0]
        val buffer = plane.buffer
        val rowStride = plane.rowStride
        val w = image.width
        val h = image.height
        val rgba = ByteArray(w * h * 4)
        for (y in 0 until h) {
            buffer.position(y * rowStride)
            buffer.get(rgba, y * w * 4, w * 4)
        }
        buffer.rewind()
        val raw = if (DocDetector.available()) {
            DocDetector.detectRgba(rgba, w, h, lastRaw)
        } else {
            val argb = IntArray(w * h) { i ->
                (0xFF shl 24) or ((rgba[i * 4].toInt() and 0xFF) shl 16) or
                    ((rgba[i * 4 + 1].toInt() and 0xFF) shl 8) or (rgba[i * 4 + 2].toInt() and 0xFF)
            }
            CvOps.detectDocumentQuad(argb, w, h)?.corners
        }
        val rotation = image.imageInfo.rotationDegrees
        val shown = tracker.update(raw?.let { upright(it, w, h, rotation).map(Double::toFloat).toFloatArray() })
        // The page being held keeps its head start in the next frame.
        lastRaw = if (shown == null) null else raw ?: lastRaw
        val payload: Map<String, Any?> = if (shown == null) {
            mapOf("type" to "quad", "found" to false, "steady" to false)
        } else {
            mapOf(
                "type" to "quad",
                "found" to true,
                "points" to shown.map(Float::toDouble),
                "steady" to tracker.steady,
            )
        }
        main.post { events?.success(payload) }
    }

    // ── Capturing ────────────────────────────────────────────────────────────

    private fun capture(result: MethodChannel.Result) {
        val still = imageCapture
        if (still == null) {
            result.error("NOT_STARTED", null, null)
            return
        }
        val dir = File(context.cacheDir, SCAN_DIR).apply { mkdirs() }
        val file = File(dir, "scan_${SystemClock.elapsedRealtimeNanos()}.jpg")
        still.targetRotation = displayRotation()
        still.takePicture(
            ImageCapture.OutputFileOptions.Builder(file).build(),
            mainExecutor,
            object : ImageCapture.OnImageSavedCallback {
                override fun onImageSaved(output: ImageCapture.OutputFileResults) {
                    result.success(file.absolutePath)
                }

                override fun onError(exception: ImageCaptureException) {
                    file.delete()
                    result.error("CAPTURE_FAILED", exception.message, null)
                }
            },
        )
    }

    private fun stop() {
        detecting = false
        if (!analysisExecutor.isShutdown) {
            analysisExecutor.execute {
                tracker.reset()
                lastRaw = null
            }
        }
        val closing = camera
        val surface = producer
        producer = null
        provider?.unbindAll()
        lifecycle?.destroy()
        lifecycle = null
        camera = null
        imageCapture = null
        if (surface != null) releaseWhenClosed(closing, surface)
    }

    /**
     * The preview's surface goes only once the camera has closed (or after
     * two seconds): a camera still draining its last frames into an
     * abandoned surface makes some drivers — the emulator's, at least —
     * abort.
     */
    private fun releaseWhenClosed(closing: Camera?, surface: TextureRegistry.SurfaceProducer) {
        val state = closing?.cameraInfo?.cameraState
        if (state == null) {
            surface.release()
            return
        }
        var released = false
        lateinit var observer: Observer<CameraState>
        val release = {
            if (!released) {
                released = true
                state.removeObserver(observer)
                surface.release()
            }
        }
        observer = Observer { s -> if (s.type == CameraState.Type.CLOSED) release() }
        state.observeForever(observer)
        main.postDelayed({ release() }, 2000)
    }

    /** Shots the Dart side never sealed (the app died in between). */
    private fun sweepScans() {
        File(context.cacheDir, SCAN_DIR).listFiles()?.forEach { it.delete() }
    }

    @Suppress("DEPRECATION")
    private fun displayRotation(): Int =
        activity?.windowManager?.defaultDisplay?.rotation ?: Surface.ROTATION_0

    companion object {
        const val SCAN_DIR = "scan_tmp"
        private const val REQUEST_CODE = 0xD0C2
        private const val DETECT_EVERY_MS = 100L

        /**
         * Corners found in a sensor-oriented frame of [w] × [h], turned
         * [rotation] degrees clockwise into the upright preview, as
         * normalised `x0, y0, … x3, y3`.
         */
        fun upright(corners: FloatArray, w: Int, h: Int, rotation: Int): List<Double> {
            val out = ArrayList<Double>(8)
            for (i in 0 until 4) {
                val x = (corners[i * 2].toDouble() / w).coerceIn(0.0, 1.0)
                val y = (corners[i * 2 + 1].toDouble() / h).coerceIn(0.0, 1.0)
                val (ux, uy) = when (((rotation % 360) + 360) % 360) {
                    90 -> (1 - y) to x
                    180 -> (1 - x) to (1 - y)
                    270 -> y to (1 - x)
                    else -> x to y
                }
                out.add(ux)
                out.add(uy)
            }
            return out
        }
    }
}

/** A lifecycle the scanner owns: resumed while the camera should run. */
private class ScannerLifecycle : LifecycleOwner {
    private val registry = LifecycleRegistry(this)

    override val lifecycle: Lifecycle
        get() = registry

    fun resume() {
        registry.currentState = Lifecycle.State.RESUMED
    }

    fun destroy() {
        if (registry.currentState != Lifecycle.State.INITIALIZED) {
            registry.currentState = Lifecycle.State.DESTROYED
        }
    }
}
