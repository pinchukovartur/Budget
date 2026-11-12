import 'package:budget/data/budget_data.dart';
import 'package:budget/data/budget_tx.dart';
import 'package:budget/data/category.dart';
import 'package:budget/data/payment.dart';
import 'package:budget/data/planned.dart';
import 'package:budget/services/budget_math.dart';
import 'package:budget/services/home.dart';
import 'package:budget/services/payments.dart';
import 'package:budget/services/planned.dart';
import 'package:budget/services/tips.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const today = '2026-11-21'; // 10 дней до конца ноября включая сегодня

  BudgetData data() => BudgetData(
        cats: [Category(name: 'Еда', color: 0xFF000000)],
        txs: [
          BudgetTx(
              id: 'i',
              date: '2026-11-05',
              title: 'Зарплата',
              cat: '',
              amount: 100000,
              isIncome: true),
          BudgetTx(
              id: 'e',
              date: '2026-11-06',
              title: 'Еда',
              cat: 'Еда',
              amount: 20000),
          // Взносы: март и ноябрь этого года, декабрь прошлого.
          for (final (id, date, amount) in [
            ('s1', '2025-12-10', 3000),
            ('s2', '2026-03-10', 4000),
            ('s3', '2026-11-10', 5000),
          ])
            BudgetTx(
                id: id,
                date: date,
                title: 'Подушка',
                cat: '',
                amount: amount,
                isSaving: true,
                paymentId: 'cushion'),
        ],
        payments: [
          Payment(
              id: 'rent',
              title: 'Аренда',
              cat: 'Еда',
              amount: 30000,
              due: 25,
              startMonth: '2026-01'),
          Payment(
              id: 'cushion',
              title: 'Подушка',
              cat: '',
              amount: 5000,
              due: 10,
              saving: true,
              goal: 100000,
              startMonth: '2025-12'),
          Payment(
              id: 'trip',
              title: 'Отпуск',
              cat: '',
              amount: 8000,
              due: 15,
              saving: true,
              startMonth: '2026-11'),
        ],
        planned: [
          PlannedExpense(
              id: 'tv',
              title: 'Телевизор',
              amount: 40000,
              cat: 'Еда',
              date: '2026-11-28'),
          PlannedExpense(
              id: 'gift',
              title: 'Подарок',
              amount: 5000,
              cat: 'Еда',
              date: '2026-11-15'),
          PlannedExpense(
              id: 'next',
              title: 'Шины',
              amount: 9000,
              cat: 'Еда',
              date: '2026-12-02'),
        ],
      );

  test('взнос в накопление — не расход и не категория', () {
    final txs = txsOfMonth(data(), '2026-11');
    expect(sumOf(txs, income: false), 20000);
    expect(sumSaved(txs), 5000);
    expect(spentByCat(txs), {'Еда': 20000});
  });

  test('накопления отдельно от платежей и не просрочиваются', () {
    final d = data();
    expect(paymentRows(d, '2026-11', today).map((r) => r.payment.id), ['rent']);
    final savings = savingRows(d, '2026-11', today);
    expect(savings.map((r) => r.payment.id), ['cushion', 'trip']);
    // «Отпуск» до 15-го не внесён, но это не просрочка.
    expect(savings[1].status, PayStatus.pending);
    expect(overdueCount(savings), 0);
    expect(savedTotal(d, 'cushion', '2026-11'), 12000);
    expect(savedTotal(d, 'cushion', '2026-10'), 7000);
  });

  test('Главная: накопления за месяц, год и резерв', () {
    final s = homeSummary(data(), '2026-11', today);
    expect(s.saved, 5000);
    expect(s.savedYear, 9000); // март + ноябрь 2026
    expect(s.savedTotal, 12000);
    expect(s.savingOpen, 8000); // «Отпуск» ещё не отложен
    expect(s.savingPlan, 13000);
    expect(s.savingGoal, 100000);
    expect(s.plannedOpen, 45000); // телевизор + подарок, шины — в декабре
    expect(s.unpaid, 30000);
    // 100 000 − 20 000 расходов − 5 000 отложено − резерв 83 000.
    expect(s.free, 100000 - 20000 - 5000 - (30000 + 8000 + 45000));
    expect(s.savingRate, 5);
  });

  test('запланированные: статусы, итоги, покупка резерв снимает', () {
    final d = data();
    var rows = plannedRows(d, '2026-11', today);
    expect(rows.map((r) => r.item.id), ['gift', 'tv']);
    expect(rows[0].status, PlannedStatus.missed);
    expect(rows[1].status, PlannedStatus.upcoming);

    d.txs.add(BudgetTx(
        id: 'b',
        date: today,
        title: 'Телевизор',
        cat: 'Еда',
        amount: 38000,
        plannedId: 'tv'));
    rows = plannedRows(d, '2026-11', today);
    expect(rows[1].status, PlannedStatus.bought);
    final t = plannedTotals(rows);
    expect((t.plan, t.bought, t.open), (43000, 38000, 5000));
    // Покупка — обычный расход категории, но не «повседневная» запись.
    expect(d.txs.last.isLinked, isTrue);
    expect(spentByCat(txsOfMonth(d, '2026-11'))['Еда'], 58000);
  });

  test('JSON: накопления и запланированные сохраняются', () {
    final back = BudgetData.fromJson(data().toJson());
    final cushion = back.payments.firstWhere((p) => p.id == 'cushion');
    expect(cushion.saving, isTrue);
    expect(cushion.goal, 100000);
    expect(back.payments.firstWhere((p) => p.id == 'rent').saving, isFalse);
    expect(back.txs.where((t) => t.isSaving).length, 3);
    expect(back.planned.map((p) => p.title), ['Телевизор', 'Подарок', 'Шины']);
    final bought = BudgetTx(
        id: 'b',
        date: today,
        title: 'x',
        cat: 'Еда',
        amount: 1,
        plannedId: 'tv');
    expect(BudgetTx.fromJson(bought.toJson()).plannedId, 'tv');
  });

  test('подсказки: доля накоплений и подушка по данным', () {
    final d = data();
    final s = homeSummary(d, '2026-11', today);
    final tips = homeTips(d, s, '2026-11', today);
    final ids = tips.map((t) => t.id).toList();
    expect(ids, contains('save-low')); // 5% < 10%
    expect(ids, contains('cushion')); // 12 000 < 3 × 30 000
    expect(ids, isNot(contains('planned'))); // траты уже запланированы
    expect(ids, contains('passive-start'));
    // Общие советы тоже есть, и порядок меняется со днём.
    expect(ids, contains('50-30-20'));
    final tomorrow = homeTips(d, s, '2026-11', '2026-11-22');
    expect(tomorrow.map((t) => t.id).toList(), isNot(ids));
  });
}
