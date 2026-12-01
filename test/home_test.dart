import 'package:budget/data/budget_data.dart';
import 'package:budget/data/budget_tx.dart';
import 'package:budget/data/category.dart';
import 'package:budget/data/passive.dart';
import 'package:budget/data/payment.dart';
import 'package:budget/services/budget_math.dart';
import 'package:budget/services/fmt.dart';
import 'package:budget/services/home.dart';
import 'package:flutter_test/flutter_test.dart';

BudgetTx _tx(String id, String date, String cat, int amount,
        {bool income = false}) =>
    BudgetTx(
        id: id,
        date: date,
        title: cat,
        cat: cat,
        amount: amount,
        isIncome: income);

void main() {
  const today = '2026-11-21'; // до конца ноября 10 дней включая сегодня

  BudgetData data() => BudgetData(
        cats: [
          for (final (i, n) in ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'].indexed)
            Category(name: n, color: 0xFF000000 + i),
        ],
        plan: 50000,
        txs: [
          _tx('i', '2026-11-05', 'Зарплата', 10000, income: true),
          _tx('a', '2026-11-06', 'A', 800),
          _tx('b', '2026-11-07', 'B', 700),
          _tx('c', '2026-11-08', 'C', 600),
          _tx('d', '2026-11-09', 'D', 500),
          _tx('e', '2026-11-10', 'E', 400),
          _tx('f', '2026-11-11', 'F', 300),
          _tx('g', '2026-11-12', 'G', 200),
          _tx('h', '2026-11-13', 'H', 100),
          _tx('p', '2026-10-05', 'Зарплата', 9000, income: true),
          _tx('o', '2026-10-06', 'A', 400),
        ],
        payments: [
          Payment(
              id: 'rent',
              title: 'Аренда',
              cat: 'A',
              amount: 2400,
              due: 25,
              startMonth: '2026-01'),
        ],
        passive: [
          PassiveSource(
              id: 'dep',
              type: 'deposit',
              title: 'Вклад',
              amount: 500,
              days: [25],
              startMonth: '2026-01'),
        ],
      );

  test('лимит в день по плану: полученное и ожидаемое минус неоплаченное', () {
    final s = homeSummary(data(), '2026-11', today);
    expect(s.received, 10000);
    expect(s.spent, 3600);
    expect(s.unpaid, 2400);
    expect(s.expectedInPlan, 500);
    expect(s.free, 10000 + 500 - 3600 - 2400);
    expect(s.daysLeft, 10);
    expect(s.dailyLimit, 450);
    expect(s.prevIncome, 9000);
  });

  test('по факту: полученное минус потраченное, без ожиданий и резервов', () {
    final s = homeSummary(data(), '2026-11', today);
    expect(s.cash, 10000 - 3600);
  });

  test('начало месяца без прихода: ожидаемый доход закрывает платежи', () {
    final empty = data()..txs.removeWhere((t) => t.isIncome);
    final e = homeSummary(empty, '2026-11', today);
    expect(e.expected, 50500, reason: 'вклад и плановый доход');
    expect(e.cash, -3600);
    expect(e.free, 50500 - 3600 - 2400);
    expect(e.dailyLimit, (50500 - 3600 - 2400) ~/ 10);
  });

  test('дефицит по плану — только если не хватает и ожидаемого', () {
    final d = data()
      ..plan = 0
      ..txs.removeWhere((t) => t.isIncome);
    final s = homeSummary(d, '2026-11', today);
    expect(s.free, 500 - 3600 - 2400);
    expect(s.dailyLimit, 0);
  });

  test('в прошедшем месяце неполученное в план не входит', () {
    final s = homeSummary(data(), '2026-11', '2026-12-03');
    expect(s.expected, greaterThan(0));
    expect(s.expectedInPlan, 0);
    expect(s.free, s.cash - s.reserved);
  });

  test('диаграмма: 6 категорий + «Остальное»', () {
    final s = homeSummary(data(), '2026-11', today);
    expect(s.slices.map((c) => c.name),
        ['A', 'B', 'C', 'D', 'E', 'F', 'Остальное']);
    expect(s.slices.last.amount, 300);
    expect(s.spentTotal, 3600);
  });

  test('инсайт подставляет символ валюты, а не данные', () {
    cur = 'Br';
    final insight = biggestMover(data(), '2026-11', '2026-10');
    expect(insight, isNotNull);
    expect(insight!.body, contains(' Br'));
    expect(insight.body, isNot(contains('{')));
    cur = AppCurrency.rub.symbol;
  });

  test('заведённая зарплата ожидается вместо планового дохода', () {
    final d = data()
      ..txs.removeWhere((t) => t.isIncome)
      ..passive.add(PassiveSource(
          id: 'sal',
          type: 'salary',
          title: 'Зарплата',
          amount: 30000,
          days: [25],
          startMonth: '2026-01'));
    final s = homeSummary(d, '2026-11', today);
    expect(s.expected, 30500);
    expect(s.incomes.map((i) => i.title), contains('Зарплата'));
    expect(s.incomes.any((i) => i.title == 'Плановый доход'), isFalse);
  });

  test('приход с будущей датой ещё не получен и не входит в лимит', () {
    final d = data()
      ..txs.add(_tx('fut', '2026-11-25', 'Аванс', 2700, income: true));
    final s = homeSummary(d, '2026-11', today);
    expect(s.received, 10000, reason: 'аванс 25-го ещё не пришёл');
    expect(s.expected, 500 + 2700);
    expect(s.incomes.firstWhere((i) => i.title == 'Аванс').received, isFalse);
  });
}
