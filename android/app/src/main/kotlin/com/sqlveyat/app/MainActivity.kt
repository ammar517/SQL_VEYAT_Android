package com.sqlveyat.app

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import androidx.core.content.FileProvider
import java.io.File
import java.io.RandomAccessFile
import java.util.UUID

/**
 * Termux köprüsü.
 *
 * Termux'un RUN_COMMAND intent'i çıktı döndürmez; bu yüzden her komut Termux
 * içinde bir betik olarak çalıştırılır ve stdout/stderr uygulamanın özel
 * dizinindeki bir dosyaya yazılır. Bu sınıf dosyayı poll edip EventChannel
 * üzerinden Flutter'a akıtır.
 */
class MainActivity : FlutterActivity() {

    private val methodChannel = "com.sqlveyat.app/termux"
    private val eventChannel = "com.sqlveyat.app/termux/output"
    private val termuxPackage = "com.termux"
    private val runPermission = "com.termux.permission.RUN_COMMAND"

    private var eventSink: EventChannel.EventSink? = null
    private val handler = Handler(Looper.getMainLooper())

    private var pollRunnable: Runnable? = null
    private var currentOutFile: File? = null
    private var currentExitFile: File? = null
    private var readOffset = 0L
    private var currentSessionId: String? = null
    private var currentPidFile: File? = null

    private val workDir: File by lazy { File(filesDir, "termux").apply { mkdirs() } }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, eventChannel)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(args: Any?, sink: EventChannel.EventSink?) {
                    eventSink = sink
                }

                override fun onCancel(args: Any?) {
                    eventSink = null
                }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, methodChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "checkEnvironment" -> result.success(checkEnvironment())
                    "openTermuxPermission" -> {
                        openTermuxPermission(); result.success(null)
                    }
                    "openTermux" -> {
                        openTermux(); result.success(null)
                    }
                    "provision" -> result.success(provision())
                    "run" -> {
                        val command = call.argument<String>("command")
                        val background = call.argument<Boolean>("background") ?: false
                        if (command == null) {
                            result.error("NO_COMMAND", "Komut boş", null)
                        } else {
                            result.success(run(command, background))
                        }
                    }
                    "stop" -> {
                        stopCurrent(); result.success(null)
                    }
                    "isRunning" -> result.success(isRunning())
                    else -> result.notImplemented()
                }
            }
    }

    // ── Ortam kontrolü ───────────────────────────────────────────────

    private fun checkEnvironment(): String {
        if (!isTermuxInstalled()) return "not_installed"
        if (!hasRunPermission()) return "no_permission"
        return "ready"
    }

    private fun isTermuxInstalled(): Boolean = try {
        packageManager.getPackageInfo(termuxPackage, 0)
        true
    } catch (e: PackageManager.NameNotFoundException) {
        false
    }

    private fun hasRunPermission(): Boolean =
        checkSelfPermission(runPermission) == PackageManager.PERMISSION_GRANTED

    private fun openTermuxPermission() {
        try {
            val intent = Intent("com.termux.permission.RUN_COMMAND_SETTINGS")
            intent.setClassName(termuxPackage, "com.termux.app.TermuxActivity")
            startActivity(intent)
        } catch (e: Exception) {
            openTermux()
        }
    }

    private fun openTermux() {
        try {
            val intent = packageManager.getLaunchIntentForPackage(termuxPackage)
            if (intent != null) {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(intent)
            } else {
                // Termux kurulu değil → Play Store
                startActivity(
                    Intent(
                        Intent.ACTION_VIEW,
                        Uri.parse("https://f-droid.org/packages/com.termux/")
                    ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                )
            }
        } catch (e: Exception) {
            /* yoksay */
        }
    }

    // ── Depo hazırlama ───────────────────────────────────────────────

    private fun provision(): String {
        if (checkEnvironment() != "ready") return "Termux hazır değil."
        val script = """
            set -e
            cd ~
            if [ ! -d SQL_VEYAT ]; then
              git clone https://github.com/ammar517/SQL_VEYAT.git
            fi
            cd SQL_VEYAT
            git pull --ff-only || true
            pip install -q -r requirements.txt
            if [ ! -f .env ]; then
              cp .env.example .env
              sed -i 's/DEGISIKLIK_YAPIN/veyat/' .env
            fi
            echo "HAZIR: ~/SQL_VEYAT"
        """.trimIndent()
        run(script, false)
        return "Hazırlık başlatıldı."
    }

    // ── Komut çalıştırma ─────────────────────────────────────────────

    private fun run(command: String, background: Boolean): String? {
        if (checkEnvironment() != "ready") return null

        val id = UUID.randomUUID().toString().take(8)
        val out = File(workDir, "$id.out").apply { writeText("") }
        val exit = File(workDir, "$id.exit").apply { delete() }
        val pid = File(workDir, "$id.pid").apply { delete() }
        val script = File(workDir, "$id.sh")

        // Betik: çıktıyı dosyaya yaz, PID'i kaydet, bitiş kodunu yaz
        script.writeText(
            """
            #!/data/data/com.termux/files/usr/bin/bash
            cd ~/SQL_VEYAT 2>/dev/null || cd ~
            echo $$ > "${pid.absolutePath}"
            {
            $command
            } > "${out.absolutePath}" 2>&1
            echo $? > "${exit.absolutePath}"
            """.trimIndent()
        )

        currentSessionId = id
        currentOutFile = out
        currentExitFile = exit
        currentPidFile = pid
        readOffset = 0L

        val intent = Intent().apply {
            setClassName(termuxPackage, "com.termux.app.RunCommandService")
            action = "com.termux.RUN_COMMAND"
            putExtra("com.termux.RUN_COMMAND_PATH",
                "/data/data/com.termux/files/usr/bin/bash")
            putExtra("com.termux.RUN_COMMAND_ARGUMENTS",
                arrayOf(script.absolutePath))
            putExtra("com.termux.RUN_COMMAND_WORKDIR",
                "/data/data/com.termux/files/home")
            putExtra("com.termux.RUN_COMMAND_BACKGROUND", background)
            putExtra("com.termux.RUN_COMMAND_SESSION_ACTION", "0")
        }

        // Termux'un kendi sandbox'ından betiğe erişebilmesi için URI izni ver.
        // Termux betiği URI'den çözer; okuma izni olmadan bash dosyayı açamaz.
        val scriptUri = try {
            FileProvider.getUriForFile(this, "$packageName.termuxprovider", script)
        } catch (e: Exception) {
            null
        }
        if (scriptUri != null) {
            intent.data = scriptUri
            intent.putExtra("com.termux.RUN_COMMAND_ARGUMENTS",
                arrayOf(script.absolutePath))
            grantUriPermission(
                termuxPackage, scriptUri,
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION
            )
            intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent)
            } else {
                startService(intent)
            }
        } catch (e: Exception) {
            eventSink?.success(mapOf("type" to "output", "data" to
                "[HATA] Termux servisi başlatılamadı: ${e.message}\n"))
            return null
        }

        startPolling()
        return id
    }

    private fun startPolling() {
        stopPolling()
        pollRunnable = object : Runnable {
            override fun run() {
                val outFile = currentOutFile
                val exitFile = currentExitFile
                if (outFile == null || exitFile == null) return

                drainOutput(outFile)

                if (exitFile.exists()) {
                    drainOutput(outFile)
                    val code = exitFile.readText().trim().toIntOrNull() ?: -1
                    eventSink?.success(mapOf("type" to "exit", "code" to code))
                    cleanup()
                    return
                }
                handler.postDelayed(this, 250)
            }
        }
        handler.post(pollRunnable!!)
    }

    private fun drainOutput(file: File) {
        try {
            if (!file.exists()) return
            val len = file.length()
            if (len <= readOffset) return
            RandomAccessFile(file, "r").use { raf ->
                raf.seek(readOffset)
                val buf = ByteArray((len - readOffset).toInt().coerceAtMost(16384))
                val n = raf.read(buf)
                if (n > 0) {
                    readOffset += n
                    eventSink?.success(mapOf(
                        "type" to "output",
                        "data" to String(buf, 0, n, Charsets.UTF_8)
                    ))
                }
            }
        } catch (e: Exception) {
            /* yoksay */
        }
    }

    private fun stopPolling() {
        pollRunnable?.let { handler.removeCallbacks(it) }
        pollRunnable = null
    }

    private fun cleanup() {
        stopPolling()
        currentOutFile = null
        currentExitFile = null
        currentPidFile = null
        currentSessionId = null
        readOffset = 0L
    }

    private fun stopCurrent() {
        val pidFile = currentPidFile
        val pid = try {
            pidFile?.readText()?.trim()?.toIntOrNull()
        } catch (e: Exception) {
            null
        }
        if (pid != null) {
            // Termux içinde kill çalıştır
            val intent = Intent().apply {
                setClassName(termuxPackage, "com.termux.app.RunCommandService")
                action = "com.termux.RUN_COMMAND"
                putExtra("com.termux.RUN_COMMAND_PATH",
                    "/data/data/com.termux/files/usr/bin/bash")
                putExtra("com.termux.RUN_COMMAND_ARGUMENTS",
                    arrayOf("-c", "kill -TERM $pid 2>/dev/null; kill -9 $pid 2>/dev/null"))
                putExtra("com.termux.RUN_COMMAND_BACKGROUND", true)
            }
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    startForegroundService(intent)
                } else {
                    startService(intent)
                }
            } catch (e: Exception) {
                /* yoksay */
            }
        }
        cleanup()
    }

    private fun isRunning(): Boolean {
        val pidFile = currentPidFile ?: return false
        val pid = try {
            pidFile.readText().trim().toIntOrNull()
        } catch (e: Exception) {
            null
        } ?: return false
        return try {
            val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            am.runningAppProcesses?.any { it.pid == pid } ?: false ||
                File("/proc/$pid").exists()
        } catch (e: Exception) {
            File("/proc/$pid").exists()
        }
    }

    override fun onDestroy() {
        stopPolling()
        super.onDestroy()
    }
}
