import '../data/budget_data.dart';
import 'budget_math.dart';
import 'fmt.dart';
import 'passive.dart';
import 'payments.dart';
import 'planned.dart';

/// Строка дохода на Главной: полученный приход или ожидаемый.
class IncomeLine {
  IncomeLine(this.title, this.amount, {required this.received});

  final String title;
  final int amount;
  final bool received;
}

/// Сегмент диаграммы категорий.
class CatSlice {
  CatSlice(this.name, this.color, this.amount);

  final String name;
  final int color;
  final int amount;
}

/// Сводка Главной. В лимит идут только полученные деньги: ожидаемые доходы
/// показываются отдельно, а неоплаченные платежи месяца резервируются.
class HomeSummary {
  HomeSummary({
    required this.received,
    required this.spent,
    required this.unpaid,
    required this.daysLeft,
    required this.incomes,
    required this.slices,
    required this.overdue,
    required this.prevIncome,
    this.saved = 0,
    this.savingOpen = 0,
    this.savedYear = 0,
    this.savedTotal = 0,
    this.savingPlan = 0,
    this.savingGoal = 0,
    this.plannedOpen = 0,
    this.paymentsPlan = 0,
  });

  final int received;
  final int spent;

  /// Неоплаченные активные платежи месяца.
  final int unpaid;

  /// Дней до конца месяца включая сегодня; 0 — месяц не текущий.
  final int daysLeft;
  final List<IncomeLine> incomes;
  final List<CatSlice> slices;
  final int overdue;
  final int prevIncome;

  /// Отложено в накопления за месяц.
  final int saved;

  /// Ещё не отложенные взносы месяца — резервируются, как платежи.
  final int savingOpen;

  /// Отложено за год месяца (январь — этот месяц).
  final int savedYear;

  /// Накоплено всего по этот месяц.
  final int savedTotal;

  /// Плановые взносы в месяц по активным накоплениям.
  final int savingPlan;

  /// Сумма целей накоплений (0 — целей нет).
  final int savingGoal;

  /// Не купленные запланированные траты месяца — резервируются.
  final int plannedOpen;

  /// План ежемесячных платежей (без накоплений) — для расчёта подушки.
  final int paymentsPlan;

  /// Всё, что зарезервировано из полученных денег: платежи, взносы
  /// в накопления и запланированные траты.
  int get reserved => unpaid + savingOpen + plannedOpen;

  int get free => received - spent - saved - reserved;

  /// Доля отложенного от полученного дохода, %; null — дохода нет.
  int? get savingRate =>
      received <= 0 ? null : (saved * 100 / received).round();

  int get dailyLimit => daysLeft > 0 && free > 0 ? free ~/ daysLeft : 0;

  int get expected =>
      incomes.where((i) => !i.received).fold(0, (s, i) => s + i.amount);

  int get spentTotal => slices.fold(0, (s, c) => s + c.amount);
}

/// Категорий на диаграмме — остальные сливаются в «Остальное».
const homeSliceCount = 6;
const otherSliceColor = 0xFF8A8578;

HomeSummary homeSummary(BudgetData data, String monthKey, String todayIso) {
  final txs = txsOfMonth(data, monthKey);
  final current = monthKey == monthKeyOf(todayIso);
  final payments = paymentRows(data, monthKey, todayIso);

  // Приход с датой позже сегодняшней ещё не получен — он ожидается.
  final incomes = <IncomeLine>[
    for (final t in txs)
      if (t.isIncome)
        IncomeLine(t.title, t.amount,
            received: t.date.compareTo(todayIso) <= 0),
  ];
  // Ожидаемые выплаты зарплаты и пассивного дохода — отдельными строками;
  // доход вклада с капитализацией ждём только в месяц закрытия.
  for (final r in incomeRows(data, monthKey, todayIso)) {
    if (r.paused || !(r.closing || r.source.expect)) continue;
    for (final p in r.payouts.skip(r.receivedCount)) {
      incomes.add(IncomeLine(
          r.closing
              ? '${r.source.title} · закрытие'
              : r.payouts.length > 1
                  ? '${r.source.title} · ${p.day}-го'
                  : r.source.title,
          p.amount,
          received: false));
    }
  }
  // Плановый доход из настроек ждём, пока в текущем месяце нет прихода.
  // Если зарплата заведена источником, ждём её вместо плана.
  final hasSalary =
      data.passive.any((s) => s.isSalary && s.visibleIn(monthKey));
  if (current &&
      data.plan > 0 &&
      !hasSalary &&
      !incomes.any((i) => i.received)) {
    incomes.add(IncomeLine('Плановый доход', data.plan, received: false));
  }

  final byCat = spentByCat(txs).entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final slices = [
    for (final e in byCat.take(homeSliceCount))
      CatSlice(e.key, data.colorOf(e.key), e.value),
  ];
  final rest = byCat.skip(homeSliceCount).fold(0, (s, e) => s + e.value);
  if (rest > 0) slices.add(CatSlice('Остальное', otherSliceColor, rest));

  final savings = savingRows(data, monthKey, todayIso);
  final year = monthKey.substring(0, 4);
  var savedYear = 0, savedTotal = 0;
  for (final t in data.txs) {
    if (!t.isSaving || t.monthKey.compareTo(monthKey) > 0) continue;
    savedTotal += t.amount;
    if (t.date.startsWith(year)) savedYear += t.amount;
  }

  return HomeSummary(
    saved: sumSaved(txs),
    savingOpen: savings
        .where((r) => r.tx == null && !r.paused)
        .fold(0, (s, r) => s + r.amount),
    savedYear: savedYear,
    savedTotal: savedTotal,
    savingPlan:
        savings.where((r) => !r.paused).fold(0, (s, r) => s + r.payment.amount),
    savingGoal: savings.fold(0, (s, r) => s + r.payment.goal),
    plannedOpen: plannedTotals(plannedRows(data, monthKey, todayIso)).open,
    paymentsPlan: monthlyTotals(payments).plan,
    received:
        sumOf(txs.where((t) => t.date.compareTo(todayIso) <= 0), income: true),
    spent: sumOf(txs, income: false),
    unpaid: payments
        .where((r) => r.tx == null && !r.paused)
        .fold(0, (s, r) => s + r.amount),
    daysLeft: current
        ? daysInMonth(monthKey) - int.parse(todayIso.substring(8, 10)) + 1
        : 0,
    incomes: incomes,
    slices: slices,
    overdue: overdueCount(payments),
    prevIncome: sumOf(txsOfMonth(data, addMonths(monthKey, -1)), income: true),
  );
}
