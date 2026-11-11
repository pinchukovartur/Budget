package com.pinchukovartur.budget

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// Канал `budget/widget` между Flutter и виджетом рабочего стола:
/// - `update` — приложение передаёт сводку месяца (JSON), виджет перерисовывается;
/// - `pin` — попросить лаунчер добавить виджет на рабочий стол;
/// - `initialAction` — команда, с которой приложение открыли из виджета;
/// - `action` (из Kotlin во Flutter) — команда из виджета, пока приложение открыто.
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
        const val EXTRA_ACTION = "budget_action"
    }
}
