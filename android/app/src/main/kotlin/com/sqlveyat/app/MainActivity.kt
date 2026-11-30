package com.sqlveyat.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.sqlveyat.app/termux"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "startTermuxBoot" -> {
                        startTermuxBoot()
                        result.success(true)
                    }
                    "stopTermuxBoot" -> {
                        stopTermuxBoot()
                        result.success(true)
                    }
                    "isTermuxRunning" -> {
                        result.success(isTermuxRunning())
                    }
                    "runCommand" -> {
                        val command = call.argument<String>("command")
                        result.success(runCommand(command))
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun startTermuxBoot() {
        try {
            val intent = android.content.Intent().apply {
                setClassName("com.termux.boot", "com.termux.boot.TermuxBootService")
                action = android.content.Intent.ACTION_START
                putExtra("command", "cd /data/data/com.termux/files/home/SQL_VEYAT && bash SQL_VEYAT_5.6.7")
            }
            startService(intent)
        } catch (e: Exception) {
            // Termux:Boot kurulu değilse sessizce geç
        }
    }

    private fun stopTermuxBoot() {
        try {
            val intent = android.content.Intent().apply {
                setClassName("com.termux.boot", "com.termux.boot.TermuxBootService")
                action = android.content.Intent.ACTION_STOP
            }
            startService(intent)
        } catch (e: Exception) {
        }
    }

    private fun isTermuxRunning(): Boolean {
        return try {
            val manager = getSystemService(ACTIVITY_SERVICE) as android.app.ActivityManager
            for (service in manager.getRunningServices(50)) {
                if (service.service.packageName == "com.termux.boot") return true
            }
            false
        } catch (e: Exception) {
            false
        }
    }

    private fun runCommand(command: String?): String {
        if (command == null) return "ERROR: no command"
        return try {
            val process = Runtime.getRuntime().exec(arrayOf("sh", "-c", command))
            process.inputStream.bufferedReader().readText()
        } catch (e: Exception) {
            "ERROR: ${e.message}"
        }
    }
}
