package com.sqlveyat.app

import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.RandomAccessFile
import java.util.UUID

/**
 * Termux köprüsü.
 *
 * Mimari (v2.200.0 — Permission Denied 126 düzeltmesi):
 *   • Betik İÇERİĞİ `bash -c "<içerik>"` olarak RUN_COMMAND'a verilir.
 *     Termux uygulamanın özel dizinindeki .sh dosyasına dokunmaz.
 *   • Çıktı/PID/exit dosyaları PAYLAŞILAN depoda (/sdcard/.sqlveyat_out).
 *     Termux oraya yazar, uygulama oradan okur (scoped storage uyumlu).
 *   • Her komut kendi Session nesnesinde izlenir → eşzamanlı komutlar
 *     birbirine karışmaz.
 *   • Etkileşimli kabuk (bash) çıktı yakalamadan terminal oturumu açar.
 */
class MainActivity : FlutterActivity() {

    private val methodChannel = "com.sqlveyat.app/termux"
    private val eventChannel = "com.sqlveyat.app/termux/output"
    private val termuxPackage = "com.termux"
    private val runPermission = "com.termux.permission.RUN_COMMAND"
    private val bashPath = "/data/data/com.termux/files/usr/bin/bash"

    private var eventSink: EventChannel.EventSink? = null
    private val handler = Handler(Looper.getMainLooper())

    /** Tek bir çalışan komutun izleme durumu. */
    private class Session(
        val id: String,
        val out: File,
        val exit: File,
        val pid: File,
    ) {
        var offset: Long = 0L
        var runnable: Runnable? = null
        @Volatile var done = false
    }

    private val sessions = HashMap<String, Session>()
    private var lastSessionId: String? = null

    private val outDir: File by lazy {
        File(Environment.getExternalStorageDirectory(), ".sqlveyat_out").apply { mkdirs() }
    }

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
                    "openTermuxPermission" -> { openTermuxPermission(); result.success(null) }
                    "requestStoragePermission" -> { requestStoragePermission(); result.success(null) }
                    "openTermux" -> { openTermux(); result.success(null) }
                    "provision" -> result.success(provision())
                    "run" -> {
                        val command = call.argument<String>("command")
                        val background = call.argument<Boolean>("background") ?: false
                        val interactive = call.argument<Boolean>("interactive") ?: false
                        if (command == null) {
                            result.error("NO_COMMAND", "Komut boş", null)
                        } else {
                            result.success(run(command, background, interactive))
                        }
                    }
                    "stop" -> { stopCurrent(); result.success(null) }
                    "isRunning" -> result.success(isRunning())
                    else -> result.notImplemented()
                }
            }
    }

    // ── Ortam kontrolü ───────────────────────────────────────────────

    private fun checkEnvironment(): String {
        if (!isTermuxInstalled()) return "not_installed"
        if (!hasRunPermission()) return "no_permission"
        if (!hasStoragePermission()) return "no_storage"
        return "ready"
    }

    private fun hasStoragePermission(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            return Environment.isExternalStorageManager()
        }
        return checkSelfPermission(android.Manifest.permission.WRITE_EXTERNAL_STORAGE) ==
            PackageManager.PERMISSION_GRANTED
    }

    private fun requestStoragePermission() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                startActivity(
                    Intent(android.provider.Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION,
                        Uri.parse("package:$packageName"))
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                )
            } else {
                requestPermissions(
                    arrayOf(android.Manifest.permission.WRITE_EXTERNAL_STORAGE), 1001)
            }
        } catch (e: Exception) { /* yoksay */ }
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
                startActivity(
                    Intent(Intent.ACTION_VIEW,
                        Uri.parse("https://f-droid.org/packages/com.termux/"))
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                )
            }
        } catch (e: Exception) { /* yoksay */ }
    }

    // ── Depo hazırlama ───────────────────────────────────────────────

    private fun provision(): String {
        if (checkEnvironment() != "ready") return "Termux hazır değil."
        val script = """
            set -e
            cd ~
            # /sdcard erişimi için depolama izni (yoksa sorar)
            [ -d ~/storage ] || termux-setup-storage || true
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
        run(script, false, false)
        return "Hazırlık başlatıldı."
    }

    // ── Komut çalıştırma ─────────────────────────────────────────────

    private fun run(command: String, background: Boolean, interactive: Boolean): String? {
        val env = checkEnvironment()
        if (env != "ready") {
            val neden = when (env) {
                "not_installed" -> "[HATA] Termux kurulu değil.\n"
                "no_permission" -> "[HATA] Termux izni yok — Termux'ta 'allow-external-apps=true' ayarla ve yeniden aç.\n"
                "no_storage" -> "[HATA] Depolama izni yok — 'Tüm dosyalara erişim' iznini ver.\n"
                else -> "[HATA] Termux hazır değil.\n"
            }
            eventSink?.success(mapOf("type" to "output", "data" to neden))
            eventSink?.success(mapOf("type" to "exit", "code" to 126))
            return null
        }

        // Etkileşimli kabuk: çıktı yakalanmaz, doğrudan terminal oturumu açılır.
        if (interactive) {
            val id = UUID.randomUUID().toString().take(8)
            val intent = Intent().apply {
                setClassName(termuxPackage, "com.termux.app.RunCommandService")
                action = "com.termux.RUN_COMMAND"
                putExtra("com.termux.RUN_COMMAND_PATH", bashPath)
                putExtra("com.termux.RUN_COMMAND_ARGUMENTS", arrayOf<String>())
                putExtra("com.termux.RUN_COMMAND_WORKDIR", "/data/data/com.termux/files/home")
                putExtra("com.termux.RUN_COMMAND_BACKGROUND", false)
                putExtra("com.termux.RUN_COMMAND_SESSION_ACTION", "0")
            }
            if (!launchService(intent)) return null
            lastSessionId = id
            return id
        }

        val id = UUID.randomUUID().toString().take(8)
        val out = File(outDir, "$id.out").apply { writeText("") }
        val exit = File(outDir, "$id.exit").apply { delete() }
        val pid = File(outDir, "$id.pid").apply { delete() }

        // Betik içeriği bash -c ile gider; dış .sh dosyası YOK.
        // Alt shell ( ) kullanılıyor: kullanıcı betiği `exit N` çağırırsa
        // sadece alt shell biter, $? yakalanıp exit dosyasına yazılır.
        val body = """
            cd ~/SQL_VEYAT 2>/dev/null || cd ~
            echo $$ > "${pid.absolutePath}"
            (
            $command
            ) > "${out.absolutePath}" 2>&1
            echo $? > "${exit.absolutePath}"
        """.trimIndent()

        val session = Session(id, out, exit, pid)
        sessions[id] = session
        lastSessionId = id

        val intent = Intent().apply {
            setClassName(termuxPackage, "com.termux.app.RunCommandService")
            action = "com.termux.RUN_COMMAND"
            putExtra("com.termux.RUN_COMMAND_PATH", bashPath)
            putExtra("com.termux.RUN_COMMAND_ARGUMENTS", arrayOf("-c", body))
            putExtra("com.termux.RUN_COMMAND_WORKDIR", "/data/data/com.termux/files/home")
            putExtra("com.termux.RUN_COMMAND_BACKGROUND", background)
            putExtra("com.termux.RUN_COMMAND_SESSION_ACTION", "0")
        }

        if (!launchService(intent)) {
            sessions.remove(id)
            return null
        }
        startPolling(session)
        return id
    }

    private fun launchService(intent: Intent): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent)
            } else {
                startService(intent)
            }
            true
        } catch (e: Exception) {
            eventSink?.success(mapOf("type" to "output", "data" to
                "[HATA] Termux servisi başlatılamadı: ${e.message}\n"))
            eventSink?.success(mapOf("type" to "exit", "code" to 126))
            false
        }
    }

    private fun startPolling(session: Session) {
        val r = object : Runnable {
            override fun run() {
                if (session.done) return
                drainOutput(session)
                if (session.exit.exists()) {
                    drainOutput(session)
                    val code = session.exit.readText().trim().toIntOrNull() ?: -1
                    eventSink?.success(mapOf("type" to "exit", "code" to code))
                    session.done = true
                    sessions.remove(session.id)
                    return
                }
                handler.postDelayed(this, 250)
            }
        }
        session.runnable = r
        handler.post(r)
    }

    private fun drainOutput(session: Session) {
        try {
            val file = session.out
            if (!file.exists()) return
            val len = file.length()
            if (len <= session.offset) return
            RandomAccessFile(file, "r").use { raf ->
                raf.seek(session.offset)
                val buf = ByteArray((len - session.offset).toInt().coerceAtMost(16384))
                val n = raf.read(buf)
                if (n > 0) {
                    session.offset += n
                    eventSink?.success(mapOf(
                        "type" to "output",
                        "data" to String(buf, 0, n, Charsets.UTF_8)
                    ))
                }
            }
        } catch (e: Exception) { /* yoksay */ }
    }

    private fun stopCurrent() {
        val id = lastSessionId ?: return
        val s = sessions[id] ?: return
        val pid = try { s.pid.readText().trim().toIntOrNull() } catch (e: Exception) { null }
        if (pid != null) {
            val intent = Intent().apply {
                setClassName(termuxPackage, "com.termux.app.RunCommandService")
                action = "com.termux.RUN_COMMAND"
                putExtra("com.termux.RUN_COMMAND_PATH", bashPath)
                putExtra("com.termux.RUN_COMMAND_ARGUMENTS",
                    arrayOf("-c", "kill -TERM $pid 2>/dev/null; kill -9 $pid 2>/dev/null"))
                putExtra("com.termux.RUN_COMMAND_BACKGROUND", true)
            }
            launchService(intent)
        }
        s.runnable?.let { handler.removeCallbacks(it) }
        s.done = true
        sessions.remove(id)
        lastSessionId = null
    }

    private fun isRunning(): Boolean {
        val id = lastSessionId ?: return false
        return sessions.containsKey(id)
    }

    override fun onDestroy() {
        sessions.values.forEach { it.runnable?.let { r -> handler.removeCallbacks(r) } }
        super.onDestroy()
    }
}
