import '../data/budget_data.dart';
import 'fmt.dart';
import 'home.dart';
import 'passive.dart';

/// Тема подсказки — по ней выбирается иконка.
enum TipKind { saving, cushion, planned, passive, warning, general }

/// Небольшая подсказка по финансовой грамотности для Главной.
class Tip {
  const Tip(this.id, this.kind, this.title, this.text);

  final String id;
  final TipKind kind;
  final String title;
  final String text;
}

/// Подсказки для Главной: сначала относящиеся к данным месяца
/// (доля накоплений, подушка, пассивный доход), затем общие советы —
/// их порядок сдвигается каждый день, чтобы первым был новый.
List<Tip> homeTips(
    BudgetData data, HomeSummary s, String monthKey, String todayIso) {
  return [
    ..._contextTips(data, s, monthKey, todayIso),
    ..._rotate(_generalTips, _dayOfYear(todayIso)),
  ];
}

List<Tip> _contextTips(
    BudgetData data, HomeSummary s, String monthKey, String todayIso) {
  final tips = <Tip>[];
  String m(int v) => '${money(v)} $cur';

  if (s.free < 0) {
    tips.add(const Tip(
      'deficit',
      TipKind.warning,
      'Траты опережают доход',
      'Откройте Статистику и найдите категории, которые выросли сильнее '
          'всего, а в Настройках поставьте им лимиты.',
    ));
  }

  // Доля накоплений: цель — 10–20% дохода.
  final hasSavings = data.stashes.any((s) => !s.archived);
  final rate = s.savingRate;
  if (rate != null) {
    final lo = (s.received * .1).round(), hi = (s.received * .2).round();
    if (!hasSavings && s.saved == 0) {
      tips.add(Tip(
        'save-start',
        TipKind.saving,
        'Откладывайте 10–20% дохода',
        'Заведите копилку или кубышку в «Расходы → Запланированные». '
            'В этом месяце это ${m(lo)}–${m(hi)}.',
      ));
    } else if (rate < 10) {
      tips.add(Tip(
        'save-low',
        TipKind.saving,
        'Отложено $rate% дохода',
        'Рекомендуют 10–20%. До 10% осталось отложить ${m(lo - s.saved)}.',
      ));
    } else if (rate < 20) {
      tips.add(Tip(
        'save-ok',
        TipKind.saving,
        'Отложено $rate% дохода — в норме',
        'Вы в коридоре 10–20%. До 20% — ещё ${m(hi - s.saved)}.',
      ));
    } else {
      tips.add(Tip(
        'save-great',
        TipKind.saving,
        'Отложено $rate% дохода',
        'Больше рекомендуемых 20% — подушка и цели растут быстрее. '
            'Так держать.',
      ));
    }
  }

  // Подушка — кубышка на 3–6 месяцев ежемесячных платежей.
  if (s.paymentsPlan > 0) {
    final min = s.paymentsPlan * 3, max = s.paymentsPlan * 6;
    final cushion = s.reserveTotal;
    final months = cushion ~/ s.paymentsPlan;
    if (cushion < min) {
      tips.add(Tip(
        'cushion',
        TipKind.cushion,
        'Соберите финансовую подушку',
        'Запас на 3–6 месяцев ежемесячных платежей — ${m(min)}–${m(max)}. '
            '${cushion > 0 ? 'В кубышке ${m(cushion)}, это $months мес.' : 'Откладывайте его в кубышку: она выручит при потере дохода или болезни.'}',
      ));
    } else if (cushion < max) {
      tips.add(Tip(
        'cushion-half',
        TipKind.cushion,
        'Подушка на $months мес. собрана',
        'Минимум в 3 месяца есть. До надёжных 6 месяцев осталось '
            '${m(max - cushion)}.',
      ));
    } else {
      tips.add(const Tip(
        'cushion-done',
        TipKind.cushion,
        'Подушка на 6 месяцев собрана',
        'Дальше можно копить на цели и вкладывать в долгую: подушку '
            'не трогайте без настоящей необходимости.',
      ));
    }
  }

  // Крупные траты лучше запланировать заранее.
  final hasPlanned =
      data.planned.any((p) => p.monthKey.compareTo(monthKey) >= 0);
  if (!hasPlanned) {
    tips.add(const Tip(
      'planned',
      TipKind.planned,
      'Запланируйте крупные траты',
      'Отпуск, техника, подарки — внесите их в «Расходы → '
          'Запланированные». Сумма зарезервируется заранее, и дневной лимит '
          'будет честным.',
    ));
  }

  // Мелкие регулярные расходы — пассивным доходом.
  final passive = passiveRows(data, monthKey, todayIso)
      .where((r) => !r.paused && !r.source.capitalize)
      .toList();
  if (!data.passive.any((p) => !p.isSalary)) {
    tips.add(const Tip(
      'passive-start',
      TipKind.passive,
      'Покрывайте мелкие расходы пассивным доходом',
      'Проценты по вкладу или аренда могут оплачивать подписки, связь, '
          'интернет. Добавьте источник во вкладке «Доходы».',
    ));
  } else if (passive.isNotEmpty) {
    final free = passiveTotals(passive).free;
    if (free > 0) {
      tips.add(Tip(
        'passive-free',
        TipKind.passive,
        'Пассивный доход не распределён',
        '${m(free)} в месяц ничего не покрывают. Укажите его источником '
            'оплаты для подписок или связи в «Ежемесячных».',
      ));
    }
  }
  return tips;
}

const _generalTips = [
  Tip(
      'pay-yourself',
      TipKind.saving,
      'Сначала заплатите себе',
      'Откладывайте в день зарплаты, а не то, что останется в конце месяца, — '
          'остатка обычно не бывает.'),
  Tip(
      '50-30-20',
      TipKind.general,
      'Правило 50/30/20',
      '50% дохода — на необходимое, 30% — на желания, 20% — на накопления '
          'и погашение долгов.'),
  Tip(
      '30-days',
      TipKind.general,
      'Правило 30 дней',
      'Захотелось дорогую вещь не из плана — подождите 30 дней, для мелочей — '
          'сутки. Половина желаний проходит сама.'),
  Tip(
      'subscriptions',
      TipKind.general,
      'Ревизия подписок',
      'Раз в квартал пересматривайте подписки: неиспользуемые тихо съедают '
          'сотни в месяц.'),
  Tip(
      'debts',
      TipKind.warning,
      'Сначала дорогие долги',
      'Кредитки и микрозаймы гасите в первую очередь: их ставка почти всегда '
          'выше дохода по вкладам.'),
  Tip(
      'cushion-place',
      TipKind.cushion,
      'Подушка — отдельно от карты',
      'Держите запас на накопительном счёте или вкладе, а не на карте для '
          'трат: так его не потратить случайно.'),
  Tip(
      'inflation',
      TipKind.general,
      'Деньги дешевеют',
      'Наличные дома теряют ценность из-за инфляции. Накопления держите там, '
          'где доходность не ниже инфляции.'),
  Tip(
      'limits',
      TipKind.general,
      'Лимиты на категории',
      'Поставьте лимиты в Настройках — перерасход станет виден сразу, '
          'а не в конце месяца.'),
  Tip(
      'small-spend',
      TipKind.general,
      'Мелочи складываются',
      'Кофе, такси, доставка: за месяц мелкие траты превращаются в крупную '
          'сумму. Проверьте их долю в «Расходах за месяц».'),
  Tip(
      'goal',
      TipKind.saving,
      'Цель с суммой',
      'Укажите в копилке сумму цели — взносы превратятся в понятный '
          'прогресс, и копить станет проще.'),
  Tip(
      'auto',
      TipKind.saving,
      'Автоматизируйте',
      'Настройте в банке автоперевод на накопительный счёт в день зарплаты — '
          'тогда откладывать не нужно помнить.'),
  Tip(
      'raise',
      TipKind.saving,
      'Прибавка — в накопления',
      'Выросла зарплата — увеличьте взнос хотя бы на половину прибавки, '
          'пока не привыкли тратить больше.'),
  Tip(
      'insurance',
      TipKind.cushion,
      'Страховка защищает подушку',
      'Медицинская страховка и страховка жилья берут на себя крупные '
          'непредвиденные траты, которые иначе съели бы весь запас.'),
  Tip(
      'hours',
      TipKind.general,
      'Цена в часах',
      'Перед крупной покупкой посчитайте, сколько часов работы она стоит. '
          'Так проще понять, нужна ли она.'),
  Tip(
      'diversify',
      TipKind.cushion,
      'Не храните всё в одном месте',
      'Разделите сбережения между несколькими банками и инструментами: '
          'вклады, накопительные счета, облигации. Если с одним банком или '
          'активом что-то случится, пострадает только часть денег.'),
  Tip(
      'split-goals',
      TipKind.general,
      'Деньги по задачам',
      'Подушка — на вкладе с быстрым доступом, долгие цели — там, '
          'где доходность выше.'),
];

int _dayOfYear(String iso) {
  final d = DateTime.parse(iso);
  return d.difference(DateTime(d.year)).inDays;
}

List<T> _rotate<T>(List<T> list, int by) {
  if (list.isEmpty) return list;
  final k = by % list.length;
  return [...list.skip(k), ...list.take(k)];
}
