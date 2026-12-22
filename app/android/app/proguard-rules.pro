# R8 keeps for the release build. Flutter's own rules cover the engine;
# these cover what this app adds.

# The plugin's method-channel entry points are reached by name from Dart.
-keep class dev.dokki.platform_android.** { *; }

# argon2kt calls into JNI; its native methods must keep their signatures.
-keep class com.lambdapioneer.argon2kt.** { *; }

# SQLCipher's loader resolves natives reflectively.
-keep class net.zetetic.database.** { *; }

# Play Services' sign-in result parcelables are read reflectively.
-keep class com.google.android.gms.auth.api.signin.** { *; }

# OpenCV's Java classes are bound to libopencv_java4.so by name (JNI).
-keep class org.opencv.** { *; }
