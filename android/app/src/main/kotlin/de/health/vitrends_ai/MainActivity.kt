package de.health.vitrends_ai

import android.content.Intent
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "vitrends_ai/health_settings",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "openHealthConnectSettings" -> {
                    // Direkt auf die Berechtigungsseite der App in Health
                    // Connect; Fallback auf App-Info, falls die Seite
                    // (Geräteabhängig) nicht existiert.
                    val hcIntent = Intent().apply {
                        component = android.content.ComponentName(
                            "com.google.android.healthconnect.controller",
                            "com.google.android.healthconnect.controller.permissions.app.AppPermissionsActivity",
                        )
                        putExtra("app_package", packageName)
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK
                    }
                    if (packageManager
                            .getLaunchIntentForPackage(
                                "com.google.android.healthconnect.controller",
                            ) != null
                    ) {
                        try {
                            startActivity(hcIntent)
                            result.success("healthconnect")
                            return@setMethodCallHandler
                        } catch (_: Exception) {
                        }
                    }
                    startActivity(
                        Intent(
                            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                            Uri.parse("package:$packageName"),
                        ).apply { flags = Intent.FLAG_ACTIVITY_NEW_TASK },
                    )
                    result.success("app_details")
                }
                else -> result.notImplemented()
            }
        }
    }
}
