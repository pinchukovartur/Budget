import 'package:pinch_l10n/pinch_l10n.dart';
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'widgets.dart';

/// Разделы приложения. Первые пять — нижняя навигация, остальные открываются
/// из «Ещё» и возвращаются в него кнопкой «Назад».
enum AppTab {
  daily,

  /// Календарь месяца: траты по дням, платежи, доходы, план.
  calendar,
  home,
  income,
  more,
  accounts,
  stats,
  settings;

  String get title => switch (this) {
        daily => tr('Расходы'),
        calendar => tr('Календарь'),
        home => tr('Главная'),
        income => tr('Доходы'),
        more => tr('Ещё'),
        accounts => tr('Счета и накопления'),
        stats => tr('Статистика'),
        settings => tr('Настройки'),
      };

  bool get isSub => index > AppTab.more.index;
}

/// Шапка раздела: заголовок, «Назад» для подразделов «Ещё»,
/// переключатель месяца для основных вкладок.
class SectionAppBar extends StatelessWidget {
  const SectionAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.month,
  });

  final String title;
  final VoidCallback? onBack;
  final MonthSwitcher? month;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Padding(
        padding: EdgeInsets.fromLTRB(onBack != null ? 4 : 16, 4, 8, 4),
        child: Row(
          children: [
            if (onBack != null)
              IconButton(
                onPressed: onBack,
                tooltip: tr('Назад'),
                icon: Icon(Icons.arrow_back, color: AppColors.ink),
              ),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontFamily: displayFont,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.2,
                    color: AppColors.ink),
              ),
            ),
            if (month != null) month!,
          ],
        ),
      ),
    );
  }
}

/// Компактный переключатель месяца: ‹ Март ›.
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    super.key,
    required this.label,
    required this.canPrev,
    required this.canNext,
    required this.onPrev,
    required this.onNext,
  });

  final String label;
  final bool canPrev;
  final bool canNext;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        roundIconButton('‹', enabled: canPrev, onTap: onPrev),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(label,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink)),
        ),
        roundIconButton('›', enabled: canNext, onTap: onNext),
      ],
    );
  }
}

/// Основные разделы в порядке страниц и кнопок нижней панели.
const mainTabs = [
  AppTab.daily,
  AppTab.calendar,
  AppTab.home,
  AppTab.income,
  AppTab.more,
];

/// Основной раздел, к которому относится [tab]: подразделы «Ещё» — к нему.
AppTab mainOf(AppTab tab) => tab.isSub ? AppTab.more : tab;

/// Нижняя навигация как в QuizExcellence: выбранная кнопка шире остальных,
/// приподнята над панелью и едет вслед за страницами при свайпе. Свайп по
/// самой панели листает страницы.
class AppTabBar extends StatefulWidget {
  const AppTabBar({
    super.key,
    required this.controller,
    required this.tab,
    required this.onTab,
    required this.onDragStart,
    required this.onDragTo,
    required this.onDragEnd,
    this.badges = const {},
  });

  final PageController controller;
  final AppTab tab;
  final ValueChanged<AppTab> onTab;
  final VoidCallback onDragStart;
  final ValueChanged<double> onDragTo;
  final ValueChanged<int> onDragEnd;

  /// Счётчики на иконках вкладок (например, просроченные платежи).
  final Map<AppTab, int> badges;

  /// Во сколько раз выбранная кнопка шире обычной.
  static const double activeScale = 1.5;

  static const double height = 64;

  /// На сколько поднимается выбранная кнопка.
  static const double lift = 18;

  @override
  State<AppTabBar> createState() => _AppTabBarState();
}

class _AppTabBarState extends State<AppTabBar> {
  double? _dragFrom;
  double _dragDx = 0;

  /// Положение страниц дробным номером: 2.4 — между третьей и четвёртой.
  double get _position {
    final c = widget.controller;
    if (c.hasClients && c.position.haveDimensions) {
      return c.page ?? mainTabs.indexOf(mainOf(widget.tab)).toDouble();
    }
    return mainTabs.indexOf(mainOf(widget.tab)).toDouble();
  }

  double _unit(double width) =>
      width / (mainTabs.length - 1 + AppTabBar.activeScale);

  void _onDragStart(DragStartDetails d) {
    _dragFrom = _position;
    _dragDx = 0;
    widget.onDragStart();
  }

  void _onDragUpdate(DragUpdateDetails d, double width) {
    final from = _dragFrom;
    if (from == null) return;
    _dragDx += d.delta.dx;
    final last = (mainTabs.length - 1).toDouble();
    widget.onDragTo((from + _dragDx / _unit(width)).clamp(0, last));
  }

  void _onDragEnd(DragEndDetails d) {
    final from = _dragFrom;
    if (from == null) return;
    _dragFrom = null;
    // Встаём на ближайшую страницу; рывок — минимум на соседнюю.
    var index = _position.round();
    if (index == from.round()) {
      if (_dragDx > 20) {
        index += 1;
      } else if (_dragDx < -20) {
        index -= 1;
      }
    }
    widget.onDragEnd(index.clamp(0, mainTabs.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.tabBar,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding:
          EdgeInsets.fromLTRB(8, 0, 8, MediaQuery.paddingOf(context).bottom),
      child: SizedBox(
        height: AppTabBar.height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return GestureDetector(
              onHorizontalDragStart: _onDragStart,
              onHorizontalDragUpdate: (d) => _onDragUpdate(d, width),
              onHorizontalDragEnd: _onDragEnd,
              child: AnimatedBuilder(
                animation: widget.controller,
                builder: (context, _) => _tabs(width),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _tabs(double width) {
    final n = mainTabs.length;
    final position = _position.clamp(0, n - 1).toDouble();
    final unit = _unit(width);
    final weights = [
      for (var i = 0; i < n; i++)
        (1 - (position - i).abs()).clamp(0.0, 1.0).toDouble(),
    ];
    final widths = [
      for (final w in weights) unit * (1 + (AppTabBar.activeScale - 1) * w),
    ];
    final lefts = <double>[0];
    for (var i = 1; i < n; i++) {
      lefts.add(lefts[i - 1] + widths[i - 1]);
    }
    // Приподнятая плашка выбранной кнопки — между двумя соседними.
    final i = position.floor().clamp(0, n - 2);
    final f = position - i;
    final pillLeft = lefts[i] + (lefts[i + 1] - lefts[i]) * f;
    final pillWidth = widths[i] + (widths[i + 1] - widths[i]) * f;
    const pillInset = 6.0;
    // Рамка уменьшена на 15% относительно своего центра.
    const pillScale = .85;
    const pillTop = -AppTabBar.lift, pillBottom = AppTabBar.height - 8;
    final pillW = (pillWidth - pillInset * 2) * pillScale;
    const pillH = (pillBottom - pillTop) * pillScale;
    final pillCx = pillLeft + pillWidth / 2;
    const pillCy = (pillTop + pillBottom) / 2;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: pillCx - pillW / 2,
          width: pillW,
          top: pillCy - pillH / 2,
          height: pillH,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.homeButton, width: 2),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: .25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                    spreadRadius: -2),
              ],
            ),
          ),
        ),
        Row(
          children: [
            for (var k = 0; k < n; k++)
              SizedBox(
                width: widths[k],
                child: _tab(mainTabs[k], weights[k]),
              ),
          ],
        ),
      ],
    );
  }

  Widget _tab(AppTab id, double weight) {
    final badge = widget.badges[id] ?? 0;
    return Semantics(
      label: id == AppTab.more ? tr('Ещё') : id.title,
      button: true,
      selected: weight > .5,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onTab(id),
        child: Transform.translate(
          // Выбранная иконка поднимается вместе с плашкой.
          offset: Offset(0, -(AppTabBar.lift / 2 + 2) * weight),
          child: Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Opacity(
                  opacity: .8 + .2 * weight,
                  child: id == AppTab.calendar
                      // Картинки в стиле остальных иконок пока нет.
                      ? Icon(Icons.calendar_month_rounded,
                          size: 30 + 9 * weight, color: AppColors.accent)
                      : Image.asset(
                          'assets/icons/nav/${id.name}.png',
                          width: 32 + 10 * weight,
                          height: 32 + 10 * weight,
                          filterQuality: FilterQuality.medium,
                        ),
                ),
                if (badge > 0)
                  Positioned(
                    top: -4,
                    right: -6,
                    child: Container(
                      constraints:
                          const BoxConstraints(minWidth: 16, minHeight: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.red,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('$badge',
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onAccent)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Плавающая кнопка действия вкладки («Расход», «Платёж»…).
class AppFab extends StatelessWidget {
  const AppFab({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: onTap,
      backgroundColor: AppColors.accent,
      foregroundColor: AppColors.onAccent,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      icon: const Icon(Icons.add, size: 24),
      label: Text(label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
    );
  }
}

/// «Ещё»: список дополнительных разделов.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.onTab, required this.subtitles});

  final ValueChanged<AppTab> onTab;

  /// Подписи под пунктами — вычисляются оболочкой из данных.
  final Map<AppTab, String> subtitles;

  static const _rows = [
    (AppTab.accounts, Icons.savings_outlined),
    (AppTab.stats, Icons.pie_chart_outline),
    (AppTab.settings, Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      children: [
        Container(
          decoration: cardDecoration(),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < _rows.length; i++)
                _row(_rows[i].$1, _rows[i].$2, divider: i > 0),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(AppTab id, IconData icon, {required bool divider}) {
    final sub = subtitles[id];
    return InkWell(
      onTap: () => onTab(id),
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: divider
              ? Border(top: BorderSide(color: AppColors.inkA(.07)))
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: AppColors.secondary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(id.title,
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.ink)),
                  if (sub != null)
                    Text(sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: AppColors.muted)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 20, color: AppColors.chevron),
          ],
        ),
      ),
    );
  }
}

/// Заглушка раздела, который есть в дизайне, но ещё не реализован.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          decoration: cardDecoration(),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, size: 26, color: AppColors.muted),
              ),
              const SizedBox(height: 14),
              Text(title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink)),
              const SizedBox(height: 6),
              Text(text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 14, height: 1.45, color: AppColors.secondary)),
            ],
          ),
        ),
      ],
    );
  }
}
