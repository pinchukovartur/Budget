import 'passive.dart';

/// Сбережение вне месячного бюджета: наличные, валюта, счёт, старый вклад —
/// то, что было отложено до начала учёта или лежит отдельно. Сумма хранится
/// в своей валюте и пересчитывается по курсу из Настроек
/// ([BudgetData.rates]), поэтому смена курса сразу меняет итог.
class Saving {
  Saving({
    required this.id,
    required this.title,
    required this.amount,
    this.bank = '',
    this.currency = baseCurrency,
  });

  final String id;
  String title;

  /// Банк или где лежит (необязательно).
  String bank;

  /// Сумма в валюте [currency].
  double amount;

  /// Код валюты (USD, EUR…) или [baseCurrency] — валюта бюджета.
  String currency;

  factory Saving.fromJson(Map<String, dynamic> json) => Saving(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        bank: json['bank'] as String? ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        currency: json['currency'] as String? ?? baseCurrency,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        if (bank.isNotEmpty) 'bank': bank,
        'amount': amount,
        'currency': currency,
      };
}
