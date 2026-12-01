import '../data/budget_data.dart';
import '../data/passive.dart';
import '../data/stash.dart';
import 'fmt.dart';
import 'payments.dart';
import 'stash.dart';

/// Валюты, которым нужен курс: все коды, кроме валюты бюджета.
List<String> rateCurrencies(String budgetCode) => [
      for (final c in ['USD', 'EUR', 'RUB', 'BYN'])
        if (c != budgetCode) c,
    ];

/// Курс [code] к валюте бюджета: из Настроек, иначе последний курс
/// валютного источника дохода; 0 — курс неизвестен.
double rateOf(BudgetData data, String code) {
  if (code == baseCurrency || code == data.currency) return 1;
  final r = data.rates[code];
  if (r != null && r > 0) return r;
  for (final p in data.passive) {
    if (p.currency == code && p.fx > 0) return p.fx;
  }
  return 0;
}

enum CapitalSource {
  /// Введено вручную в Настройках.
  saving,

  /// Вклад из «Доходов».
  deposit,

  /// Копилка или кубышка из «Запланированных».
  stash,
}

/// Строка капитала: откуда деньги и сколько это в валюте бюджета.
class CapitalLine {
  CapitalLine({
    required this.source,
    required this.id,
    required this.title,
    required this.base,
    this.bank = '',
    this.amount = 0,
    this.currency = baseCurrency,
    this.noRate = false,
  });

  final CapitalSource source;
  final String id;
  final String title;
  final String bank;

  /// Сумма в своей валюте.
  final double amount;
  final String currency;

  /// В валюте бюджета; 0, если курса нет ([noRate]).
  final int base;
  final bool noRate;

  bool get foreign => currency != baseCurrency;
}

/// Весь капитал на дату [todayIso]: сбережения из Настроек, вклады из
/// «Доходов» и копилки с кубышками. Взносы в накопление-депозит уже
/// пополнили капитал вклада, поэтому такое накопление не считается
/// второй раз.
List<CapitalLine> capitalLines(BudgetData data, String todayIso) {
  final month = monthKeyOf(todayIso);
  final lines = <CapitalLine>[];

  CapitalLine line(CapitalSource src, String id, String title, String bank,
      double amount, String currency) {
    final rate = rateOf(data, currency);
    return CapitalLine(
      source: src,
      id: id,
      title: title,
      bank: bank,
      amount: amount,
      currency: currency == data.currency ? baseCurrency : currency,
      base: (amount * rate).round(),
      noRate: rate <= 0,
    );
  }

  for (final s in data.savings) {
    lines.add(line(
        CapitalSource.saving, s.id, s.title, s.bank, s.amount, s.currency));
  }

  final deposits = <String>{};
  for (final p in data.passive) {
    if (p.type != PassiveType.deposit.name || !p.visibleIn(month)) continue;
    if (p.closeDate != null && p.closeDate!.compareTo(todayIso) < 0) continue;
    final balance = p.balanceAt(todayIso);
    if (balance <= 0) continue;
    deposits.add(p.id);
    lines.add(line(
        CapitalSource.deposit, p.id, p.title, p.bank, balance, p.currency));
  }

  for (final r in stashRows(data, month)) {
    if (r.total <= 0) continue;
    if (r.stash.kind == StashKind.deposit &&
        deposits.contains(r.stash.depositId)) {
      continue;
    }
    lines.add(CapitalLine(
      source: CapitalSource.stash,
      id: r.stash.id,
      title: r.stash.title,
      base: r.total,
      amount: r.total.toDouble(),
    ));
  }
  return lines;
}

/// Сколько месяцев проживём на капитал, если доход пропадёт.
class Cushion {
  Cushion({
    required this.capital,
    required this.payments,
    required this.living,
    required this.livingMonths,
    required this.deferrable,
    required this.noRate,
  });

  /// Весь капитал в валюте бюджета.
  final int capital;

  /// Ежемесячные платежи по плану текущего месяца.
  final int payments;

  /// Прочие траты в месяц: среднее за последние полные месяцы.
  final int living;

  /// За сколько полных месяцев взято среднее (0 — данных ещё нет).
  final int livingMonths;

  /// Платежи статьи с отсрочкой ([BudgetData.deferArticleId]).
  final int deferrable;

  /// Есть суммы в валюте без курса — они не вошли в капитал.
  final bool noRate;

  /// Нужно в месяц.
  int get monthly => payments + living;

  /// Нужно в месяц при отсрочке.
  int get monthlyDeferred => monthly - deferrable;

  /// На сколько месяцев хватит; null — считать не из чего.
  double? get months => monthly > 0 ? capital / monthly : null;

  /// То же с отсрочкой; null — отсрочка не выбрана.
  double? get monthsDeferred =>
      deferrable > 0 && monthlyDeferred > 0 ? capital / monthlyDeferred : null;
}

/// Подушка за месяцев [target] — цель по умолчанию 6.
const cushionTarget = 6;

/// Последних полных месяцев для средних трат.
const livingWindow = 3;

Cushion cushionOf(BudgetData data, String todayIso) {
  final month = monthKeyOf(todayIso);
  final lines = capitalLines(data, todayIso);
  final rows = paymentRows(data, month, todayIso);

  // Прочие траты — без оплат ежемесячных платежей: они уже в [payments].
  final first = data.txs.isEmpty
      ? month
      : data.txs
          .map((t) => t.monthKey)
          .reduce((a, b) => a.compareTo(b) < 0 ? a : b);
  var living = 0, n = 0;
  for (var i = 1; i <= livingWindow; i++) {
    final k = addMonths(month, -i);
    if (k.compareTo(first) < 0) break;
    n++;
    for (final t in data.txs) {
      if (t.monthKey == k && t.isExpense && t.paymentId.isEmpty) {
        living += t.amount;
      }
    }
  }

  final defer = data.deferArticleId;
  return Cushion(
    capital: lines.fold(0, (s, l) => s + l.base),
    payments: monthlyTotals(rows).plan,
    living: n == 0 ? 0 : (living / n).round(),
    livingMonths: n,
    deferrable: defer.isEmpty
        ? 0
        : rows
            .where((r) =>
                r.payment.articleId == defer && (r.tx != null || !r.paused))
            .fold(0, (s, r) => s + r.amount),
    noRate: lines.any((l) => l.noRate),
  );
}
