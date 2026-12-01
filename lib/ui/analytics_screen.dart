import 'package:flutter/material.dart';
import 'package:pinch_l10n/pinch_l10n.dart';

import '../data/budget_data.dart';
import '../services/budget_math.dart';
import '../services/capital.dart';
import '../services/fmt.dart';
import 'app_colors.dart';
import 'savings_ui.dart';
import 'widgets.dart';

/// «Аналитика»: расход по месяцам, инсайт и раскладка по категориям
/// с дельтами к прошлому месяцу.
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({
    super.key,
    required this.data,
    required this.keys,
    required this.monthKey,
    required this.stats,
    required this.insight,
    required this.onOpenCat,
    required this.cushion,
    required this.onOpenSavings,
  });

  final BudgetData data;
  final List<String> keys;
  final String monthKey;
  final MonthStats stats;
  final ({String title, String body})? insight;
  final void Function(String name) onOpenCat;

  /// Подушка от текущего капитала.
  final Cushion cushion;
  final VoidCallback onOpenSavings;

  @override
  Widget build(BuildContext context) {
    final bars = [
      for (final k in keys)
        (
          key: k,
          value: sumOf(txsOfMonth(data, k), income: false),
          label: monthsShort[monthNum(k) - 1],
        ),
    ];
    var maxBar = 1;
    var total = 0;
    for (final b in bars) {
      if (b.value > maxBar) maxBar = b.value;
      total += b.value;
    }
    final avg = (total / bars.length).round();

    final insightTitle = insight?.title ?? tr('Данных пока мало');
    final insightBody = insight?.body ??
        tr('Запишите траты за пару недель — покажу, что выросло и где можно '
            'поджаться.');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      children: [
        CushionCard(
          cushion: cushion,
          deferArticle: data.articleById(data.deferArticleId)?.name,
          onOpenSettings: onOpenSavings,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
          decoration: cardDecoration(radius: 22),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(tr('Расход по месяцам'),
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.muted)),
                  Text(
                      tr('в среднем {amount}',
                          {'amount': '${money(avg)} $cur'}),
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink)),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 150,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 10,
                  children: [
                    for (final b in bars)
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                                tr('{n}к',
                                    {'n': money((b.value / 1000).round())}),
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.muted)),
                            const SizedBox(height: 6),
                            FractionallySizedBox(
                              widthFactor: 1,
                              child: Container(
                                height:
                                    (b.value / maxBar * 118).clamp(7.0, 118.0),
                                decoration: BoxDecoration(
                                  color: b.key == monthKey
                                      ? AppColors.accent
                                      : AppColors.inkA(.13),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6),
                                    bottom: Radius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final b in bars)
                    Expanded(
                      child: Text(
                        b.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: b.key == monthKey
                              ? AppColors.ink
                              : AppColors.faint,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            color: const Color(0xFFE8A33D).withValues(alpha: .14),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(insightTitle,
                  style: TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink)),
              const SizedBox(height: 5),
              Text(insightBody,
                  style: TextStyle(
                      fontSize: 12.5, height: 1.5, color: AppColors.secondary)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(tr('Куда ушли деньги'),
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.ink)),
        const SizedBox(height: 4),
        for (final r in stats.rows)
          CatRowTile(
            row: r,
            trailing: r.delta,
            trailingColor: r.deltaUp == null
                ? AppColors.muted
                : (r.deltaUp! ? AppColors.red : AppColors.accent),
            onTap: () => onOpenCat(r.name),
          ),
      ],
    );
  }
}
