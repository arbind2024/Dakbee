package com.app.daakbee

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.app.daakbee/google_maps",
        ).setMethodCallHandler { call, result ->
            if (call.method != "getApiKey") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            val metadata = packageManager
                .getApplicationInfo(packageName, android.content.pm.PackageManager.GET_META_DATA)
                .metaData
            val apiKey = metadata?.getString("com.google.android.geo.API_KEY")
            if (apiKey.isNullOrBlank()) {
                result.error("MISSING_API_KEY", "Google Maps API key is missing from AndroidManifest.xml.", null)
            } else {
                result.success(apiKey)
            }
        }
    }
}
