package dev.dokki.platform_android.keystore

import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.biometric.BiometricManager.Authenticators
import androidx.biometric.BiometricPrompt
import androidx.fragment.app.FragmentActivity
import java.util.concurrent.CompletableFuture

class UserCancelledException : Exception("user cancelled authentication")
class NoActivityException : Exception("no activity to show the auth prompt")

/**
 * The phone's own authentication — fingerprint, face, or the screen-lock
 * PIN / pattern / password — shown as the system prompt. It satisfies the
 * Keystore's user-authentication gate (§8.3); dokki has no PIN of its own.
 * Runs the prompt on the main thread and blocks the calling worker until
 * the user answers, so the Keystore op can simply be retried afterwards.
 */
class UserAuthGate(private val activityProvider: () -> FragmentActivity?) {
    /** The prompt's wording, already in the app's language. */
    class Prompt(val title: String, val subtitle: String?)

    private val main = Handler(Looper.getMainLooper())

    /** Runs [op]; if the Keystore demands authentication, prompts once and retries. */
    fun <T> withAuth(prompt: Prompt, op: () -> T): T = try {
        op()
    } catch (e: UserAuthRequiredException) {
        authenticate(prompt)
        op()
    }

    /** Prompts first, always, then runs [op] (retrying once if the Keystore still asks). */
    fun <T> withPrompt(prompt: Prompt, op: () -> T): T {
        authenticate(prompt)
        return withAuth(prompt, op)
    }

    private fun authenticate(prompt: Prompt) {
        val activity = activityProvider() ?: throw NoActivityException()
        val done = CompletableFuture<Unit>()
        main.post {
            val biometricPrompt = BiometricPrompt(
                activity,
                object : BiometricPrompt.AuthenticationCallback() {
                    override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) {
                        done.complete(Unit)
                    }

                    override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                        done.completeExceptionally(UserCancelledException())
                    }
                },
            )
            val info = BiometricPrompt.PromptInfo.Builder()
                .setTitle(prompt.title)
                .setAllowedAuthenticators(allowedAuthenticators())
            prompt.subtitle?.let { info.setSubtitle(it) }
            biometricPrompt.authenticate(info.build())
        }
        try {
            done.get()
        } catch (e: java.util.concurrent.ExecutionException) {
            throw e.cause ?: e
        }
    }

    /**
     * Strong biometrics or the screen lock. Below API 30 androidx does not
     * accept BIOMETRIC_STRONG together with DEVICE_CREDENTIAL; there the
     * Keystore's validity window accepts any unlock anyway.
     */
    private fun allowedAuthenticators(): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Authenticators.BIOMETRIC_STRONG or Authenticators.DEVICE_CREDENTIAL
        } else {
            Authenticators.BIOMETRIC_WEAK or Authenticators.DEVICE_CREDENTIAL
        }
}
