import 'package:budget/data/article.dart';
import 'package:budget/data/budget_data.dart';
import 'package:budget/data/budget_tx.dart';
import 'package:budget/data/payment.dart';
import 'package:budget/services/fmt.dart';
import 'package:budget/services/payments.dart';
import 'package:flutter_test/flutter_test.dart';

Payment _pay(String id, int amount, int due,
        {String article = '', String start = '2026-07', String? end}) =>
    Payment(
        id: id,
        title: id,
        cat: 'Жильё',
        amount: amount,
        due: due,
        articleId: article,
        startMonth: start,
        endMonth: end);

void main() {
  const today = '2026-08-12';

  BudgetData data() => BudgetData(
        articles: [
          Article(
              id: 'home', name: 'Дом', icon: 'house', color: 1, limit: 1000),
          Article(
              id: 'old', name: 'Старое', icon: 'car', color: 1, archived: true),
        ],
        payments: [
          _pay('rent', 800, 5, article: 'home'),
          _pay('net', 40, 20, article: 'home'),
          _pay('car', 300, 25, article: 'old'),
          _pay('once', 50, 10, start: '2026-08', end: '2026-09'),
        ],
        txs: [
          BudgetTx(
              id: 't1',
              date: '2026-08-05',
              title: 'rent',
              cat: 'Жильё',
              amount: 780,
              paymentId: 'rent'),
        ],
      );

  test('статусы: оплачено по записи, просрочено после срока', () {
    final rows = {
      for (final r in paymentRows(data(), '2026-08', today)) r.payment.id: r
    };
    expect(rows['rent']!.status, PayStatus.paid);
    expect(rows['rent']!.amount, 780, reason: 'фактическая сумма оплаты');
    expect(rows['net']!.status, PayStatus.pending);
    expect(rows['once']!.status, PayStatus.overdue);
    final july = paymentRows(data(), '2026-07', today);
    expect(july.every((r) => r.status == PayStatus.overdue), isTrue);
    expect(july.any((r) => r.payment.id == 'once'), isFalse);
  });

  test('итоги без приостановленных, с фактом оплаты', () {
    final d = data();
    d.payments.firstWhere((p) => p.id == 'car').pausedFrom = '2026-08';
    final rows = paymentRows(d, '2026-08', today);
    final t = monthlyTotals(rows);
    expect(t.plan, 780 + 40 + 50);
    expect(t.paid, 780);
    expect(t.left, 90);
    expect(overdueCount(rows), 1);
  });

  test('группы: архивная статья уходит в «Без статьи»', () {
    final d = data();
    final groups = groupByArticle(d, paymentRows(d, '2026-08', today));
    expect(groups.map((g) => g.article?.name), ['Дом', null]);
    expect(groups.first.paid, 780);
    expect(groups.first.open, 40);
    expect(groups.last.rows.map((r) => r.payment.id), ['once', 'car']);
  });

  test('удаление с месяца сохраняет прошлые месяцы', () {
    final p = _pay('x', 10, 1)..endMonth = '2026-08';
    expect(p.visibleIn('2026-07'), isTrue);
    expect(p.visibleIn('2026-08'), isFalse);
    expect(p.visibleIn('2026-06'), isFalse);
  });

  test('JSON round-trip статей, платежей и оплат', () {
    final restored = BudgetData.fromJson(data().toJson());
    expect(restored.articles.length, 2);
    expect(restored.articles.last.archived, isTrue);
    expect(restored.payments.last.endMonth, '2026-09');
    expect(restored.txs.single.paymentId, 'rent');
    expect(BudgetData.fromJson({}).articles, isNotEmpty,
        reason: 'старые данные получают стартовые статьи');
  });

  test('даты и склонения', () {
    expect(nextMonthKey('2026-12'), '2027-01');
    expect(addMonths('2026-01', -1), '2025-12');
    expect(addMonths('2026-11', 14), '2028-01');
    expect(paymentDate('2026-02', 30, today), '2026-02-28');
    expect(paymentDate('2026-08', 30, today), today);
    expect(paymentsCount(1), '1 платёж');
    expect(paymentsCount(3), '3 платежа');
    expect(paymentsCount(12), '12 платежей');
  });
}
