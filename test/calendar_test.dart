import 'package:budget/data/budget_data.dart';
import 'package:budget/data/budget_tx.dart';
import 'package:budget/data/payment.dart';
import 'package:budget/services/calendar.dart';
import 'package:flutter_test/flutter_test.dart';

BudgetTx _tx(String id, String date, int amount,
        {bool income = false, String payment = ''}) =>
    BudgetTx(
        id: id,
        date: date,
        title: id,
        cat: 'Продукты',
        amount: amount,
        isIncome: income,
        paymentId: payment);

void main() {
  const today = '2026-09-03';

  BudgetData data() => BudgetData(
        payments: [
          Payment(
              id: 'rent',
              title: 'Аренда',
              cat: 'Жильё',
              amount: 600,
              due: 10,
              startMonth: '2026-09'),
        ],
        txs: [
          _tx('salary', '2026-09-01', 3000, income: true),
          _tx('food', '2026-09-01', 100),
          _tx('cafe', '2026-09-02', 30),
        ],
      );

  test('лимит прошлого дня — на начало дня, с приходом этого дня', () {
    final days = {
      for (final d in calendarMonth(data(), '2026-09', today).days) d.day: d
    };
    // 3000 − 600 (платёж зарезервирован) = 2400 на 30 дней.
    expect(days[1]!.limit, 80);
    expect(days[1]!.spent, 100);
    expect(days[1]!.withinLimit, isFalse);
    // 2400 − 100 = 2300 на 29 дней.
    expect(days[2]!.limit, 79);
    expect(days[2]!.withinLimit, isTrue);
    // Сегодня и дальше — сегодняшний лимит: 2270 / 28.
    expect(days[3]!.limit, 81);
    expect(days[20]!.limit, 81);
    expect(days[20]!.withinLimit, isNull, reason: 'будущий день не судим');
  });

  test('события: неоплаченный платёж в день срока, оплаченный — в день оплаты',
      () {
    var m = calendarMonth(data(), '2026-09', today);
    final due = m.days[9];
    expect(due.has(DayEventKind.payment), isTrue);
    expect(due.events.single.state, DayEventState.expected);

    final paid = data()
      ..txs.add(_tx('rentPaid', '2026-09-04', 600, payment: 'rent'));
    m = calendarMonth(paid, '2026-09', '2026-09-05');
    expect(m.days[9].has(DayEventKind.payment), isFalse);
    expect(m.days[3].has(DayEventKind.payment), isTrue);
    expect(m.days[3].spent, 0, reason: 'платёж не идёт против дневного лимита');
    // 3000 − 130 − 600 на 27 дней: оплата зарезервированного платежа
    // лимит не уменьшает.
    expect(m.days[3].limit, 84);
  });

  test('сводка: дни в лимите считаются только по прошедшим', () {
    final m = calendarMonth(data(), '2026-09', today);
    expect(m.judged.length, 3);
    expect(m.daysWithinLimit, 2);
  });

  test('будущий месяц без лимита', () {
    final m = calendarMonth(data(), '2026-10', today);
    expect(m.days.every((d) => d.limit == null), isTrue);
    expect(m.today, isNull);
  });
}
