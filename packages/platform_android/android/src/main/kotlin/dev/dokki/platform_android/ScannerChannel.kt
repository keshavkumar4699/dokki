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
import androidx.camera.core.UseCase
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
import dev.dokki.platform_android.imaging.DocDetector
import dev.dokki.platform_android.imaging.ModelAsset
import dev.dokki.platform_android.imaging.PageChoice
import dev.dokki.platform_android.imaging.PageFinder
import dev.dokki.platform_android.imaging.PageWatch
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import io.flutter.view.TextureRegistry
import org.opencv.core.CvType
import org.opencv.core.Mat
import java.io.File
import java.util.concurrent.ConcurrentLinkedQueue
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.RejectedExecutionException
import java.util.concurrent.atomic.AtomicBoolean

/**
 * `dokki/scanner` — dokki's own camera (2026-10-15). A CameraX preview
 * drawn into a Flutter texture, a low-resolution analysis stream in which
 * the page is watched ([PageWatch]) — its four corners, and whether it is
 * holding still, go to Dart with every frame (`dokki/scanner/events`) —
 * and a full-resolution still written to `cache/scan_tmp` for the vault to
 * seal at once.
 *
 * Why not the system camera app: the shot would pass through another
 * app, which may keep its own copy in the gallery. Here the frames never
 * leave the process, and the only plaintext file is the one the Dart side
 * seals and deletes the moment it arrives (leftovers are swept on start).
 *
 * All camera calls happen on the main thread. Every analysis frame moves
 * the outline on one thread of its own; now and then one is searched for
 * the page on another ([PageFinder]), which takes several frames' time
 * and never holds up the outline.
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
    private val finderExecutor: ExecutorService = Executors.newSingleThreadExecutor()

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

    /** The page is being traced; off while something else is shot. */
    @Volatile private var detecting = false

    /** Analysis thread only: the outline, and which run of the camera it belongs to. */
    private var watch: PageWatch? = null
    private var round = 0

    /** Something is drawn right now, as far as Dart knows; analysis thread only. */
    private var drawn = false

    /** What the finder saw in a frame, waiting for the analysis thread. */
    private class Answer(val round: Int, val frame: Long, val found: PageChoice.Found?)

    private val answers = ConcurrentLinkedQueue<Answer>()
    private val searching = AtomicBoolean(false)

    init {
        ModelAsset.install(context.assets)
    }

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
        finderExecutor.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> start(call.argument<Boolean>("detect") ?: false, result)
            "capture" -> capture(result)
            "torch" -> {
                camera?.cameraControl?.enableTorch(call.argument<Boolean>("on") ?: false)
                result.success(null)
            }
            "trace" -> {
                trace(call.argument<Boolean>("on") ?: false)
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
            detecting = detect
            // Bound even while a photo is shot: switching to a document
            // then only has to say so ([trace]).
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
            val owner = ScannerLifecycle()
            lifecycle = owner
            val bound = bindAll(provider, owner, preview, still, analysis) ?: bindAll(provider, owner, preview, still)
            if (bound == null) {
                stop()
                result.error("NO_CAMERA", null, null)
                return@addListener
            }
            camera = bound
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

    /** Null when this phone's camera cannot run these streams together. */
    private fun bindAll(provider: ProcessCameraProvider, owner: LifecycleOwner, vararg streams: UseCase): Camera? = try {
        provider.bindToLifecycle(owner, CameraSelector.DEFAULT_BACK_CAMERA, *streams)
    } catch (_: IllegalArgumentException) {
        provider.unbindAll()
        null
    } catch (_: IllegalStateException) {
        provider.unbindAll()
        null
    }

    /**
     * One camera frame: the outline moves with the picture, answers the
     * finder has ready are taken in, and if it is idle this frame is its
     * next question.
     */
    private fun analyze(image: ImageProxy) {
        if (!detecting || !DocDetector.available()) return
        val plane = image.planes[0]
        // A view of the camera's own buffer: nothing is copied at full size.
        val frame = Mat(image.height, image.width, CvType.CV_8UC4, plane.buffer, plane.rowStride.toLong())
        try {
            val page = watch ?: PageWatch().also { watch = it }
            var outline = page.frame(frame, image.imageInfo.rotationDegrees, image.imageInfo.timestamp * 1e-9)
            while (true) {
                val answer = answers.poll() ?: break
                if (answer.round == round) outline = page.answer(answer.frame, answer.found)
            }
            if (searching.compareAndSet(false, true)) search(page.aside(), round)
            send(outline)
        } catch (_: RuntimeException) {
            // OpenCV refused a frame: the next one is a fresh start.
            endWatch()
        } finally {
            frame.release()
        }
    }

    private fun search(aside: PageWatch.Aside, round: Int) {
        try {
            finderExecutor.execute {
                try {
                    answers.add(Answer(round, aside.id, PageFinder.look(aside.bgr, aside.prefer)))
                } catch (_: RuntimeException) {
                    // One frame without an answer; the outline holds on.
                } finally {
                    aside.bgr.release()
                    searching.set(false)
                }
            }
        } catch (_: RejectedExecutionException) {
            aside.bgr.release()
            searching.set(false)
        }
    }

    private fun send(outline: PageWatch.Outline) {
        val points = outline.points
        // "Still nothing" is said once, not thirty times a second.
        if (points == null && !drawn) return
        drawn = points != null
        val payload: Map<String, Any?> = if (points == null) {
            mapOf("type" to "quad", "found" to false, "steady" to false)
        } else {
            mapOf(
                "type" to "quad",
                "found" to true,
                "points" to points.map(Float::toDouble),
                "steady" to outline.steady,
            )
        }
        main.post { events?.success(payload) }
    }

    /** Tracing on or off without touching the camera. */
    private fun trace(on: Boolean) {
        if (detecting == on) return
        detecting = on
        forget()
    }

    /** The outline and all that was seen go; the next frame starts anew. */
    private fun forget() {
        if (!analysisExecutor.isShutdown) analysisExecutor.execute { endWatch() }
    }

    private fun endWatch() {
        watch?.release()
        watch = null
        round++
        send(PageWatch.Outline(null, false))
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
        forget()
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
