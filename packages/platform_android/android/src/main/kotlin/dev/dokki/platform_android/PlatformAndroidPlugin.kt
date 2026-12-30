package dev.dokki.platform_android

import android.app.Activity
import android.content.ActivityNotFoundException
import android.app.KeyguardManager
import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.net.Uri
import android.os.Debug
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import android.provider.Settings
import android.os.Build
import android.view.WindowManager
import androidx.fragment.app.FragmentActivity
import dev.dokki.platform_android.intake.IntakeChannel
import dev.dokki.platform_android.keystore.KeySession
import dev.dokki.platform_android.keystore.KeystoreKek
import dev.dokki.platform_android.keystore.UserAuthGate
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/**
 * Android bridge for the dokki vault (ARCHITECTURE.md §3, `platform_android`).
 *
 * Contains no business logic. Channels:
 *  - `dokki/vault_security`  — FLAG_SECURE, device-lock probe, root signals,
 *    and the `phoneLocked` event (native → Dart) that locks the vault.
 *  - `dokki/vault_keymanager` — Keystore-bound master key wrapping (§8).
 *  - `dokki/vault_crypto`     — per-chunk AES-GCM over session-held DEKs (§7.2).
 *  - `dokki/vault_imaging`    — the native image pipeline (§17 Phase 4):
 *    sealed file in, sealed file out, bitmaps only in native memory.
 *  - `dokki/vault_share`      — the share sheet over this plugin's own
 *    FileProvider (§7.1 export output), no second plaintext copy.
 *  - `dokki/vault_sounds`     — the app's few short sounds, silent when
 *    the phone is.
 *  - `dokki/scanner` (+ `/events`) — dokki's own camera: preview texture,
 *    live document corners, full-resolution stills.
 *  - `dokki/intake`           — pictures and PDFs shared to dokki or picked
 *    from the phone's files, and the `arrived` event (native → Dart).
 */
class PlatformAndroidPlugin : FlutterPlugin, ActivityAware, MethodCallHandler {
    private lateinit var securityChannel: MethodChannel
    private lateinit var keyManagerChannel: MethodChannel
    private lateinit var cryptoChannel: MethodChannel
    private lateinit var imagingChannel: MethodChannel
    private lateinit var shareChannel: MethodChannel
    private lateinit var soundChannel: MethodChannel
    private lateinit var scannerChannel: MethodChannel
    private lateinit var scannerEvents: EventChannel
    private lateinit var intakeChannel: MethodChannel
    private var scannerHandler: ScannerChannel? = null
    private var keyManagerHandler: KeyManagerChannel? = null
    private var cryptoHandler: CryptoChannel? = null
    private var imagingHandler: ImagingChannel? = null
    private var shareHandler: ShareChannel? = null
    private var soundHandler: SoundChannel? = null
    private var intakeHandler: IntakeChannel? = null
    private var context: Context? = null
    private var activity: Activity? = null
    private var activityBinding: ActivityPluginBinding? = null

    // The master keys belong to the process (VaultProcess), not to this
    // engine: an engine going away no longer locks the vault (2026-12-22).
    private val session: KeySession = VaultProcess.session
    private val main = Handler(Looper.getMainLooper())

    /**
     * The vault stays open while the app is in the background and locks
     * when the phone does (PhoneLockWatcher). The keys are zeroed natively
     * first, synchronously — a backgrounded Flutter isolate may be paused
     * and only hear this when it resumes — and Dart is then told so it can
     * close the database and show the lock. A lock the app asked for
     * itself needs no event.
     */
    private val phoneLocked = KeySession.LockListener { fromApp ->
        if (fromApp) return@LockListener
        main.post {
            if (::securityChannel.isInitialized) securityChannel.invokeMethod("phoneLocked", null)
        }
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        VaultProcess.install(binding.applicationContext)
        session.onLock(phoneLocked)
        securityChannel = MethodChannel(binding.binaryMessenger, "dokki/vault_security")
        securityChannel.setMethodCallHandler(this)

        val keystore = KeystoreKek(binding.applicationContext)
        val gate = UserAuthGate { activity as? FragmentActivity }
        keyManagerHandler = KeyManagerChannel(session, keystore, gate)
        keyManagerChannel = MethodChannel(binding.binaryMessenger, "dokki/vault_keymanager")
        keyManagerChannel.setMethodCallHandler(keyManagerHandler)
        cryptoHandler = CryptoChannel(session)
        cryptoChannel = MethodChannel(binding.binaryMessenger, "dokki/vault_crypto")
        cryptoChannel.setMethodCallHandler(cryptoHandler)
        val imaging = ImagingChannel(session, binding.applicationContext)
        imagingHandler = imaging
        imagingChannel = MethodChannel(binding.binaryMessenger, "dokki/vault_imaging")
        imagingChannel.setMethodCallHandler(imagingHandler)
        shareHandler = ShareChannel(binding.applicationContext)
        shareChannel = MethodChannel(binding.binaryMessenger, "dokki/vault_share")
        shareChannel.setMethodCallHandler(shareHandler)
        soundHandler = SoundChannel(binding.applicationContext)
        soundChannel = MethodChannel(binding.binaryMessenger, "dokki/vault_sounds")
        soundChannel.setMethodCallHandler(soundHandler)
        val scanner = ScannerChannel(binding.applicationContext, binding.textureRegistry)
        scannerHandler = scanner
        scannerChannel = MethodChannel(binding.binaryMessenger, "dokki/scanner")
        scannerChannel.setMethodCallHandler(scanner)
        scannerEvents = EventChannel(binding.binaryMessenger, "dokki/scanner/events")
        scannerEvents.setStreamHandler(scanner)
        val intake = IntakeChannel(binding.applicationContext, imaging::decode)
        intakeHandler = intake
        intakeChannel = MethodChannel(binding.binaryMessenger, "dokki/intake")
        intakeChannel.setMethodCallHandler(intake)
        intake.onArrived = { intakeChannel.invokeMethod("arrived", null) }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        securityChannel.setMethodCallHandler(null)
        keyManagerChannel.setMethodCallHandler(null)
        cryptoChannel.setMethodCallHandler(null)
        imagingChannel.setMethodCallHandler(null)
        shareChannel.setMethodCallHandler(null)
        soundChannel.setMethodCallHandler(null)
        scannerChannel.setMethodCallHandler(null)
        scannerEvents.setStreamHandler(null)
        intakeChannel.setMethodCallHandler(null)
        scannerHandler?.shutdown()
        intakeHandler?.close()
        keyManagerHandler?.shutdown()
        cryptoHandler?.shutdown()
        imagingHandler?.close()
        shareHandler?.shutdown()
        soundHandler?.shutdown()
        session.removeOnLock(phoneLocked)
        // This engine's Dart side bound the DEKs and can no longer release
        // them; the master keys stay open for the next engine (the user
        // left with Back, or the system recreated the screen).
        session.releaseAllDeks()
        context = null
    }

    // ── ActivityAware ───────────────────────────────────────────────────────

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        activityBinding = binding
        shareHandler?.attach(binding)
        scannerHandler?.attach(binding)
        intakeHandler?.attach(binding)
        // §8.5: applied ALWAYS, from the moment the activity exists, so no
        // screen can ever be captured before Dart gets a chance to ask.
        applySecureWindow()
    }

    override fun onDetachedFromActivityForConfigChanges() {
        shareHandler?.detach(activityBinding)
        scannerHandler?.detach()
        intakeHandler?.detach(activityBinding)
        activityBinding = null
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        activityBinding = binding
        shareHandler?.attach(binding)
        scannerHandler?.attach(binding)
        intakeHandler?.attach(binding)
        applySecureWindow()
    }

    override fun onDetachedFromActivity() {
        shareHandler?.detach(activityBinding)
        scannerHandler?.detach()
        intakeHandler?.detach(activityBinding)
        activityBinding = null
        activity = null
    }

    // ── dokki/vault_security ────────────────────────────────────────────────

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "applySecureWindow" -> {
                applySecureWindow()
                result.success(null)
            }
            "hasDeviceLock" -> result.success(hasDeviceLock())
            "rootSignals" -> result.success(rootSignals())
            "freeDiskSpace" -> result.success(freeDiskSpace())
            "copySensitive" -> {
                copySensitive(call.argument<String>("text") ?: "")
                result.success(null)
            }
            "clearClipboardIfMatches" -> result.success(
                clearClipboardIfMatches(call.argument<String>("text") ?: ""),
            )
            "openSystemSettings" -> result.success(
                openSystemSettings(call.argument<String>("page") ?: ""),
            )
            else -> result.notImplemented()
        }
    }

    private fun applySecureWindow() {
        val current = activity ?: return
        if (captureAllowedForDebugging(current)) return
        current.runOnUiThread {
            current.window.setFlags(
                WindowManager.LayoutParams.FLAG_SECURE,
                WindowManager.LayoutParams.FLAG_SECURE,
            )
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                current.setRecentsScreenshotEnabled(false)
            }
        }
    }

    /**
     * Debug builds and emulators only: `adb shell settings put global
     * dokki_allow_capture 1` lets screenshots through for UI review (a
     * profile build on the emulator is how startup is measured). A
     * release build on real hardware ignores it.
     */
    private fun captureAllowedForDebugging(current: Activity): Boolean {
        val debuggable = (current.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
        if (!debuggable && !isEmulator()) return false
        return Settings.Global.getInt(current.contentResolver, "dokki_allow_capture", 0) == 1
    }

    private fun isEmulator(): Boolean {
        val fingerprint = Build.FINGERPRINT.lowercase()
        val hardware = Build.HARDWARE.lowercase()
        val product = Build.PRODUCT.lowercase()
        return fingerprint.startsWith("generic") || fingerprint.contains("emulator") ||
            fingerprint.contains("unknown") ||
            hardware == "goldfish" || hardware == "ranchu" || hardware.contains("cutf") ||
            product.startsWith("sdk") || product.contains("emulator") || product.contains("simulator") ||
            Build.MODEL.contains("Emulator") || Build.MODEL.contains("Android SDK built for") ||
            Build.MODEL.startsWith("sdk_gphone") || Build.BRAND.startsWith("generic") ||
            Build.MANUFACTURER.contains("Genymotion")
    }

    /**
     * A failure's fix, one tap away (2026-12-02): the screen-lock settings
     * when the phone has no lock, storage when it is full, this app's own
     * page when camera access was refused. Any page this phone does not
     * have falls back to the main Settings screen; false when even that
     * cannot open.
     */
    private fun openSystemSettings(page: String): Boolean {
        val current = activity ?: return false
        val intent = when (page) {
            "security" -> Intent(Settings.ACTION_SECURITY_SETTINGS)
            "storage" -> Intent(Settings.ACTION_INTERNAL_STORAGE_SETTINGS)
            "app" -> Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", current.packageName, null),
            )
            else -> Intent(Settings.ACTION_SETTINGS)
        }
        for (candidate in listOf(intent, Intent(Settings.ACTION_SETTINGS))) {
            try {
                current.startActivity(candidate)
                return true
            } catch (_: ActivityNotFoundException) {
                // try the next, more general page
            }
        }
        return false
    }

    /** §7.6: free bytes on the vault's filesystem, for the storage budget. */
    private fun freeDiskSpace(): Long {
        val dir = context?.filesDir ?: return -1L
        return android.os.StatFs(dir.absolutePath).availableBytes
    }

    /** §8.3: auth-bound Keystore keys need a secure lock screen. */
    private fun hasDeviceLock(): Boolean {
        val keyguard = context?.getSystemService(Context.KEYGUARD_SERVICE) as? KeyguardManager
        return keyguard?.isDeviceSecure ?: false
    }

    /**
     * §8.5 clipboard: a copied secret is flagged sensitive so Android 13+
     * hides it from the clipboard preview and clipboard-history UIs; the
     * Dart side clears it again (`clearClipboardIfMatches`): after 30 s,
     * what was copied off a paper for a form after two minutes.
     */
    private fun copySensitive(text: String) {
        val manager = context?.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager ?: return
        val clip = ClipData.newPlainText("", text)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            clip.description.extras = PersistableBundle().apply {
                putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true)
            }
        }
        manager.setPrimaryClip(clip)
    }

    /** Clears the clipboard only if it still holds [text]; true when it did. */
    private fun clearClipboardIfMatches(text: String): Boolean {
        val manager = context?.getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager ?: return false
        val current = manager.primaryClip?.takeIf { it.itemCount > 0 }?.getItemAt(0)?.coerceToText(context).toString()
        if (current != text) return false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) manager.clearPrimaryClip()
        else manager.setPrimaryClip(ClipData.newPlainText("", ""))
        return true
    }

    /**
     * Advisory only (§8.7 T4): the app warns, it does not refuse. Root
     * (su binaries, Magisk mounts, test-keys builds), a debugger on this
     * process or a debuggable build, and an emulator.
     */
    private fun rootSignals(): List<String> {
        val signals = mutableListOf<String>()
        val suPaths = listOf(
            "/system/bin/su", "/system/xbin/su", "/sbin/su", "/su/bin/su",
            "/system/app/Superuser.apk", "/data/local/xbin/su", "/data/local/bin/su",
            "/system/sd/xbin/su", "/system/bin/failsafe/su", "/data/local/su",
        )
        if (suPaths.any { java.io.File(it).exists() }) signals.add("SU_BINARY")
        val magiskPaths = listOf("/sbin/.magisk", "/data/adb/magisk", "/data/adb/modules")
        if (magiskPaths.any { java.io.File(it).exists() }) signals.add("MAGISK")
        if (Build.TAGS?.contains("test-keys") == true) signals.add("TEST_KEYS")
        if (Debug.isDebuggerConnected() || Debug.waitingForDebugger()) signals.add("DEBUGGER")
        val app = context?.applicationInfo
        if (app != null && (app.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0) signals.add("DEBUGGABLE")
        if (isEmulator()) signals.add("EMULATOR")
        return signals
    }
}
