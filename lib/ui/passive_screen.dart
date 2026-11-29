import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinch_l10n/pinch_l10n.dart';

import '../data/passive.dart';
import '../services/fmt.dart';
import '../services/passive.dart';
import '../services/payments.dart';
import 'app_colors.dart';
import 'monthly_screen.dart';
import 'sheets.dart';
import 'widgets.dart';

const _typeIcons = {
  PassiveType.salary: Icons.work_outline,
  PassiveType.deposit: Icons.account_balance_outlined,
  PassiveType.rent: Icons.key_outlined,
  PassiveType.other: Icons.auto_awesome_outlined,
};

const _accent = 0xFF13726B;

({String label, Color fg, Color bg}) get _paidBadge =>
    (label: tr('Получено'), fg: AppColors.okFg, bg: AppColors.okBg);
({Color fg, Color bg}) get _waitBadge =>
    (fg: AppColors.waitFg, bg: AppColors.waitBg);

/// Подпись валюты источника: символ бюджета или код (USD, EUR…).
String currencyLabel(String c) => c == baseCurrency ? cur : c;

/// Сумма в валюте источника: «100 Br», «6,25 USD».
String sourceAmount(PassiveSource s, double v) => s.currency == baseCurrency
    ? '${money(v)} $cur'
    : '${decimalText((v * 100).round() / 100)} ${s.currency}';

String sourceMoney(PassiveSource s) => sourceAmount(s, s.amount);

/// «25-го», «10-го и 25-го», «5-го, 15-го и 25-го».
String daysText(List<int> days) {
  final d = [
    for (final x in days) tr('{day}-го', {'day': x})
  ];
  if (d.length <= 1) return d.isEmpty ? '' : d.first;
  return tr('{list} и {last}',
      {'list': d.sublist(0, d.length - 1).join(', '), 'last': d.last});
}

/// «Пассивный доход»: выплаты месяца, вклады с капитализацией, покрытие
/// платежей.
class PassiveScreen extends StatelessWidget {
  const PassiveScreen({
    super.key,
    required this.rows,
    required this.todayIso,
    required this.onEdit,
    required this.onConfirm,
    this.embedded = false,
    this.salary = false,
  });

  /// Встроен в экран «Доходы»: без своей прокрутки.
  final bool embedded;

  /// Карточки зарплаты: без сводки пассивного дохода и покрытия платежей.
  final bool salary;

  final List<PassiveRow> rows;
  final String todayIso;
  final void Function(PassiveSource source) onEdit;
  final void Function(PassiveRow row) onConfirm;

  @override
  Widget build(BuildContext context) {
    final t = passiveTotals(rows);
    final payout = rows.where((r) => !r.source.capitalize).toList();
    final capital = rows.where((r) => r.source.capitalize).toList();
    final children = <Widget>[
      if (!salary && rows.isNotEmpty) _summary(t),
      if (!embedded && rows.isEmpty) ...[
        const SizedBox(height: 12),
        _empty(),
      ],
      if (!salary && payout.isNotEmpty && capital.isNotEmpty)
        _section(tr('С выплатами')),
      for (final r in payout) ...[
        const SizedBox(height: 12),
        Opacity(opacity: r.paused ? .6 : 1, child: _payoutCard(r)),
      ],
      if (capital.isNotEmpty) _section(tr('С капитализацией')),
      for (final r in capital) ...[
        const SizedBox(height: 12),
        Opacity(opacity: r.paused ? .6 : 1, child: _capitalCard(r)),
      ],
    ];
    if (embedded) {
      return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      children: [
        ...children,
        const SizedBox(height: 12),
        Text(
          tr('Пока выплата не подтверждена, она считается ожидаемой и не входит '
              'в бюджет месяца.'),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    );
  }

  Widget _summary(PassiveTotals t) => Container(
        padding: const EdgeInsets.all(16),
        decoration: cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('Пассивный доход в этом месяце'),
                style: TextStyle(fontSize: 13, color: AppColors.secondary)),
            const SizedBox(height: 2),
            Text('${t.monthly > 0 ? '+' : ''}${money(t.monthly)} $cur',
                style: TextStyle(
                    fontFamily: displayFont,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.5,
                    color: AppColors.income)),
            const SizedBox(height: 14),
            Row(children: [
              _stat(tr('Получено'), t.received),
              _stat(tr('Ожидается'), t.expected, color: AppColors.muted),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              _stat(tr('На платежи'), t.covered),
              _stat(tr('Свободно'), t.free,
                  color: t.free < 0 ? AppColors.red : AppColors.ink),
            ]),
            if (t.free < 0) ...[
              const SizedBox(height: 12),
              warningBox(
                  tr('Распределено больше, чем приносит: {amount}',
                      {'amount': '${money(-t.free)} $cur'}),
                  tr('Разница будет оплачена из основного бюджета.')),
            ],
          ],
        ),
      );

  Widget _empty() => Container(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
        decoration: cardDecoration(),
        child: Column(
          children: [
            Icon(Icons.account_balance_outlined,
                size: 28, color: AppColors.muted),
            const SizedBox(height: 10),
            Text(tr('Источников пока нет'),
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink)),
            const SizedBox(height: 4),
            Text(
              tr('Добавьте вклад, аренду или другой регулярный доход, '
                  'который не требует работы.'),
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14, height: 1.4, color: AppColors.secondary),
            ),
          ],
        ),
      );

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 0),
        child: Text(title.toUpperCase(),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: .7,
                color: AppColors.muted)),
      );

  Widget _stat(String label, int value, {Color? color}) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(fontSize: 12, color: AppColors.secondary)),
            Text('${money(value)} $cur',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: color ?? AppColors.ink)),
          ],
        ),
      );

  Widget _header(PassiveRow r, String sub, String amount, bool income,
      ({String label, Color fg, Color bg}) badge) {
    final s = r.source;
    return InkWell(
      onTap: () => onEdit(s),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Row(
          children: [
            iconTile(_typeIcons[PassiveType.of(s.type)]!, _accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink)),
                  Text(sub,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: AppColors.muted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(amount,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: income ? AppColors.income : AppColors.muted)),
                const SizedBox(height: 4),
                statusBadge(badge),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value, {Color? color}) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: TextStyle(fontSize: 13, color: AppColors.secondary)),
            ),
            Text(value,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: color ?? AppColors.ink)),
          ],
        ),
      );

  Widget _confirm(String label, VoidCallback onTap) => Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.inkA(.07))),
        ),
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: onTap,
          icon: const Icon(Icons.check, size: 18),
          label: Text(label,
              style:
                  const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
          style: TextButton.styleFrom(foregroundColor: AppColors.accent),
        ),
      );

  /// Источник с выплатами: одна или несколько в месяц.
  Widget _payoutCard(PassiveRow r) {
    final s = r.source;
    final type = PassiveType.of(s.type);
    final n = r.payouts.length;
    // Выплата с будущей датой ещё не пришла.
    final arrived = r.txs.where((t) => t.date.compareTo(todayIso) <= 0).length;
    final allArrived = n > 0 && arrived >= n;
    final sub = [
      type.label,
      if (s.bank.isNotEmpty) s.bank,
      if (type == PassiveType.deposit && s.rate > 0)
        tr('{rate}% годовых', {'rate': decimalText(s.rate)}),
      tr('{days} числа', {'days': daysText(s.days)}),
    ].join(' · ');
    final badge = r.paused
        ? (label: tr('Пауза'), fg: AppColors.secondary, bg: AppColors.inkA(.06))
        : allArrived
            ? _paidBadge
            : arrived > 0
                ? (
                    label: tr('Получено {done} из {total}',
                        {'done': arrived, 'total': n}),
                    fg: _paidBadge.fg,
                    bg: _paidBadge.bg,
                  )
                : (
                    label: s.expect ? tr('Ожидается') : tr('Не ожидается'),
                    fg: _waitBadge.fg,
                    bg: _waitBadge.bg,
                  );
    final next = r.nextPayout;

    return Container(
      decoration: cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(r, sub, '+${sourceMoney(s)}', allArrived, badge),
          if (type == PassiveType.deposit && s.capital > 0)
            _line(tr('Капитал'), sourceAmount(s, s.capital)),
          if (s.closeDate != null)
            _line(tr('Закрытие вклада'), dateLabel(s.closeDate!)),
          if (n > 1)
            for (final (i, p) in r.payouts.indexed)
              _line(
                i < arrived
                    ? tr('{day}-го · получено', {'day': p.day})
                    : tr('{day}-го', {'day': p.day}),
                '${money(i < arrived ? r.txs[i].amount : p.amount)} '
                '$cur',
                color: i < arrived ? AppColors.income : AppColors.muted,
              ),
          if (!s.isSalary)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: _CoverageBar(row: r),
            )
          else
            const SizedBox(height: 4),
          if (next != null && !r.paused)
            _confirm(
                n > 1
                    ? tr('Подтвердить выплату {day}-го · {amount}', {
                        'day': next.day,
                        'amount': '${money(next.amount)} $cur',
                      })
                    : tr('Подтвердить получение'),
                () => onConfirm(r)),
        ],
      ),
    );
  }

  /// Вклад с капитализацией: копится до закрытия, доход — одной суммой.
  Widget _capitalCard(PassiveRow r) {
    final s = r.source;
    final sub = [
      tr('Депозит'),
      if (s.bank.isNotEmpty) s.bank,
      if (s.rate > 0) tr('{rate}% годовых', {'rate': decimalText(s.rate)}),
      tr('капитализация'),
    ].join(' · ');
    final hasTerm = s.openDate != null && s.closeDate != null;
    final now = s.balanceAt(todayIso);
    final badge = r.paused
        ? (label: tr('Пауза'), fg: AppColors.secondary, bg: AppColors.inkA(.06))
        : r.received
            ? _paidBadge
            : r.closing
                ? (
                    label: tr('Закрытие'),
                    fg: AppColors.warnFg,
                    bg: AppColors.warnBg,
                  )
                : (label: tr('Копится'), fg: _waitBadge.fg, bg: _waitBadge.bg);

    return Container(
      decoration: cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(
              r,
              sub,
              hasTerm ? '+${sourceAmount(s, s.profitAtClose)}' : '—',
              r.received,
              badge),
          _line(tr('Капитал'), sourceAmount(s, s.capital)),
          if (hasTerm) ...[
            _line(tr('Сейчас на вкладе ≈'), sourceAmount(s, now)),
            _line(tr('Начислено ≈'), '+${sourceAmount(s, now - s.capital)}',
                color: AppColors.income),
            _line(tr('При закрытии {date}', {'date': dateLabel(s.closeDate!)}),
                sourceAmount(s, s.balanceAt(s.closeDate!))),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: _TermBar(
                  openIso: s.openDate!,
                  closeIso: s.closeDate!,
                  todayIso: todayIso),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                tr('Укажите даты открытия и закрытия — посчитаю доход.'),
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              tr('Проценты прибавляются к вкладу. В бюджет доход попадёт '
                  'при закрытии.'),
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
          if (r.nextPayout != null && !r.paused)
            _confirm(
                tr('Подтвердить доход при закрытии · {amount}',
                    {'amount': '${money(r.nextPayout!.amount)} $cur'}),
                () => onConfirm(r)),
        ],
      ),
    );
  }
}

/// Срок вклада: сколько прошло от открытия до закрытия.
class _TermBar extends StatelessWidget {
  const _TermBar(
      {required this.openIso, required this.closeIso, required this.todayIso});

  final String openIso;
  final String closeIso;
  final String todayIso;

  @override
  Widget build(BuildContext context) {
    final open = DateTime.parse(openIso);
    final close = DateTime.parse(closeIso);
    final today = DateTime.parse(todayIso);
    final total = close.difference(open).inDays;
    final passed = today.difference(open).inDays.clamp(0, total);
    final left = close.difference(today).inDays;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: total <= 0 ? 1 : passed / total,
            minHeight: 6,
            backgroundColor: AppColors.inkA(.07),
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(tr('открыт {date}', {'date': dateLabel(openIso)}),
                  style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ),
            Text(
                left > 0
                    ? trn('ещё {n} день|ещё {n} дня|ещё {n} дней', left)
                    : tr('срок истёк'),
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.muted)),
          ],
        ),
      ],
    );
  }
}

/// Какая часть выплат распределена на платежи.
class _CoverageBar extends StatelessWidget {
  const _CoverageBar({required this.row});

  final PassiveRow row;

  @override
  Widget build(BuildContext context) {
    final max = row.source.baseAmount;
    final covered = row.covered;
    final over = covered > max;
    final fill = max <= 0 ? 0.0 : (covered / max).clamp(0.0, 1.0);
    final label = row.covers.isEmpty
        ? tr('Не привязан к платежам')
        : tr('Покрывает: {payments}', {
            'payments': row.covers.map((c) => c.payment.title).join(', '),
          });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: fill,
            minHeight: 6,
            backgroundColor: AppColors.inkA(.07),
            color: over ? AppColors.red : AppColors.accent,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ),
            if (row.covers.isNotEmpty)
              Text(
                  over
                      ? tr('не хватает {amount}',
                          {'amount': '${money(covered - max)} $cur'})
                      : '${max == 0 ? 0 : (covered * 100 / max).round()}%',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: over ? AppColors.red : AppColors.muted)),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Шторка источника

class PassiveDraft {
  PassiveDraft({
    required this.type,
    required this.title,
    required this.bank,
    required this.capital,
    required this.rate,
    required this.amount,
    required this.currency,
    required this.fx,
    required this.days,
    required this.capitalize,
    required this.expect,
    required this.paused,
    required this.openDate,
    required this.closeDate,
    this.fromBudget = false,
  });

  final String type;
  final String title;
  final String bank;
  final double capital;
  final double rate;
  final double amount;
  final String currency;
  final double fx;
  final List<int> days;
  final bool capitalize;
  final bool expect;
  final bool paused;
  final String? openDate;
  final String? closeDate;

  /// Новый вклад открыт на деньги из бюджета месяца: сумма открытия
  /// записывается взносом в накопление этого вклада.
  final bool fromBudget;
}

enum PassiveAction { save, delete, unconfirm }

class PassiveSheetResult {
  PassiveSheetResult(this.action, [this.draft]);

  final PassiveAction action;
  final PassiveDraft? draft;
}

/// Стандартные дни для N выплат в месяц.
const _defaultDays = {
  1: [25],
  2: [10, 25],
  3: [5, 15, 25],
  4: [7, 14, 21, 28],
};

class PassiveSheet extends StatefulWidget {
  const PassiveSheet({
    super.key,
    this.row,
    required this.monthKey,
    required this.todayIso,
    required this.budgetCode,
    this.initialType = PassiveType.deposit,
    this.offerFromBudget = true,
  });

  /// Тип нового источника.
  final PassiveType initialType;

  /// Предлагать «Отложено из бюджета этого месяца» для нового вклада.
  final bool offerFromBudget;

  /// null — новый источник.
  final PassiveRow? row;
  final String monthKey;
  final String todayIso;

  /// Код валюты бюджета — его нет среди «чужих» валют источника.
  final String budgetCode;

  @override
  State<PassiveSheet> createState() => _PassiveSheetState();
}

class _PassiveSheetState extends State<PassiveSheet> {
  late final PassiveSource? _s = widget.row?.source;
  late PassiveType _type =
      _s == null ? widget.initialType : PassiveType.of(_s.type);
  late final _title = TextEditingController(text: _s?.title);
  late final _bank = TextEditingController(text: _s?.bank);
  late final _capital = TextEditingController(
      text: (_s?.capital ?? 0) > 0 ? decimalText(_s!.capital) : '');
  late final _rate = TextEditingController(
      text: (_s?.rate ?? 0) > 0 ? decimalText(_s!.rate) : '');
  late final _amount = TextEditingController(
      text: _s == null || _s.amount == 0 ? '' : decimalText(_s.amount));
  // Для валюты бюджета курс не нужен; у валютного источника курс 1 по
  // умолчанию незаметно превращал 3000 USD в 3000 в валюте бюджета.
  late final _fx = TextEditingController(
      text:
          _s != null && _s.currency != baseCurrency ? decimalText(_s.fx) : '');
  late String _currency = _s?.currency ?? baseCurrency;
  late List<int> _days = List.of(_s?.days ?? _defaultDays[1]!);
  late bool _capitalize = _s?.capitalize ?? false;
  late bool _expect = _s?.expect ?? true;
  bool _fromBudget = true;
  late bool _paused = widget.row?.paused ?? false;
  late String? _open = _s?.openDate ?? (_s == null ? widget.todayIso : null);
  late String? _close = _s?.closeDate;
  bool _confirmDelete = false;
  String? _error;

  bool get _isDeposit => _type == PassiveType.deposit;

  /// Новый вклад, открытый в этом месяце или позже.
  bool get _offerFromBudget =>
      widget.offerFromBudget &&
      _s == null &&
      _isDeposit &&
      _open != null &&
      monthKeyOf(_open!).compareTo(monthKeyOf(widget.todayIso)) >= 0 &&
      parseDecimal(_capital.text) > 0;
  bool get _isCapital => _isDeposit && _capitalize;

  @override
  void dispose() {
    for (final c in [_title, _bank, _capital, _rate, _amount, _fx]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Выплаты депозита пересчитываются из капитала и ставки.
  void _recalc() {
    if (_isDeposit && !_capitalize) {
      final c = parseDecimal(_capital.text), r = parseDecimal(_rate.text);
      if (c > 0 && r > 0) _amount.text = decimalText(depositMonthly(c, r));
    }
    setState(() {});
  }

  /// Черновик источника из полей — для предпросчёта и сохранения.
  PassiveSource _preview() => PassiveSource(
        id: '',
        type: _type.name,
        title: '',
        amount: _isCapital ? 0 : parseDecimal(_amount.text),
        days: _days,
        startMonth: widget.monthKey,
        capital: _isDeposit ? parseDecimal(_capital.text) : 0,
        rate: _isDeposit ? parseDecimal(_rate.text) : 0,
        currency: _currency,
        fx: _currency == baseCurrency ? 1 : parseDecimal(_fx.text),
        capitalize: _isCapital,
        openDate: _isDeposit ? _open : null,
        closeDate: _isDeposit ? _close : null,
      );

  void _save() {
    final title = _title.text.trim();
    final p = _preview();
    String? error;
    if (title.isEmpty) {
      error = tr('Введите название');
    } else if (p.fx <= 0) {
      error = tr('Укажите курс');
    } else if (_isCapital) {
      if (p.capital <= 0 || p.rate <= 0) {
        error = tr('Укажите капитал и ставку');
      } else if (_open == null || _close == null) {
        error = tr('Укажите даты открытия и закрытия');
      } else if (_close!.compareTo(_open!) <= 0) {
        error = tr('Закрытие должно быть позже открытия');
      }
    } else if (p.amount <= 0) {
      error = tr('Введите сумму');
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(
      context,
      PassiveSheetResult(
        PassiveAction.save,
        PassiveDraft(
          type: _type.name,
          title: title,
          bank: _isDeposit ? _bank.text.trim() : '',
          capital: p.capital,
          rate: p.rate,
          amount: p.amount,
          currency: _currency,
          fx: p.fx,
          days: [..._days]..sort(),
          capitalize: _isCapital,
          expect: _expect,
          paused: _paused,
          openDate: p.openDate,
          closeDate: p.closeDate,
          fromBudget: _offerFromBudget && _fromBudget,
        ),
      ),
    );
  }

  Widget _decimalField(TextEditingController c,
          {String? hint, String? suffix, VoidCallback? onChanged}) =>
      TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
        ],
        onChanged: (_) => onChanged?.call(),
        style: TextStyle(
            fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.ink),
        decoration: sheetInput(hint: hint).copyWith(
          suffixText: suffix,
          suffixStyle: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.muted),
        ),
      );

  Widget _segmented<T>(T value, Map<T, String> options, ValueChanged<T> on) =>
      SizedBox(
        width: double.infinity,
        child: SegmentedButton<T>(
          showSelectedIcon: false,
          segments: [
            for (final e in options.entries)
              ButtonSegment(
                value: e.key,
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(e.value, maxLines: 1, softWrap: false),
                ),
              ),
          ],
          selected: {value},
          onSelectionChanged: (s) => on(s.first),
          style: SegmentedButton.styleFrom(
            visualDensity: VisualDensity.compact,
            selectedBackgroundColor: AppColors.card,
            selectedForegroundColor: AppColors.ink,
            foregroundColor: AppColors.secondary,
            backgroundColor: AppColors.inkA(.05),
            side: BorderSide(color: AppColors.inkA(.08)),
          ),
        ),
      );

  Widget _switch(String title, String sub, bool value, ValueChanged<bool> on) =>
      SwitchListTile(
        value: value,
        onChanged: on,
        contentPadding: EdgeInsets.zero,
        activeTrackColor: AppColors.accent,
        title: Text(title,
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.ink)),
        subtitle:
            Text(sub, style: TextStyle(fontSize: 13, color: AppColors.muted)),
      );

  Widget _dateField(String? iso, String hint, ValueChanged<String?> on,
          {bool clearable = false}) =>
      InkWell(
        onTap: () async {
          FocusScope.of(context).unfocus();
          final picked = await pickDate(context, iso ?? widget.todayIso);
          if (picked != null) setState(() => on(picked));
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 48,
          padding: const EdgeInsets.only(left: 14, right: 4),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.inkA(.09)),
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_today_outlined,
                  size: 16, color: AppColors.muted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(iso == null ? hint : dateLabel(iso),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: iso == null ? AppColors.hint : AppColors.ink)),
              ),
              if (clearable && iso != null)
                IconButton(
                  onPressed: () => setState(() => on(null)),
                  icon: const Icon(Icons.close, size: 16),
                  color: AppColors.muted,
                  tooltip: tr('Убрать дату'),
                ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final gen = monthsGen[monthNum(widget.monthKey) - 1];
    final s = _s;
    if (_confirmDelete && s != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: sheetGrip()),
            sheetHeader(context, tr('Удалить «{title}»?', {'title': s.title})),
            Text(
              tr(
                  'Источник перестанет учитываться с {month}. Полученные ранее '
                  'суммы останутся в истории, платежи вернутся на основной '
                  'бюджет.',
                  {'month': gen}),
              style: TextStyle(
                  fontSize: 15, height: 1.45, color: AppColors.secondary),
            ),
            const SizedBox(height: 18),
            accentButton(
                tr('Отмена'), () => setState(() => _confirmDelete = false)),
            const SizedBox(height: 8),
            dangerTextButton(
                tr('Удалить'),
                () => Navigator.pop(
                    context, PassiveSheetResult(PassiveAction.delete))),
          ],
        ),
      );
    }

    final row = widget.row;
    final p = _preview();
    final covers = row?.covers ?? const <PaymentRow>[];
    final cl = currencyLabel(_currency);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: sheetGrip()),
          sheetHeader(
              context,
              s?.title ??
                  (_type == PassiveType.salary
                      ? tr('Новая зарплата')
                      : tr('Новый источник дохода'))),
          Text(
              _type == PassiveType.salary
                  ? tr('Доход от работы')
                  : tr('Пассивный доход'),
              style: TextStyle(fontSize: 13, color: AppColors.muted)),
          const SizedBox(height: 14),
          // Зарплата заводится в своей категории — тип у неё не выбирают.
          if (_type != PassiveType.salary) ...[
            fieldLabel(tr('Тип')),
            _segmented<PassiveType>(
              _type,
              {
                for (final t in PassiveType.values)
                  if (t != PassiveType.salary) t: t.label,
              },
              (t) {
                _type = t;
                _recalc();
              },
            ),
            const SizedBox(height: 14),
          ],
          fieldLabel(tr('Название')),
          TextField(
            controller: _title,
            autofocus: s == null,
            style: TextStyle(fontSize: 15, color: AppColors.ink),
            decoration: sheetInput(
                hint: switch (_type) {
              PassiveType.salary => tr('Например, Зарплата или Аванс'),
              PassiveType.deposit => tr('Например, Резервный вклад'),
              PassiveType.rent => tr('Например, Аренда гаража'),
              PassiveType.other => tr('Например, Дивиденды'),
            }),
          ),
          if (_isDeposit) ...[
            const SizedBox(height: 14),
            fieldLabel(tr('Вид вклада')),
            _segmented<bool>(
              _capitalize,
              {false: tr('С выплатами'), true: tr('С капитализацией')},
              (v) {
                _capitalize = v;
                _recalc();
              },
            ),
            const SizedBox(height: 6),
            Text(
              _capitalize
                  ? tr('Проценты прибавляются к вкладу, доход — одной суммой '
                      'при закрытии.')
                  : tr(
                      'Проценты приходят вам по ходу срока, одна или несколько '
                      'выплат в месяц.'),
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 14),
            fieldLabel(tr('Банк (необязательно)')),
            TextField(
              controller: _bank,
              style: TextStyle(fontSize: 15, color: AppColors.ink),
              decoration: sheetInput(),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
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
                          DropdownMenuItem(
                              value: c, child: Text(currencyLabel(c))),
                      ],
                      onChanged: (v) =>
                          setState(() => _currency = v ?? _currency),
                    ),
                  ],
                ),
              ),
              if (_currency != baseCurrency) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      fieldLabel(tr('Курс, {base} за 1 {currency}',
                          {'base': cur, 'currency': _currency})),
                      _decimalField(_fx,
                          hint: '0', onChanged: () => setState(() {})),
                    ],
                  ),
                ),
              ],
            ],
          ),
          if (_isDeposit) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      fieldLabel(tr('Капитал')),
                      _decimalField(_capital,
                          hint: '0', suffix: cl, onChanged: _recalc),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      fieldLabel(tr('Ставка')),
                      _decimalField(_rate,
                          hint: '10', suffix: '%', onChanged: _recalc),
                    ],
                  ),
                ),
              ],
            ),
          ],
          if (_isCapital) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      fieldLabel(tr('Открыт')),
                      _dateField(_open, tr('Дата'), (v) => _open = v),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      fieldLabel(tr('Закрытие')),
                      _dateField(_close, tr('Дата'), (v) => _close = v),
                    ],
                  ),
                ),
              ],
            ),
            if (p.closeDate != null &&
                p.openDate != null &&
                p.closeDate!.compareTo(p.openDate!) > 0 &&
                p.capital > 0 &&
                p.rate > 0) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  tr(
                      'При закрытии {date}: {balance}\n'
                      'Доход ≈ +{profit} (ежемесячная капитализация, '
                      '{months} мес.)',
                      {
                        'date': dateLabel(p.closeDate!),
                        'balance': sourceAmount(p, p.balanceAt(p.closeDate!)),
                        'profit': sourceAmount(p, p.profitAtClose),
                        'months': fullMonthsBetween(p.openDate!, p.closeDate!),
                      }),
                  style: TextStyle(
                      fontSize: 13, height: 1.45, color: AppColors.ink),
                ),
              ),
            ],
          ] else ...[
            if (_isDeposit) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        fieldLabel(tr('Открыт')),
                        _dateField(_open, tr('Дата'), (v) => _open = v),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        fieldLabel(tr('Закрытие')),
                        _dateField(_close, tr('бессрочно'), (v) => _close = v,
                            clearable: true),
                      ],
                    ),
                  ),
                ],
              ),
              if (_open != null) ...[
                const SizedBox(height: 6),
                Text(
                  tr(
                      'Выплаты — с {month}: в месяц открытия проценты ещё '
                      'не начислены.',
                      {
                        'month': monthsGen[
                            monthNum(addMonths(monthKeyOf(_open!), 1)) - 1],
                      }),
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ],
            const SizedBox(height: 14),
            fieldLabel(_isDeposit
                ? tr('Доход в месяц (рассчитан, можно изменить)')
                : tr('Сумма в месяц')),
            _decimalField(_amount,
                hint: '0', suffix: cl, onChanged: () => setState(() {})),
            const SizedBox(height: 14),
            fieldLabel(tr('Выплат в месяц')),
            _segmented<int>(
              _days.length,
              const {1: '1', 2: '2', 3: '3', 4: '4'},
              (n) => setState(() => _days = List.of(_defaultDays[n]!)),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 0; i < _days.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      key: ValueKey('day$i-${_days.length}'),
                      initialValue: _days[i],
                      isExpanded: true,
                      decoration: sheetInput().copyWith(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 13)),
                      items: [
                        for (var d = 1; d <= 28; d++)
                          DropdownMenuItem(
                              value: d,
                              child: Text(tr('{day}-го', {'day': d}))),
                      ],
                      onChanged: (v) => setState(() => _days[i] = v ?? 1),
                    ),
                  ),
                ],
              ],
            ),
            if (_days.length > 1 && p.baseAmount > 0) ...[
              const SizedBox(height: 6),
              Text(
                tr('По {amount} за выплату',
                    {'amount': '${money(p.basePayouts.first)} $cur'}),
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
            if (_currency != baseCurrency && p.baseAmount > 0) ...[
              const SizedBox(height: 4),
              Text(
                  tr('≈ {amount} в месяц',
                      {'amount': '${money(p.baseAmount)} $cur'}),
                  style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
            const SizedBox(height: 6),
            _switch(
              tr('Ожидать каждый месяц'),
              tr('Считать ожидаемым доходом; в бюджет попадёт после '
                  'подтверждения'),
              _expect,
              (v) => setState(() => _expect = v),
            ),
          ],
          if (_offerFromBudget)
            _switch(
              tr('Отложено из бюджета этого месяца'),
              _fromBudget
                  ? tr('Сумма открытия попадёт в «Накопления» этого месяца как '
                      'отложенная. Капитал не удвоится.')
                  : tr('Деньги были отложены раньше — в бюджете месяца '
                      'вклад не учитывается.'),
              _fromBudget,
              (v) => setState(() => _fromBudget = v),
            ),
          if (s != null)
            _switch(
              tr('Приостановить'),
              _type == PassiveType.salary
                  ? tr('Например, отпуск без сохранения')
                  : tr('Например, аренда прервана'),
              _paused,
              (v) => setState(() => _paused = v),
            ),
          if (_type == PassiveType.salary) ...[
            const SizedBox(height: 4),
            Text(
              tr('Аванс и зарплату удобнее завести отдельно: у них разные '
                  'суммы и дни.'),
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
          if (!_isCapital && _type != PassiveType.salary) ...[
            const SizedBox(height: 8),
            fieldLabel(tr('Покрывает платежи')),
            if (covers.isEmpty)
              Text(tr('Пока ни один платёж не оплачивается из этого дохода.'),
                  style: TextStyle(fontSize: 13, color: AppColors.muted))
            else
              Container(
                decoration: BoxDecoration(
                  color: AppColors.inkA(.04),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    for (final c in covers)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(c.payment.title,
                                  style: TextStyle(
                                      fontSize: 14, color: AppColors.ink)),
                            ),
                            Text('${money(c.amount)} $cur',
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.ink)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Text(
              tr('Источник оплаты выбирается в платеже на вкладке '
                  '«Ежемесячные».'),
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: TextStyle(fontSize: 13, color: AppColors.red)),
          ],
          const SizedBox(height: 18),
          accentButton(s == null ? tr('Добавить') : tr('Сохранить'), _save),
          if (row != null && row.receivedCount > 0) ...[
            const SizedBox(height: 8),
            dangerTextButton(
                row.receivedCount > 1
                    ? tr('Отменить последнюю выплату')
                    : tr('Отменить получение'),
                () => Navigator.pop(
                    context, PassiveSheetResult(PassiveAction.unconfirm))),
          ],
          if (s != null) ...[
            const SizedBox(height: 4),
            dangerTextButton(tr('Удалить источник'),
                () => setState(() => _confirmDelete = true)),
          ],
        ],
      ),
    );
  }
}
