package com.pinchukovartur.budget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context

/// Минималистичный виджет 4×1: дневной лимит, потрачено за месяц, дни до
/// конца месяца и кнопка «+». Данные и отрисовка — общие с «Сводкой месяца»
/// (BudgetWidgetProvider.build с mini = true).
class BudgetWidgetMiniProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val views = BudgetWidgetProvider.build(context, mini = true)
        for (id in ids) manager.updateAppWidget(id, views)
    }
}
