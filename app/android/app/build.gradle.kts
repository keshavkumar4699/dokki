import java.util.Properties
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    // No `kotlin-android`: AGP 9's built-in Kotlin compiles this module
    // (`android.builtInKotlin=true` in gradle.properties). Applying KGP on top
    // is what Flutter warns about today and will refuse to build tomorrow.
    // The Flutter Gradle Plugin must be applied after the Android plugin.
    id("dev.flutter.flutter-gradle-plugin")
}

// Play upload key. `android/key.properties` is git-ignored and names a
// keystore outside the repo (see docs/RELEASE.md); when it is absent —
// a contributor's checkout, CI without secrets — release builds fall
// back to the debug key so `flutter run --release` still works, and the
// bundle they produce is simply not publishable.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) {
        file.inputStream().use { load(it) }
    }
}
val hasUploadKey = keystoreProperties.getProperty("storeFile") != null

android {
    namespace = "com.sweatik2.dokki"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    // The backdrop's person model (44 MB of int8 weights, from the
    // platform_android plugin's assets) is memory-mapped straight from the
    // APK; that needs the entry stored, not deflated. Weights barely
    // compress anyway.
    androidResources {
        noCompress += "tflite"
    }

    defaultConfig {
        applicationId = "com.sweatik2.dokki"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // A1 (ARCHITECTURE.md §0): Keystore AES-GCM + auth-bound keys need 26.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasUploadKey) {
            create("release") {
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(
                if (hasUploadKey) "release" else "debug"
            )
            // R8 with the Flutter defaults; the plugin's Kotlin is
            // reflection-free, so nothing extra to keep.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

// AGP 9 removed `android { kotlinOptions { … } }`; the Kotlin plugin's own
// extension is where the JVM target lives now. It has to match
// `compileOptions` above, or the two toolchains disagree.
kotlin {
    compilerOptions {
        jvmTarget = JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
