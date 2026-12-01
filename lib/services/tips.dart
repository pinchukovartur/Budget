import 'package:pinch_l10n/pinch_l10n.dart';

import '../data/budget_data.dart';
import '../data/passive.dart' show baseCurrency;
import 'capital.dart';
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
    tips.add(Tip(
      'deficit',
      TipKind.warning,
      tr('Траты опережают доход'),
      tr('Откройте Статистику и найдите категории, которые выросли сильнее '
          'всего, а в Настройках поставьте им лимиты.'),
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
        tr('Откладывайте 10–20% дохода'),
        tr(
            'Заведите копилку или кубышку в «Расходы → Запланированные». '
            'В этом месяце это {from}–{to}.',
            {'from': m(lo), 'to': m(hi)}),
      ));
    } else if (rate < 10) {
      tips.add(Tip(
        'save-low',
        TipKind.saving,
        tr('Отложено {rate}% дохода', {'rate': rate}),
        tr('Рекомендуют 10–20%. До 10% осталось отложить {amount}.',
            {'amount': m(lo - s.saved)}),
      ));
    } else if (rate < 20) {
      tips.add(Tip(
        'save-ok',
        TipKind.saving,
        tr('Отложено {rate}% дохода — в норме', {'rate': rate}),
        tr('Вы в коридоре 10–20%. До 20% — ещё {amount}.',
            {'amount': m(hi - s.saved)}),
      ));
    } else {
      tips.add(Tip(
        'save-great',
        TipKind.saving,
        tr('Отложено {rate}% дохода', {'rate': rate}),
        tr('Больше рекомендуемых 20% — подушка и цели растут быстрее. '
            'Так держать.'),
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
        tr('Соберите финансовую подушку'),
        cushion > 0
            ? trn(
                'Запас на 3–6 месяцев ежемесячных платежей — {from}–{to}. '
                'В кубышке {amount}, это {n} мес.'
                '|Запас на 3–6 месяцев ежемесячных платежей — {from}–{to}. '
                'В кубышке {amount}, это {n} мес.'
                '|Запас на 3–6 месяцев ежемесячных платежей — {from}–{to}. '
                'В кубышке {amount}, это {n} мес.',
                months,
                {'from': m(min), 'to': m(max), 'amount': m(cushion)})
            : tr(
                'Запас на 3–6 месяцев ежемесячных платежей — {from}–{to}. '
                'Откладывайте его в кубышку: она выручит при потере '
                'дохода или болезни.',
                {'from': m(min), 'to': m(max)}),
      ));
    } else if (cushion < max) {
      tips.add(Tip(
        'cushion-half',
        TipKind.cushion,
        trn(
            'Подушка на {n} мес. собрана|Подушка на {n} мес. собрана'
            '|Подушка на {n} мес. собрана',
            months),
        tr(
            'Минимум в 3 месяца есть. До надёжных 6 месяцев осталось '
            '{amount}.',
            {'amount': m(max - cushion)}),
      ));
    } else {
      tips.add(Tip(
        'cushion-done',
        TipKind.cushion,
        tr('Подушка на 6 месяцев собрана'),
        tr('Дальше можно копить на цели и вкладывать в долгую: подушку '
            'не трогайте без настоящей необходимости.'),
      ));
    }
  }

  // Все сбережения в одной валюте — риск резкого изменения курса.
  // Советуем, только когда запас уже заметный: хотя бы месяц расходов.
  final cushion = cushionOf(data, todayIso);
  final held = {
    for (final l in capitalLines(data, todayIso))
      if (l.base > 0) l.currency == baseCurrency ? data.currency : l.currency,
  };
  if (held.length == 1 &&
      cushion.monthly > 0 &&
      cushion.capital >= cushion.monthly) {
    tips.add(Tip(
      'one-currency',
      TipKind.cushion,
      tr('Все сбережения в {currency}', {'currency': held.first}),
      tr('Если курс резко изменится, весь запас подешевеет разом. '
          'Часть сбережений стоит держать в другой валюте — например, в той, '
          'в которой у вас доход или крупные траты.'),
    ));
  }

  // Крупные траты лучше запланировать заранее.
  final hasPlanned =
      data.planned.any((p) => p.monthKey.compareTo(monthKey) >= 0);
  if (!hasPlanned) {
    tips.add(Tip(
      'planned',
      TipKind.planned,
      tr('Запланируйте крупные траты'),
      tr('Отпуск, техника, подарки — внесите их в «Расходы → '
          'Запланированные». Сумма зарезервируется заранее, и дневной лимит '
          'будет честным.'),
    ));
  }

  // Мелкие регулярные расходы — пассивным доходом.
  final passive = passiveRows(data, monthKey, todayIso)
      .where((r) => !r.paused && !r.source.capitalize)
      .toList();
  if (!data.passive.any((p) => !p.isSalary)) {
    tips.add(Tip(
      'passive-start',
      TipKind.passive,
      tr('Покрывайте мелкие расходы пассивным доходом'),
      tr('Проценты по вкладу или аренда могут оплачивать подписки, связь, '
          'интернет. Добавьте источник во вкладке «Доходы».'),
    ));
  } else if (passive.isNotEmpty) {
    final free = passiveTotals(passive).free;
    if (free > 0) {
      tips.add(Tip(
        'passive-free',
        TipKind.passive,
        tr('Пассивный доход не распределён'),
        tr(
            '{amount} в месяц ничего не покрывают. Укажите его источником '
            'оплаты для подписок или связи в «Ежемесячных».',
            {'amount': m(free)}),
      ));
    }
  }
  return tips;
}

/// Общие советы. Список строится при каждом вызове — тексты идут через
/// tr() и зависят от текущего языка.
List<Tip> get _generalTips => [
      Tip(
          'pay-yourself',
          TipKind.saving,
          tr('Сначала заплатите себе'),
          tr('Откладывайте в день зарплаты, а не то, что останется в конце месяца, — '
              'остатка обычно не бывает.')),
      Tip(
          '50-30-20',
          TipKind.general,
          tr('Правило 50/30/20'),
          tr('50% дохода — на необходимое, 30% — на желания, 20% — на накопления '
              'и погашение долгов.')),
      Tip(
          '30-days',
          TipKind.general,
          tr('Правило 30 дней'),
          tr('Захотелось дорогую вещь не из плана — подождите 30 дней, для мелочей — '
              'сутки. Половина желаний проходит сама.')),
      Tip(
          'subscriptions',
          TipKind.general,
          tr('Ревизия подписок'),
          tr('Раз в квартал пересматривайте подписки: неиспользуемые тихо съедают '
              'сотни в месяц.')),
      Tip(
          'debts',
          TipKind.warning,
          tr('Сначала дорогие долги'),
          tr('Кредитки и микрозаймы гасите в первую очередь: их ставка почти всегда '
              'выше дохода по вкладам.')),
      Tip(
          'cushion-place',
          TipKind.cushion,
          tr('Подушка — отдельно от карты'),
          tr('Держите запас на накопительном счёте или вкладе, а не на карте для '
              'трат: так его не потратить случайно.')),
      Tip(
          'inflation',
          TipKind.general,
          tr('Деньги дешевеют'),
          tr('Наличные дома теряют ценность из-за инфляции. Накопления держите там, '
              'где доходность не ниже инфляции.')),
      Tip(
          'limits',
          TipKind.general,
          tr('Лимиты на категории'),
          tr('Поставьте лимиты в Настройках — перерасход станет виден сразу, '
              'а не в конце месяца.')),
      Tip(
          'small-spend',
          TipKind.general,
          tr('Мелочи складываются'),
          tr('Кофе, такси, доставка: за месяц мелкие траты превращаются в крупную '
              'сумму. Проверьте их долю в «Расходах за месяц».')),
      Tip(
          'goal',
          TipKind.saving,
          tr('Цель с суммой'),
          tr('Укажите в копилке сумму цели — взносы превратятся в понятный '
              'прогресс, и копить станет проще.')),
      Tip(
          'auto',
          TipKind.saving,
          tr('Автоматизируйте'),
          tr('Настройте в банке автоперевод на накопительный счёт в день зарплаты — '
              'тогда откладывать не нужно помнить.')),
      Tip(
          'raise',
          TipKind.saving,
          tr('Прибавка — в накопления'),
          tr('Выросла зарплата — увеличьте взнос хотя бы на половину прибавки, '
              'пока не привыкли тратить больше.')),
      Tip(
          'insurance',
          TipKind.cushion,
          tr('Страховка защищает подушку'),
          tr('Медицинская страховка и страховка жилья берут на себя крупные '
              'непредвиденные траты, которые иначе съели бы весь запас.')),
      Tip(
          'hours',
          TipKind.general,
          tr('Цена в часах'),
          tr('Перед крупной покупкой посчитайте, сколько часов работы она стоит. '
              'Так проще понять, нужна ли она.')),
      Tip(
          'diversify',
          TipKind.cushion,
          tr('Не храните всё в одном месте'),
          tr('Разделите сбережения между несколькими банками и инструментами: '
              'вклады, накопительные счета, облигации. Если с одним банком или '
              'активом что-то случится, пострадает только часть денег.')),
      Tip(
          'split-goals',
          TipKind.general,
          tr('Деньги по задачам'),
          tr('Подушка — на вкладе с быстрым доступом, долгие цели — там, '
              'где доходность выше.')),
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
