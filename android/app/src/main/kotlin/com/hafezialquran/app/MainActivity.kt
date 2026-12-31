package com.hafezialquran.app

import android.app.UiModeManager
import android.content.Context
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.hafezialquran.app/theme"
        ).setMethodCallHandler { call, result ->
            if (call.method == "setNightMode") {
                val isDark = call.argument<Boolean>("isDark")
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && isDark != null) {
                    val uiModeManager =
                        getSystemService(Context.UI_MODE_SERVICE) as UiModeManager
                    uiModeManager.setApplicationNightMode(
                        if (isDark) UiModeManager.MODE_NIGHT_YES
                        else UiModeManager.MODE_NIGHT_NO
                    )
                }
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
    }
}
