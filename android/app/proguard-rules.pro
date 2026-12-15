# Kumo — R8 / ProGuard rules for Release APK
# Keep Flutter engine & plugin entry points
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.** { *; }

# Keep WorkManager & background workers
-keep class * extends androidx.work.Worker { *; }
-keep class * extends androidx.work.ListenableWorker { *; }
-keep class dev.fluttercommunity.workmanager.** { *; }

# Keep flutter_local_notifications & Gson/JSON models
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class com.google.gson.** { *; }
-keepattributes Signature
-keepattributes *Annotation*

# Keep WebView & Secure Storage
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-keep class io.flutter.plugins.webviewflutter.** { *; }

# Keep SQLite / Drift native bindings
-keep class eu.simonbinder.sqlite3_flutter_libs.** { *; }
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**
# Optional Play Store deferred components not bundled in standalone APK
-dontwarn com.google.android.play.core.**
