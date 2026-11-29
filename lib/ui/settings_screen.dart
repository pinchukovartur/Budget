import 'package:flutter/material.dart';
import 'package:pinch_l10n/pinch_l10n.dart';

import '../data/budget_data.dart';
import '../data/category.dart';
import '../services/fmt.dart';
import 'app_colors.dart';
import 'language_sheet.dart';
import 'widgets.dart';

/// «Настройки»: плановый доход, категории с лимитами, прочее.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.data,
    required this.spentThisMonth,
    required this.onOpenIncome,
    required this.onOpenCat,
    required this.onNewCat,
    required this.onToggleReminder,
    required this.onToggleTips,
    required this.onToggleTheme,
    required this.onAddWidget,
    required this.onOpenCurrency,
    required this.onOpenLanguage,
    required this.onReset,
    required this.onBackupSave,
    required this.onBackupRestore,
    required this.onExportText,
  });

  final BudgetData data;

  /// Потрачено по категориям в текущем месяце — для правой колонки.
  final Map<String, int> spentThisMonth;
  final VoidCallback onOpenIncome;
  final void Function(Category cat) onOpenCat;
  final VoidCallback onNewCat;
  final VoidCallback onToggleReminder;
  final VoidCallback onToggleTips;
  final VoidCallback onToggleTheme;
  final VoidCallback onAddWidget;
  final VoidCallback onOpenCurrency;
  final VoidCallback onOpenLanguage;
  final VoidCallback onReset;
  final VoidCallback onBackupSave;
  final VoidCallback onBackupRestore;
  final VoidCallback onExportText;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      children: [
        Container(
          decoration: cardDecoration(),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _row(
                onTap: onOpenIncome,
                divider: true,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(tr('Плановый доход в месяц'),
                          style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.ink)),
                    ),
                    Text('${money(data.plan)} $cur',
                        style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink)),
                    const SizedBox(width: 8),
                    _chevron(),
                  ],
                ),
              ),
              _row(
                divider: true,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(tr('Начало месяца'),
                          style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.ink)),
                    ),
                    Text(tr('1 числа'),
                        style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.muted)),
                  ],
                ),
              ),
              _row(
                onTap: onOpenCurrency,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(tr('Валюта'),
                          style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.ink)),
                    ),
                    Text(
                        '${AppCurrency.of(data.currency).symbol} '
                        '${inSentence(AppCurrency.of(data.currency).title)}',
                        style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.muted)),
                    const SizedBox(width: 8),
                    _chevron(),
                  ],
                ),
              ),
              _row(
                onTap: onOpenLanguage,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(tr('Язык'),
                          style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.ink)),
                    ),
                    Text(languageLabel(data.language),
                        style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.muted)),
                    const SizedBox(width: 8),
                    _chevron(),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(tr('Категории'),
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink)),
            Text(tr('потрачено · лимит'),
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.muted)),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: cardDecoration(),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final c in data.cats)
                _row(
                  onTap: () => onOpenCat(c),
                  divider: true,
                  child: Row(
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: Color(c.color),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.name,
                                style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.ink)),
                            const SizedBox(height: 2),
                            Text(
                              c.limit > 0
                                  ? tr('лимит {amount}',
                                      {'amount': '${money(c.limit)} $cur'})
                                  : tr('без лимита'),
                              style: TextStyle(
                                  fontSize: 12, color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        spentThisMonth.containsKey(c.name)
                            ? '${money(spentThisMonth[c.name]!)} $cur'
                            : '—',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink),
                      ),
                      const SizedBox(width: 8),
                      _chevron(),
                    ],
                  ),
                ),
              _row(
                onTap: onNewCat,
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
                    Text(tr('Добавить категорию'),
                        style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(tr('Данные'),
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondary)),
        ),
        Container(
          decoration: cardDecoration(),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _actionRow(
                  Icons.save_alt,
                  tr('Сохранить резервную копию'),
                  tr('JSON в «Загрузки» — для переноса и восстановления'),
                  onBackupSave,
                  divider: true),
              _actionRow(
                  Icons.settings_backup_restore,
                  tr('Восстановить из копии'),
                  tr('Заменит все текущие данные'),
                  onBackupRestore,
                  divider: true),
              _actionRow(
                  Icons.description_outlined,
                  tr('Экспорт в TXT'),
                  tr('Читаемая выгрузка: платежи, накопления, все записи'),
                  onExportText),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: cardDecoration(),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _row(
                onTap: onAddWidget,
                divider: true,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr('Виджет на рабочий стол'),
                              style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.ink)),
                          Text(tr('Дневной лимит, траты и платежи'),
                              style: TextStyle(
                                  fontSize: 12.5, color: AppColors.muted)),
                        ],
                      ),
                    ),
                    _chevron(),
                  ],
                ),
              ),
              _row(
                onTap: onToggleTheme,
                divider: true,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(tr('Тёмная тема'),
                          style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.ink)),
                    ),
                    _toggle(data.darkTheme),
                  ],
                ),
              ),
              _row(
                onTap: onToggleReminder,
                divider: true,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(tr('Напоминание записать траты'),
                          style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.ink)),
                    ),
                    _toggle(data.reminder),
                  ],
                ),
              ),
              _row(
                onTap: onToggleTips,
                divider: true,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr('Советы на Главной'),
                              style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.ink)),
                          Text(tr('Подсказки по накоплениям и бюджету'),
                              style: TextStyle(
                                  fontSize: 12.5, color: AppColors.muted)),
                        ],
                      ),
                    ),
                    _toggle(data.showTips),
                  ],
                ),
              ),
              _row(
                onTap: onReset,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(tr('Сбросить все данные'),
                          style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.red)),
                    ),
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

  Widget _row(
      {required Widget child, VoidCallback? onTap, bool divider = false}) {
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: divider
          ? BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.inkA(.06))))
          : null,
      child: child,
    );
    return onTap == null ? content : InkWell(onTap: onTap, child: content);
  }

  Widget _actionRow(IconData icon, String title, String sub, VoidCallback onTap,
          {bool divider = false}) =>
      _row(
        onTap: onTap,
        divider: divider,
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.ink)),
                  const SizedBox(height: 2),
                  Text(sub,
                      style: TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
            _chevron(),
          ],
        ),
      );

  Widget _toggle(bool on) => AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 44,
        height: 26,
        padding: const EdgeInsets.all(3),
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: on ? AppColors.accent : AppColors.inkA(.15),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
              color: AppColors.onAccent, shape: BoxShape.circle),
        ),
      );

  Widget _chevron() => Text('›',
      style: TextStyle(
          fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.chevron));
}
