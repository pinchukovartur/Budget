import 'package:budget/data/budget_data.dart';
import 'package:budget/data/budget_tx.dart';
import 'package:budget/data/passive.dart';
import 'package:budget/data/payment.dart';
import 'package:budget/services/fmt.dart';
import 'package:budget/services/passive.dart';
import 'package:budget/ui/sheets.dart';
import 'package:flutter_test/flutter_test.dart';

BudgetTx _payout(String id, String source, String date, int amount) => BudgetTx(
    id: id,
    date: date,
    title: source,
    cat: '',
    amount: amount,
    isIncome: true,
    passiveId: source);

void main() {
  const today = '2026-08-12';
  const mk = '2026-08';

  BudgetData data() => BudgetData(
        passive: [
          // Вклад с выплатами дважды в месяц.
          PassiveSource(
              id: 'dep',
              type: 'deposit',
              title: 'Вклад',
              capital: 120000,
              rate: 10,
              amount: 1001,
              days: [10, 25],
              startMonth: '2026-01'),
          // Вклад с капитализацией: доход при закрытии в октябре.
          PassiveSource(
              id: 'cap',
              type: 'deposit',
              title: 'Накопительный',
              capital: 10000,
              rate: 12,
              amount: 0,
              days: [1],
              capitalize: true,
              openDate: '2026-04-15',
              closeDate: '2026-10-15',
              startMonth: '2026-04'),
          PassiveSource(
              id: 'rent',
              type: 'rent',
              title: 'Гараж',
              amount: 3000,
              days: [1],
              startMonth: '2026-01'),
        ],
        payments: [
          Payment(
              id: 'net',
              title: 'Интернет',
              cat: 'Прочее',
              amount: 700,
              due: 15,
              fundedBy: 'dep',
              startMonth: '2026-01'),
          Payment(
              id: 'phone',
              title: 'Связь',
              cat: 'Прочее',
              amount: 500,
              due: 15,
              fundedBy: 'dep',
              startMonth: '2026-01'),
        ],
        txs: [
          _payout('r', 'rent', '2026-08-01', 3000),
          _payout('d1', 'dep', '2026-08-10', 500),
        ],
      );

  Map<String, PassiveRow> rows(BudgetData d, String month) =>
      {for (final r in passiveRows(d, month, today)) r.source.id: r};

  test('две выплаты в месяц: делятся, остаток — в последнюю', () {
    final dep = rows(data(), mk)['dep']!;
    expect(dep.payouts, [(day: 10, amount: 500), (day: 25, amount: 501)]);
    expect(dep.receivedCount, 1);
    expect(dep.received, isFalse);
    expect(dep.nextPayout, (day: 25, amount: 501));
    expect(dep.remaining, 501);
  });

  test('итоги месяца: капитализация до закрытия не входит', () {
    final t = passiveTotals(passiveRows(data(), mk, today));
    expect(t.received, 3500);
    expect(t.expected, 501);
    expect(t.monthly, 4001);
    expect(t.covered, 1200);
    expect(t.free, 2801);
  });

  test('капитализация: копится, доход — в месяц закрытия', () {
    final d = data();
    final cap = d.passive[1];
    expect(fullMonthsBetween('2026-04-15', '2026-10-15'), 6);
    expect(fullMonthsBetween('2026-04-15', '2026-10-14'), 5);
    // 10 000 × 1,01^6 ≈ 10 615,20
    expect(cap.profitAtClose, closeTo(615.20, .01));
    expect(cap.balanceAt('2026-06-20'), closeTo(10201, .01));
    expect(
        cap.balanceAt('2027-01-01'), closeTo(cap.balanceAt('2026-10-15'), 1e-9),
        reason: 'после закрытия не растёт');

    expect(rows(d, mk)['cap']!.payouts, isEmpty);
    final oct = rows(d, '2026-10')['cap']!;
    expect(oct.closing, isTrue);
    expect(oct.payouts, [(day: 15, amount: 615)]);
    expect(rows(d, '2026-11').containsKey('cap'), isFalse,
        reason: 'после закрытия вклад не показывается');
  });

  test('покрытие и свободный остаток источника', () {
    final r = rows(data(), mk);
    expect(r['dep']!.covers.map((c) => c.payment.id), ['net', 'phone']);
    expect(r['dep']!.free, -199);
    expect(r['rent']!.received, isTrue);
  });

  test('варианты источника оплаты без самого платежа', () {
    final opts = fundingOptions(data(), mk, today, 'net');
    final dep = opts.firstWhere((o) => o.source.id == 'dep');
    expect(dep.free, 501);
    expect(opts.any((o) => o.source.id == 'cap'), isFalse,
        reason: 'капитализация не покрывает платежи');
  });

  test('связанные записи помечены для «Повседневных»', () {
    expect(data().txs.first.isLinked, isTrue);
    expect(
        BudgetTx(id: 'x', date: today, title: '', cat: '', amount: 1).isLinked,
        isFalse);
  });

  test('расчёт депозита и разбор чисел', () {
    expect(depositMonthly(120000, 10), 1000);
    expect(depositMonthly(3000, 2.5), 6.25);
    expect(parseDecimal('10,5'), 10.5);
    expect(parseDecimal('abc'), 0);
    expect(decimalText(6.25), '6,25');
    expect(decimalText(100), '100');
  });

  test('JSON: новые поля и старый формат с одним днём', () {
    final r = BudgetData.fromJson(data().toJson());
    expect(r.passive.first.days, [10, 25]);
    expect(r.passive[1].capitalize, isTrue);
    expect(r.passive[1].openDate, '2026-04-15');
    expect(r.passive[1].closeDate, '2026-10-15');
    expect(r.payments.first.fundedBy, 'dep');
    expect(r.txs.first.passiveId, 'rent');
    final old = PassiveSource.fromJson(
        {'id': 'o', 'title': 'Старый', 'amount': 100, 'day': 7});
    expect(old.days, [7]);
  });

  test('валюта бюджета: сохраняется, по умолчанию рубль', () {
    expect(BudgetData.fromJson({}).currency, 'RUB');
    final d = data()..currency = 'BYN';
    expect(BudgetData.fromJson(d.toJson()).currency, 'BYN');
    expect(AppCurrency.of('BYN').symbol, 'BYN');
    expect(AppCurrency.of('???'), AppCurrency.rub);
    expect(passiveCurrencies('USD', baseCurrency), ['₽', 'EUR', 'RUB', 'BYN']);
    expect(passiveCurrencies('USD', 'USD'), contains('USD'),
        reason: 'источник в USD не теряет валюту после смены валюты бюджета');
  });

  test('приход в валюте: исходная сумма и курс сохраняются', () {
    final t = BudgetTx(
        id: 's',
        date: today,
        title: 'Зарплата',
        cat: '',
        amount: 3250,
        isIncome: true,
        currency: 'USD',
        orig: 1000,
        fx: 3.25);
    final r = BudgetTx.fromJson(t.toJson());
    expect(r.isForeign, isTrue);
    expect((r.currency, r.orig, r.fx, r.amount), ('USD', 1000.0, 3.25, 3250));
    expect(r.copyWith(title: 'x').currency, 'USD');
    expect(BudgetTx.fromJson(data().txs.first.toJson()).isForeign, isFalse);
  });

  test('зарплата — источник дохода, но не пассивный', () {
    final d = data()
      ..passive.add(PassiveSource(
          id: 'sal',
          type: 'salary',
          title: 'Зарплата',
          amount: 2000,
          days: [10],
          startMonth: '2026-01'))
      ..payments.first.fundedBy = 'dep';
    expect(d.passive.last.isSalary, isTrue);
    expect(passiveRows(d, mk, today).any((r) => r.source.isSalary), isFalse);
    expect(salaryRows(d, mk, today).single.source.id, 'sal');
    expect(incomeRows(d, mk, today).length, 4);
    expect(fundingOptions(d, mk, today, 'net').any((o) => o.source.isSalary),
        isFalse,
        reason: 'платежи покрывает только пассивный доход');
    expect(passiveTotals(passiveRows(d, mk, today)).expected, 501,
        reason: 'зарплата не входит в сводку пассивного дохода');
  });

  group('автозачисление', () {
    var n = 0;
    String id() => 'auto${n++}';

    test('выплаты, день которых наступил, становятся приходами', () {
      final d = data();
      // сегодня 12 августа: у вклада 10-е уже записано вручную, 25-е впереди;
      // аренда 1-го записана; капитализация закрывается в октябре.
      expect(autoCredit(d, today, id), 0);
      expect(d.passive.every((s) => s.paidThrough == today), isTrue);
      // 25 августа приходит вторая выплата вклада.
      expect(autoCredit(d, '2026-08-25', id), 1);
      final t = d.txs.last;
      expect((t.passiveId, t.date, t.amount, t.isIncome),
          ('dep', '2026-08-25', 501, true));
      expect(t.title, 'Вклад · 25-го');
      // 1 сентября: аренда и первая выплата вклада ещё не наступила (10-е).
      expect(autoCredit(d, '2026-09-01', id), 1);
      expect(d.txs.last.passiveId, 'rent');
    });

    test('удалённая вручную выплата не создаётся снова', () {
      final d = data();
      autoCredit(d, '2026-08-25', id);
      d.txs.removeWhere((t) => t.date == '2026-08-25');
      expect(autoCredit(d, '2026-08-26', id), 0);
      final dep = rows(d, mk)['dep']!;
      expect(dep.pending, isEmpty, reason: 'удалённую выплату больше не ждём');
    });

    test('новый источник: только текущий месяц, без прошлых', () {
      final d = data();
      d.passive.add(PassiveSource(
          id: 'sal',
          type: 'salary',
          title: 'Зарплата',
          amount: 3000,
          currency: 'USD',
          fx: 3,
          days: [10],
          startMonth: '2026-01'));
      autoCredit(d, today, id);
      final sal = d.txs.where((t) => t.passiveId == 'sal').toList();
      expect(sal.length, 1, reason: 'январь–июль не досоздаются');
      expect((
        sal.single.date,
        sal.single.amount,
        sal.single.currency,
        sal.single.orig
      ), (
        '2026-08-10',
        9000,
        'USD',
        3000.0
      ));
    });

    test('капитализация зачисляется в день закрытия', () {
      final d = data();
      autoCredit(d, '2026-10-14', id);
      expect(d.txs.any((t) => t.passiveId == 'cap'), isFalse);
      autoCredit(d, '2026-10-15', id);
      final cap = d.txs.singleWhere((t) => t.passiveId == 'cap');
      expect((cap.date, cap.amount), ('2026-10-15', 615));
    });
  });

  test('сумма в окне записи: целые не теряют нули', () {
    expect(txDecimal(3000), '3000');
    expect(txDecimal(900), '900');
    expect(txDecimal(3.25), '3,25');
    expect(txDecimal(3.1), '3,1');
  });
}
