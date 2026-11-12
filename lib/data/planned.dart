/// Запланированная трата: крупная разовая покупка на конкретную дату
/// (отпуск, техника, подарок). Пока не куплена — сумма резервируется
/// из свободных денег месяца. Покупка хранится записью-расходом
/// с [BudgetTx.plannedId], поэтому попадает в остаток и статистику.
class PlannedExpense {
  PlannedExpense({
    required this.id,
    required this.title,
    required this.amount,
    required this.cat,
    required this.date,
  });

  final String id;
  String title;

  /// Плановая сумма.
  int amount;

  /// Имя категории — для статистики.
  String cat;

  /// yyyy-MM-dd, к которой планируется покупка.
  String date;

  String get monthKey => date.substring(0, 7);

  factory PlannedExpense.fromJson(Map<String, dynamic> json) => PlannedExpense(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        amount: (json['amount'] as num?)?.toInt() ?? 0,
        cat: json['cat'] as String? ?? '',
        date: json['date'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'cat': cat,
        'date': date,
      };
}
