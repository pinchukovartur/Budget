import 'dart:math' as math;

import 'package:pinch_l10n/pinch_l10n.dart';

/// Источник пассивного дохода: депозит, аренда или другое.
///
/// Обычный источник платит каждый месяц в дни [days] (одна или несколько
/// выплат); каждая полученная выплата хранится записью-приходом с
/// [BudgetTx.passiveId] и только тогда попадает в бюджет.
///
/// Депозит с капитализацией ([capitalize]) ничего не платит по ходу: проценты
/// ежемесячно прибавляются к вкладу, а доход приходит одной суммой при
/// закрытии [closeDate] — в этом месяце его и ждём.
class PassiveSource {
  PassiveSource({
    required this.id,
    required this.type,
    required this.title,
    required this.amount,
    required this.days,
    required this.startMonth,
    this.bank = '',
    this.capital = 0,
    this.rate = 0,
    this.currency = baseCurrency,
    this.fx = 1,
    this.capitalize = false,
    this.expect = true,
    this.openDate,
    this.closeDate,
    this.endMonth,
    this.pausedFrom,
    this.paidThrough,
  });

  final String id;

  /// [PassiveType.name].
  String type;

  /// Зарплата или аванс — регулярный доход от работы.
  bool get isSalary => type == PassiveType.salary.name;

  String title;
  String bank;

  /// Капитал вклада в валюте [currency].
  double capital;

  /// Ставка, % годовых.
  double rate;

  /// Доход в месяц (сумма всех выплат) в валюте [currency].
  double amount;
  String currency;

  /// Курс: единиц валюты бюджета за 1 единицу [currency].
  double fx;

  /// Дни выплат в месяце (1–28), по возрастанию.
  List<int> days;

  /// Проценты прибавляются к вкладу; доход — при закрытии.
  bool capitalize;

  /// Ожидать выплаты каждый месяц — учитывать в «Ожидается».
  bool expect;

  /// yyyy-MM-dd открытия и закрытия вклада; null — не указано (бессрочно).
  String? openDate;
  String? closeDate;

  final String startMonth;
  String? endMonth;
  String? pausedFrom;

  /// yyyy-MM-dd, по которую выплаты уже зачислены автоматически. Выплата
  /// становится приходом сама, когда наступает её день; удалённая вручную
  /// запись не создаётся снова.
  String? paidThrough;

  double get _rateFx => currency == baseCurrency ? 1 : fx;

  /// Доход в месяц в валюте бюджета.
  int get baseAmount => (amount * _rateFx).round();

  /// Сумма каждой выплаты в валюте бюджета; остаток от деления — в последнюю.
  List<int> get basePayouts {
    final n = days.isEmpty ? 1 : days.length;
    final each = baseAmount ~/ n;
    return [
      for (var i = 0; i < n; i++)
        i == n - 1 ? baseAmount - each * (n - 1) : each,
    ];
  }

  String? get closeMonth => closeDate?.substring(0, 7);

  bool visibleIn(String monthKey) =>
      startMonth.compareTo(monthKey) <= 0 &&
      (endMonth == null || monthKey.compareTo(endMonth!) < 0) &&
      (closeMonth == null || monthKey.compareTo(closeMonth!) <= 0);

  bool pausedIn(String monthKey) =>
      pausedFrom != null && pausedFrom!.compareTo(monthKey) <= 0;

  /// Сумма на вкладе с капитализацией на дату [iso] (ежемесячное начисление
  /// с даты открытия, не дальше даты закрытия), в валюте [currency].
  double balanceAt(String iso) {
    final open = openDate;
    if (!capitalize || open == null) return capital;
    final until =
        closeDate != null && closeDate!.compareTo(iso) < 0 ? closeDate! : iso;
    final months = fullMonthsBetween(open, until);
    return capital * math.pow(1 + rate / 1200, math.max(months, 0));
  }

  /// Доход при закрытии вклада с капитализацией, в валюте [currency].
  double get profitAtClose =>
      closeDate == null ? 0 : balanceAt(closeDate!) - capital;

  int get baseProfitAtClose => (profitAtClose * _rateFx).round();

  factory PassiveSource.fromJson(Map<String, dynamic> json) => PassiveSource(
        id: json['id'] as String? ?? '',
        type: json['type'] as String? ?? PassiveType.other.name,
        title: json['title'] as String? ?? '',
        bank: json['bank'] as String? ?? '',
        capital: (json['capital'] as num?)?.toDouble() ?? 0,
        rate: (json['rate'] as num?)?.toDouble() ?? 0,
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        currency: json['currency'] as String? ?? baseCurrency,
        fx: (json['fx'] as num?)?.toDouble() ?? 1,
        // Раньше день выплаты был один — поле 'day'.
        days: json['days'] is List
            ? [
                for (final d in json['days'] as List)
                  if (d is num) d.toInt(),
              ]
            : [(json['day'] as num?)?.toInt() ?? 1],
        capitalize: json['capitalize'] as bool? ?? false,
        expect: json['expect'] as bool? ?? true,
        openDate: json['open'] as String?,
        closeDate: json['close'] as String?,
        startMonth: json['start'] as String? ?? '',
        endMonth: json['end'] as String?,
        pausedFrom: json['paused'] as String?,
        paidThrough: json['paidThrough'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'bank': bank,
        'capital': capital,
        'rate': rate,
        'amount': amount,
        'currency': currency,
        'fx': fx,
        'days': days,
        'capitalize': capitalize,
        'expect': expect,
        if (openDate != null) 'open': openDate,
        if (closeDate != null) 'close': closeDate,
        'start': startMonth,
        if (endMonth != null) 'end': endMonth,
        if (pausedFrom != null) 'paused': pausedFrom,
        if (paidThrough != null) 'paidThrough': paidThrough,
      };
}

/// Полных месяцев между датами yyyy-MM-dd (день месяца учитывается).
int fullMonthsBetween(String fromIso, String toIso) {
  int p(String s, int a, int b) => int.parse(s.substring(a, b));
  var m = (p(toIso, 0, 4) - p(fromIso, 0, 4)) * 12 +
      p(toIso, 5, 7) -
      p(fromIso, 5, 7);
  if (p(toIso, 8, 10) < p(fromIso, 8, 10)) m--;
  return m;
}

enum PassiveType {
  /// Зарплата, аванс и другой регулярный доход от работы — не пассивный:
  /// не покрывает платежи и не входит в сводку пассивного дохода.
  salary,
  deposit,
  rent,
  other;

  String get label => switch (this) {
        salary => tr('Зарплата'),
        deposit => tr('Депозит'),
        rent => tr('Аренда'),
        other => tr('Другое'),
      };

  static PassiveType of(String name) =>
      values.firstWhere((t) => t.name == name, orElse: () => other);
}

/// Маркер «в валюте бюджета» — такой источник пересчитывать не нужно.
/// Значение '₽' осталось от первой версии данных, где валюта была одна.
const baseCurrency = '₽';

/// Валюты для источника: валюта бюджета + остальные коды из настроек.
/// [current] добавляется, если совпал с валютой бюджета после её смены.
List<String> passiveCurrencies(String budgetCode, String current) => [
      baseCurrency,
      for (final c in ['USD', 'EUR', 'RUB', 'BYN'])
        if (c != budgetCode || c == current) c,
    ];
