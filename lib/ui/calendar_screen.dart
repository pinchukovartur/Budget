import 'package:flutter/material.dart';
import 'package:pinch_l10n/pinch_l10n.dart';

import '../data/budget_tx.dart';
import '../services/calendar.dart';
import '../services/fmt.dart';
import '../services/payments.dart';
import '../services/planned.dart';
import 'app_colors.dart';
import 'widgets.dart';

/// Календарь месяца: траты по дням против дневного лимита, платежи,
/// доходы и покупки из плана. Тап по дню — карточка дня под сеткой.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.month,
    required this.onOpenTx,
    required this.onPay,
    required this.onOpenPlanned,
    required this.onAddExpense,
    required this.onPlan,
  });

  final CalendarMonth month;
  final void Function(BudgetTx tx) onOpenTx;
  final void Function(PaymentRow row) onPay;
  final void Function(PlannedRow row) onOpenPlanned;
  final void Function(String dateIso) onAddExpense;
  final void Function(String dateIso) onPlan;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  String? _selected;

  CalendarMonth get m => widget.month;

  @override
  void initState() {
    super.initState();
    _selected = _defaultSelection();
  }

  @override
  void didUpdateWidget(CalendarScreen old) {
    super.didUpdateWidget(old);
    if (old.month.monthKey != m.monthKey) _selected = _defaultSelection();
  }

  /// Сегодня в текущем месяце; в остальных — ничего не выбрано.
  String? _defaultSelection() {
    for (final d in m.days) {
      if (d.isToday) return d.iso;
    }
    return null;
  }

  CalendarDay? get _day {
    for (final d in m.days) {
      if (d.iso == _selected) return d;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final day = _day;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      children: [
        _summary(),
        const SizedBox(height: 10),
        _grid(),
        const SizedBox(height: 8),
        _legend(),
        if (day != null) ...[
          const SizedBox(height: 12),
          _dayCard(day),
        ],
      ],
    );
  }

  // ---------- Сводка ----------

  Widget _summary() {
    final judged = m.judged.length;
    final s = m.today;
    final unpaid = m.days
        .expand((d) => d.events)
        .where((e) => e.kind == DayEventKind.payment && e.tx == null)
        .fold(0, (sum, e) => sum + e.amount);
    Widget tile(String label, String value, {Color? color}) => Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
            decoration: cardDecoration(radius: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: AppColors.muted)),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value,
                      style: TextStyle(
                          fontFamily: displayFont,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: color ?? AppColors.ink)),
                ),
              ],
            ),
          ),
        );
    return Row(
      children: [
        tile(
            tr('В лимите'),
            judged == 0
                ? '—'
                : tr('{n} из {total} дн.',
                    {'n': m.daysWithinLimit, 'total': judged})),
        const SizedBox(width: 8),
        tile(tr('Ещё платежей'), unpaid == 0 ? '—' : '${money(unpaid)} $cur'),
        const SizedBox(width: 8),
        tile(
            tr('Можно в день'),
            s == null
                ? '—'
                : s.free < 0
                    ? '−${money(-s.free)} $cur'
                    : '${money(s.dailyLimit)} $cur',
            color: s != null && s.free < 0 ? AppColors.red : null),
      ],
    );
  }

  // ---------- Сетка ----------

  Widget _grid() {
    final sunday = weekStartsSunday;
    final names = weekdaysShort;
    final heads = sunday ? [names[6], ...names.take(6)] : names;
    // DateTime.weekday: пн = 1 … вс = 7.
    final first = DateTime(yearNum(m.monthKey), monthNum(m.monthKey)).weekday;
    final lead = sunday ? first % 7 : first - 1;
    final cells = <Widget>[
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (final d in m.days) _cell(d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(const SizedBox.shrink());
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
      decoration: cardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              for (final h in heads)
                Expanded(
                  child: Center(
                    child: Text(h,
                        style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var r = 0; r < cells.length; r += 7)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  for (var c = 0; c < 7; c++) ...[
                    if (c > 0) const SizedBox(width: 4),
                    Expanded(child: cells[r + c]),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _cell(CalendarDay d) {
    final selected = d.iso == _selected;
    final within = d.withinLimit;
    final barColor = within == null
        ? Colors.transparent
        : within
            ? AppColors.accent
            : AppColors.red;
    final String amount;
    final Color amountColor;
    if (d.isFuture) {
      amount = d.limit == null ? '' : '≤${_short(d.limit!)}';
      amountColor = AppColors.accent;
    } else {
      amount = d.spent == 0 ? '—' : _short(d.spent);
      amountColor = within == false ? AppColors.red : AppColors.muted;
    }
    final dots = <Color>[
      if (d.has(DayEventKind.income)) AppColors.teal,
      if (d.has(DayEventKind.payment))
        d.hasOverdue ? AppColors.red : AppColors.warnFg,
      if (d.has(DayEventKind.planned)) _plannedColor,
    ];
    return GestureDetector(
      onTap: () => setState(() => _selected = selected ? null : d.iso),
      child: AspectRatio(
        aspectRatio: .78,
        child: Container(
          decoration: BoxDecoration(
            color: selected ? AppColors.okBg : AppColors.inkA(.04),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: d.isToday ? AppColors.accent : Colors.transparent,
              width: 2,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 4,
                right: 4,
                child: Row(
                  children: [
                    for (final c in dots)
                      Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsets.only(left: 2),
                        decoration:
                            BoxDecoration(color: c, shape: BoxShape.circle),
                      ),
                  ],
                ),
              ),
              Align(
                alignment: const Alignment(0, -.25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${d.day}',
                        style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color:
                                d.isFuture ? AppColors.muted : AppColors.ink)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(amount,
                          maxLines: 1,
                          style: TextStyle(fontSize: 10.5, color: amountColor)),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 6,
                right: 6,
                bottom: 5,
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: d.spent == 0 && within == true
                        ? barColor.withValues(alpha: .3)
                        : barColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Сумма в ячейке: «1 484», «12k» — чтобы влезала.
  String _short(int n) =>
      n >= 10000 ? tr('{n}к', {'n': (n / 1000).round()}) : money(n);

  static const _plannedColor = Color(0xFF7B5EA7);

  Widget _legend() {
    Widget item(Color c, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(fontSize: 11.5, color: AppColors.muted)),
          ],
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Wrap(
        spacing: 10,
        runSpacing: 4,
        children: [
          item(AppColors.accent, tr('в лимите')),
          item(AppColors.red, tr('сверх лимита')),
          item(AppColors.warnFg, tr('платёж')),
          item(AppColors.teal, tr('доход')),
          item(_plannedColor, tr('покупка в плане')),
        ],
      ),
    );
  }

  // ---------- Карточка дня ----------

  Widget _dayCard(CalendarDay d) {
    final weekday = weekdaysLong[DateTime.parse(d.iso).weekday - 1];
    final head = tr('{date}, {weekday}', {
      'date': tr('{day} {month}',
          {'day': d.day, 'month': monthsGen[monthNum(d.iso) - 1]}),
      'weekday': weekday,
    });
    String? status;
    Color statusColor = AppColors.muted;
    if (d.limit != null && !d.isFuture) {
      status = tr('потрачено {spent} из {limit}',
          {'spent': money(d.spent), 'limit': money(d.limit!)});
      statusColor = d.withinLimit! ? AppColors.accent : AppColors.red;
    } else if (d.isFuture && d.limit != null) {
      status = tr('можно {limit}', {'limit': '${money(d.limit!)} $cur'});
      statusColor = AppColors.accent;
    }
    final canPlan = d.isToday || d.isFuture;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(head,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
              ),
              if (status != null)
                Text(status,
                    style: TextStyle(fontSize: 12.5, color: statusColor)),
            ],
          ),
          const SizedBox(height: 6),
          if (d.events.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                  d.isFuture
                      ? tr('На этот день ничего не запланировано.')
                      : tr('В этот день записей нет.'),
                  style: TextStyle(fontSize: 13.5, color: AppColors.muted)),
            ),
          for (final (i, e) in d.events.indexed) ...[
            if (i > 0) Divider(height: 1, color: AppColors.inkA(.08)),
            _event(e),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              if (!d.isFuture)
                Expanded(
                  child: FilledButton(
                    onPressed: () => widget.onAddExpense(d.iso),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(tr('+ Расход в этот день'), maxLines: 1)),
                  ),
                ),
              if (!d.isFuture && canPlan) const SizedBox(width: 8),
              if (canPlan)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => widget.onPlan(d.iso),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.ink,
                      side: BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(tr('Запланировать'), maxLines: 1)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _event(DayEvent e) {
    final (IconData icon, Color fg) = switch (e.kind) {
      DayEventKind.income => (Icons.south_west, AppColors.teal),
      DayEventKind.payment => (
          Icons.receipt_long_outlined,
          e.state == DayEventState.missed ? AppColors.red : AppColors.warnFg
        ),
      DayEventKind.planned => (Icons.event_note_outlined, _plannedColor),
      DayEventKind.saving => (Icons.savings_outlined, AppColors.accent),
      DayEventKind.expense => (Icons.shopping_bag_outlined, AppColors.accent),
    };
    final sign = e.isIncome ? '+' : '−';
    final waiting = e.state != DayEventState.done;
    final VoidCallback? onTap = e.tx != null
        ? () => widget.onOpenTx(e.tx!)
        : e.payment != null
            ? () => widget.onPay(e.payment!)
            : e.planned != null
                ? () => widget.onOpenPlanned(e.planned!)
                : null;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: fg.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 17, color: fg),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.ink)),
                  if (e.note.isNotEmpty)
                    Text(e.note,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 12,
                            color: e.state == DayEventState.missed
                                ? AppColors.red
                                : AppColors.muted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text('$sign${money(e.amount)} $cur',
                style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: waiting
                        ? AppColors.muted
                        : e.isIncome
                            ? AppColors.income
                            : AppColors.ink)),
          ],
        ),
      ),
    );
  }
}
