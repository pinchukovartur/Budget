import '../data/article.dart';
import '../data/budget_data.dart';
import '../data/budget_tx.dart';
import '../data/payment.dart';
import 'fmt.dart';

enum PayStatus { paid, pending, overdue }

/// Платёж в конкретном месяце: шаблон + запись об оплате, если есть.
class PaymentRow {
  PaymentRow(this.payment, this.status, this.tx, {required this.paused});

  final Payment payment;
  final PayStatus status;

  /// Запись-оплата за месяц; null — не оплачено.
  final BudgetTx? tx;
  final bool paused;

  /// Фактическая сумма для оплаченного, плановая — для остальных.
  int get amount => tx?.amount ?? payment.amount;
}

/// Группа платежей статьи. [article] == null — «Без статьи».
class ArticleGroup {
  ArticleGroup(this.article, this.rows);

  final Article? article;
  final List<PaymentRow> rows;

  int get paid => _sum(rows.where((r) => r.tx != null));
  int get open => _sum(rows.where((r) => r.tx == null && !r.paused));
  int get total => paid + open;
}

/// Сводка месяца: план, оплачено, осталось.
class MonthlyTotals {
  MonthlyTotals(this.plan, this.paid);

  final int plan;
  final int paid;

  int get left => plan - paid;
}

int _sum(Iterable<PaymentRow> rows) => rows.fold(0, (s, r) => s + r.amount);

/// Платежи месяца в порядке срока оплаты (без накоплений — они
/// в [savingRows]).
List<PaymentRow> paymentRows(
        BudgetData data, String monthKey, String todayIso) =>
    _rows(data, monthKey, todayIso, saving: false);

/// Накопления месяца в порядке дня взноса. Невнесённый взнос не бывает
/// просроченным — только «ожидает».
List<PaymentRow> savingRows(
        BudgetData data, String monthKey, String todayIso) =>
    _rows(data, monthKey, todayIso, saving: true);

List<PaymentRow> _rows(BudgetData data, String monthKey, String todayIso,
    {required bool saving}) {
  final current = monthKeyOf(todayIso);
  final today = int.parse(todayIso.substring(8, 10));
  final rows = <PaymentRow>[];
  for (final p in data.payments) {
    if (p.saving != saving || !p.visibleIn(monthKey)) continue;
    BudgetTx? tx;
    for (final t in data.txs) {
      if (t.paymentId == p.id && t.monthKey == monthKey) {
        tx = t;
        break;
      }
    }
    final overdue = !saving &&
        (monthKey.compareTo(current) < 0 ||
            (monthKey == current && today > p.due));
    final status = tx != null
        ? PayStatus.paid
        : overdue
            ? PayStatus.overdue
            : PayStatus.pending;
    rows.add(PaymentRow(p, status, tx, paused: p.pausedIn(monthKey)));
  }
  rows.sort((a, b) => a.payment.due.compareTo(b.payment.due));
  return rows;
}

MonthlyTotals monthlyTotals(List<PaymentRow> rows) {
  final active = rows.where((r) => r.tx != null || !r.paused);
  return MonthlyTotals(_sum(active), _sum(rows.where((r) => r.tx != null)));
}

/// Группы по активным статьям; платежи без статьи или из архивной —
/// в конце, в «Без статьи».
List<ArticleGroup> groupByArticle(BudgetData data, List<PaymentRow> rows) {
  final active = [
    for (final a in data.articles)
      if (!a.archived) a
  ];
  final ids = {for (final a in active) a.id};
  final groups = [
    for (final a in active)
      ArticleGroup(a, [
        for (final r in rows)
          if (r.payment.articleId == a.id) r
      ]),
  ];
  final loose = [
    for (final r in rows)
      if (!ids.contains(r.payment.articleId)) r,
  ];
  if (loose.isNotEmpty) groups.add(ArticleGroup(null, loose));
  return groups;
}

/// Всего отложено в накопление [paymentId] по месяц [monthKey] включительно.
int savedTotal(BudgetData data, String paymentId, String monthKey) {
  var s = 0;
  for (final t in data.txs) {
    if (t.paymentId == paymentId && t.monthKey.compareTo(monthKey) <= 0) {
      s += t.amount;
    }
  }
  return s;
}

int overdueCount(List<PaymentRow> rows) =>
    rows.where((r) => r.status == PayStatus.overdue && !r.paused).length;

/// Дата записи-оплаты: сегодня для текущего месяца, иначе срок платежа.
String paymentDate(String monthKey, int due, String todayIso) {
  if (monthKey == monthKeyOf(todayIso)) return todayIso;
  final day = due.clamp(1, daysInMonth(monthKey));
  return '$monthKey-${day.toString().padLeft(2, '0')}';
}

/// yyyy-MM следующего месяца.
String nextMonthKey(String monthKey) => addMonths(monthKey, 1);

/// «1 цель», «3 цели», «5 целей».
String goalsCount(int n) {
  final m10 = n % 10, m100 = n % 100;
  final word = m10 == 1 && m100 != 11
      ? 'цель'
      : m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)
          ? 'цели'
          : 'целей';
  return '$n $word';
}

/// «2 платежа», «5 платежей».
String paymentsCount(int n) {
  final m10 = n % 10, m100 = n % 100;
  final word = m10 == 1 && m100 != 11
      ? 'платёж'
      : m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)
          ? 'платежа'
          : 'платежей';
  return '$n $word';
}
