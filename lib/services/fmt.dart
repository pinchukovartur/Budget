/// Форматирование чисел и дат (приложение одноязычное — русский).
library;

const monthsGen = [
  'января',
  'февраля',
  'марта',
  'апреля',
  'мая',
  'июня',
  'июля',
  'августа',
  'сентября',
  'октября',
  'ноября',
  'декабря',
];
const monthsNom = [
  'Январь',
  'Февраль',
  'Март',
  'Апрель',
  'Май',
  'Июнь',
  'Июль',
  'Август',
  'Сентябрь',
  'Октябрь',
  'Ноябрь',
  'Декабрь',
];
const monthsShort = [
  'янв',
  'фев',
  'мар',
  'апр',
  'май',
  'июн',
  'июл',
  'авг',
  'сен',
  'окт',
  'ноя',
  'дек',
];
const monthsDat = [
  'январю',
  'февралю',
  'марту',
  'апрелю',
  'маю',
  'июню',
  'июлю',
  'августу',
  'сентябрю',
  'октябрю',
  'ноябрю',
  'декабрю',
];

/// Валюта бюджета. Суммы хранятся числами без валюты, поэтому смена
/// валюты меняет только подпись, а не пересчитывает суммы.
enum AppCurrency {
  byn('BYN', 'BYN', 'Белорусский рубль'),
  rub('RUB', '₽', 'Российский рубль'),
  usd('USD', r'$', 'Доллар США'),
  eur('EUR', '€', 'Евро');

  const AppCurrency(this.code, this.symbol, this.title);

  final String code;
  final String symbol;
  final String title;

  static AppCurrency of(String code) =>
      values.firstWhere((c) => c.code == code, orElse: () => rub);
}

/// Символ валюты бюджета для подписей сумм. Приложение однодокументное,
/// поэтому значение глобальное: его выставляет оболочка при загрузке данных
/// и при смене валюты в настройках.
String cur = AppCurrency.rub.symbol;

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
String dateLabel(String isoDate) => '${int.parse(isoDate.substring(8, 10))} '
    '${monthsGen[int.parse(isoDate.substring(5, 7)) - 1]} '
    '${isoDate.substring(0, 4)}';

/// «Сегодня, 16 августа» / «13 августа».
String dayLabel(String isoDate) {
  final day = int.parse(isoDate.substring(8, 10));
  final month = monthsGen[int.parse(isoDate.substring(5, 7)) - 1];
  final label = '$day $month';
  return isoDate == isoToday() ? 'Сегодня, $label' : label;
}
