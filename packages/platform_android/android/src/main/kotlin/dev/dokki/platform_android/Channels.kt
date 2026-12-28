package dev.dokki.platform_android

import android.app.ActivityManager
import android.content.Context
import android.graphics.Bitmap
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.util.Base64
import dev.dokki.platform_android.crypto.EnvelopeFormatException
import dev.dokki.platform_android.crypto.EnvelopePurposeMismatch
import dev.dokki.platform_android.crypto.Primitives
import dev.dokki.platform_android.crypto.TagVerificationFailed
import dev.dokki.platform_android.imaging.DecodeTooLargeException
import dev.dokki.platform_android.imaging.JobCancelledException
import dev.dokki.platform_android.imaging.ModelAsset
import dev.dokki.platform_android.imaging.NativeImaging
import dev.dokki.platform_android.imaging.NobodyException
import dev.dokki.platform_android.imaging.Patch
import dev.dokki.platform_android.imaging.UndecodableImageException
import dev.dokki.platform_android.imaging.UnsupportedOpException
import dev.dokki.platform_android.intake.IntakeChannel
import dev.dokki.platform_android.keystore.AuthFailedException
import dev.dokki.platform_android.keystore.KeyInvalidatedException
import dev.dokki.platform_android.keystore.KeySession
import dev.dokki.platform_android.keystore.KeystoreKek
import dev.dokki.platform_android.keystore.LockedException
import dev.dokki.platform_android.keystore.MasterKeyWrap
import dev.dokki.platform_android.keystore.NoActivityException
import dev.dokki.platform_android.keystore.NoDeviceLockException
import dev.dokki.platform_android.keystore.UserAuthGate
import dev.dokki.platform_android.keystore.UserCancelledException
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Runs channel handlers off the main thread (Argon2 takes seconds, AES on
 * 256 KiB chunks is not free) and answers on it, translating exceptions to
 * the stable error codes the Dart `guardChannel` understands (§12.6).
 * Kotlin never sends a human-readable message.
 */
abstract class WorkerChannel : MethodChannel.MethodCallHandler {
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    abstract fun handle(call: MethodCall): Any?

    /**
     * Methods answered on the platform thread instead of queued behind
     * the worker — for things that must reach a running job, like a
     * cancellation. They must be trivial and thread-safe.
     */
    protected open val immediateMethods: Set<String> = emptySet()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method in immediateMethods) {
            runCatching { handle(call) }.fold(
                onSuccess = { result.success(it) },
                onFailure = { e -> result.error(codeFor(e), null, null) },
            )
            return
        }
        onWorker(result) { handle(call) }
    }

    /** Runs [job] on the worker, or another [thread], and answers [result] with what comes of it. */
    protected fun onWorker(
        result: MethodChannel.Result,
        thread: ExecutorService = worker,
        job: () -> Any?,
    ) = thread.execute {
        val outcome = runCatching(job)
        main.post {
            outcome.fold(
                onSuccess = { result.success(it) },
                onFailure = { e ->
                    if (e is NotImplementedError) result.notImplemented()
                    else result.error(codeFor(e), null, null)
                },
            )
        }
    }

    protected open fun codeFor(e: Throwable): String = when (e) {
        is TagVerificationFailed -> "TAG_VERIFICATION_FAILED"
        is AuthFailedException -> "AUTH_FAILED"
        is KeyInvalidatedException -> "KEY_INVALIDATED"
        is NoDeviceLockException -> "NO_DEVICE_LOCK"
        is UserCancelledException, is NoActivityException -> "USER_CANCELLED"
        is LockedException -> "LOCKED"
        is EnvelopeFormatException, is EnvelopePurposeMismatch -> "ENVELOPE_FORMAT"
        is UndecodableImageException -> "UNSUPPORTED_FORMAT"
        is DecodeTooLargeException -> "DECODE_TOO_LARGE"
        is UnsupportedOpException -> "UNSUPPORTED_OP"
        is JobCancelledException -> "CANCELLED"
        is NobodyException -> "NOBODY"
        is OutOfMemoryError -> "OUT_OF_MEMORY"
        is java.io.IOException -> "STORAGE_IO"
        else -> "NATIVE_${e::class.java.simpleName.uppercase()}"
    }

    open fun shutdown() {
        worker.shutdownNow()
    }

    protected fun MethodCall.bytes(key: String): ByteArray = Base64.decode(argument<String>(key)!!, Base64.NO_WRAP)
    protected fun MethodCall.string(key: String): String = argument<String>(key)!!
    protected fun MethodCall.int(key: String): Int = argument<Int>(key)!!
    protected fun ByteArray.b64(): String = Base64.encodeToString(this, Base64.NO_WRAP)
}

/** `dokki/vault_keymanager` — see the Dart `NativeKeyManagerBridge` for the protocol. */
class KeyManagerChannel(
    private val session: KeySession,
    private val keystore: KeystoreKek,
    private val gate: UserAuthGate,
) : WorkerChannel() {
    private val wrap = MasterKeyWrap(keystore)

    override fun handle(call: MethodCall): Any? = when (call.method) {
        // A process Android stopped while the phone stayed unlocked comes
        // back open (VaultProcess.restoreWarm), without a prompt.
        "isUnlocked" -> VaultProcess.restoreWarm()
        "lock" -> { session.lock(fromApp = true); null }
        "createVault" -> createVault(call)
        "unlock" -> unlock(call)
        "verifyRecoveryPassphrase" -> verifyRecovery(call)
        "changeRecovery" -> changeRecovery(call)
        "deriveDbKey" -> mapOf("key" to session.deriveDbKey(call.argument<Int>("epoch")).b64())
        "importUnwrapped" -> importUnwrapped(call)
        "rotateMaster" -> rotateMaster(call)
        "rewrapDek" -> mapOf(
            "wrappedDek" to session.rewrapDek(
                call.bytes("wrappedDek"),
                call.int("fromEpoch"),
                call.int("toEpoch"),
                call.int("purpose"),
            ).b64(),
        )
        else -> throw NotImplementedError()
    }

    /** The system prompt's wording, in the app's language (sent from Dart). */
    private fun MethodCall.prompt() = UserAuthGate.Prompt(
        argument<String>("promptTitle") ?: "dokki",
        argument<String>("promptSubtitle"),
    )

    /** §8.6 steps 1–3: a NEW master key under a NEW epoch alias, bound
     * active while every older epoch stays readable for the rewrap job. */
    private fun rotateMaster(call: MethodCall): Map<String, Any?> {
        if (!keystore.hasDeviceLock()) throw NoDeviceLockException()
        val epoch = call.int("epoch")
        val mk = Primitives.randomBytes(32)
        val wrapped = gate.withAuth(call.prompt()) {
            wrap.wrapNew(epoch, mk, call.string("recoveryPassphrase"))
        }
        // Older epochs stay bound (readable) — the rewrap job needs them.
        session.bindMasterKey(epoch, mk, active = true)
        VaultProcess.rememberWarm()
        return wrapped.toMap()
    }

    private fun createVault(call: MethodCall): Map<String, Any?> {
        if (!keystore.hasDeviceLock()) throw NoDeviceLockException()
        val epoch = call.int("epoch")
        val mk = Primitives.randomBytes(32)
        val wrapped = gate.withAuth(call.prompt()) { wrap.wrapNew(epoch, mk, call.string("recoveryPassphrase")) }
        session.bindMasterKey(epoch, mk, active = true)
        VaultProcess.rememberWarm()
        return wrapped.toMap()
    }

    /**
     * Always shows the system prompt first, even inside the Keystore's
     * validity window: a phone unlocked a moment ago must not open the
     * vault on its own.
     */
    private fun unlock(call: MethodCall): Any? {
        // Removing the screen lock deletes auth-bound keys: the recovery
        // words are the only way back, so say "invalidated", not "no lock".
        if (!keystore.hasDeviceLock()) throw KeyInvalidatedException()
        val epochs = call.argument<List<Map<String, Any?>>>("epochs")!!
        val unwrapped = ArrayList<Pair<Int, ByteArray>>()
        try {
            gate.withPrompt(call.prompt()) {
                unwrapped.forEach { it.second.fill(0) }
                unwrapped.clear()
                for (e in epochs) {
                    val mk = wrap.unwrapDevice(
                        e["alias"] as String,
                        Base64.decode(e["wrappedMkDevice"] as String, Base64.NO_WRAP),
                    )
                    unwrapped.add((e["epoch"] as Int) to mk)
                }
            }
        } catch (e: Exception) {
            unwrapped.forEach { it.second.fill(0) }
            throw e
        }
        // The highest epoch is the active one; older ones stay readable (§8.6).
        val active = unwrapped.maxOf { it.first }
        unwrapped.forEach { (epoch, mk) -> session.bindMasterKey(epoch, mk, active = epoch == active) }
        VaultProcess.rememberWarm()
        return null
    }

    private fun verifyRecovery(call: MethodCall): Boolean = try {
        wrap.unwrapRecovery(
            call.bytes("wrappedMkRecovery"),
            call.string("passphrase"),
            MasterKeyWrap.KdfParams.parse(call.string("kdfParamsJson")),
        ).fill(0)
        true
    } catch (e: AuthFailedException) {
        false
    }

    private fun changeRecovery(call: MethodCall): Map<String, Any?> {
        val mk = session.masterKeyCopy(call.int("epoch"))
        try {
            val params = MasterKeyWrap.KdfParams.parse(call.string("kdfParamsJson"))
                .withRecoverySalt(Primitives.randomBytes(16))
            return mapOf(
                "wrappedMkRecovery" to wrap.wrapRecovery(mk, call.string("newPassphrase"), params).b64(),
                "kdfParamsJson" to params.toJson(),
            )
        } finally {
            mk.fill(0)
        }
    }

    /**
     * Bootstrap §9.9 steps 3–4, and recovery on this phone after its screen
     * lock changed: recover MK from the passphrase, re-wrap it for this
     * device under a fresh hardware key.
     */
    private fun importUnwrapped(call: MethodCall): Map<String, Any?> {
        if (!keystore.hasDeviceLock()) throw NoDeviceLockException()
        val epoch = call.int("epoch")
        val mk = wrap.unwrapRecovery(
            call.bytes("wrappedMkRecovery"),
            call.string("passphrase"),
            MasterKeyWrap.KdfParams.parse(call.string("kdfParamsJson")),
        )
        val wrapped = gate.withAuth(call.prompt()) { wrap.wrapNew(epoch, mk, call.string("passphrase")) }
        session.bindMasterKey(epoch, mk, active = call.argument<Boolean>("active") ?: true)
        VaultProcess.rememberWarm()
        return wrapped.toMap()
    }

    private fun MasterKeyWrap.Wrapped.toMap() = mapOf(
        "wrappedMkDevice" to device.b64(),
        "wrappedMkRecovery" to recovery.b64(),
        "kdfParamsJson" to params.toJson(),
        "alias" to alias,
        "strongbox" to strongBox,
    )
}

/** `dokki/vault_crypto` — see the Dart `NativeCryptoBridge` for the protocol. */
class CryptoChannel(private val session: KeySession) : WorkerChannel() {
    override fun handle(call: MethodCall): Any? = when (call.method) {
        "generateAndBind" -> {
            val (wrapped, keyId) = session.generateAndBind(call.int("epoch"), call.int("purpose"))
            mapOf("wrappedDek" to wrapped.b64(), "keyId" to keyId)
        }
        "bindWrappedDek" -> session.bindWrapped(call.bytes("wrappedDek"), call.int("epoch"), call.int("purpose"))
        "gcmEncrypt" -> mapOf(
            "ciphertext" to session.encryptChunk(
                call.int("keyId"), call.bytes("salt"), call.bytes("nonce"), call.bytes("aad"), call.bytes("plaintext"),
            ).b64(),
        )
        "gcmDecrypt" -> mapOf(
            "plaintext" to session.decryptChunk(
                call.int("keyId"), call.bytes("salt"), call.bytes("nonce"), call.bytes("aad"), call.bytes("ciphertext"),
            ).b64(),
        )
        "gcmHeaderEncrypt" -> mapOf(
            "tag" to session.sealHeader(call.int("keyId"), call.bytes("salt"), call.bytes("aad")).b64(),
        )
        "gcmHeaderDecrypt" -> {
            session.verifyHeader(call.int("keyId"), call.bytes("salt"), call.bytes("aad"), call.bytes("tag"))
            null
        }
        "releaseKey" -> { session.release(call.int("keyId")); null }
        else -> throw NotImplementedError()
    }
}

/**
 * `dokki/vault_imaging` — see the Dart `NativeImagingBridge` for the protocol.
 * Rasters (export bitmaps) live in [rasters] between calls and are dropped
 * on lock, since they are plaintext pixels.
 */
class ImagingChannel(private val session: KeySession, private val context: Context) : WorkerChannel() {
    private val imaging = NativeImaging(
        session,
        memoryCeilingPixels = { NativeImaging.memoryCeilingFor(freeMemory()) },
        spareBytes = ::freeMemory,
    )

    /** Rasters are plaintext pixels, a backdrop's mask is somebody's outline: they go with the keys. */
    private val dropPictures = KeySession.LockListener { clearPictures() }
    private val rasters = HashMap<Int, NativeImaging.Raster>()
    private var nextRasterId = 1

    /** Jobs cancelled from Dart while (or before) they run on the worker. */
    private val cancelled = java.util.Collections.synchronizedSet(HashSet<Int>())

    /**
     * Reading a paper takes a second or two, and nobody should wait for it
     * to save a file: it has a thread of its own, one that gives way to
     * what is on the screen. The networks' threads take after it.
     */
    private val reader = Executors.newSingleThreadExecutor { job ->
        Thread {
            Process.setThreadPriority(Process.THREAD_PRIORITY_DEFAULT + 5)
            job.run()
        }
    }

    override val immediateMethods = setOf("ping", "cancelJob")

    init {
        session.onLock(dropPictures)
        // The backdrop's networks are in the app's assets.
        ModelAsset.install(context.assets)
    }

    /**
     * R2: what the device can hold right now. Bitmaps live in native
     * memory on API 26+, so the Java heap is not the limit — free RAM is.
     */
    private fun freeMemory(): Long {
        val manager = context.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
            ?: return Long.MAX_VALUE
        val info = ActivityManager.MemoryInfo()
        manager.getMemoryInfo(info)
        return info.availMem
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "readText") {
            onWorker(result, reader) { readText(call) }
        } else {
            super.onMethodCall(call, result)
        }
    }

    override fun handle(call: MethodCall): Any? = when (call.method) {
        "ping" -> true
        "cancelJob" -> { cancelled.add(call.int("jobId")); null }
        "inspect" -> inspect(call)
        "process" -> process(call)
        "prepareRaster" -> prepareRaster(call)
        "prepareSheet" -> prepareSheet(call)
        "measureRaster" -> imaging.measure(raster(call), call.string("format"), call.int("quality"))
        "encodeRaster" -> encodeRaster(call)
        "downscaleRaster" -> register(imaging.downscale(raster(call), call.argument<Double>("factor")!!))
        "disposeRaster" -> { dispose(call.int("rasterId")); null }
        "detectDocument" -> detectDocument(call)
        else -> throw NotImplementedError()
    }

    /** §5.3: detection is separate from application — the quad it finds
     * becomes a `PerspectiveOp` in the recipe, so upgrading the detector
     * later never invalidates a stored recipe. */
    private fun detectDocument(call: MethodCall): Map<String, Any?> {
        val held = call.argument<List<Double>>("held")?.takeIf { it.size == 8 }
        val quad = imaging.detectQuad(
            File(call.string("inputPath")),
            call.int("purpose"),
            held?.let { q -> FloatArray(8) { q[it].toFloat() } },
        ) ?: return mapOf("found" to false)
        return mapOf(
            "found" to true,
            "quad" to mapOf(
                "p0" to mapOf("x" to quad[0].toDouble(), "y" to quad[1].toDouble()),
                "p1" to mapOf("x" to quad[2].toDouble(), "y" to quad[3].toDouble()),
                "p2" to mapOf("x" to quad[4].toDouble(), "y" to quad[5].toDouble()),
                "p3" to mapOf("x" to quad[6].toDouble(), "y" to quad[7].toDouble()),
            ),
        )
    }

    /** What is printed on a paper, line by line. */
    private fun readText(call: MethodCall): List<Map<String, Any?>> {
        val jobId = call.int("jobId")
        val lines = try {
            imaging.read(File(call.string("inputPath")), call.int("purpose")) { jobId in cancelled }
        } finally {
            cancelled.remove(jobId)
        }
        return lines.map { line ->
            mapOf(
                "text" to line.text,
                "sure" to line.sure,
                "rivals" to line.rivals,
                "rivalSure" to line.rivalSure,
                "at" to line.at,
                "place" to line.place,
            )
        }
    }

    private fun inspect(call: MethodCall): Map<String, Any?> {
        val info = imaging.inspect(File(call.string("inputPath")), call.int("purpose"))
        return mapOf("width" to info.width, "height" to info.height, "mime" to info.mime)
    }

    private fun process(call: MethodCall): Map<String, Any?> {
        val jobId = call.argument<Int>("jobId")
        val processed = try {
            imaging.process(
                input = File(call.string("inputPath")),
                inputPurpose = call.int("purpose"),
                output = File(call.string("outputPath")),
                outputPurpose = call.int("outputPurpose"),
                epoch = call.int("epoch"),
                opsJson = call.string("opsJson"),
                decodeTargetPixels = call.long("decodeTargetPixels"),
                maxDecodedPixels = call.long("maxDecodedPixels"),
                maxEdge = call.argument<Int>("maxEdge") ?: 0,
                preferredMime = call.argument<String>("preferredMime"),
                quality = call.int("quality"),
                isCancelled = { jobId != null && jobId in cancelled },
            )
        } finally {
            if (jobId != null) cancelled.remove(jobId)
        }
        val sealed = processed.sealed
        return mapOf(
            "width" to processed.width,
            "height" to processed.height,
            "mime" to processed.mime,
            "keyEpoch" to sealed.keyEpoch,
            "wrappedDek" to sealed.wrappedDek.b64(),
            "plaintextSize" to sealed.plaintextSize,
            "ciphertextSize" to sealed.ciphertextSize,
            "plaintextSha256" to sealed.plaintextSha256,
            "ciphertextSha256" to sealed.ciphertextSha256,
        )
    }

    private fun prepareRaster(call: MethodCall): Map<String, Any?> {
        val raster = imaging.prepareRaster(
            input = File(call.string("inputPath")),
            purpose = call.int("purpose"),
            width = call.argument<Int>("width"),
            height = call.argument<Int>("height"),
            fit = call.argument<String>("fit") ?: "contain",
            grayscale = call.argument<Boolean>("grayscale") ?: false,
            bw = call.argument<Boolean>("bw") ?: false,
            background = call.color("background"),
            maxDecodedPixels = call.long("maxDecodedPixels"),
            patches = patches(call),
        )
        return register(raster)
    }

    private fun prepareSheet(call: MethodCall): Map<String, Any?> {
        val raster = imaging.prepareSheet(
            width = call.int("width"),
            height = call.int("height"),
            cells = call.argument<List<Map<String, Any?>>>("cells")!!.map { cell ->
                NativeImaging.SheetCell(
                    input = File(cell["inputPath"] as String),
                    purpose = cell["purpose"] as Int,
                    left = cell["left"] as Int,
                    top = cell["top"] as Int,
                    right = cell["right"] as Int,
                    bottom = cell["bottom"] as Int,
                    fit = cell["fit"] as String,
                )
            },
            grayscale = call.argument<Boolean>("grayscale") ?: false,
            bw = call.argument<Boolean>("bw") ?: false,
            background = call.color("background"),
            maxDecodedPixels = call.long("maxDecodedPixels"),
            patches = patches(call),
        )
        return register(raster)
    }

    private fun patches(call: MethodCall): List<Patch> =
        call.argument<List<Map<String, Any?>>>("patches").orEmpty().map { patch ->
            Patch(
                left = (patch["left"] as Number).toDouble(),
                top = (patch["top"] as Number).toDouble(),
                right = (patch["right"] as Number).toDouble(),
                bottom = (patch["bottom"] as Number).toDouble(),
                png = patch["png"] as ByteArray?,
                color = (patch["color"] as Number?)?.toLong()?.toInt() ?: 0,
            )
        }

    /** An ARGB colour: with full opacity it does not fit a signed 32-bit number, so it arrives as a long. */
    private fun MethodCall.color(key: String): Int? = argument<Number>(key)?.toLong()?.toInt()

    private fun encodeRaster(call: MethodCall): Map<String, Any?> {
        val raster = raster(call)
        val bytes = imaging.encodeRaster(raster, call.string("format"), call.int("quality"))
        return mapOf(
            "bytes" to bytes,
            "width" to raster.bitmap.width,
            "height" to raster.bitmap.height,
        )
    }

    @Synchronized
    private fun register(raster: NativeImaging.Raster): Map<String, Any?> {
        val id = nextRasterId++
        rasters[id] = raster
        return mapOf(
            "rasterId" to id,
            "width" to raster.bitmap.width,
            "height" to raster.bitmap.height,
            "sourceWidth" to raster.sourceWidth,
            "sourceHeight" to raster.sourceHeight,
        )
    }

    @Synchronized
    private fun raster(call: MethodCall): NativeImaging.Raster =
        rasters[call.int("rasterId")] ?: throw IllegalArgumentException("unknown raster")

    @Synchronized
    private fun dispose(id: Int) {
        rasters.remove(id)?.bitmap?.recycle()
    }

    @Synchronized
    private fun clearRasters() {
        rasters.values.forEach { it.bitmap.recycle() }
        rasters.clear()
    }

    private fun clearPictures() {
        clearRasters()
        imaging.forget()
    }

    /** A picture that is not in the vault yet, upright and with about [pixels] pixels: see [IntakeChannel]. */
    fun decode(bytes: ByteArray, pixels: Long): Bitmap = imaging.decodeBytes(bytes, pixels, Long.MAX_VALUE).bitmap

    /** The engine is going: its pictures and its place on the session's list too. */
    fun close() {
        session.removeOnLock(dropPictures)
        clearPictures()
        shutdown()
    }

    override fun shutdown() {
        reader.shutdownNow()
        super.shutdown()
    }

    private fun MethodCall.long(key: String): Long = (argument<Number>(key)!!).toLong()
}
