import 'package:pinch_l10n/pinch_l10n.dart';

import '../data/budget_data.dart';
import '../data/budget_tx.dart';
import '../data/passive.dart';
import 'fmt.dart';
import 'payments.dart';

/// Ожидаемая выплата месяца: день и сумма в валюте бюджета.
typedef Payout = ({int day, int amount});

/// Источник в конкретном месяце.
class PassiveRow {
  PassiveRow(this.source, this.txs, this.covers,
      {required this.paused, required this.monthKey});

  final PassiveSource source;
  final String monthKey;

  /// Полученные выплаты месяца по дате.
  final List<BudgetTx> txs;

  /// Платежи месяца, которые оплачиваются из этого источника.
  final List<PaymentRow> covers;
  final bool paused;

  /// Вклад с капитализацией закрывается в этом месяце — ждём доход.
  bool get closing => source.capitalize && source.closeMonth == monthKey;

  /// Выплаты, положенные в этом месяце. У вклада с капитализацией —
  /// только доход при закрытии.
  List<Payout> get payouts {
    if (source.capitalize) {
      return closing
          ? [
              (
                day: int.parse(source.closeDate!.substring(8, 10)),
                amount: source.baseProfitAtClose,
              ),
            ]
          : const [];
    }
    // В месяце открытия вклада проценты ещё не набежали — первая
    // выплата в следующем месяце.
    if (opening) return const [];
    final amounts = source.basePayouts;
    return [
      for (var i = 0; i < amounts.length; i++)
        (day: source.days.isEmpty ? 1 : source.days[i], amount: amounts[i]),
    ];
  }

  /// Вклад с выплатами открыт в этом месяце (или позже) — выплат ещё нет.
  bool get opening {
    final open = source.openDate;
    return !source.capitalize &&
        source.type == PassiveType.deposit.name &&
        open != null &&
        monthKey.compareTo(monthKeyOf(open)) <= 0;
  }

  /// Дата первой выплаты вклада, открытого в этом месяце; иначе null.
  String? get firstPayoutDate {
    if (!opening) return null;
    final next = addMonths(monthKeyOf(source.openDate!), 1);
    final day = (source.days.isEmpty ? 1 : source.days.first)
        .clamp(1, daysInMonth(next));
    return '$next-${day.toString().padLeft(2, '0')}';
  }

  int get receivedCount => txs.length;

  /// Дата выплаты месяца yyyy-MM-dd.
  String payoutDate(Payout p) => closing
      ? source.closeDate!
      : '$monthKey-${p.day.clamp(1, daysInMonth(monthKey)).toString().padLeft(2, '0')}';

  /// Ещё не зачисленные выплаты: без записи и позже даты автозачисления
  /// (удалённую вручную выплату больше не ждём).
  List<Payout> get pending => [
        for (final p in payouts.skip(txs.length))
          if (payoutDate(p).compareTo(source.paidThrough ?? '') > 0) p,
      ];

  /// Все положенные выплаты месяца получены.
  bool get received => payouts.isNotEmpty && txs.length >= payouts.length;

  int get receivedSum => txs.fold(0, (s, t) => s + t.amount);

  /// Следующая неполученная выплата; null — всё получено или нечего ждать.
  Payout? get nextPayout => pending.firstOrNull;

  int get remaining => pending.fold(0, (s, p) => s + p.amount);

  int get covered => covers.fold(0, (s, r) => s + r.amount);

  /// Сколько выплат ещё не распределено на платежи (может быть < 0).
  int get free => source.baseAmount - covered;
}

/// Сводка вкладки: выплаты месяца и доход закрывающихся вкладов.
/// Капитализация по ходу срока свободных денег не даёт.
class PassiveTotals {
  PassiveTotals({
    required this.received,
    required this.expected,
    required this.covered,
  });

  final int received;
  final int expected;
  final int covered;

  int get monthly => received + expected;
  int get free => monthly - covered;
}

/// Пассивные источники месяца (без зарплаты).
List<PassiveRow> passiveRows(
        BudgetData data, String monthKey, String todayIso) =>
    [
      for (final r in incomeRows(data, monthKey, todayIso))
        if (!r.source.isSalary) r,
    ];

/// Регулярные доходы от работы: зарплата, аванс.
List<PassiveRow> salaryRows(
        BudgetData data, String monthKey, String todayIso) =>
    [
      for (final r in incomeRows(data, monthKey, todayIso))
        if (r.source.isSalary) r,
    ];

/// Все источники дохода месяца: зарплата и пассивные.
List<PassiveRow> incomeRows(BudgetData data, String monthKey, String todayIso) {
  final payments = [
    for (final r in paymentRows(data, monthKey, todayIso))
      if (r.payment.fundedBy.isNotEmpty && (!r.paused || r.tx != null)) r,
  ];
  return [
    for (final s in data.passive)
      if (s.visibleIn(monthKey))
        PassiveRow(
          s,
          [
            for (final t in data.txs)
              if (t.passiveId == s.id && t.monthKey == monthKey) t,
          ]..sort((a, b) => a.date.compareTo(b.date)),
          [
            for (final r in payments)
              if (r.payment.fundedBy == s.id) r
          ],
          paused: s.pausedIn(monthKey),
          monthKey: monthKey,
        ),
  ];
}

PassiveTotals passiveTotals(List<PassiveRow> rows) {
  var received = 0, expected = 0, covered = 0;
  for (final r in rows) {
    received += r.receivedSum;
    if (r.paused) continue;
    // Ожидаем выплаты, если источник ожидается каждый месяц; доход
    // закрывающегося вклада ждём всегда.
    if (r.closing || r.source.expect) expected += r.remaining;
    covered += r.covered;
  }
  return PassiveTotals(
      received: received, expected: expected, covered: covered);
}

/// Источники, из которых можно оплатить платёж, со свободным остатком
/// без учёта самого платежа [paymentId].
List<({PassiveSource source, int free})> fundingOptions(
    BudgetData data, String monthKey, String todayIso, String paymentId) {
  return [
    for (final r in passiveRows(data, monthKey, todayIso))
      if (!r.paused && !r.source.capitalize)
        (
          source: r.source,
          free: r.source.baseAmount -
              r.covers
                  .where((c) => c.payment.id != paymentId)
                  .fold(0, (s, c) => s + c.amount),
        ),
  ];
}

/// Сумма выплат в месяц по капиталу и ставке (без капитализации).
double depositMonthly(double capital, double rate) =>
    (capital * rate / 100 / 12 * 100).round() / 100;

/// «10,5» → 10.5; пустая или кривая строка → 0.
double parseDecimal(String s) =>
    double.tryParse(s.trim().replaceAll(' ', '').replaceAll(',', '.')) ?? 0;

/// 6.25 → «6,25», 100.0 → «100».
String decimalText(double v) {
  final s =
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(2);
  return s.replaceAll('.', ',');
}

/// Зачисляет выплаты источников, день которых наступил: каждая становится
/// приходом-записью. Ручного подтверждения нет — неверную сумму правят в
/// записи, лишнюю удаляют. Возвращает число новых записей.
///
/// Источник без [PassiveSource.paidThrough] (новый или из старых данных)
/// зачисляется только в текущем месяце: прошлые месяцы не досоздаются.
int autoCredit(BudgetData data, String todayIso, String Function() newId) {
  final today = monthKeyOf(todayIso);
  var added = 0;
  for (final s in data.passive) {
    final from = s.paidThrough;
    var month = from == null ? today : monthKeyOf(from);
    if (month.compareTo(s.startMonth) < 0) month = s.startMonth;
    for (; month.compareTo(today) <= 0; month = addMonths(month, 1)) {
      if (!s.visibleIn(month) || s.pausedIn(month)) continue;
      final row = PassiveRow(
        s,
        [
          for (final t in data.txs)
            if (t.passiveId == s.id && t.monthKey == month) t,
        ],
        const [],
        paused: false,
        monthKey: month,
      );
      if (!(row.closing || s.expect)) continue;
      for (final p in row.pending) {
        final date = row.payoutDate(p);
        if (date.compareTo(todayIso) > 0) continue;
        final foreign = s.currency != baseCurrency;
        data.txs.add(BudgetTx(
          id: newId(),
          date: date,
          title: row.closing
              ? tr('{title} · закрытие', {'title': s.title})
              : row.payouts.length > 1
                  ? tr('{title} · {day}-го', {'title': s.title, 'day': p.day})
                  : s.title,
          cat: '',
          amount: p.amount,
          isIncome: true,
          passiveId: s.id,
          currency: foreign ? s.currency : '',
          orig: foreign && s.fx > 0 ? p.amount / s.fx : 0,
          fx: foreign ? s.fx : 1,
        ));
        added++;
      }
    }
    s.paidThrough = todayIso;
  }
  return added;
}
