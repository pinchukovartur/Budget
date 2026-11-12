/// Ежемесячный платёж — шаблон, который повторяется с [startMonth]
/// до [endMonth] (не включая). Оплата за конкретный месяц хранится обычной
/// записью-расходом с [BudgetTx.paymentId], поэтому попадает в остаток,
/// аналитику и историю, а фактическая сумма не меняет шаблон.
class Payment {
  Payment({
    required this.id,
    required this.title,
    required this.cat,
    required this.amount,
    required this.due,
    required this.startMonth,
    this.articleId = '',
    this.fundedBy = '',
    this.saving = false,
    this.goal = 0,
    this.endMonth,
    this.pausedFrom,
  });

  final String id;
  String title;

  /// Имя категории — для статистики.
  String cat;

  /// Плановая сумма в месяц.
  int amount;

  /// День месяца, до которого нужно оплатить (1–28).
  int due;

  /// id статьи, пустая строка — без статьи.
  String articleId;

  /// id источника пассивного дохода, из которого оплачивается;
  /// пустая строка — основной бюджет. Платёж всё равно остаётся
  /// в общей сумме расходов.
  String fundedBy;

  /// Накопление: ежемесячно откладываемая сумма, а не трата. Взносы
  /// хранятся записями с [BudgetTx.isSaving] и не входят в расходы,
  /// но уменьшают свободные деньги месяца.
  final bool saving;

  /// Цель накопления — сколько всего хотим собрать; 0 — без цели.
  int goal;

  /// yyyy-MM первого месяца.
  final String startMonth;

  /// yyyy-MM, с которого платёж больше не показывается; null — бессрочно.
  String? endMonth;

  /// yyyy-MM, с которого платёж приостановлен; null — активен.
  String? pausedFrom;

  bool visibleIn(String monthKey) =>
      startMonth.compareTo(monthKey) <= 0 &&
      (endMonth == null || monthKey.compareTo(endMonth!) < 0);

  bool pausedIn(String monthKey) =>
      pausedFrom != null && pausedFrom!.compareTo(monthKey) <= 0;

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        cat: json['cat'] as String? ?? '',
        amount: (json['amount'] as num?)?.toInt() ?? 0,
        due: (json['due'] as num?)?.toInt() ?? 1,
        articleId: json['article'] as String? ?? '',
        fundedBy: json['fundedBy'] as String? ?? '',
        saving: json['saving'] as bool? ?? false,
        goal: (json['goal'] as num?)?.toInt() ?? 0,
        startMonth: json['start'] as String? ?? '',
        endMonth: json['end'] as String?,
        pausedFrom: json['paused'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'cat': cat,
        'amount': amount,
        'due': due,
        'article': articleId,
        if (fundedBy.isNotEmpty) 'fundedBy': fundedBy,
        if (saving) 'saving': true,
        if (goal > 0) 'goal': goal,
        'start': startMonth,
        if (endMonth != null) 'end': endMonth,
        if (pausedFrom != null) 'paused': pausedFrom,
      };
}
