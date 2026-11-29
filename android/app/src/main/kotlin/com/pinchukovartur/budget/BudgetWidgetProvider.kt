package com.pinchukovartur.budget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.util.Calendar

/// Виджет «Сводка месяца»: дневной лимит, потрачено за месяц, ближайшие
/// неоплаченные платежи и кнопка «+ Расход».
///
/// Сам виджет ничего не считает: сводку присылает приложение после каждого
/// сохранения (lib/services/widget_summary.dart). Дневной лимит виджет
/// пересчитывает при смене дня — Android обновляет его раз в 30 минут
/// (updatePeriodMillis в res/xml/budget_widget_info.xml).
class BudgetWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val views = build(context, mini = false)
        for (id in ids) manager.updateAppWidget(id, views)
    }

    companion object {
        private const val PREFS = "budget_widget"
        private const val KEY_SUMMARY = "summary"

        private val PAYMENT_ROWS = listOf(
            Triple(R.id.pay1, R.id.pay1_title, R.id.pay1_amount),
            Triple(R.id.pay2, R.id.pay2_title, R.id.pay2_amount),
            Triple(R.id.pay3, R.id.pay3_title, R.id.pay3_amount),
        )
        private val PAYMENT_DUES = listOf(R.id.pay1_due, R.id.pay2_due, R.id.pay3_due)

        /// Сохранить сводку из приложения и перерисовать все виджеты.
        fun save(context: Context, json: String) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .edit().putString(KEY_SUMMARY, json).apply()
            refresh(context)
        }

        /// Попросить лаунчер добавить виджет на рабочий стол (Android 8+).
        /// Возвращает false, если лаунчер так не умеет — тогда виджет
        /// добавляют вручную из списка виджетов.
        fun requestPin(context: Context): Boolean {
            if (android.os.Build.VERSION.SDK_INT < android.os.Build.VERSION_CODES.O) return false
            val manager = AppWidgetManager.getInstance(context)
            if (!manager.isRequestPinAppWidgetSupported) return false
            return manager.requestPinAppWidget(
                ComponentName(context, BudgetWidgetProvider::class.java), null, null)
        }

        /// Перерисовать оба виджета: «Сводку месяца» и минималистичный.
        fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            for ((cls, mini) in listOf(
                BudgetWidgetProvider::class.java to false,
                BudgetWidgetMiniProvider::class.java to true,
            )) {
                val ids = manager.getAppWidgetIds(ComponentName(context, cls))
                if (ids.isEmpty()) continue
                val views = build(context, mini)
                for (id in ids) manager.updateAppWidget(id, views)
            }
        }

        /// [mini] — минималистичный виджет: без месяца и платежей.
        fun build(context: Context, mini: Boolean): RemoteViews {
            val views = RemoteViews(context.packageName,
                if (mini) R.layout.widget_mini else R.layout.widget_summary)
            views.setOnClickPendingIntent(R.id.widget_root, openApp(context, null, 0))
            views.setOnClickPendingIntent(R.id.btn_add, openApp(context, "add_expense", 1))

            val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .getString(KEY_SUMMARY, null)
            if (raw == null) {
                // Виджет поставили, а приложение ещё ни разу не открывали.
                if (!mini) views.setTextViewText(R.id.tv_month,
                    context.getString(R.string.app_name))
                views.setTextViewText(R.id.tv_limit_label,
                    context.getString(R.string.widget_open_app))
                views.setTextViewText(R.id.tv_limit, "—")
                views.setTextViewText(R.id.tv_days, "")
                views.setTextViewText(R.id.tv_spent, "")
                if (!mini) showPayments(views, emptyList(), 0, "")
                return views
            }

            val s = JSONObject(raw)
            val l = s.optJSONObject("labels") ?: JSONObject()
            // Подписи приходят из приложения уже переведёнными; запасной
            // английский — для сводки, сохранённой до появления подписей.
            fun t(key: String, fallback: String) = l.optString(key, fallback)
            val cur = s.optString("currency")
            val free = s.optInt("free")
            val now = Calendar.getInstance()
            val month = String.format("%04d-%02d",
                now.get(Calendar.YEAR), now.get(Calendar.MONTH) + 1)
            val current = s.optString("month") == month

            if (!mini) views.setTextViewText(R.id.tv_month, s.optString("monthLabel"))
            views.setTextViewText(R.id.btn_add, t("add", "+ Expense"))
            views.setTextViewText(R.id.tv_spent,
                t("spent", "spent {amount}")
                    .replace("{amount}", "${money(s.optInt("spent"))} $cur"))

            if (!current) {
                // Наступил новый месяц, а приложение ещё не открывали.
                views.setTextViewText(R.id.tv_limit_label, t("newMonth", "New month"))
                views.setTextViewText(R.id.tv_limit, "—")
                views.setTextViewText(R.id.tv_days, t("openApp", "open the app"))
                views.setInt(R.id.banner, "setBackgroundResource", R.drawable.widget_banner)
            } else {
                val daysLeft = now.getActualMaximum(Calendar.DAY_OF_MONTH) -
                    now.get(Calendar.DAY_OF_MONTH) + 1
                if (free < 0) {
                    views.setTextViewText(R.id.tv_limit_label,
                        t("deficit", "Shortfall until month end"))
                    views.setTextViewText(R.id.tv_limit, "${money(-free)} $cur")
                    views.setInt(R.id.banner, "setBackgroundResource",
                        R.drawable.widget_banner_red)
                } else {
                    views.setTextViewText(R.id.tv_limit_label, t("perDay", "You can spend per day"))
                    views.setTextViewText(R.id.tv_limit, "${money(free / daysLeft)} $cur")
                    views.setInt(R.id.banner, "setBackgroundResource", R.drawable.widget_banner)
                }
                val days = l.optJSONArray("daysLeft")
                views.setTextViewText(R.id.tv_days,
                    if (days != null && daysLeft in 1..days.length())
                        days.getString(daysLeft - 1)
                    else "$daysLeft d left")
            }

            if (mini) return views
            val list = s.optJSONArray("payments")
            val payments = (0 until (list?.length() ?: 0)).map { list!!.getJSONObject(it) }
            views.setTextViewText(R.id.tv_payments_empty,
                t("allPaid", "All payments this month are paid"))
            showPayments(views, payments, s.optInt("paymentsMore"), cur, ::t)
            return views
        }

        private fun showPayments(
            views: RemoteViews, payments: List<JSONObject>, more: Int, cur: String,
            t: (String, String) -> String = { _, fallback -> fallback },
        ) {
            for ((i, row) in PAYMENT_ROWS.withIndex()) {
                val p = payments.getOrNull(i)
                views.setViewVisibility(row.first, if (p == null) View.GONE else View.VISIBLE)
                if (p == null) continue
                views.setTextViewText(row.second, p.optString("title"))
                views.setTextViewText(row.third, "${money(p.optInt("amount"))} $cur")
                val overdue = p.optBoolean("overdue")
                views.setTextViewText(PAYMENT_DUES[i],
                    if (overdue) t("overdue", "overdue")
                    else t("due", "by the {day}").replace("{day}", "${p.optInt("due")}"))
                views.setTextColor(PAYMENT_DUES[i],
                    if (overdue) 0xFFF2C219.toInt() else 0xFF98A3BE.toInt())
            }
            views.setViewVisibility(R.id.tv_payments_empty,
                if (payments.isEmpty()) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.tv_more, if (more > 0) View.VISIBLE else View.GONE)
            views.setTextViewText(R.id.tv_more, t("more", "+{n} more").replace("{n}", "$more"))
        }

        /// Открыть приложение; [action] — команда для Flutter (null — просто открыть).
        private fun openApp(context: Context, action: String?, code: Int): PendingIntent {
            val intent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
                if (action != null) putExtra(MainActivity.EXTRA_ACTION, action)
            }
            return PendingIntent.getActivity(context, code, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        }

        /// «1 265» — тысячи через неразрывный пробел, как в приложении.
        private fun money(n: Int): String {
            val digits = kotlin.math.abs(n).toString()
            val out = StringBuilder()
            for ((i, c) in digits.withIndex()) {
                if (i > 0 && (digits.length - i) % 3 == 0) out.append(' ')
                out.append(c)
            }
            return if (n < 0) "−$out" else out.toString()
        }
    }
}
