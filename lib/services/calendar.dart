import 'package:pinch_l10n/pinch_l10n.dart';

import '../data/budget_data.dart';
import '../data/budget_tx.dart';
import 'fmt.dart';
import 'home.dart';
import 'passive.dart';
import 'payments.dart';
import 'planned.dart';

/// Что случилось или ожидается в день календаря.
enum DayEventKind { expense, income, payment, planned, saving }

/// Состояние события: уже было, ещё ждём, срок прошёл, а его нет.
enum DayEventState { done, expected, missed }

class DayEvent {
  DayEvent(this.kind, this.state, this.title, this.amount,
      {this.tx, this.payment, this.planned, this.note = ''});

  final DayEventKind kind;
  final DayEventState state;
  final String title;
  final int amount;

  /// Пояснение под названием: категория, «по плану» и т. п.
  final String note;

  /// Запись, если событие уже случилось.
  final BudgetTx? tx;

  /// Платёж месяца — для неоплаченного, чтобы открыть оплату.
  final PaymentRow? payment;

  /// Запланированная покупка — чтобы открыть её.
  final PlannedRow? planned;

  bool get isIncome => kind == DayEventKind.income;
}

/// День календаря.
class CalendarDay {
  CalendarDay({
    required this.iso,
    required this.spent,
    required this.limit,
    required this.events,
    required this.isToday,
    required this.isFuture,
  });

  /// yyyy-MM-dd.
  final String iso;

  /// Повседневные траты дня — то, что идёт против дневного лимита
  /// (платежи и запланированные покупки зарезервированы отдельно).
  final int spent;

  /// Дневной лимит, каким он был в начале дня (для будущих — сегодняшний);
  /// null — лимита нет (месяц ещё не начался).
  final int? limit;

  final List<DayEvent> events;
  final bool isToday;
  final bool isFuture;

  int get day => int.parse(iso.substring(8, 10));

  /// Уложился ли день в лимит; null — день ещё впереди или лимита нет.
  bool? get withinLimit => isFuture || limit == null ? null : spent <= limit!;

  bool has(DayEventKind k) => events.any((e) => e.kind == k);

  /// Есть неоплаченный платёж с прошедшим сроком.
  bool get hasOverdue => events.any(
      (e) => e.kind == DayEventKind.payment && e.state == DayEventState.missed);
}

class CalendarMonth {
  CalendarMonth(this.monthKey, this.days, this.today);

  final String monthKey;
  final List<CalendarDay> days;

  /// Сводка на сегодня; null — месяц не текущий.
  final HomeSummary? today;

  /// Прошедшие дни (с сегодняшним) с известным лимитом.
  Iterable<CalendarDay> get judged => days.where((d) => d.withinLimit != null);

  int get daysWithinLimit => judged.where((d) => d.withinLimit!).length;
}

/// Данные такими, какими они были в начале дня [dayIso]: без трат этого
/// дня и всех записей позже; приход этого дня уже учтён (в день зарплаты
/// лимит считается с зарплатой). Так дневной лимит прошлого дня считается
/// честно — по деньгам и платежам на тот момент.
BudgetData _asOf(BudgetData d, String dayIso) => BudgetData(
      cats: d.cats,
      txs: [
        for (final t in d.txs)
          if (t.date.compareTo(dayIso) < 0 || (t.date == dayIso && t.isIncome))
            t
      ],
      articles: d.articles,
      payments: d.payments,
      passive: d.passive,
      planned: d.planned,
      stashes: d.stashes,
      plan: d.plan,
      currency: d.currency,
      language: d.language,
    );

/// Лимит на день [dayIso]: свободные деньги на начало дня, делённые на
/// оставшиеся дни; при дефиците — 0.
int dayLimit(BudgetData data, String dayIso) =>
    homeSummary(_asOf(data, dayIso), monthKeyOf(dayIso), dayIso).dailyLimit;

String _iso(String monthKey, int day) =>
    '$monthKey-${day.clamp(1, daysInMonth(monthKey)).toString().padLeft(2, '0')}';

CalendarMonth calendarMonth(BudgetData data, String monthKey, String todayIso) {
  final n = daysInMonth(monthKey);
  final events = {for (var d = 1; d <= n; d++) _iso(monthKey, d): <DayEvent>[]};
  void add(String iso, DayEvent e) => events[iso]?.add(e);

  // Записи: траты, приходы, взносы, оплаты платежей и покупки из плана.
  for (final t in data.txs) {
    if (t.monthKey != monthKey) continue;
    final kind = t.isIncome
        ? DayEventKind.income
        : t.isSaving
            ? DayEventKind.saving
            : t.paymentId.isNotEmpty
                ? DayEventKind.payment
                : t.plannedId.isNotEmpty
                    ? DayEventKind.planned
                    : DayEventKind.expense;
    final future = t.date.compareTo(todayIso) > 0;
    add(
        t.date,
        DayEvent(kind, future ? DayEventState.expected : DayEventState.done,
            t.title, t.amount,
            tx: t,
            note: switch (kind) {
              DayEventKind.income => tr('доход'),
              DayEventKind.saving => tr('в накопления'),
              DayEventKind.payment => tr('платёж · оплачен'),
              DayEventKind.planned => tr('покупка из плана'),
              DayEventKind.expense => t.cat,
            }));
  }

  // Неоплаченные платежи — в день срока.
  for (final r in paymentRows(data, monthKey, todayIso)) {
    if (r.tx != null || r.paused) continue;
    final overdue = r.status == PayStatus.overdue;
    add(
        _iso(monthKey, r.payment.due),
        DayEvent(
            DayEventKind.payment,
            overdue ? DayEventState.missed : DayEventState.expected,
            r.payment.title,
            r.amount,
            payment: r,
            note: overdue ? tr('платёж · просрочен') : tr('платёж')));
  }

  // Не купленные запланированные траты — в день покупки.
  for (final r in plannedRows(data, monthKey, todayIso)) {
    if (r.bought) continue;
    final missed = r.status == PlannedStatus.missed;
    add(
        r.item.date,
        DayEvent(
            DayEventKind.planned,
            missed ? DayEventState.missed : DayEventState.expected,
            r.item.title,
            r.amount,
            planned: r,
            note: missed ? tr('в плане · не куплено') : tr('в плане')));
  }

  // Ожидаемые выплаты зарплаты и пассивного дохода.
  for (final r in incomeRows(data, monthKey, todayIso)) {
    if (r.paused || !(r.closing || r.source.expect)) continue;
    for (final p in r.pending) {
      add(
          r.payoutDate(p),
          DayEvent(DayEventKind.income, DayEventState.expected, r.source.title,
              p.amount,
              note: tr('доход · ожидается')));
    }
  }

  final current = monthKey == monthKeyOf(todayIso);
  final summary = current ? homeSummary(data, monthKey, todayIso) : null;
  final started = monthKey.compareTo(monthKeyOf(todayIso)) <= 0;

  final days = <CalendarDay>[
    for (final e in events.entries)
      () {
        final isFuture = e.key.compareTo(todayIso) > 0;
        final spent = e.value
            .where((x) =>
                x.kind == DayEventKind.expense && x.state == DayEventState.done)
            .fold(0, (s, x) => s + x.amount);
        final int? limit = !started
            ? null
            : isFuture
                ? summary?.dailyLimit
                : dayLimit(data, e.key);
        return CalendarDay(
          iso: e.key,
          spent: spent,
          limit: limit,
          events: e.value..sort(_order),
          isToday: e.key == todayIso,
          isFuture: isFuture,
        );
      }(),
  ];
  return CalendarMonth(monthKey, days, summary);
}

/// Порядок в карточке дня: доходы, платежи, план, траты, накопления.
int _order(DayEvent a, DayEvent b) => a.kind.index == b.kind.index
    ? b.amount.compareTo(a.amount)
    : _rank(a.kind).compareTo(_rank(b.kind));

int _rank(DayEventKind k) => switch (k) {
      DayEventKind.income => 0,
      DayEventKind.payment => 1,
      DayEventKind.planned => 2,
      DayEventKind.expense => 3,
      DayEventKind.saving => 4,
    };

/// Первый день недели: понедельник, кроме языков, где неделя
/// начинается с воскресенья.
bool get weekStartsSunday =>
    const {'en', 'ja', 'ko', 'zht'}.contains(L10n.language.value);

/// Короткие дни недели с понедельника.
List<String> get weekdaysShort => [
      tr('пн'),
      tr('вт'),
      tr('ср'),
      tr('чт'),
      tr('пт'),
      tr('сб'),
      tr('вс'),
    ];

/// Полные названия дней недели с понедельника — для карточки дня.
List<String> get weekdaysLong => [
      tr('понедельник'),
      tr('вторник'),
      tr('среда'),
      tr('четверг'),
      tr('пятница'),
      tr('суббота'),
      tr('воскресенье'),
    ];
