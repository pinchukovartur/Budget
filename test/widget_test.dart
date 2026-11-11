import 'package:budget/data/budget_data.dart';
import 'package:budget/data/budget_tx.dart';
import 'package:budget/data/payment.dart';
import 'package:budget/services/widget_summary.dart';
import 'package:flutter_test/flutter_test.dart';

Payment _pay(String id, int amount, int due) => Payment(
    id: id,
    title: id,
    cat: 'Жильё',
    amount: amount,
    due: due,
    startMonth: '2026-01');

void main() {
  const today = '2026-11-12';

  test('сводка виджета: текущий месяц, свободные и 3 ближайших платежа', () {
    final d = BudgetData(
      payments: [
        _pay('rent', 900, 5),
        _pay('net', 30, 20),
        _pay('phone', 25, 10),
        _pay('car', 60, 25),
        _pay('kids', 120, 28),
      ],
      txs: [
        BudgetTx(
            id: 'i',
            date: '2026-11-05',
            title: 'Зарплата',
            cat: '',
            amount: 3000,
            isIncome: true),
        BudgetTx(
            id: 'r',
            date: '2026-11-05',
            title: 'rent',
            cat: 'Жильё',
            amount: 900,
            paymentId: 'rent'),
        BudgetTx(
            id: 'f',
            date: '2026-11-06',
            title: 'Еда',
            cat: 'Продукты',
            amount: 100),
      ],
    );
    final s = widgetSummary(d, today);
    expect(s['month'], '2026-11');
    expect(s['monthLabel'], 'Ноябрь');
    expect(s['spent'], 1000);
    // 3000 − 1000 потрачено − 235 неоплачено
    expect(s['free'], 1765);
    final pays = s['payments'] as List;
    expect(pays.map((p) => (p as Map)['title']), ['phone', 'net', 'car'],
        reason: 'оплаченная аренда не показывается, порядок по дню');
    expect((pays.first as Map)['overdue'], isTrue, reason: '10-е прошло');
    expect(s['paymentsMore'], 1);
  });
}
