import 'package:pinch_l10n/pinch_l10n.dart';

import '../data/budget_data.dart';
import 'fmt.dart';
import 'home.dart';
import 'payments.dart';

/// Сводка текущего месяца для виджета рабочего стола «Сводка месяца».
///
/// Виджет — нативный (android/.../BudgetWidgetProvider.kt) и сам ничего не
/// считает: приложение после каждого сохранения передаёт ему эту сводку.
/// Дневной лимит виджет пересчитывает сам при смене дня по [free] и
/// [monthKey] — чтобы цифра не устаревала, пока приложение закрыто.
Map<String, Object?> widgetSummary(BudgetData data, String todayIso) {
  final month = monthKeyOf(todayIso);
  final s = homeSummary(data, month, todayIso);
  final rows = [
    for (final r in paymentRows(data, month, todayIso))
      if (r.tx == null && !r.paused) r,
  ]..sort((a, b) => a.payment.due.compareTo(b.payment.due));

  return {
    'month': month,
    'monthLabel': monthsNom[monthNum(month) - 1],
    'currency': cur,
    'free': s.free,
    'spent': s.spent,
    'received': s.received,
    'unpaid': s.unpaid,
    'payments': [
      for (final r in rows.take(3))
        {
          'title': r.payment.title,
          'amount': r.amount,
          'due': r.payment.due,
          'overdue': r.status == PayStatus.overdue,
        },
    ],
    'paymentsMore': rows.length > 3 ? rows.length - 3 : 0,
    // Подписи на языке приложения: виджет сам не переводит. Шаблоны
    // с {n}/{amount} Kotlin заполняет сам; daysLeft — готовые строки
    // для 1…31 дня, потому что дни до конца месяца виджет считает сам.
    'labels': {
      'title': tr('Бюджет'),
      'add': tr('+ Расход'),
      'perDay': tr('Можно тратить в день'),
      'deficit': tr('Дефицит до конца месяца'),
      'newMonth': tr('Новый месяц'),
      'openApp': tr('откройте приложение'),
      'spent': tr('потрачено {amount}'),
      'overdue': tr('просрочен'),
      'due': tr('до {day}-го'),
      'more': tr('ещё {n}'),
      'allPaid': tr('Все платежи месяца оплачены'),
      'daysLeft': [
        for (var d = 1; d <= 31; d++)
          trn('{n} день до конца|{n} дня до конца|{n} дней до конца', d),
      ],
    },
  };
}
