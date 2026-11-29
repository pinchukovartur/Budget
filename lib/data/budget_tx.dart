/// Одна запись: расход или приход.
class BudgetTx {
  BudgetTx({
    required this.id,
    required this.date,
    required this.title,
    required this.cat,
    required this.amount,
    this.isIncome = false,
    this.isSaving = false,
    this.paymentId = '',
    this.passiveId = '',
    this.plannedId = '',
    this.stashId = '',
    this.toCapital = false,
    this.currency = '',
    this.orig = 0,
    this.fx = 1,
  });

  final String id;

  /// yyyy-MM-dd.
  final String date;
  final String title;

  /// Имя категории; для прихода — пустая строка.
  final String cat;
  final int amount;
  final bool isIncome;

  /// Взнос в накопление: деньги отложены, а не потрачены — не входит
  /// в расходы и статистику категорий.
  final bool isSaving;

  /// Расход (не приход и не накопление).
  bool get isExpense => !isIncome && !isSaving;

  /// id ежемесячного платежа, оплатой которого является запись;
  /// пустая строка — обычная запись.
  final String paymentId;

  /// id источника пассивного дохода, выплатой которого является приход.
  final String passiveId;

  /// id запланированной траты, покупкой которой является запись.
  final String plannedId;

  /// id накопления ([Stash]), взносом в которое является запись.
  final String stashId;

  /// Взнос в депозит увеличил капитал вклада (а не учёл деньги, которые
  /// уже на нём, — например, сумму открытия). Отмена взноса вернёт капитал.
  final bool toCapital;

  /// Валюта, в которой пришли деньги (код ISO); пустая — валюта бюджета.
  /// Тогда [amount] — пересчёт по курсу [fx], а [orig] — исходная сумма.
  final String currency;
  final double orig;
  final double fx;

  bool get isForeign => currency.isNotEmpty;

  /// Запись создана вкладкой «Ежемесячные», «Доходы» или
  /// «Запланированные» (покупка или взнос в накопление).
  bool get isLinked =>
      paymentId.isNotEmpty ||
      passiveId.isNotEmpty ||
      plannedId.isNotEmpty ||
      stashId.isNotEmpty;

  String get monthKey => date.substring(0, 7);

  factory BudgetTx.fromJson(Map<String, dynamic> json) => BudgetTx(
        id: json['id'] as String? ?? '',
        date: json['date'] as String? ?? '',
        title: json['title'] as String? ?? '',
        cat: json['cat'] as String? ?? '',
        amount: (json['amount'] as num?)?.toInt() ?? 0,
        isIncome: json['type'] == 'income',
        isSaving: json['type'] == 'saving',
        paymentId: json['payment'] as String? ?? '',
        passiveId: json['passive'] as String? ?? '',
        plannedId: json['planned'] as String? ?? '',
        stashId: json['stash'] as String? ?? '',
        toCapital: json['cap'] as bool? ?? false,
        currency: json['cur'] as String? ?? '',
        orig: (json['orig'] as num?)?.toDouble() ?? 0,
        fx: (json['fx'] as num?)?.toDouble() ?? 1,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'title': title,
        'cat': cat,
        'amount': amount,
        'type': isIncome
            ? 'income'
            : isSaving
                ? 'saving'
                : 'expense',
        if (paymentId.isNotEmpty) 'payment': paymentId,
        if (passiveId.isNotEmpty) 'passive': passiveId,
        if (plannedId.isNotEmpty) 'planned': plannedId,
        if (stashId.isNotEmpty) 'stash': stashId,
        if (toCapital) 'cap': true,
        if (currency.isNotEmpty) ...{'cur': currency, 'orig': orig, 'fx': fx},
      };

  BudgetTx copyWith({
    String? date,
    String? title,
    String? cat,
    int? amount,
    bool? isIncome,
    String? currency,
    double? orig,
    double? fx,
  }) =>
      BudgetTx(
        id: id,
        date: date ?? this.date,
        title: title ?? this.title,
        cat: cat ?? this.cat,
        amount: amount ?? this.amount,
        isIncome: isIncome ?? this.isIncome,
        isSaving: isSaving,
        paymentId: paymentId,
        passiveId: passiveId,
        plannedId: plannedId,
        stashId: stashId,
        toCapital: toCapital,
        currency: currency ?? this.currency,
        orig: orig ?? this.orig,
        fx: fx ?? this.fx,
      );
}
