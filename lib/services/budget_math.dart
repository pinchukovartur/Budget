import 'package:pinch_l10n/pinch_l10n.dart';

import '../data/budget_data.dart';
import '../data/budget_tx.dart';
import 'fmt.dart';

/// Строка категории на экранах «Месяц» и «Аналитика».
class CatRow {
  CatRow({
    required this.name,
    required this.color,
    required this.amount,
    required this.pct,
    required this.note,
    required this.overLimit,
    required this.delta,
    required this.deltaUp,
  });

  final String name;
  final int color;
  final int amount;

  /// Доля от самой большой категории, 0–100 — ширина мини-бара.
  final int pct;

  /// «остаток лимита» / «+перерасход» / «N%» от расхода.
  final String note;
  final bool overLimit;

  /// «+12%» к прошлому месяцу / «−8%» / «новое» / «без изм.».
  final String delta;

  /// null — нейтрально, true — рост (красный), false — экономия (зелёный).
  final bool? deltaUp;
}

/// Сводка одного месяца.
class MonthStats {
  MonthStats({
    required this.monthKey,
    required this.income,
    required this.spent,
    required this.rows,
  });

  final String monthKey;
  final int income;
  final int spent;
  final List<CatRow> rows;

  int get left => income - spent;
}

/// Ключи всех месяцев с записями + текущий, по возрастанию.
List<String> monthKeys(BudgetData data, String todayIso) {
  final set = <String>{for (final t in data.txs) t.monthKey};
  set.add(monthKeyOf(todayIso));
  final keys = set.toList()..sort();
  return keys;
}

List<BudgetTx> txsOfMonth(BudgetData data, String monthKey) => [
      for (final t in data.txs)
        if (t.monthKey == monthKey) t
    ];

/// Сумма приходов ([income]) или расходов. Взносы в накопления —
/// не расход: они считаются отдельно ([sumSaved]).
int sumOf(Iterable<BudgetTx> txs, {required bool income}) {
  var s = 0;
  for (final t in txs) {
    if (income ? t.isIncome : t.isExpense) s += t.amount;
  }
  return s;
}

/// Сумма взносов в накопления.
int sumSaved(Iterable<BudgetTx> txs) {
  var s = 0;
  for (final t in txs) {
    if (t.isSaving) s += t.amount;
  }
  return s;
}

Map<String, int> spentByCat(Iterable<BudgetTx> txs) {
  final map = <String, int>{};
  for (final t in txs) {
    if (t.isExpense) map[t.cat] = (map[t.cat] ?? 0) + t.amount;
  }
  return map;
}

/// Полная сводка месяца [monthKey]; [prevKey] — предыдущий месяц для дельт.
MonthStats monthStats(
  BudgetData data,
  String monthKey, {
  String? prevKey,
  required String todayIso,
}) {
  final list = txsOfMonth(data, monthKey);
  var income = sumOf(list, income: true);
  if (income == 0 && monthKey == monthKeyOf(todayIso)) income = data.plan;
  final spent = sumOf(list, income: false);

  final byCat = spentByCat(list);
  final prevByCat = prevKey == null
      ? const <String, int>{}
      : spentByCat(txsOfMonth(data, prevKey));

  final entries = byCat.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final maxCat = entries.isEmpty ? 1 : entries.first.value;

  final rows = <CatRow>[];
  for (final e in entries) {
    final limit = data.catByName(e.key)?.limit ?? 0;
    final over = limit > 0 && e.value > limit;
    final prev = prevByCat[e.key] ?? 0;
    final int? deltaPct =
        prev == 0 ? null : (((e.value - prev) / prev) * 100).round();
    rows.add(CatRow(
      name: e.key,
      color: data.colorOf(e.key),
      amount: e.value,
      pct: ((e.value / maxCat) * 100).round(),
      note: limit > 0
          ? (over ? '+${money(e.value - limit)}' : money(limit - e.value))
          : '${((e.value / (spent == 0 ? 1 : spent)) * 100).round()}%',
      overLimit: over,
      delta: deltaPct == null
          ? tr('новое')
          : deltaPct == 0
              ? tr('без изм.')
              : deltaPct > 0
                  ? '+$deltaPct%'
                  : '−${deltaPct.abs()}%',
      deltaUp: deltaPct == null || deltaPct == 0 ? null : deltaPct > 0,
    ));
  }

  return MonthStats(
      monthKey: monthKey, income: income, spent: spent, rows: rows);
}

/// Инсайт для «Аналитики»: категория с максимальным изменением к прошлому
/// месяцу. null — данных мало.
({String title, String body})? biggestMover(
    BudgetData data, String monthKey, String prevKey) {
  final now = spentByCat(txsOfMonth(data, monthKey));
  final prev = spentByCat(txsOfMonth(data, prevKey));
  String? bestName;
  var bestPct = 0;
  var bestDiff = 0;
  for (final e in now.entries) {
    final p = prev[e.key] ?? 0;
    if (p == 0) continue;
    final pct = (((e.value - p) / p) * 100).round();
    if (pct != 0 && pct.abs() > bestPct.abs()) {
      bestName = e.key;
      bestPct = pct;
      bestDiff = e.value - p;
    }
  }
  if (bestName == null) return null;
  final prevName = monthsDat[monthNum(prevKey) - 1];
  final amount = '${money(bestDiff.abs())} $cur';
  return bestPct > 0
      ? (
          title: tr('{category}: +{pct}% к {month}',
              {'category': bestName, 'pct': bestPct, 'month': prevName}),
          body: tr(
              'Разница {amount}. Если вернуться к прошлому уровню, остаток '
              'вырастет на столько же.',
              {'amount': amount})
        )
      : (
          title: tr('{category}: −{pct}% к {month}',
              {'category': bestName, 'pct': bestPct.abs(), 'month': prevName}),
          body: tr(
              'Экономия {amount} относительно прошлого месяца. Хороший темп, '
              'так держать.',
              {'amount': amount})
        );
}
