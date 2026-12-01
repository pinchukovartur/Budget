import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pinch_l10n/pinch_l10n.dart';

import '../services/fmt.dart';
import '../services/home.dart';
import '../services/passive.dart';
import '../services/payments.dart';
import '../services/tips.dart';
import 'app_colors.dart';
import 'monthly_screen.dart';
import 'passive_screen.dart';
import 'widgets.dart';

/// «Главная»: сколько можно тратить в день, пассивный доход и покрытые им
/// платежи, расходы по категориям, доходы месяца.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.summary,
    required this.tips,
    required this.passive,
    required this.monthKey,
    required this.onOpenSavings,
    required this.onOpenMonthly,
    required this.onOpenPassive,
    required this.onOpenIncome,
    required this.onAddIncome,
  });

  final HomeSummary summary;
  final List<Tip> tips;
  final List<PassiveRow> passive;
  final String monthKey;
  final VoidCallback onOpenSavings;
  final VoidCallback onOpenMonthly;
  final VoidCallback onOpenPassive;
  final VoidCallback onOpenIncome;
  final VoidCallback onAddIncome;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      children: [
        _banner(),
        if (summary.overdue > 0) ...[
          const SizedBox(height: 12),
          _overdueAlert(),
        ],
        if (tips.isNotEmpty) ...[
          const SizedBox(height: 12),
          _TipCard(tips: tips),
        ],
        const SizedBox(height: 12),
        _SavingsCard(
            summary: summary, monthKey: monthKey, onOpen: onOpenSavings),
        if (passive.isNotEmpty) ...[
          const SizedBox(height: 12),
          _PassiveCard(
              rows: passive, monthKey: monthKey, onOpen: onOpenPassive),
        ],
        const SizedBox(height: 12),
        _CategoryDonut(slices: summary.slices),
        const SizedBox(height: 12),
        _IncomeCard(
            summary: summary,
            monthKey: monthKey,
            onOpen: onOpenIncome,
            onAdd: onAddIncome),
      ],
    );
  }

  Widget _banner() {
    final s = summary;
    final current = s.daysLeft > 0;
    final deficit = s.free < 0;
    final String label;
    final int value;
    if (deficit) {
      label = current ? tr('Дефицит до конца месяца') : tr('Дефицит месяца');
      value = -s.free;
    } else if (current) {
      label = tr('Можно тратить в день');
      value = s.dailyLimit;
    } else {
      label = tr('Свободно в месяце');
      value = s.free;
    }
    final soft = AppColors.onAccent.withValues(alpha: .85);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: deficit ? AppColors.red : AppColors.banner,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: TextStyle(fontSize: 13, color: soft)),
                    const SizedBox(height: 2),
                    Text('${money(value)} $cur',
                        style: const TextStyle(
                            fontFamily: displayFont,
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -.6,
                            color: AppColors.onAccent)),
                  ],
                ),
              ),
              Text(
                [
                  tr('по плану {amount}', {'amount': money(s.free)}),
                  if (current) tr('{n} дн. до конца', {'n': s.daysLeft}),
                  if (s.expectedInPlan > 0)
                    tr('ожидается {amount}',
                        {'amount': money(s.expectedInPlan)}),
                  if (s.unpaid > 0)
                    tr('к оплате {amount}', {'amount': money(s.unpaid)}),
                  if (s.plannedOpen > 0)
                    tr('в планах {amount}', {'amount': money(s.plannedOpen)}),
                ].join('\n'),
                textAlign: TextAlign.right,
                style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.onAccent.withValues(alpha: .9)),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Divider(
                height: 1,
                thickness: 1,
                color: AppColors.onAccent.withValues(alpha: .2)),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('По факту на руках'),
                        style: TextStyle(fontSize: 13, color: soft)),
                    const SizedBox(height: 2),
                    Text(
                        tr('получено {received} · потрачено {spent}', {
                          'received': money(s.received),
                          'spent': money(s.spent + s.saved),
                        }),
                        style: TextStyle(fontSize: 12, color: soft)),
                  ],
                ),
              ),
              Text('${s.cash < 0 ? '−' : ''}${money(s.cash.abs())} $cur',
                  style: const TextStyle(
                      fontFamily: displayFont,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onAccent)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _overdueAlert() => Container(
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        decoration: BoxDecoration(
          color: AppColors.warnBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded,
                size: 20, color: AppColors.warnFg),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                  tr('Просрочено платежей: {n}', {'n': summary.overdue}),
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warnFg)),
            ),
            TextButton(
              onPressed: onOpenMonthly,
              style: TextButton.styleFrom(foregroundColor: AppColors.warnFg),
              child: Text(tr('Открыть'),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
}

Widget _cardTitle(String title, String sub, IconData icon,
        {VoidCallback? onOpen}) =>
    Row(
      children: [
        iconTile(icon, 0xFF13726B, size: 36),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      fontFamily: displayFont,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink)),
              Text(sub, style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ),
        if (onOpen != null)
          IconButton(
            onPressed: onOpen,
            tooltip: title,
            icon: Icon(Icons.chevron_right, color: AppColors.muted),
          ),
      ],
    );

Widget _figure(String label, String value, {Color? color}) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(fontSize: 12, color: AppColors.secondary)),
          Text(value,
              style: TextStyle(
                  fontFamily: displayFont,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.4,
                  color: color ?? AppColors.ink)),
        ],
      ),
    );

Widget _legendLine(Widget mark, String label, String value, {Color? color}) =>
    Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          mark,
          const SizedBox(width: 8),
          Expanded(
            child: Text(label,
                style: TextStyle(fontSize: 14, color: AppColors.secondary)),
          ),
          Text(value,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color ?? AppColors.ink)),
        ],
      ),
    );

Widget _square(Color c) => Container(
      width: 8,
      height: 8,
      decoration:
          BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)),
    );

/// Подсказка по финансовой грамотности; «Ещё совет» листает следующую.
class _TipCard extends StatefulWidget {
  const _TipCard({required this.tips});

  final List<Tip> tips;

  @override
  State<_TipCard> createState() => _TipCardState();
}

class _TipCardState extends State<_TipCard> {
  int _index = 0;

  static IconData _icon(TipKind k) => switch (k) {
        TipKind.saving => Icons.savings_outlined,
        TipKind.cushion => Icons.shield_outlined,
        TipKind.planned => Icons.event_available_outlined,
        TipKind.passive => Icons.account_balance_outlined,
        TipKind.warning => Icons.warning_amber_rounded,
        TipKind.general => Icons.lightbulb_outline,
      };

  @override
  Widget build(BuildContext context) {
    final tips = widget.tips;
    final tip = tips[_index % tips.length];
    final warn = tip.kind == TipKind.warning;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 6, 6),
      decoration: cardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          iconTile(_icon(tip.kind), warn ? 0xFFB8495B : savingColor, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('СОВЕТ'),
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: .8,
                        color: AppColors.muted)),
                const SizedBox(height: 2),
                Text(tip.title,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink)),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(tip.text,
                      style: TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: AppColors.secondary)),
                ),
                if (tips.length > 1)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => setState(() => _index++),
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.accent),
                      child: Text(tr('Ещё совет'),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  )
                else
                  const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Накопления: отложено за месяц и за год, всего и прогресс к целям.
class _SavingsCard extends StatelessWidget {
  const _SavingsCard(
      {required this.summary, required this.monthKey, required this.onOpen});

  final HomeSummary summary;
  final String monthKey;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final rate = s.savingRate;
    final empty = s.savedTotal == 0 && s.savingGoal == 0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onOpen,
            child: Row(
              children: [
                iconTile(Icons.savings_outlined, savingColor, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr('Накопления'),
                          style: TextStyle(
                              fontFamily: displayFont,
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                      Text(
                          empty
                              ? tr('пока ничего не отложено')
                              : s.savingGoal > 0
                                  ? tr('всего {amount} из {goal}', {
                                      'amount': '${money(s.savedTotal)} $cur',
                                      'goal': money(s.savingGoal),
                                    })
                                  : tr('всего {amount}', {
                                      'amount': '${money(s.savedTotal)} $cur',
                                    }),
                          style:
                              TextStyle(fontSize: 12, color: AppColors.muted)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            _figure(tr('За месяц'), '${money(s.saved)} $cur',
                color: s.saved > 0 ? const Color(savingColor) : null),
            _figure(tr('За {year} год', {'year': monthKey.substring(0, 4)}),
                '${money(s.savedYear)} $cur'),
          ]),
          if (rate != null && s.saved > 0) ...[
            const SizedBox(height: 10),
            _legendLine(Icon(Icons.percent, size: 14, color: AppColors.muted),
                tr('Доля дохода'), '$rate%'),
          ],
          if (s.reserveTotal > 0) ...[
            const SizedBox(height: 4),
            _legendLine(
                Icon(Icons.shield_outlined, size: 14, color: AppColors.muted),
                tr('В кубышке'),
                '${money(s.reserveTotal)} $cur'),
          ],
          if (s.savingGoal > 0) ...[
            const SizedBox(height: 4),
            _legendLine(
                Icon(Icons.flag_outlined, size: 14, color: AppColors.muted),
                tr('К целям'),
                '${(s.savedTotal * 100 / s.savingGoal).clamp(0, 100).round()}%'),
          ],
          if (empty) ...[
            const SizedBox(height: 10),
            Text(
              tr('Заведите копилку, кубышку или пополняйте депозит '
                  'в «Расходы → Запланированные».'),
              style:
                  TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }
}

/// Пассивный доход: сколько приносит, сколько уходит на платежи
/// и какие платежи оплачиваются из него.
class _PassiveCard extends StatelessWidget {
  const _PassiveCard(
      {required this.rows, required this.monthKey, required this.onOpen});

  final List<PassiveRow> rows;
  final String monthKey;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = passiveTotals(rows);
    final active = rows.where((r) => !r.paused).length;
    final capitalized = rows.where((r) => !r.paused && r.source.capitalize);
    final covers = [
      for (final r in rows)
        if (!r.paused && !r.source.capitalize)
          for (final c in r.covers) (payment: c, source: r.source.title),
    ];
    final coveredShare =
        t.monthly <= 0 ? 0.0 : (t.covered / t.monthly).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(
              tr('Пассивный доход'),
              trn('{n} источник|{n} источника|{n} источников', active),
              Icons.account_balance_outlined,
              onOpen: onOpen),
          const SizedBox(height: 12),
          Row(children: [
            _figure(tr('В месяц'), '+${money(t.monthly)} $cur',
                color: AppColors.income),
            _figure(tr('Получено'), '${money(t.received)} $cur'),
          ]),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  if (coveredShare > 0)
                    Expanded(
                      flex: (coveredShare * 1000).round(),
                      child: Container(
                          color: t.free < 0 ? AppColors.red : AppColors.accent),
                    ),
                  if (coveredShare > 0 && coveredShare < 1)
                    const SizedBox(width: 2),
                  if (coveredShare < 1)
                    Expanded(
                      flex: ((1 - coveredShare) * 1000).round(),
                      child: Container(color: AppColors.teal),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          _legendLine(_square(AppColors.accent), tr('Покрывает платежи'),
              '${money(t.covered)} $cur'),
          _legendLine(_square(AppColors.teal), tr('Свободный остаток'),
              '${money(t.free)} $cur',
              color: t.free < 0 ? AppColors.red : AppColors.ink),
          // Вклады с капитализацией: доход придёт при закрытии.
          for (final r in capitalized)
            if (r.source.closeDate != null)
              _legendLine(
                Icon(Icons.autorenew, size: 12, color: AppColors.muted),
                '${r.source.title} · ${dateLabel(r.source.closeDate!)}',
                '+${sourceAmount(r.source, r.source.profitAtClose)}',
                color: AppColors.muted,
              ),
          if (covers.isNotEmpty) ...[
            const SizedBox(height: 14),
            Divider(height: 1, color: AppColors.inkA(.07)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                      tr('ОПЛАЧИВАЕТСЯ ИЗ ПАССИВА · {n}', {'n': covers.length}),
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: .7,
                          color: AppColors.muted)),
                ),
                Text('${money(t.covered)} $cur',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink)),
              ],
            ),
            const SizedBox(height: 4),
            for (final c in covers) _coveredRow(c.payment, c.source),
          ],
        ],
      ),
    );
  }

  Widget _coveredRow(PaymentRow r, String source) {
    final paid = r.tx != null;
    final badge = paid
        ? (label: tr('Оплачено'), fg: AppColors.okFg, bg: AppColors.okBg)
        : r.status == PayStatus.overdue
            ? (
                label: tr('Просрочено'),
                fg: AppColors.badFg,
                bg: AppColors.badBg
              )
            : (
                label: tr('до {day}', {'day': r.payment.due}),
                fg: AppColors.warnFg,
                bg: AppColors.warnBg
              );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.payment.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, color: AppColors.ink)),
                Text(tr('из «{source}»', {'source': source}),
                    style: TextStyle(fontSize: 12, color: AppColors.muted)),
              ],
            ),
          ),
          Text('${money(r.amount)} $cur',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: paid ? AppColors.muted : AppColors.ink)),
          const SizedBox(width: 8),
          statusBadge(badge),
        ],
      ),
    );
  }
}

/// Кольцевая диаграмма расходов по категориям; тап по строке легенды
/// выделяет сегмент.
class _CategoryDonut extends StatefulWidget {
  const _CategoryDonut({required this.slices});

  final List<CatSlice> slices;

  @override
  State<_CategoryDonut> createState() => _CategoryDonutState();
}

class _CategoryDonutState extends State<_CategoryDonut> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final slices = widget.slices;
    final total = slices.fold(0, (s, c) => s + c.amount);
    final active = slices.where((s) => s.name == _selected).firstOrNull;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(tr('Расходы за месяц'),
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink)),
              ),
              Text(tr('потрачено'),
                  style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
          const SizedBox(height: 14),
          if (slices.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Text(tr('В этом месяце пока пусто'),
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink)),
                  const SizedBox(height: 6),
                  Text(tr('Нажмите «Расход» — сумма и категория, две секунды.'),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppColors.muted)),
                ],
              ),
            )
          else ...[
            Center(
              child: SizedBox(
                width: 196,
                height: 196,
                child: CustomPaint(
                  painter: _DonutPainter(slices, _selected),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${money(active?.amount ?? total)} $cur',
                            style: TextStyle(
                                fontFamily: displayFont,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -.4,
                                color: AppColors.ink)),
                        const SizedBox(height: 2),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 34),
                          child: Text(
                            active == null
                                ? tr('потрачено')
                                : '${active.name} · '
                                    '${(active.amount * 100 / total).round()}%',
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style:
                                TextStyle(fontSize: 12, color: AppColors.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            for (final s in slices) _legendRow(s, total),
          ],
        ],
      ),
    );
  }

  Widget _legendRow(CatSlice s, int total) {
    final on = s.name == _selected;
    return InkWell(
      onTap: () => setState(() => _selected = on ? null : s.name),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: on ? AppColors.inkA(.05) : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Color(s.color).withValues(alpha: .14),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Color(s.color),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(s.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 14, color: AppColors.ink)),
            ),
            SizedBox(
              width: 40,
              child: Text('${(s.amount * 100 / total).round()}%',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ),
            SizedBox(
              width: 92,
              child: Text('${money(s.amount)} $cur',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink)),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.slices, this.selected);

  final List<CatSlice> slices;
  final String? selected;

  static const _thickness = 26.0;
  static const _gap = .025; // радиан между сегментами

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold(0, (s, c) => s + c.amount);
    if (total <= 0) return;
    final rect = Rect.fromCircle(
        center: size.center(Offset.zero),
        radius: size.shortestSide / 2 - _thickness / 2);
    final gap = slices.length > 1 ? _gap : 0.0;
    var start = -math.pi / 2;
    for (final s in slices) {
      final sweep = s.amount / total * 2 * math.pi;
      final dim = selected != null && selected != s.name;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _thickness
        ..color = dim
            ? Color.lerp(Color(s.color), AppColors.card, .75)!
            : Color(s.color);
      canvas.drawArc(
          rect, start + gap / 2, math.max(sweep - gap, .001), false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.slices != slices || old.selected != selected;
}

/// Доходы месяца: получено, ожидается, прогноз и список.
class _IncomeCard extends StatelessWidget {
  const _IncomeCard({
    required this.summary,
    required this.monthKey,
    required this.onOpen,
    required this.onAdd,
  });

  final HomeSummary summary;
  final String monthKey;
  final VoidCallback onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final lines = s.incomes;
    final forecast = s.received + s.expected;
    final maxLine = lines.fold(1, (m, l) => math.max(m, l.amount));
    final prevMonth = monthNum(addMonths(monthKey, -1));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Expanded(
              child: InkWell(
                onTap: onOpen,
                child: _cardTitle(tr('Доходы'),
                    tr('зарплата, разовые, пассивные'), Icons.work_outline),
              ),
            ),
            TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 18),
              label: Text(tr('Доход')),
              style: TextButton.styleFrom(foregroundColor: AppColors.income),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _figure(tr('Получено'), '+${money(s.received)} $cur',
                color: AppColors.income),
            _figure(tr('Ожидается'), '${money(s.expected)} $cur',
                color: AppColors.muted),
          ]),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: forecast <= 0 ? 0 : s.received / forecast,
              minHeight: 6,
              backgroundColor: AppColors.inkA(.07),
              color: AppColors.income,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                    tr('Прогноз {amount}',
                        {'amount': '${money(forecast)} $cur'}),
                    style: TextStyle(fontSize: 12, color: AppColors.muted)),
              ),
              Text(
                  forecast <= 0
                      ? '0%'
                      : '${(s.received * 100 / forecast).round()}%',
                  style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
          if (lines.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(tr('Доходов пока нет — нажмите «+ Доход».'),
                  style: TextStyle(fontSize: 13, color: AppColors.muted)),
            ),
          for (final l in lines) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.received
                        ? l.title
                        : tr('{title} · ожидается', {'title': l.title}),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 14,
                        color: l.received ? AppColors.ink : AppColors.muted),
                  ),
                ),
                Text('${money(l.amount)} $cur',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: l.received ? AppColors.ink : AppColors.muted)),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: l.amount / maxLine,
                minHeight: 4,
                backgroundColor: AppColors.inkA(.05),
                color: l.received ? AppColors.income : AppColors.inkA(.25),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Divider(height: 1, color: AppColors.inkA(.07)),
          const SizedBox(height: 10),
          Text(
            tr(
                '{inMonth}: {amount} · '
                'ожидаемые деньги не входят в дневной лимит',
                {
                  'inMonth': _monthsIn[prevMonth - 1],
                  'amount': '${money(s.prevIncome)} $cur',
                }),
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  /// «В январе» … «В декабре» — целыми фразами, в других языках
  /// предлог и падеж свои.
  static List<String> get _monthsIn => [
        tr('В январе'),
        tr('В феврале'),
        tr('В марте'),
        tr('В апреле'),
        tr('В мае'),
        tr('В июне'),
        tr('В июле'),
        tr('В августе'),
        tr('В сентябре'),
        tr('В октябре'),
        tr('В ноябре'),
        tr('В декабре'),
      ];
}
