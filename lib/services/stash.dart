import '../data/budget_data.dart';
import '../data/budget_tx.dart';
import '../data/passive.dart';
import '../data/stash.dart';
import 'passive.dart';

/// Накопление в листаемом месяце.
class StashRow {
  StashRow(this.stash, this.total, this.monthTxs, this.deposit);

  final Stash stash;

  /// Отложено всего по этот месяц включительно.
  final int total;

  /// Взносы этого месяца, новые сверху.
  final List<BudgetTx> monthTxs;

  /// Вклад, который пополняет депозит; null — не депозит или вклад удалён.
  final PassiveSource? deposit;

  int get month => monthTxs.fold(0, (s, t) => s + t.amount);

  /// Доля собранного от цели, 0–1; null — цели нет.
  double? get progress =>
      stash.goal > 0 ? (total / stash.goal).clamp(0.0, 1.0) : null;
}

/// Накопления (кроме удалённых): кубышка, копилки, депозиты.
List<StashRow> stashRows(BudgetData data, String monthKey) {
  final rows = <StashRow>[];
  for (final s in data.stashes) {
    if (s.archived) continue;
    var total = 0;
    final month = <BudgetTx>[];
    for (final t in data.txs) {
      if (t.stashId != s.id || t.monthKey.compareTo(monthKey) > 0) continue;
      total += t.amount;
      if (t.monthKey == monthKey) month.add(t);
    }
    month.sort((a, b) => b.date.compareTo(a.date));
    final deposit =
        s.kind == StashKind.deposit ? data.passiveById(s.depositId) : null;
    rows.add(StashRow(s, total, month, deposit));
  }
  rows.sort((a, b) => a.stash.kind.index.compareTo(b.stash.kind.index));
  return rows;
}

/// Отложено всего в кубышки по месяц [monthKey] — подушка безопасности.
int reserveTotal(BudgetData data, String monthKey) => stashRows(data, monthKey)
    .where((r) => r.stash.kind == StashKind.reserve)
    .fold(0, (s, r) => s + r.total);

/// Вклады, которые можно пополнять.
List<PassiveSource> depositOptions(BudgetData data, String monthKey) => [
      for (final s in data.passive)
        if (s.type == PassiveType.deposit.name && s.visibleIn(monthKey)) s,
    ];

/// Пополнение (или отмена пополнения при [sign] = -1) вклада на [amount]
/// в валюте бюджета: капитал растёт, доход вклада без капитализации
/// пересчитывается по ставке.
void topUpDeposit(PassiveSource s, int amount, {int sign = 1}) {
  final foreign = s.currency != baseCurrency && s.fx > 0;
  final delta = foreign ? amount / s.fx : amount.toDouble();
  s.capital = ((s.capital + sign * delta) * 100).round() / 100;
  if (s.capital < 0) s.capital = 0;
  if (!s.capitalize && s.rate > 0) {
    s.amount = depositMonthly(s.capital, s.rate);
  }
}
