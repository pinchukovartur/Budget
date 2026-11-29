/// Форматирование чисел и дат. Названия месяцев — через tr(): ключ —
/// русская форма в нужном падеже, переводы — форма своего языка.
library;

import 'package:pinch_l10n/pinch_l10n.dart';

List<String> get monthsGen => [
      tr('января'),
      tr('февраля'),
      tr('марта'),
      tr('апреля'),
      tr('мая'),
      tr('июня'),
      tr('июля'),
      tr('августа'),
      tr('сентября'),
      tr('октября'),
      tr('ноября'),
      tr('декабря'),
    ];
List<String> get monthsNom => [
      tr('Январь'),
      tr('Февраль'),
      tr('Март'),
      tr('Апрель'),
      tr('Май'),
      tr('Июнь'),
      tr('Июль'),
      tr('Август'),
      tr('Сентябрь'),
      tr('Октябрь'),
      tr('Ноябрь'),
      tr('Декабрь'),
    ];
List<String> get monthsShort => [
      tr('янв'),
      tr('фев'),
      tr('мар'),
      tr('апр'),
      tr('май'),
      tr('июн'),
      tr('июл'),
      tr('авг'),
      tr('сен'),
      tr('окт'),
      tr('ноя'),
      tr('дек'),
    ];
List<String> get monthsDat => [
      tr('январю'),
      tr('февралю'),
      tr('марту'),
      tr('апрелю'),
      tr('маю'),
      tr('июню'),
      tr('июлю'),
      tr('августу'),
      tr('сентябрю'),
      tr('октябрю'),
      tr('ноябрю'),
      tr('декабрю'),
    ];

/// Валюта бюджета. Суммы хранятся числами без валюты, поэтому смена
/// валюты меняет только подпись, а не пересчитывает суммы.
enum AppCurrency {
  byn('BYN', 'BYN'),
  rub('RUB', '₽'),
  usd('USD', r'$'),
  eur('EUR', '€');

  const AppCurrency(this.code, this.symbol);

  final String code;
  final String symbol;

  String get title => switch (this) {
        byn => tr('Белорусский рубль'),
        rub => tr('Российский рубль'),
        usd => tr('Доллар США'),
        eur => tr('Евро'),
      };

  static AppCurrency of(String code) =>
      values.firstWhere((c) => c.code == code, orElse: () => rub);
}

/// Символ валюты бюджета для подписей сумм. Приложение однодокументное,
/// поэтому значение глобальное: его выставляет оболочка при загрузке данных
/// и при смене валюты в настройках.
String cur = AppCurrency.rub.symbol;

/// Слово-название (месяц, валюта, вид накопления) внутри фразы: строчными,
/// кроме языков, где такие слова пишутся с заглавной (английский месяц,
/// немецкое существительное) или регистра нет.
String inSentence(String word) =>
    const {'en', 'de', 'ja', 'ko', 'zh', 'zht'}.contains(L10n.language.value)
        ? word
        : word.toLowerCase();

/// «12 340» — целое с пробелами между тысячами.
String money(num n) {
  final s = n.round().abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
    b.write(s[i]);
  }
  return n.round() < 0 ? '−$b' : b.toString();
}

String isoToday() {
  final d = DateTime.now();
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

/// yyyy-MM месяца.
String monthKeyOf(String isoDate) => isoDate.substring(0, 7);

int monthNum(String monthKey) => int.parse(monthKey.substring(5, 7));
int yearNum(String monthKey) => int.parse(monthKey.substring(0, 4));

/// yyyy-MM, сдвинутый на [n] месяцев (n может быть отрицательным).
String addMonths(String monthKey, int n) {
  final total = yearNum(monthKey) * 12 + monthNum(monthKey) - 1 + n;
  return '${total ~/ 12}-${(total % 12 + 1).toString().padLeft(2, '0')}';
}

int daysInMonth(String monthKey) =>
    DateTime(yearNum(monthKey), monthNum(monthKey) + 1, 0).day;

/// «14 ноября 2027».
String dateLabel(String isoDate) => tr('{day} {month} {year}', {
      'day': int.parse(isoDate.substring(8, 10)),
      'month': monthsGen[int.parse(isoDate.substring(5, 7)) - 1],
      'year': isoDate.substring(0, 4),
    });

/// «Сегодня, 16 августа» / «13 августа».
String dayLabel(String isoDate) {
  final day = int.parse(isoDate.substring(8, 10));
  final month = monthsGen[int.parse(isoDate.substring(5, 7)) - 1];
  final label = tr('{day} {month}', {'day': day, 'month': month});
  return isoDate == isoToday() ? tr('Сегодня, {date}', {'date': label}) : label;
}
