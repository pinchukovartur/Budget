/// Одна запись: расход или приход.
class BudgetTx {
  BudgetTx({
    required this.id,
    required this.date,
    required this.title,
    required this.cat,
    required this.amount,
    this.isIncome = false,
    this.paymentId = '',
    this.passiveId = '',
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

  /// id ежемесячного платежа, оплатой которого является запись;
  /// пустая строка — обычная запись.
  final String paymentId;

  /// id источника пассивного дохода, выплатой которого является приход.
  final String passiveId;

  /// Валюта, в которой пришли деньги (код ISO); пустая — валюта бюджета.
  /// Тогда [amount] — пересчёт по курсу [fx], а [orig] — исходная сумма.
  final String currency;
  final double orig;
  final double fx;

  bool get isForeign => currency.isNotEmpty;

  /// Запись создана вкладкой «Ежемесячные» или «Пассивный».
  bool get isLinked => paymentId.isNotEmpty || passiveId.isNotEmpty;

  String get monthKey => date.substring(0, 7);

  factory BudgetTx.fromJson(Map<String, dynamic> json) => BudgetTx(
        id: json['id'] as String? ?? '',
        date: json['date'] as String? ?? '',
        title: json['title'] as String? ?? '',
        cat: json['cat'] as String? ?? '',
        amount: (json['amount'] as num?)?.toInt() ?? 0,
        isIncome: json['type'] == 'income',
        paymentId: json['payment'] as String? ?? '',
        passiveId: json['passive'] as String? ?? '',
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
        'type': isIncome ? 'income' : 'expense',
        if (paymentId.isNotEmpty) 'payment': paymentId,
        if (passiveId.isNotEmpty) 'passive': passiveId,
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
        paymentId: paymentId,
        passiveId: passiveId,
        currency: currency ?? this.currency,
        orig: orig ?? this.orig,
        fx: fx ?? this.fx,
      );
}
