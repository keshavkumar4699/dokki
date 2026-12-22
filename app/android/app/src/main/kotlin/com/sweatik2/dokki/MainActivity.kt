package com.sweatik2.dokki

import android.os.Build
import android.os.Bundle
import androidx.activity.OnBackPressedCallback
import io.flutter.embedding.android.FlutterFragmentActivity

/**
 * FragmentActivity flavour so `platform_android` can show the
 * BiometricPrompt (device credential / biometric) that gates the
 * auth-bound Keystore key (ARCHITECTURE.md §8.3).
 */
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            // Back on the first screen sends dokki to the background, as
            // Android 12+ does by itself, instead of closing it: coming
            // back finds the same screen (2026-12-22). Added before
            // Flutter's own handler, so it runs only once Flutter has
            // nothing left to go back to.
            onBackPressedDispatcher.addCallback(object : OnBackPressedCallback(true) {
                override fun handleOnBackPressed() {
                    moveTaskToBack(true)
                }
            })
        }
        super.onCreate(savedInstanceState)
    }
}
