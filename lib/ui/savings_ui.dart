import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinch_l10n/pinch_l10n.dart';

import '../data/article.dart';
import '../data/passive.dart';
import '../data/saving.dart';
import '../services/capital.dart';
import '../services/fmt.dart';
import '../services/passive.dart';
import 'app_colors.dart';
import 'monthly_screen.dart';
import 'passive_screen.dart';
import 'sheets.dart';
import 'widgets.dart';

/// «12,5 USD» / «4 000 Br» — сумма строки капитала в её валюте.
String capitalAmount(CapitalLine l) => l.foreign
    ? '${decimalText((l.amount * 100).round() / 100)} ${l.currency}'
    : '${money(l.amount)} $cur';

/// «2 мес.», «4,3 мес.» — срок подушки.
String monthsText(double m) {
  final v = m >= 10 ? m.round().toString() : ((m * 10).floor() / 10).toString();
  return tr('{n} мес.',
      {'n': v.replaceAll(RegExp(r'\.0$'), '').replaceAll('.', ',')});
}

TextStyle get _title => TextStyle(
    fontSize: 14.5, fontWeight: FontWeight.w500, color: AppColors.ink);
TextStyle get _sub => TextStyle(fontSize: 12, color: AppColors.muted);
TextStyle get _value => TextStyle(
    fontSize: 14.5, fontWeight: FontWeight.w600, color: AppColors.ink);

Widget _chevron() => Text('›',
    style: TextStyle(
        fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.chevron));

Widget _row(
    {required Widget child, VoidCallback? onTap, bool divider = false}) {
  final content = Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    decoration: divider
        ? BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.inkA(.06))))
        : null,
    child: child,
  );
  return onTap == null ? content : InkWell(onTap: onTap, child: content);
}

// ---------------------------------------------------------------------------
// Раздел «Сбережения» в Настройках

class SavingsSection extends StatelessWidget {
  const SavingsSection({
    super.key,
    required this.lines,
    required this.rates,
    required this.budgetCode,
    required this.deferArticle,
    required this.onOpenSaving,
    required this.onAddSaving,
    required this.onOpenRates,
    required this.onOpenDefer,
  });

  final List<CapitalLine> lines;
  final Map<String, double> rates;
  final String budgetCode;

  /// Статья с отсрочкой; null — не выбрана.
  final Article? deferArticle;
  final void Function(String id) onOpenSaving;
  final VoidCallback onAddSaving;
  final VoidCallback onOpenRates;
  final VoidCallback onOpenDefer;

  @override
  Widget build(BuildContext context) {
    final total = lines.fold(0, (s, l) => s + l.base);
    final known = [
      for (final c in rateCurrencies(budgetCode))
        if ((rates[c] ?? 0) > 0) '$c ${decimalText(rates[c]!)}',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(tr('Сбережения'),
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink)),
            ),
            const SizedBox(width: 8),
            Text(tr('всего {amount}', {'amount': '${money(total)} $cur'}),
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.muted)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          tr('Что уже отложено: наличные, валюта, счета и вклады. '
              'Вклады из «Доходов» и копилки считаются сами.'),
          style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.muted),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: cardDecoration(),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final l in lines)
                _row(
                  onTap: l.source == CapitalSource.saving
                      ? () => onOpenSaving(l.id)
                      : null,
                  divider: true,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.title, style: _title),
                            const SizedBox(height: 2),
                            Text(
                              [
                                switch (l.source) {
                                  CapitalSource.saving => l.bank,
                                  CapitalSource.deposit =>
                                    tr('вклад из «Доходов»'),
                                  CapitalSource.stash => tr('из «Накоплений»'),
                                },
                                if (l.source == CapitalSource.deposit &&
                                    l.bank.isNotEmpty)
                                  l.bank,
                                if (l.foreign) capitalAmount(l),
                              ].where((s) => s.isNotEmpty).join(' · '),
                              style: _sub,
                            ),
                          ],
                        ),
                      ),
                      Text(l.noRate ? tr('нет курса') : '${money(l.base)} $cur',
                          style: l.noRate
                              ? _value.copyWith(color: AppColors.red)
                              : _value),
                      if (l.source == CapitalSource.saving) ...[
                        const SizedBox(width: 8),
                        _chevron(),
                      ],
                    ],
                  ),
                ),
              _row(
                onTap: onAddSaving,
                divider: true,
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: AppColors.inkA(.06), shape: BoxShape.circle),
                      child: Text('+',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondary)),
                    ),
                    const SizedBox(width: 11),
                    Flexible(
                      child: Text(tr('Добавить сбережение'),
                          style: _title.copyWith(color: AppColors.secondary)),
                    ),
                  ],
                ),
              ),
              _row(
                onTap: onOpenRates,
                divider: true,
                child: Row(
                  children: [
                    Expanded(child: Text(tr('Курсы валют'), style: _title)),
                    Flexible(
                      child: Text(
                          known.isEmpty ? tr('не заданы') : known.join(' · '),
                          overflow: TextOverflow.ellipsis,
                          style: _title.copyWith(color: AppColors.muted)),
                    ),
                    const SizedBox(width: 8),
                    _chevron(),
                  ],
                ),
              ),
              _row(
                onTap: onOpenDefer,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr('Отсрочка платежей'), style: _title),
                          const SizedBox(height: 2),
                          Text(tr('Подушка посчитается и без этой статьи'),
                              style: _sub),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(deferArticle?.name ?? tr('нет'),
                          overflow: TextOverflow.ellipsis,
                          style: _title.copyWith(color: AppColors.muted)),
                    ),
                    const SizedBox(width: 8),
                    _chevron(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Шторка сбережения

class SavingSheetResult {
  SavingSheetResult.save(this.saving, {this.rate}) : delete = false;
  SavingSheetResult.delete()
      : saving = null,
        rate = null,
        delete = true;

  final Saving? saving;

  /// Курс валюты сбережения — сохраняется в общую таблицу.
  final double? rate;
  final bool delete;
}

class SavingSheet extends StatefulWidget {
  const SavingSheet({
    super.key,
    this.existing,
    required this.budgetCode,
    required this.rates,
    required this.newId,
  });

  final Saving? existing;
  final String budgetCode;

  /// Курсы для подстановки ([rateOf]).
  final double Function(String code) rates;
  final String newId;

  @override
  State<SavingSheet> createState() => _SavingSheetState();
}

class _SavingSheetState extends State<SavingSheet> {
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _bank = TextEditingController(text: widget.existing?.bank);
  late final _amount = TextEditingController(
      text:
          widget.existing != null ? decimalText(widget.existing!.amount) : '');
  late String _currency = widget.existing?.currency ?? baseCurrency;
  late final _rate = TextEditingController(text: _rateText(_currency));
  String? _error;
  bool _confirmDelete = false;

  String _rateText(String c) {
    if (c == baseCurrency) return '';
    final r = widget.rates(c);
    return r > 0 ? decimalText(r) : '';
  }

  @override
  void dispose() {
    for (final c in [_title, _bank, _amount, _rate]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    final amount = parseDecimal(_amount.text);
    final rate = _currency == baseCurrency ? null : parseDecimal(_rate.text);
    final String? error = title.isEmpty
        ? tr('Введите название')
        : amount <= 0
            ? tr('Введите сумму')
            : rate != null && rate <= 0
                ? tr('Укажите курс')
                : null;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(
      context,
      SavingSheetResult.save(
        Saving(
          id: widget.existing?.id ?? widget.newId,
          title: title,
          bank: _bank.text.trim(),
          amount: amount,
          currency: _currency,
        ),
        rate: rate,
      ),
    );
  }

  Widget _decimal(TextEditingController c, {String? hint, String? suffix}) =>
      TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
        ],
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        style: TextStyle(
            fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.ink),
        decoration: sheetInput(hint: hint).copyWith(
          suffixText: suffix,
          suffixStyle: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.chevron),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    if (_confirmDelete) {
      return _sheet([
        sheetHeader(
            context, tr('Удалить «{title}»?', {'title': existing!.title})),
        Text(tr('Сбережение пропадёт из капитала и расчёта подушки.'),
            style: TextStyle(
                fontSize: 15, height: 1.45, color: AppColors.secondary)),
        const SizedBox(height: 18),
        accentButton(
            tr('Отмена'), () => setState(() => _confirmDelete = false)),
        const SizedBox(height: 4),
        dangerTextButton(tr('Удалить'),
            () => Navigator.pop(context, SavingSheetResult.delete())),
      ]);
    }
    final amount = parseDecimal(_amount.text);
    final rate = parseDecimal(_rate.text);
    return _sheet([
      sheetHeader(
          context,
          existing != null
              ? tr('Сбережение «{title}»', {'title': existing.title})
              : tr('Новое сбережение')),
      Text(
        tr('Деньги, отложенные раньше или вне бюджета. В траты месяца '
            'не попадают — только в капитал и подушку.'),
        style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
      ),
      const SizedBox(height: 14),
      fieldLabel(tr('Название')),
      TextField(
        controller: _title,
        autofocus: existing == null,
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        style: TextStyle(fontSize: 15, color: AppColors.ink),
        decoration: sheetInput(hint: tr('Например, Доллары дома')),
      ),
      const SizedBox(height: 14),
      fieldLabel(tr('Банк или где лежит (необязательно)')),
      TextField(
        controller: _bank,
        style: TextStyle(fontSize: 15, color: AppColors.ink),
        decoration: sheetInput(),
      ),
      const SizedBox(height: 14),
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                fieldLabel(tr('Сумма')),
                _decimal(_amount, hint: '0'),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                fieldLabel(tr('Валюта')),
                DropdownButtonFormField<String>(
                  initialValue: _currency,
                  decoration: sheetInput(),
                  items: [
                    for (final c
                        in passiveCurrencies(widget.budgetCode, _currency))
                      DropdownMenuItem(value: c, child: Text(currencyLabel(c))),
                  ],
                  onChanged: (v) => setState(() {
                    _currency = v ?? _currency;
                    _rate.text = _rateText(_currency);
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
      if (_currency != baseCurrency) ...[
        const SizedBox(height: 14),
        fieldLabel(tr('Курс, {base} за 1 {currency}',
            {'base': cur, 'currency': _currency})),
        _decimal(_rate, hint: '0'),
        const SizedBox(height: 6),
        Text(
          amount > 0 && rate > 0
              ? tr('≈ {amount}. Курс общий для всех сумм в {currency}.', {
                  'amount': '${money(amount * rate)} $cur',
                  'currency': _currency,
                })
              : tr('Курс общий для всех сумм в {currency}.',
                  {'currency': _currency}),
          style: TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
      if (_error != null) ...[
        const SizedBox(height: 10),
        Text(_error!, style: TextStyle(fontSize: 13, color: AppColors.red)),
      ],
      const SizedBox(height: 18),
      accentButton(existing != null ? tr('Сохранить') : tr('Добавить'), _save),
      if (existing != null) ...[
        const SizedBox(height: 4),
        dangerTextButton(tr('Удалить сбережение'),
            () => setState(() => _confirmDelete = true)),
      ],
    ]);
  }

  Widget _sheet(List<Widget> children) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Center(child: sheetGrip()), ...children],
        ),
      );
}

// ---------------------------------------------------------------------------
// Курсы валют

class RatesSheet extends StatefulWidget {
  const RatesSheet({super.key, required this.budgetCode, required this.rates});

  final String budgetCode;

  /// Текущий курс по коду ([rateOf]).
  final double Function(String code) rates;

  @override
  State<RatesSheet> createState() => _RatesSheetState();
}

class _RatesSheetState extends State<RatesSheet> {
  late final _codes = rateCurrencies(widget.budgetCode);
  late final _fields = {
    for (final c in _codes)
      c: TextEditingController(
          text: widget.rates(c) > 0 ? decimalText(widget.rates(c)) : ''),
  };

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() => Navigator.pop(context, {
        for (final e in _fields.entries)
          if (parseDecimal(e.value.text) > 0) e.key: parseDecimal(e.value.text),
      });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: sheetGrip()),
          sheetHeader(context, tr('Курсы валют')),
          Text(
            tr(
                'Сколько {base} за 1 единицу валюты. По этим курсам '
                'пересчитываются сбережения и вклады в капитале.',
                {'base': cur}),
            style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          for (final c in _codes) ...[
            Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Text(c,
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink)),
                ),
                Expanded(
                  child: TextField(
                    controller: _fields[c],
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
                    ],
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink),
                    decoration: sheetInput(hint: tr('не задан')).copyWith(
                      suffixText: cur,
                      suffixStyle: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.chevron),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 10),
          accentButton(tr('Сохранить'), _save),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Статья с отсрочкой

/// Возвращает id статьи или '' — «не учитывать»; null — закрыли.
class DeferSheet extends StatelessWidget {
  const DeferSheet({super.key, required this.articles, required this.selected});

  final List<Article> articles;
  final String selected;

  @override
  Widget build(BuildContext context) {
    Widget option(String id, String label) {
      final on = id == selected;
      return InkWell(
        onTap: () => Navigator.pop(context, id),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          margin: const EdgeInsets.only(bottom: 6),
          decoration: BoxDecoration(
            color: on ? AppColors.card : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border:
                Border.all(color: on ? AppColors.accent : AppColors.inkA(.09)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(label,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.ink)),
              ),
              if (on) Icon(Icons.check, size: 18, color: AppColors.accent),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: sheetGrip()),
          sheetHeader(context, tr('Отсрочка платежей')),
          Text(
            tr('Например, ипотека: если банк даст отсрочку, на подушку '
                'уйдёт меньше. В Статистике покажу оба срока.'),
            style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          option('', tr('Не учитывать')),
          for (final a in articles) option(a.id, a.name),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Карточка подушки в Статистике

class CushionCard extends StatelessWidget {
  const CushionCard({
    super.key,
    required this.cushion,
    required this.deferArticle,
    this.onOpenSettings,
  });

  final Cushion cushion;
  final String? deferArticle;

  /// Открыть «Счета и накопления»; null — карточка уже там.
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final c = cushion;
    final months = c.months;
    final target = c.monthly * cushionTarget;
    final share = target > 0 ? (c.capital / target).clamp(0.0, 1.0) : 0.0;
    final Color tone = months == null
        ? AppColors.muted
        : months >= cushionTarget
            ? AppColors.accent
            : months >= 3
                ? const Color(savingColor)
                : AppColors.red;
    String m(int v) => '${money(v)} $cur';

    return InkWell(
      onTap: onOpenSettings,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        decoration: cardDecoration(radius: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                iconTile(Icons.shield_outlined, savingColor, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr('Финансовая подушка'),
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink)),
                      Text(tr('капитал {amount}', {'amount': m(c.capital)}),
                          style:
                              TextStyle(fontSize: 12, color: AppColors.muted)),
                    ],
                  ),
                ),
                Text(
                  months == null ? '—' : monthsText(months),
                  style: TextStyle(
                      fontFamily: displayFont,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: tone),
                ),
              ],
            ),
            if (months != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: share,
                  minHeight: 7,
                  backgroundColor: AppColors.inkA(.08),
                  color: tone,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                c.capital >= target
                    ? tr('Цель {n} мес. ({amount}) собрана',
                        {'n': cushionTarget, 'amount': m(target)})
                    : tr('До {n} мес. ({amount}) не хватает {left}', {
                        'n': cushionTarget,
                        'amount': m(target),
                        'left': m(target - c.capital),
                      }),
                style: TextStyle(fontSize: 12, color: AppColors.secondary),
              ),
              const SizedBox(height: 12),
              _line(tr('Нужно в месяц'), m(c.monthly), bold: true),
              _line(tr('ежемесячные платежи'), m(c.payments)),
              _line(
                  c.livingMonths > 0
                      ? tr('прочие траты, среднее за {n} мес.',
                          {'n': c.livingMonths})
                      : tr('прочие траты — пока нет полных месяцев'),
                  m(c.living)),
              if (c.monthsDeferred != null && deferArticle != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.inkA(.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          tr('С отсрочкой «{article}»: {amount} в месяц', {
                            'article': deferArticle!,
                            'amount': m(c.monthlyDeferred)
                          }),
                          style: TextStyle(
                              fontSize: 12.5, color: AppColors.secondary),
                        ),
                      ),
                      Text(monthsText(c.monthsDeferred!),
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                    ],
                  ),
                ),
              ],
            ] else ...[
              const SizedBox(height: 8),
              Text(
                  tr('Добавьте платежи или запишите траты — посчитаю, '
                      'на сколько хватит.'),
                  style: TextStyle(fontSize: 12.5, color: AppColors.muted)),
            ],
            if (c.noRate) ...[
              const SizedBox(height: 8),
              Text(tr('Не у всех валют задан курс — эти суммы не учтены.'),
                  style: TextStyle(fontSize: 12, color: AppColors.red)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
                      color: bold ? AppColors.ink : AppColors.secondary)),
            ),
            Text(value,
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
                    color: AppColors.ink)),
          ],
        ),
      );
}
