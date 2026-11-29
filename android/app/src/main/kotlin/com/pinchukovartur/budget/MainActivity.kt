package com.pinchukovartur.budget

import android.content.ContentValues
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/// Канал `budget/widget` между Flutter и виджетом рабочего стола:
/// - `update` — приложение передаёт сводку месяца (JSON), виджет перерисовывается;
/// - `pin` — попросить лаунчер добавить виджет на рабочий стол;
/// - `initialAction` — команда, с которой приложение открыли из виджета;
/// - `action` (из Kotlin во Flutter) — команда из виджета, пока приложение открыто.
///
/// Канал `budget/export`: `saveToDownloads` кладёт резервную копию
/// в системные «Загрузки».
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var pendingAction: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Команду читаем до super.onCreate: там же создаётся движок Flutter.
        pendingAction = takeAction(intent)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "update" -> {
                        BudgetWidgetProvider.save(this@MainActivity, call.arguments as String)
                        result.success(null)
                    }
                    "pin" -> result.success(BudgetWidgetProvider.requestPin(this@MainActivity))
                    "initialAction" -> {
                        result.success(pendingAction)
                        pendingAction = null
                    }
                    else -> result.notImplemented()
                }
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, EXPORT_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method != "saveToDownloads") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val fileName = call.argument<String>("fileName")
                val content = call.argument<String>("content")
                val mimeType = call.argument<String>("mimeType") ?: "application/json"
                if (fileName == null || content == null) {
                    result.error("ARGS", "fileName and content are required", null)
                    return@setMethodCallHandler
                }
                try {
                    result.success(saveToDownloads(fileName, content, mimeType))
                } catch (e: Exception) {
                    result.error("SAVE_FAILED", e.message, null)
                }
            }
    }

    /** Кладёт текстовый файл в системные «Загрузки», возвращает видимый путь. */
    private fun saveToDownloads(fileName: String, content: String, mimeType: String): String {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            // Android 10+: MediaStore, разрешения не нужны.
            val values = ContentValues().apply {
                put(MediaStore.Downloads.DISPLAY_NAME, fileName)
                put(MediaStore.Downloads.MIME_TYPE, mimeType)
                put(MediaStore.Downloads.IS_PENDING, 1)
            }
            val resolver = contentResolver
            val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                ?: throw IllegalStateException("MediaStore insert failed")
            resolver.openOutputStream(uri)?.use {
                it.write(content.toByteArray(Charsets.UTF_8))
            } ?: throw IllegalStateException("openOutputStream failed")
            values.clear()
            values.put(MediaStore.Downloads.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
            return Environment.DIRECTORY_DOWNLOADS + "/" + fileName
        }
        // Android 8–9: прямая запись; без разрешения на хранилище бросит
        // исключение — Dart-слой сохранит копию в папку приложения.
        @Suppress("DEPRECATION")
        val dir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        dir.mkdirs()
        val file = File(dir, fileName)
        file.writeText(content, Charsets.UTF_8)
        return file.absolutePath
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        takeAction(intent)?.let { channel?.invokeMethod("action", it) }
    }

    /// Команда из виджета; убираем её из интента, чтобы при пересоздании
    /// экрана окно траты не открывалось повторно.
    private fun takeAction(intent: Intent?): String? {
        val action = intent?.getStringExtra(EXTRA_ACTION) ?: return null
        intent.removeExtra(EXTRA_ACTION)
        return action
    }

    companion object {
        const val CHANNEL = "budget/widget"
        const val EXPORT_CHANNEL = "budget/export"
        const val EXTRA_ACTION = "budget_action"
    }
}
