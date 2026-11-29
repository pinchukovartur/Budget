import 'package:budget/data/budget_data.dart';
import 'package:budget/data/budget_tx.dart';
import 'package:budget/data/category.dart';
import 'package:budget/data/passive.dart';
import 'package:budget/data/payment.dart';
import 'package:budget/data/planned.dart';
import 'package:budget/data/stash.dart';
import 'package:budget/services/budget_math.dart';
import 'package:budget/services/home.dart';
import 'package:budget/services/payments.dart';
import 'package:budget/services/passive.dart';
import 'package:budget/services/planned.dart';
import 'package:budget/services/stash.dart';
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
                stashId: 'cushion'),
        ],
        payments: [
          Payment(
              id: 'rent',
              title: 'Аренда',
              cat: 'Еда',
              amount: 30000,
              due: 25,
              startMonth: '2026-01'),
        ],
        stashes: [
          Stash(
              id: 'cushion',
              kind: StashKind.reserve,
              title: 'Подушка',
              goal: 100000),
          Stash(id: 'trip', kind: StashKind.goal, title: 'Отпуск'),
          Stash(
              id: 'old',
              kind: StashKind.goal,
              title: 'Удалённая',
              goal: 5000,
              archived: true),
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

  test('накопления: разовые взносы, итоги по месяц, без повторов', () {
    final d = data();
    expect(paymentRows(d, '2026-11', today).map((r) => r.payment.id), ['rent']);
    final rows = stashRows(d, '2026-11');
    // Копилка раньше кубышки, удалённые не показываются.
    expect(rows.map((r) => r.stash.id), ['trip', 'cushion']);
    final cushion = rows[1];
    expect(cushion.total, 12000);
    expect(cushion.month, 5000);
    expect(cushion.progress, closeTo(.12, 1e-9));
    expect(rows[0].total, 0);
    expect(rows[0].progress, isNull);
    // В октябре — только взносы по октябрь, в этом месяце ничего.
    final oct = stashRows(d, '2026-10')[1];
    expect((oct.total, oct.month), (7000, 0));
    // Взносы — не «повседневные» записи.
    expect(d.txs.where((t) => t.isSaving).every((t) => t.isLinked), isTrue);
    expect(reserveTotal(d, '2026-11'), 12000);
  });

  test('Главная: накопления за месяц, год и резерв', () {
    final s = homeSummary(data(), '2026-11', today);
    expect(s.saved, 5000);
    expect(s.savedYear, 9000); // март + ноябрь 2026
    expect(s.savedTotal, 12000);
    expect(s.savingGoal, 100000);
    expect(s.reserveTotal, 12000);
    expect(s.plannedOpen, 45000); // телевизор + подарок, шины — в декабре
    expect(s.unpaid, 30000);
    // Невнесённые взносы больше не резервируются: только платежи и планы.
    expect(s.free, 100000 - 20000 - 5000 - (30000 + 45000));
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
    final cushion = back.stashById('cushion')!;
    expect(cushion.kind, StashKind.reserve);
    expect(cushion.goal, 100000);
    expect(back.stashById('old')!.archived, isTrue);
    expect(back.payments.map((p) => p.id), ['rent']);
    expect(back.txs.where((t) => t.stashId == 'cushion').length, 3);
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

  test('старые ежемесячные накопления становятся копилками', () {
    final json = {
      'payments': [
        {
          'id': 'rent',
          'title': 'Аренда',
          'cat': 'Еда',
          'amount': 300,
          'due': 25,
          'start': '2026-01',
        },
        {
          'id': 'c',
          'title': 'Подушка',
          'cat': '',
          'amount': 150,
          'due': 10,
          'saving': true,
          'goal': 3000,
          'start': '2026-09',
        },
        {
          'id': 'gone',
          'title': 'Старое',
          'cat': '',
          'amount': 50,
          'due': 5,
          'saving': true,
          'start': '2026-01',
          'end': '2026-05',
        },
      ],
      'txs': [
        {
          'id': 's1',
          'date': '2026-10-10',
          'title': 'Подушка',
          'cat': '',
          'amount': 150,
          'type': 'saving',
          'payment': 'c',
        },
        {
          'id': 'p1',
          'date': '2026-10-25',
          'title': 'Аренда',
          'cat': 'Еда',
          'amount': 300,
          'type': 'expense',
          'payment': 'rent',
        },
      ],
    };
    final d = BudgetData.fromJson(json);
    expect(d.payments.map((p) => p.id), ['rent']);
    expect(d.stashes.map((s) => (s.id, s.title, s.goal, s.archived)), [
      ('c', 'Подушка', 3000, false),
      ('gone', 'Старое', 0, true),
    ]);
    final saved = d.txs.firstWhere((t) => t.id == 's1');
    expect((saved.isSaving, saved.stashId, saved.paymentId), (true, 'c', ''));
    // Оплата платежа осталась оплатой.
    expect(d.txs.firstWhere((t) => t.id == 'p1').paymentId, 'rent');
    expect(stashRows(d, '2026-11').single.total, 150);
    // Повторная загрузка уже перенесённых данных ничего не дублирует.
    final again = BudgetData.fromJson(d.toJson());
    expect(again.stashes.length, 2);
    expect(jsonEncodeSafe(again), jsonEncodeSafe(d));
  });

  test('взнос в депозит пополняет капитал и пересчитывает доход', () {
    final dep = PassiveSource(
      id: 'dep',
      type: PassiveType.deposit.name,
      title: 'Вклад',
      capital: 10000,
      rate: 12,
      amount: 100,
      days: [25],
      startMonth: '2026-01',
    );
    topUpDeposit(dep, 2000);
    expect(dep.capital, 12000);
    expect(dep.amount, 120); // 12 000 × 12% / 12
    topUpDeposit(dep, 2000, sign: -1);
    expect((dep.capital, dep.amount), (10000, 100));

    // Валютный вклад: взнос в валюте бюджета переводится по курсу.
    final usd = PassiveSource(
      id: 'usd',
      type: PassiveType.deposit.name,
      title: 'USD',
      capital: 1000,
      rate: 0,
      amount: 0,
      currency: 'USD',
      fx: 3.2,
      capitalize: true,
      days: [1],
      startMonth: '2026-01',
    );
    topUpDeposit(usd, 320);
    expect(usd.capital, 1100);
    expect(usd.amount, 0); // с капитализацией доход не пересчитывается
  });

  test('вклад, открытый в этом месяце, начинает платить со следующего', () {
    final d = BudgetData(passive: [
      PassiveSource(
        id: 'bel',
        type: PassiveType.deposit.name,
        title: 'Белагро',
        capital: 4000,
        rate: 12,
        amount: 40,
        days: [5],
        startMonth: '2026-11',
        openDate: '2026-11-02',
      ),
    ]);
    // 13 ноября: день выплаты (5-е) прошёл, но вклад открыт в ноябре.
    expect(passiveRows(d, '2026-11', '2026-11-13').single.payouts, isEmpty);
    final nov = passiveRows(d, '2026-11', '2026-11-13').single;
    expect(nov.opening, isTrue);
    expect(nov.firstPayoutDate, '2026-12-05');
    expect(passiveRows(d, '2026-12', '2026-11-13').single.opening, isFalse);
    expect(autoCredit(d, '2026-11-13', () => 'x'), 0);
    expect(passiveRows(d, '2026-12', '2026-11-13').single.payouts.single,
        (day: 5, amount: 40));
    var n = 0;
    expect(autoCredit(d, '2026-12-06', () => 'x${n++}'), 1);
    expect(d.txs.single.date, '2026-12-05');
  });

  test('взнос в депозит помнит, пополнял ли он капитал', () {
    final top = BudgetTx(
        id: 't',
        date: '2026-11-13',
        title: 'Белагро',
        cat: '',
        amount: 4000,
        isSaving: true,
        stashId: 'bel',
        toCapital: true);
    expect(BudgetTx.fromJson(top.toJson()).toCapital, isTrue);
    // Сумма открытия: деньги уже на вкладе — флага нет.
    final opening = BudgetTx(
        id: 'o',
        date: '2026-11-13',
        title: 'Белагро',
        cat: '',
        amount: 4000,
        isSaving: true,
        stashId: 'bel');
    expect(opening.toJson().containsKey('cap'), isFalse);
    // Старые взносы (без поля) капитал не увеличивали.
    final legacy = top.toJson()..remove('cap');
    expect(BudgetTx.fromJson(legacy).toCapital, isFalse);
    expect(top.copyWith(amount: 5000).toCapital, isTrue);
  });
}

String jsonEncodeSafe(BudgetData d) => d.toJson().toString();
