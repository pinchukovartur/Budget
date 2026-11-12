import '../data/budget_data.dart';
import '../data/budget_tx.dart';
import '../data/planned.dart';

enum PlannedStatus { bought, upcoming, missed }

/// Запланированная трата месяца + запись о покупке, если есть.
class PlannedRow {
  PlannedRow(this.item, this.tx, this.status);

  final PlannedExpense item;

  /// Запись-покупка; null — ещё не куплено.
  final BudgetTx? tx;
  final PlannedStatus status;

  bool get bought => tx != null;

  /// Фактическая сумма для купленного, плановая — для остальных.
  int get amount => tx?.amount ?? item.amount;
}

/// Итоги запланированных трат месяца.
class PlannedTotals {
  PlannedTotals(this.plan, this.bought, this.open);

  final int plan;
  final int bought;

  /// Ещё не куплено — эта сумма резервируется.
  final int open;
}

/// Запланированные траты месяца по дате. Не купленная до даты трата
/// прошлого дня — «не куплено» (её можно перенести).
List<PlannedRow> plannedRows(
    BudgetData data, String monthKey, String todayIso) {
  final rows = <PlannedRow>[];
  for (final p in data.planned) {
    if (p.monthKey != monthKey) continue;
    BudgetTx? tx;
    for (final t in data.txs) {
      if (t.plannedId == p.id) {
        tx = t;
        break;
      }
    }
    final status = tx != null
        ? PlannedStatus.bought
        : p.date.compareTo(todayIso) < 0
            ? PlannedStatus.missed
            : PlannedStatus.upcoming;
    rows.add(PlannedRow(p, tx, status));
  }
  rows.sort((a, b) => a.item.date.compareTo(b.item.date));
  return rows;
}

PlannedTotals plannedTotals(List<PlannedRow> rows) {
  var bought = 0, open = 0;
  for (final r in rows) {
    if (r.bought) {
      bought += r.amount;
    } else {
      open += r.amount;
    }
  }
  return PlannedTotals(bought + open, bought, open);
}
