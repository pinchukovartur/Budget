import 'package:budget/data/budget_data.dart';
import 'package:budget/data/budget_tx.dart';
import 'package:budget/data/passive.dart';
import 'package:budget/data/payment.dart';
import 'package:budget/data/saving.dart';
import 'package:budget/data/stash.dart';
import 'package:budget/services/capital.dart';
import 'package:budget/services/home.dart';
import 'package:budget/services/tips.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const today = '2026-12-01';

  BudgetTx spend(String id, String date, int amount, {String payment = ''}) =>
      BudgetTx(
          id: id,
          date: date,
          title: id,
          cat: 'Еда',
          amount: amount,
          paymentId: payment);

  BudgetData data() => BudgetData(
        currency: 'BYN',
        rates: {'USD': 3},
        savings: [
          Saving(
              id: 'usd', title: 'Доллары дома', amount: 1000, currency: 'USD'),
          Saving(id: 'old', title: 'Старый вклад', bank: 'Банк', amount: 500),
          Saving(id: 'eur', title: 'Евро', amount: 100, currency: 'EUR'),
        ],
        passive: [
          PassiveSource(
              id: 'dep',
              type: 'deposit',
              title: 'Депозит',
              amount: 40,
              capital: 2000,
              days: [15],
              startMonth: '2026-11'),
        ],
        stashes: [
          Stash(
              id: 'sd',
              kind: StashKind.deposit,
              title: 'Депозит',
              depositId: 'dep'),
          Stash(id: 'res', kind: StashKind.reserve, title: 'Кубышка'),
        ],
        payments: [
          Payment(
              id: 'mort',
              title: 'Ипотека',
              cat: 'Ипотека',
              amount: 1500,
              due: 25,
              articleId: 'home',
              startMonth: '2026-01'),
          Payment(
              id: 'net',
              title: 'Интернет',
              cat: 'Связь',
              amount: 100,
              due: 25,
              startMonth: '2026-01'),
        ],
        deferArticleId: 'home',
        txs: [
          // Взнос в депозит уже в капитале вклада — второй раз не считается.
          BudgetTx(
              id: 'p1',
              date: '2026-11-13',
              title: 'Депозит',
              cat: '',
              amount: 2000,
              isSaving: true,
              stashId: 'sd'),
          BudgetTx(
              id: 'p2',
              date: '2026-11-14',
              title: 'Кубышка',
              cat: '',
              amount: 300,
              isSaving: true,
              stashId: 'res'),
          spend('a', '2026-09-10', 900),
          spend('b', '2026-10-10', 1200),
          spend('c', '2026-11-10', 900),
          // Оплата платежа — уже в «платежах», в средние траты не идёт.
          spend('m', '2026-11-04', 1400, payment: 'mort'),
          // Текущий месяц в среднее не входит.
          spend('d', '2026-12-01', 5000),
        ],
      );

  test('капитал: сбережения по курсу, вклад, кубышка без двойного счёта', () {
    final lines = capitalLines(data(), today);
    final byId = {for (final l in lines) l.id: l};
    expect(byId['usd']!.base, 3000);
    expect(byId['old']!.base, 500);
    expect(byId['eur']!.noRate, isTrue, reason: 'курса EUR нет');
    expect(byId['eur']!.base, 0);
    expect(byId['dep']!.base, 2000);
    expect(byId['res']!.base, 300);
    expect(byId.containsKey('sd'), isFalse);
  });

  test('курс из настроек важнее курса источника', () {
    final d = data()
      ..passive.first.currency = 'USD'
      ..passive.first.fx = 2.5
      ..passive.first.capital = 100;
    expect(capitalLines(d, today).firstWhere((l) => l.id == 'dep').base, 300);
    d.rates.remove('USD');
    expect(rateOf(d, 'USD'), 2.5, reason: 'без настроек — курс источника');
  });

  test('подушка: платежи + средние прочие траты за 3 месяца', () {
    final c = cushionOf(data(), today);
    expect(c.capital, 3000 + 500 + 2000 + 300);
    expect(c.payments, 1600);
    expect(c.livingMonths, 3);
    expect(c.living, 1000);
    expect(c.monthly, 2600);
    expect(c.months, closeTo(5800 / 2600, 1e-9));
    expect(c.noRate, isTrue);
  });

  test('подушка с отсрочкой статьи', () {
    final c = cushionOf(data(), today);
    expect(c.deferrable, 1500);
    expect(c.monthlyDeferred, 1100);
    expect(c.monthsDeferred, closeTo(5800 / 1100, 1e-9));
    final none = data()..deferArticleId = '';
    expect(cushionOf(none, today).monthsDeferred, isNull);
  });

  test('среднее только за месяцы, где уже есть записи', () {
    final d = data()..txs.removeWhere((t) => t.date.startsWith('2026-09'));
    final c = cushionOf(d, today);
    expect(c.livingMonths, 2);
    expect(c.living, (1200 + 900) ~/ 2);
  });

  test('JSON: сбережения, курсы и отсрочка переживают сохранение', () {
    final back = BudgetData.fromJson(data().toJson());
    expect(back.savings.map((s) => s.title),
        ['Доллары дома', 'Старый вклад', 'Евро']);
    expect(back.savings.first.currency, 'USD');
    expect(back.savings[1].bank, 'Банк');
    expect(back.rates, {'USD': 3.0});
    expect(back.deferArticleId, 'home');
    expect(BudgetData().toJson().containsKey('savings'), isFalse);
  });

  test('совет: все сбережения в одной валюте', () {
    List<String> ids(BudgetData d) => [
          for (final t in homeTips(
              d, homeSummary(d, '2026-12', today), '2026-12', today))
            t.id
        ];
    // Доллары и рубли — две валюты, совета нет.
    expect(ids(data()), isNot(contains('one-currency')));
    // Только BYN и запаса больше месяца — советуем.
    final byn = data()..savings.removeWhere((s) => s.currency != baseCurrency);
    final tip =
        homeTips(byn, homeSummary(byn, '2026-12', today), '2026-12', today)
            .firstWhere((t) => t.id == 'one-currency');
    expect(tip.title, 'Все сбережения в BYN');
    // Запас меньше месяца расходов — рано советовать.
    final small = byn
      ..savings.clear()
      ..passive.clear()
      ..stashes.clear();
    expect(ids(small), isNot(contains('one-currency')));
  });
}
