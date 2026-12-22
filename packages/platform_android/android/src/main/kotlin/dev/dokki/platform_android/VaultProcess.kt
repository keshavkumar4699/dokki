package dev.dokki.platform_android

import android.app.Activity
import android.app.Application
import android.content.Context
import android.os.Bundle
import dev.dokki.platform_android.keystore.KeySession
import dev.dokki.platform_android.keystore.WarmSession
import java.util.concurrent.Executors

/**
 * The vault's keys belong to the app's process, not to one Flutter
 * engine (2026-12-22): leaving with Back, the system recreating the
 * screen, or a second engine never closes the vault. Only the phone's own
 * lock does ([PhoneLockWatcher]), or the user's Lock; a process Android
 * stopped in the meantime comes back open through the [WarmSession].
 */
object VaultProcess {
    val session = KeySession()

    private var installed = false
    private lateinit var warm: WarmSession
    private lateinit var watcher: PhoneLockWatcher
    private val io = Executors.newSingleThreadExecutor()

    /** Once per process; later engines find it done. */
    @Synchronized
    fun install(context: Context) {
        if (installed) return
        installed = true
        val app = context.applicationContext
        warm = WarmSession(app)
        // Any lock — the phone's or the user's — ends the warm session.
        session.onLock { warm.forget() }
        watcher = PhoneLockWatcher(
            app,
            isVaultOpen = { session.isUnlocked },
            onPhoneLocked = { session.lock() },
            onStillUnlocked = { rememberWarm() },
        )
        watcher.start()
        // A cached process can be frozen with its broadcasts queued: look
        // again whenever one of our screens comes to the front.
        (app as? Application)?.registerActivityLifecycleCallbacks(object : Application.ActivityLifecycleCallbacks {
            override fun onActivityStarted(activity: Activity) = watcher.check()
            override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) {}
            override fun onActivityResumed(activity: Activity) {}
            override fun onActivityPaused(activity: Activity) {}
            override fun onActivityStopped(activity: Activity) {}
            override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) {}
            override fun onActivityDestroyed(activity: Activity) {}
        })
    }

    /** The keys were just bound by the user's own authentication: keep them warm. */
    fun rememberWarm() {
        if (!installed) return
        val snapshot = session.snapshot() ?: return
        io.execute {
            try {
                warm.remember(snapshot) { session.isUnlocked }
            } finally {
                snapshot.wipe()
            }
        }
    }

    /** Open already, or put back from the warm session; false means ask. */
    fun restoreWarm(): Boolean =
        session.isUnlocked || (installed && warm.restore(session))

}
