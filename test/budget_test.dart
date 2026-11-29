import 'package:budget/data/budget_data.dart';
import 'package:budget/data/budget_tx.dart';
import 'package:budget/data/category.dart';
import 'package:budget/services/budget_math.dart';
import 'package:budget/services/fmt.dart';
import 'package:flutter_test/flutter_test.dart';

BudgetTx _tx(String id, String date, String title, String cat, int amount,
        {bool income = false}) =>
    BudgetTx(
        id: id,
        date: date,
        title: title,
        cat: cat,
        amount: amount,
        isIncome: income);

void main() {
  test('money: пробелы между тысячами', () {
    expect(money(0), '0');
    expect(money(999), '999');
    expect(money(1240), '1\u00A0240');
    expect(money(1234567), '1\u00A0234\u00A0567');
    expect(money(-5000), '−5\u00A0000');
  });

  test('JSON round-trip данных', () {
    final data = BudgetData(
      cats: [Category(name: 'Кафе', color: 0xFFB4462F, limit: 8000)],
      txs: [_tx('a', '2026-08-10', 'Кофе', 'Кафе', 290)],
      plan: 96000,
      reminder: true,
    );
    final restored = BudgetData.fromJson(data.toJson());
    expect(restored.cats.single.name, 'Кафе');
    expect(restored.cats.single.color, 0xFFB4462F);
    expect(restored.cats.single.limit, 8000);
    expect(restored.txs.single.amount, 290);
    expect(restored.txs.single.isIncome, isFalse);
    expect(restored.plan, 96000);
    expect(restored.reminder, isTrue);
  });

  test('Советы: включены по умолчанию, выключение сохраняется', () {
    expect(BudgetData.fromJson({}).showTips, isTrue);
    final off = BudgetData(showTips: false);
    expect(BudgetData.fromJson(off.toJson()).showTips, isFalse);
  });

  group('monthStats', () {
    final data = BudgetData(
      cats: [
        Category(name: 'Продукты', color: 0xFF2E6F55, limit: 10000),
        Category(name: 'Кафе', color: 0xFFB4462F),
      ],
      txs: [
        _tx('i', '2026-08-01', 'Зарплата', '', 50000, income: true),
        _tx('a', '2026-08-05', 'Магазин', 'Продукты', 12000),
        _tx('b', '2026-08-06', 'Обед', 'Кафе', 3000),
        _tx('p', '2026-07-10', 'Магазин', 'Продукты', 10000),
      ],
      plan: 90000,
    );

    test('суммы и остаток', () {
      final s = monthStats(data, '2026-08',
          prevKey: '2026-07', todayIso: '2026-08-16');
      expect(s.income, 50000); // записанный приход, не план
      expect(s.spent, 15000);
      expect(s.left, 35000);
    });

    test('план подставляется только в текущем месяце без прихода', () {
      final s = monthStats(data, '2026-07', todayIso: '2026-08-16');
      expect(s.income, 0); // прошлый месяц — плана нет
      final cur = monthStats(
          BudgetData(cats: data.cats, txs: [], plan: 90000), '2026-08',
          todayIso: '2026-08-16');
      expect(cur.income, 90000);
    });

    test('перерасход лимита и дельта к прошлому месяцу', () {
      final s = monthStats(data, '2026-08',
          prevKey: '2026-07', todayIso: '2026-08-16');
      final food = s.rows.firstWhere((r) => r.name == 'Продукты');
      expect(food.overLimit, isTrue);
      expect(food.note, '+2\u00A0000'); // 12000 при лимите 10000
      expect(food.delta, '+20%'); // 12000 против 10000
      final cafe = s.rows.firstWhere((r) => r.name == 'Кафе');
      expect(cafe.delta, 'новое');
      expect(cafe.note, '20%'); // без лимита — доля от расхода
    });

    test('инсайт — крупнейшее изменение', () {
      final insight = biggestMover(data, '2026-08', '2026-07')!;
      expect(insight.title, contains('Продукты'));
      expect(insight.title, contains('+20%'));
      expect(insight.body, contains('2\u00A0000'));
    });
  });

  test('monthKeys включает текущий месяц и сортирован', () {
    final data = BudgetData(txs: [
      _tx('a', '2026-06-10', 'x', 'Прочее', 1),
      _tx('b', '2026-08-01', 'y', 'Прочее', 1),
    ]);
    expect(monthKeys(data, '2026-08-16'), ['2026-06', '2026-08']);
    expect(monthKeys(BudgetData(), '2026-08-16'), ['2026-08']);
  });

  test('fmt: dayLabel и daysInMonth', () {
    expect(daysInMonth('2026-02'), 28);
    expect(daysInMonth('2026-08'), 31);
    expect(dayLabel('2026-08-13'), '13 августа');
  });
}
