import 'package:pinch_l10n/pinch_l10n.dart';

import 'article.dart';
import 'budget_tx.dart';
import 'category.dart';
import 'passive.dart';
import 'payment.dart';
import 'planned.dart';
import 'stash.dart';

/// Всё состояние приложения одним документом (budget.json).
class BudgetData {
  BudgetData({
    List<Category>? cats,
    List<BudgetTx>? txs,
    List<Article>? articles,
    List<Payment>? payments,
    List<PassiveSource>? passive,
    List<PlannedExpense>? planned,
    List<Stash>? stashes,
    this.plan = 0,
    this.reminder = false,
    this.currency = 'RUB',
    this.darkTheme = true,
    this.showTips = true,
    this.language,
  })  : cats = cats ?? [],
        txs = txs ?? [],
        articles = articles ?? [],
        payments = payments ?? [],
        passive = passive ?? [],
        planned = planned ?? [],
        stashes = stashes ?? [];

  final List<Category> cats;
  final List<BudgetTx> txs;
  final List<Article> articles;
  final List<Payment> payments;
  final List<PassiveSource> passive;
  final List<PlannedExpense> planned;
  final List<Stash> stashes;

  /// Плановый доход в месяц — используется, пока приход за текущий месяц
  /// не записан.
  int plan;
  bool reminder;

  /// Код валюты бюджета ([AppCurrency.code]).
  String currency;

  /// Тёмная тема (по умолчанию); светлая включается в настройках.
  bool darkTheme;

  /// Советы на Главной (включены по умолчанию).
  bool showTips;

  /// Язык интерфейса ([L10n.languages]); null — язык устройства.
  String? language;

  /// Новый бюджет: категории и статьи — на текущем языке, валюта —
  /// рубль для русского интерфейса, иначе доллар.
  factory BudgetData.initial() => BudgetData(
        cats: seedCategories(),
        articles: seedArticles(),
        currency: L10n.language.value == 'ru' ? 'RUB' : 'USD',
      );

  factory BudgetData.fromJson(Map<String, dynamic> json) =>
      _migrateSavings(json, BudgetData._fromJson(json));

  factory BudgetData._fromJson(Map<String, dynamic> json) => BudgetData(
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
            if (p is Map<String, dynamic> && p['saving'] != true)
              Payment.fromJson(p),
        ],
        passive: [
          for (final p in (json['passive'] as List? ?? []))
            if (p is Map<String, dynamic>) PassiveSource.fromJson(p),
        ],
        planned: [
          for (final p in (json['planned'] as List? ?? []))
            if (p is Map<String, dynamic>) PlannedExpense.fromJson(p),
        ],
        stashes: [
          for (final s in (json['stashes'] as List? ?? []))
            if (s is Map<String, dynamic>) Stash.fromJson(s),
        ],
        plan: (json['plan'] as num?)?.toInt() ?? 0,
        reminder: json['reminder'] as bool? ?? false,
        currency: json['currency'] as String? ?? 'RUB',
        darkTheme: json['theme'] != 'light',
        showTips: json['showTips'] as bool? ?? true,
        language: L10n.languages.contains(json['language'])
            ? json['language'] as String
            : null,
      );

  Map<String, dynamic> toJson() => {
        'cats': [for (final c in cats) c.toJson()],
        'txs': [for (final t in txs) t.toJson()],
        'articles': [for (final a in articles) a.toJson()],
        'payments': [for (final p in payments) p.toJson()],
        'passive': [for (final p in passive) p.toJson()],
        'planned': [for (final p in planned) p.toJson()],
        'stashes': [for (final s in stashes) s.toJson()],
        'plan': plan,
        'reminder': reminder,
        'currency': currency,
        'theme': darkTheme ? 'dark' : 'light',
        'showTips': showTips,
        if (language != null) 'language': language,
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

  Stash? stashById(String id) {
    for (final s in stashes) {
      if (s.id == id) return s;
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

/// Раньше накопления были ежемесячными платежами с флагом `saving`.
/// Каждое такое становится копилкой с тем же id и целью, а его взносы —
/// взносами в копилку.
BudgetData _migrateSavings(Map<String, dynamic> json, BudgetData data) {
  final old = [
    for (final p in (json['payments'] as List? ?? []))
      if (p is Map<String, dynamic> && p['saving'] == true) p,
  ];
  if (old.isEmpty) return data;
  for (final p in old) {
    final id = p['id'] as String? ?? '';
    if (data.stashById(id) != null) continue;
    data.stashes.add(Stash(
      id: id,
      kind: StashKind.goal,
      title: p['title'] as String? ?? '',
      goal: (p['goal'] as num?)?.toInt() ?? 0,
      // Удалённое ранее накопление (с концом) — в архиве.
      archived: p['end'] != null,
    ));
  }
  final ids = {for (final p in old) p['id']};
  for (var i = 0; i < data.txs.length; i++) {
    final t = data.txs[i];
    if (!t.isSaving || !ids.contains(t.paymentId)) continue;
    data.txs[i] = BudgetTx(
      id: t.id,
      date: t.date,
      title: t.title,
      cat: '',
      amount: t.amount,
      isSaving: true,
      stashId: t.paymentId,
    );
  }
  return data;
}
