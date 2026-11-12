import 'article.dart';
import 'budget_tx.dart';
import 'category.dart';
import 'passive.dart';
import 'payment.dart';
import 'planned.dart';

/// Всё состояние приложения одним документом (budget.json).
class BudgetData {
  BudgetData({
    List<Category>? cats,
    List<BudgetTx>? txs,
    List<Article>? articles,
    List<Payment>? payments,
    List<PassiveSource>? passive,
    List<PlannedExpense>? planned,
    this.plan = 0,
    this.reminder = false,
    this.currency = 'RUB',
    this.darkTheme = true,
  })  : cats = cats ?? [],
        txs = txs ?? [],
        articles = articles ?? [],
        payments = payments ?? [],
        passive = passive ?? [],
        planned = planned ?? [];

  final List<Category> cats;
  final List<BudgetTx> txs;
  final List<Article> articles;
  final List<Payment> payments;
  final List<PassiveSource> passive;
  final List<PlannedExpense> planned;

  /// Плановый доход в месяц — используется, пока приход за текущий месяц
  /// не записан.
  int plan;
  bool reminder;

  /// Код валюты бюджета ([AppCurrency.code]).
  String currency;

  /// Тёмная тема (по умолчанию); светлая включается в настройках.
  bool darkTheme;

  factory BudgetData.initial() =>
      BudgetData(cats: seedCategories(), articles: seedArticles());

  factory BudgetData.fromJson(Map<String, dynamic> json) => BudgetData(
        cats: [
          for (final c in (json['cats'] as List? ?? []))
            if (c is Map<String, dynamic>) Category.fromJson(c),
        ],
        txs: [
          for (final t in (json['txs'] as List? ?? []))
            if (t is Map<String, dynamic>) BudgetTx.fromJson(t),
        ],
        // Данные до появления статей получают стартовый набор.
        articles: json['articles'] is List
            ? [
                for (final a in json['articles'] as List)
                  if (a is Map<String, dynamic>) Article.fromJson(a),
              ]
            : seedArticles(),
        payments: [
          for (final p in (json['payments'] as List? ?? []))
            if (p is Map<String, dynamic>) Payment.fromJson(p),
        ],
        passive: [
          for (final p in (json['passive'] as List? ?? []))
            if (p is Map<String, dynamic>) PassiveSource.fromJson(p),
        ],
        planned: [
          for (final p in (json['planned'] as List? ?? []))
            if (p is Map<String, dynamic>) PlannedExpense.fromJson(p),
        ],
        plan: (json['plan'] as num?)?.toInt() ?? 0,
        reminder: json['reminder'] as bool? ?? false,
        currency: json['currency'] as String? ?? 'RUB',
        darkTheme: json['theme'] != 'light',
      );

  Map<String, dynamic> toJson() => {
        'cats': [for (final c in cats) c.toJson()],
        'txs': [for (final t in txs) t.toJson()],
        'articles': [for (final a in articles) a.toJson()],
        'payments': [for (final p in payments) p.toJson()],
        'passive': [for (final p in passive) p.toJson()],
        'planned': [for (final p in planned) p.toJson()],
        'plan': plan,
        'reminder': reminder,
        'currency': currency,
        'theme': darkTheme ? 'dark' : 'light',
      };

  Category? catByName(String name) {
    for (final c in cats) {
      if (c.name == name) return c;
    }
    return null;
  }

  int colorOf(String name) => catByName(name)?.color ?? 0xFF8A8578;

  PassiveSource? passiveById(String id) {
    for (final p in passive) {
      if (p.id == id) return p;
    }
    return null;
  }

  Article? articleById(String id) {
    for (final a in articles) {
      if (a.id == id) return a;
    }
    return null;
  }
}
