import 'package:flutter/material.dart';
import 'package:pinch_l10n/pinch_l10n.dart';

import '../data/budget_data.dart';
import '../data/budget_tx.dart';
import '../services/budget_math.dart';
import '../services/fmt.dart';
import 'app_colors.dart';
import 'monthly_screen.dart';

/// Вид раздела «Расходы».
enum SpendMode { daily, monthly, planned }

/// «Расходы»: переключатель «Повседневные / Ежемесячные / Запланированные».
/// Повседневные — записи месяца по дням, поиск, тап — редактирование;
/// ежемесячные — [monthlyView], запланированные — [plannedView].
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.data,
    required this.monthKey,
    required this.search,
    required this.onOpenTx,
    required this.onChanged,
    required this.mode,
    required this.onMode,
    required this.monthlyView,
    required this.plannedView,
  });

  final SpendMode mode;
  final ValueChanged<SpendMode> onMode;
  final Widget monthlyView;
  final Widget plannedView;

  final BudgetData data;
  final String monthKey;
  final TextEditingController search;
  final void Function(BudgetTx tx) onOpenTx;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final q = search.text.trim().toLowerCase();
    final filtered = [
      for (final t in txsOfMonth(data, monthKey))
        // Оплаты ежемесячных платежей и пассивные доходы ведутся
        // на своих вкладках.
        if (!t.isLinked &&
            (q.isEmpty ||
                t.title.toLowerCase().contains(q) ||
                t.cat.toLowerCase().contains(q)))
          t,
    ];
    final dates = {for (final t in filtered) t.date}.toList()
      ..sort((a, b) => b.compareTo(a));

    final switcher = Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<SpendMode>(
          showSelectedIcon: false,
          segments: [
            for (final (m, label) in [
              (SpendMode.daily, tr('Повседневные')),
              (SpendMode.monthly, tr('Ежемесячные')),
              (SpendMode.planned, tr('Запланированные')),
            ])
              ButtonSegment(
                value: m,
                // Три подписи не всегда влезают в ширину телефона.
                label: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
              ),
          ],
          selected: {mode},
          onSelectionChanged: (s) => onMode(s.first),
          style: segmentStyle(),
        ),
      ),
    );
    switch (mode) {
      case SpendMode.monthly:
        return Column(children: [switcher, Expanded(child: monthlyView)]);
      case SpendMode.planned:
        return Column(children: [switcher, Expanded(child: plannedView)]);
      case SpendMode.daily:
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        switcher,
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: TextField(
            controller: search,
            onChanged: (_) => onChanged(),
            style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: AppColors.ink),
            decoration: InputDecoration(
              hintText: tr('Поиск по названию или категории'),
              hintStyle: TextStyle(color: AppColors.hint),
              filled: true,
              fillColor: AppColors.card,
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.inkA(.09)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.accent),
              ),
            ),
          ),
        ),
        Expanded(
          child: dates.isEmpty
              ? Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 40, horizontal: 30),
                  child: Column(
                    children: [
                      Text(
                          q.isEmpty
                              ? tr('Расходов пока нет')
                              : tr('Ничего не нашлось'),
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink)),
                      const SizedBox(height: 6),
                      Text(
                        q.isEmpty
                            ? tr('Нажмите «Расход», введите сумму и выберите '
                                'категорию.')
                            : tr(
                                'Попробуйте другое слово или переключите месяц.'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 13, height: 1.5, color: AppColors.muted),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
                  children: [
                    for (final d in dates) ..._dayGroup(d, filtered),
                  ],
                ),
        ),
      ],
    );
  }

  static String _initials(BudgetTx t) {
    if (t.isIncome) return tr('Пр');
    if (t.cat.isEmpty) return '—';
    return t.cat.length >= 2 ? t.cat.substring(0, 2) : t.cat;
  }

  List<Widget> _dayGroup(String date, List<BudgetTx> filtered) {
    final items = [
      for (final t in filtered)
        if (t.date == date) t
    ];
    var net = 0;
    for (final t in items) {
      net += t.isIncome ? t.amount : -t.amount;
    }
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(2, 18, 2, 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(dayLabel(date).toUpperCase(),
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: .6,
                    color: AppColors.muted)),
            Text(
              '${net > 0 ? '+' : '−'}${money(net.abs())} $cur',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: net > 0 ? AppColors.accent : AppColors.red),
            ),
          ],
        ),
      ),
      for (final t in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: InkWell(
            onTap: () => onOpenTx(t),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.inkA(.05),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      _initials(t),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: t.isIncome
                            ? AppColors.accent
                            : Color(data.colorOf(t.cat)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.ink)),
                        const SizedBox(height: 2),
                        Text(t.isIncome ? tr('Приход') : t.cat,
                            style: TextStyle(
                                fontSize: 12, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  Text(
                    '${t.isIncome ? '+' : '−'}${money(t.amount)} $cur',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: t.isIncome ? AppColors.accent : AppColors.ink),
                  ),
                ],
              ),
            ),
          ),
        ),
    ];
  }
}
