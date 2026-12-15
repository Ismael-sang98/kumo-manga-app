package com.ismaelsanogo.kumo

import android.os.Build
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity : requis par local_auth (BiometricPrompt), ADR-0003.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kumo/privacy")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // Masque l'aperçu dans les applications récentes sans
                    // bloquer les captures d'écran (pas de FLAG_SECURE).
                    "setRecentsHidden" -> {
                        val hidden = call.argument<Boolean>("hidden") ?: false
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            setRecentsScreenshotEnabled(!hidden)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
