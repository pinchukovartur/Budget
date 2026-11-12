import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/article.dart';
import '../data/budget_data.dart';
import '../data/category.dart';
import '../data/passive.dart';
import '../data/payment.dart';
import '../services/fmt.dart';
import '../services/payments.dart';
import 'app_colors.dart';
import 'sheets.dart';
import 'widgets.dart';

const _articleIcons = <String, IconData>{
  'house': Icons.home_outlined,
  'car': Icons.directions_car_outlined,
  'baby': Icons.child_friendly_outlined,
  'trees': Icons.park_outlined,
  'plug-zap': Icons.bolt_outlined,
  'paw-print': Icons.pets_outlined,
  'sprout': Icons.eco_outlined,
  'graduation-cap': Icons.school_outlined,
  'heart-pulse': Icons.monitor_heart_outlined,
  'plane': Icons.flight_outlined,
  'dumbbell': Icons.fitness_center,
  'gift': Icons.card_giftcard_outlined,
};

IconData articleIcon(String key) => _articleIcons[key] ?? Icons.folder_outlined;

/// Цвета статусов из токенов дизайн-системы (--status-*-fg / -bg).
({String label, Color fg, Color bg}) _statusStyle(PayStatus s,
        {bool saving = false}) =>
    switch (s) {
      PayStatus.paid => (
          label: saving ? 'Отложено' : 'Оплачено',
          fg: AppColors.okFg,
          bg: AppColors.okBg
        ),
      PayStatus.pending => (
          label: 'Ожидает',
          fg: AppColors.warnFg,
          bg: AppColors.warnBg
        ),
      PayStatus.overdue => (
          label: 'Просрочено',
          fg: AppColors.badFg,
          bg: AppColors.badBg
        ),
    };

String dueText(PaymentRow r, String monthKey) {
  final gen = monthsGen[monthNum(monthKey) - 1];
  final saving = r.payment.saving;
  if (r.tx != null) {
    return '${saving ? 'отложено' : 'оплачено'} '
        '${int.parse(r.tx!.date.substring(8, 10))} $gen';
  }
  final prefix = r.status == PayStatus.overdue
      ? 'просрочено с'
      : saving
          ? 'взнос до'
          : 'до';
  return '$prefix ${r.payment.due} $gen';
}

Widget iconTile(IconData icon, int color, {double size = 40}) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Color(color).withValues(alpha: .14),
        borderRadius: BorderRadius.circular(size * .3),
      ),
      child: Icon(icon, size: size * .5, color: Color(color)),
    );

enum _Filter { all, open, paid }

/// «Ежемесячные»: платежи месяца, сгруппированные по статьям бюджета.
class MonthlyScreen extends StatefulWidget {
  const MonthlyScreen({
    super.key,
    required this.data,
    required this.monthKey,
    required this.todayIso,
    required this.onPay,
    required this.onAddPayment,
    required this.onArticle,
    required this.onAddSaving,
  });

  final BudgetData data;
  final String monthKey;
  final String todayIso;
  final void Function(PaymentRow row) onPay;

  /// id статьи, в которую добавить платёж; пустая строка — без статьи.
  final void Function(String articleId) onAddPayment;

  /// null — новая статья.
  final void Function(Article? article) onArticle;

  /// Новое накопление.
  final VoidCallback onAddSaving;

  @override
  State<MonthlyScreen> createState() => _MonthlyScreenState();
}

class _MonthlyScreenState extends State<MonthlyScreen> {
  _Filter _filter = _Filter.all;

  bool _show(PaymentRow r) => switch (_filter) {
        _Filter.all => true,
        _Filter.open => r.tx == null,
        _Filter.paid => r.tx != null,
      };

  @override
  Widget build(BuildContext context) {
    final rows = paymentRows(widget.data, widget.monthKey, widget.todayIso);
    final totals = monthlyTotals(rows);
    final groups = groupByArticle(widget.data, rows);
    final savings = savingRows(widget.data, widget.monthKey, widget.todayIso);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(),
          child: Row(
            children: [
              for (final (label, value) in [
                ('План', totals.plan),
                ('Оплачено', totals.paid),
                ('Осталось', totals.left),
              ])
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: TextStyle(
                              fontSize: 12, color: AppColors.secondary)),
                      const SizedBox(height: 2),
                      Text('${money(value)} $cur',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SegmentedButton<_Filter>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: _Filter.all, label: Text('Все')),
            ButtonSegment(value: _Filter.open, label: Text('К оплате')),
            ButtonSegment(value: _Filter.paid, label: Text('Оплачено')),
          ],
          selected: {_filter},
          onSelectionChanged: (s) => setState(() => _filter = s.first),
          style: segmentStyle(),
        ),
        const SizedBox(height: 12),
        _savingsCard(savings),
        for (final g in groups) ...[
          const SizedBox(height: 12),
          _groupCard(g),
        ],
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => widget.onArticle(null),
            icon: const Icon(Icons.create_new_folder_outlined, size: 20),
            label: const Text('Новая статья расходов',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.ink,
              backgroundColor: AppColors.card,
              side: BorderSide(color: AppColors.inkA(.12)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Статья группирует платежи и задаёт лимит. '
          'Категория нужна для статистики.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    );
  }

  Widget _groupCard(ArticleGroup g) {
    final a = g.article;
    final visible = g.rows.where(_show).toList();
    final limit = a?.limit ?? 0;
    final divider = BorderSide(color: AppColors.inkA(.07));

    return Container(
      decoration: cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: a == null ? null : () => widget.onArticle(a),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
              child: Row(
                children: [
                  iconTile(
                    a == null ? Icons.more_horiz : articleIcon(a.icon),
                    a?.color ?? 0xFF5A6B85,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a?.name ?? 'Без статьи',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink)),
                        Text(
                          paymentsCount(g.rows.length) +
                              (limit > 0
                                  ? ' · лимит ${money(limit)} $cur'
                                  : ''),
                          style:
                              TextStyle(fontSize: 13, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  Text('${money(g.total)} $cur',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink)),
                  if (a != null)
                    Icon(Icons.chevron_right,
                        size: 20, color: AppColors.chevron),
                ],
              ),
            ),
          ),
          if (limit > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: _LimitBar(paid: g.paid, open: g.open, limit: limit),
            ),
          for (final r in visible) _paymentRow(r),
          if (g.rows.isEmpty)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(border: Border(top: divider)),
              child: Text(
                'Платежей пока нет. Добавьте первый — он будет повторяться '
                'каждый месяц.',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(border: Border(top: divider)),
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => widget.onAddPayment(a?.id ?? ''),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Добавить платёж',
                  style:
                      TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
              style: TextButton.styleFrom(foregroundColor: AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }

  /// Накопления месяца: взносы, прогресс к цели, кнопка «Добавить».
  Widget _savingsCard(List<PaymentRow> rows) {
    final visible = rows.where(_show).toList();
    final active = rows.where((r) => r.tx != null || !r.paused);
    final plan = active.fold(0, (s, r) => s + r.amount);
    final saved =
        rows.where((r) => r.tx != null).fold(0, (s, r) => s + r.amount);
    final divider = BorderSide(color: AppColors.inkA(.07));

    return Container(
      decoration: cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                iconTile(Icons.savings_outlined, savingColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Накопления',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink)),
                      Text(
                        rows.isEmpty
                            ? 'откладывайте 10–20% дохода'
                            : '${goalsCount(rows.length)} · отложено '
                                '${money(saved)} из ${money(plan)} $cur',
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          for (final r in visible) _savingRow(r),
          if (rows.isEmpty)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(border: Border(top: divider)),
              child: Text(
                'Подушка, отпуск, крупная покупка — задайте взнос в месяц '
                'и цель. Отложенное не считается расходом, но уменьшает '
                'свободные деньги.',
                style: TextStyle(
                    fontSize: 13, height: 1.4, color: AppColors.muted),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(border: Border(top: divider)),
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: widget.onAddSaving,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Добавить накопление',
                  style:
                      TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
              style: TextButton.styleFrom(foregroundColor: const Color(savingColor)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _savingRow(PaymentRow r) {
    final p = r.payment;
    final st = _statusStyle(r.status, saving: true);
    final total = savedTotal(widget.data, p.id, widget.monthKey);
    final muted = r.tx != null || r.paused;
    return InkWell(
      onTap: () => widget.onPay(r),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.inkA(.07))),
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
                      Text(p.title + (r.paused ? ' · пауза' : ''),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: AppColors.ink)),
                      Text(
                        r.paused && r.tx == null
                            ? 'приостановлено · накоплено ${money(total)} $cur'
                            : '${dueText(r, widget.monthKey)} · накоплено '
                                '${money(total)}'
                                '${p.goal > 0 ? ' из ${money(p.goal)}' : ''} $cur',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${money(r.amount)} $cur',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: muted ? AppColors.muted : AppColors.ink,
                          decoration: r.paused && r.tx == null
                              ? TextDecoration.lineThrough
                              : null,
                        )),
                    if (!r.paused || r.tx != null) ...[
                      const SizedBox(height: 4),
                      statusBadge(st),
                    ],
                  ],
                ),
              ],
            ),
            if (p.goal > 0) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: (total / p.goal).clamp(0.0, 1.0),
                  minHeight: 5,
                  backgroundColor: AppColors.inkA(.07),
                  color: const Color(savingColor),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _paymentRow(PaymentRow r) {
    final p = r.payment;
    final st = _statusStyle(r.status);
    final muted = r.tx != null || r.paused;
    return InkWell(
      onTap: () => widget.onPay(r),
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.inkA(.07))),
        ),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: Color(widget.data.colorOf(p.cat)),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.title + (r.paused ? ' · пауза' : ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.ink)),
                  Text(
                    r.paused && r.tx == null
                        ? 'приостановлен'
                        : [
                            p.cat,
                            dueText(r, widget.monthKey),
                            if (widget.data.passiveById(p.fundedBy) != null)
                              'из «${widget.data.passiveById(p.fundedBy)!.title}»',
                          ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 13,
                        color: r.status == PayStatus.overdue && !r.paused
                            ? st.fg
                            : AppColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${money(r.amount)} $cur',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: muted ? AppColors.muted : AppColors.ink,
                      decoration: r.paused && r.tx == null
                          ? TextDecoration.lineThrough
                          : null,
                    )),
                if (!r.paused || r.tx != null) ...[
                  const SizedBox(height: 4),
                  statusBadge(st),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Цвет накоплений (категориальный «золотой» из дизайн-системы).
const savingColor = 0xFFC79A1E;

/// Стиль переключателей-сегментов (фильтры, «Повседневные/Запланированные»).
ButtonStyle segmentStyle() => SegmentedButton.styleFrom(
      visualDensity: VisualDensity.compact,
      selectedBackgroundColor: AppColors.card,
      selectedForegroundColor: AppColors.ink,
      foregroundColor: AppColors.secondary,
      backgroundColor: AppColors.inkA(.05),
      side: BorderSide(color: AppColors.inkA(.08)),
    );

Widget statusBadge(({String label, Color fg, Color bg}) st) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: st.bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(st.label,
          style: TextStyle(
              fontSize: 11.5, fontWeight: FontWeight.w600, color: st.fg)),
    );

/// Прогресс лимита статьи: оплачено + зарезервировано под неоплаченные.
class _LimitBar extends StatelessWidget {
  const _LimitBar(
      {required this.paid, required this.open, required this.limit});

  final int paid;
  final int open;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final over = paid + open > limit;
    final pct = (paid * 100 / limit).round();
    final paidFlex = paid.clamp(0, limit);
    final openFlex = open.clamp(0, limit - paidFlex);
    final restFlex = limit - paidFlex - openFlex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: SizedBox(
            height: 6,
            child: Row(
              children: [
                if (paidFlex > 0)
                  Expanded(
                    flex: paidFlex,
                    child: Container(
                        color: over ? AppColors.red : AppColors.accent),
                  ),
                if (openFlex > 0)
                  Expanded(
                    flex: openFlex,
                    child: Container(
                        color: (over ? AppColors.red : AppColors.accent)
                            .withValues(alpha: .3)),
                  ),
                if (restFlex > 0)
                  Expanded(
                      flex: restFlex,
                      child: Container(color: AppColors.inkA(.07))),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text('оплачено ${money(paid)} $cur',
                  style: TextStyle(fontSize: 12, color: AppColors.muted)),
            ),
            Text(
              over
                  ? 'сверх лимита ${money(paid + open - limit)} $cur'
                  : '$pct%',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: over ? AppColors.red : AppColors.muted),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Шторки

Widget fieldLabel(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.secondary)),
    );

Widget moneyField(TextEditingController c,
        {String? hint,
        bool autofocus = false,
        ValueChanged<String>? onChanged}) =>
    TextField(
      controller: c,
      autofocus: autofocus,
      onChanged: onChanged,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: TextStyle(
          fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.ink),
      decoration: sheetInput(hint: hint).copyWith(
        suffixText: cur,
        suffixStyle: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.chevron),
      ),
    );

/// Результат шторки статьи: сохранить или в архив.
class ArticleSheetResult {
  ArticleSheetResult.save({
    required this.name,
    required this.icon,
    required this.color,
    required this.limit,
  }) : archive = false;

  ArticleSheetResult.archive()
      : archive = true,
        name = '',
        icon = '',
        color = 0,
        limit = 0;

  final bool archive;
  final String name;
  final String icon;
  final int color;
  final int limit;
}

class ArticleSheet extends StatefulWidget {
  const ArticleSheet({super.key, this.existing, required this.takenNames});

  final Article? existing;

  /// Имена остальных активных статей — для проверки уникальности.
  final Set<String> takenNames;

  @override
  State<ArticleSheet> createState() => _ArticleSheetState();
}

class _ArticleSheetState extends State<ArticleSheet> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _limit = TextEditingController(
      text: (widget.existing?.limit ?? 0) > 0
          ? widget.existing!.limit.toString()
          : '');
  late String _icon = widget.existing?.icon ?? 'trees';
  late int _color = widget.existing?.color ?? articlePalette.last;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _limit.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Введите название');
      return;
    }
    if (widget.takenNames.contains(name)) {
      setState(() => _error = 'Такая статья уже есть');
      return;
    }
    Navigator.pop(
      context,
      ArticleSheetResult.save(
        name: name,
        icon: _icon,
        color: _color,
        limit: int.tryParse(_limit.text) ?? 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.existing == null;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: sheetGrip()),
          sheetHeader(context,
              isNew ? 'Новая статья' : 'Статья «${widget.existing!.name}»'),
          Text('Например: Деревня, Автомобиль, Дети, Животные',
              style: TextStyle(fontSize: 13, color: AppColors.muted)),
          const SizedBox(height: 14),
          Row(
            children: [
              iconTile(articleIcon(_icon), _color, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _name,
                  autofocus: isNew,
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                  style: TextStyle(fontSize: 15, color: AppColors.ink),
                  decoration: sheetInput(hint: 'Название статьи'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          fieldLabel('Иконка'),
          GridView.count(
            crossAxisCount: 6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            children: [
              for (final key in articleIconKeys)
                InkWell(
                  onTap: () => setState(() => _icon = key),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: key == _icon
                          ? AppColors.accent.withValues(alpha: .1)
                          : null,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: key == _icon
                              ? AppColors.accent
                              : AppColors.inkA(.09)),
                    ),
                    child: Icon(articleIcon(key),
                        size: 22,
                        color: key == _icon
                            ? AppColors.accent
                            : AppColors.secondary),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          fieldLabel('Цвет'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final color in articlePalette)
                GestureDetector(
                  onTap: () => setState(() => _color = color),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Color(color),
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 2,
                        color: _color == color
                            ? AppColors.ink
                            : Colors.transparent,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          fieldLabel('Месячный лимит (необязательно)'),
          moneyField(_limit, hint: 'без лимита'),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: TextStyle(fontSize: 13, color: AppColors.red)),
          ],
          const SizedBox(height: 18),
          accentButton(isNew ? 'Создать статью' : 'Сохранить', _save),
          if (!isNew) ...[
            const SizedBox(height: 8),
            dangerTextButton('В архив',
                () => Navigator.pop(context, ArticleSheetResult.archive())),
          ],
        ],
      ),
    );
  }
}

/// Новый ежемесячный платёж.
class PaymentDraft {
  PaymentDraft({
    required this.title,
    required this.amount,
    required this.due,
    required this.cat,
    required this.articleId,
    required this.repeat,
    required this.fundedBy,
  });

  final String title;
  final int amount;
  final int due;
  final String cat;
  final String articleId;
  final bool repeat;
  final String fundedBy;
}

/// Новый платёж или редактирование шаблона ([existing]).
class PaymentSheet extends StatefulWidget {
  const PaymentSheet({
    super.key,
    this.existing,
    required this.articles,
    required this.cats,
    required this.presetArticleId,
    required this.monthKey,
    required this.sources,
  });

  final Payment? existing;
  final List<Article> articles;
  final List<Category> cats;
  final String presetArticleId;
  final String monthKey;

  /// Источники пассивного дохода со свободным остатком.
  final List<({PassiveSource source, int free})> sources;

  @override
  State<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<PaymentSheet> {
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _amount =
      TextEditingController(text: widget.existing?.amount.toString());
  late final bool _util = widget.existing == null &&
      widget.articles
          .any((a) => a.id == widget.presetArticleId && a.name == 'ЖКХ');
  late int _due = widget.existing?.due ?? (_util ? 25 : 15);
  late String _cat = widget.existing?.cat ?? _defaultCat();
  late String _articleId = widget.existing?.articleId ?? widget.presetArticleId;
  late bool _repeat =
      widget.existing == null || widget.existing!.endMonth == null;
  late String _fundedBy =
      widget.sources.any((o) => o.source.id == widget.existing?.fundedBy)
          ? widget.existing!.fundedBy
          : '';
  String? _error;

  String _defaultCat() {
    final names = widget.cats.map((c) => c.name).toList();
    for (final n in [if (_util) 'Жильё', 'Прочее']) {
      if (names.contains(n)) return n;
    }
    return names.isEmpty ? '' : names.first;
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    final amount = int.tryParse(_amount.text) ?? 0;
    if (title.isEmpty || amount <= 0) {
      setState(() => _error = 'Введите название и сумму');
      return;
    }
    Navigator.pop(
      context,
      PaymentDraft(
        title: title,
        amount: amount,
        due: _due,
        cat: _cat,
        articleId: _articleId,
        repeat: _repeat,
        fundedBy: _fundedBy,
      ),
    );
  }

  Widget _sourceField() {
    final opt = widget.sources.where((o) => o.source.id == _fundedBy);
    final amount = int.tryParse(_amount.text) ?? 0;
    final short =
        opt.isEmpty ? 0 : amount - (opt.first.free < 0 ? 0 : opt.first.free);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldLabel('Источник оплаты'),
        DropdownButtonFormField<String>(
          initialValue: _fundedBy,
          isExpanded: true,
          decoration: sheetInput(),
          items: [
            const DropdownMenuItem(value: '', child: Text('Основной бюджет')),
            for (final o in widget.sources)
              DropdownMenuItem(
                value: o.source.id,
                child: Text(
                    '${o.source.title} · свободно ${money(o.free)} $cur',
                    overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) => setState(() => _fundedBy = v ?? ''),
        ),
        const SizedBox(height: 6),
        Text('Платёж остаётся в общей сумме расходов',
            style: TextStyle(fontSize: 12, color: AppColors.muted)),
        if (short > 0) ...[
          const SizedBox(height: 8),
          warningBox(
              'Не хватает ${money(short)} $cur',
              'Свободный остаток этого дохода меньше суммы платежа. '
                  'Разница будет оплачена из основного бюджета.'),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final gen = monthsGen[monthNum(widget.monthKey) - 1];
    final monthName = monthsNom[monthNum(widget.monthKey) - 1].toLowerCase();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: sheetGrip()),
          sheetHeader(
              context,
              widget.existing != null
                  ? 'Платёж «${widget.existing!.title}»'
                  : _util
                      ? 'Новая коммунальная услуга'
                      : 'Новый ежемесячный платёж'),
          Text(
            widget.existing != null
                ? 'Меняется шаблон платежа. Уже сделанные оплаты '
                    'не меняются.'
                : _repeat
                    ? 'Появится с $gen и в следующих месяцах'
                    : 'Только в $monthName',
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          fieldLabel('Название'),
          TextField(
            controller: _title,
            autofocus: true,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            style: TextStyle(fontSize: 15, color: AppColors.ink),
            decoration: sheetInput(
                hint: _util
                    ? 'Например, Электроэнергия'
                    : 'Например, Свет в деревне'),
          ),
          const SizedBox(height: 14),
          fieldLabel('Сумма'),
          moneyField(_amount, hint: '0', onChanged: (_) => setState(() {})),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    fieldLabel('Срок оплаты'),
                    DropdownButtonFormField<int>(
                      initialValue: _due,
                      isExpanded: true,
                      decoration: sheetInput(),
                      items: [
                        for (var d = 1; d <= 28; d++)
                          DropdownMenuItem(value: d, child: Text('до $d-го')),
                      ],
                      onChanged: (v) => setState(() => _due = v ?? _due),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    fieldLabel('Категория'),
                    DropdownButtonFormField<String>(
                      initialValue: _cat.isEmpty ? null : _cat,
                      isExpanded: true,
                      decoration: sheetInput(),
                      items: [
                        for (final c in widget.cats)
                          DropdownMenuItem(
                              value: c.name,
                              child: Text(c.name,
                                  overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: (v) => setState(() => _cat = v ?? _cat),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          fieldLabel('Статья бюджета'),
          DropdownButtonFormField<String>(
            initialValue: _articleId,
            isExpanded: true,
            decoration: sheetInput(),
            items: [
              const DropdownMenuItem(value: '', child: Text('Без статьи')),
              for (final a in widget.articles)
                if (!a.archived)
                  DropdownMenuItem(value: a.id, child: Text(a.name)),
            ],
            onChanged: (v) => setState(() => _articleId = v ?? ''),
          ),
          const SizedBox(height: 14),
          _sourceField(),
          const SizedBox(height: 6),
          SwitchListTile(
            value: _repeat,
            onChanged: (v) => setState(() => _repeat = v),
            contentPadding: EdgeInsets.zero,
            activeTrackColor: AppColors.accent,
            title: Text('Повторять каждый месяц',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.ink)),
            subtitle: Text(
                widget.existing != null && !_repeat
                    ? 'Последний месяц — ${monthsNom[monthNum(widget.monthKey) - 1].toLowerCase()}'
                    : 'Прошлые месяцы не изменятся',
                style: TextStyle(fontSize: 13, color: AppColors.muted)),
          ),
          if (_error != null) ...[
            const SizedBox(height: 6),
            Text(_error!, style: TextStyle(fontSize: 13, color: AppColors.red)),
          ],
          const SizedBox(height: 12),
          accentButton(
              widget.existing != null ? 'Сохранить' : 'Добавить', _save),
        ],
      ),
    );
  }
}

enum PayAction { pay, unpay, pause, delete, edit }

class PaySheetResult {
  PaySheetResult(this.action, {this.amount = 0});

  final PayAction action;

  /// Фактическая сумма для [PayAction.pay].
  final int amount;
}

/// Платёж месяца: отметить оплату с фактической суммой, отменить оплату,
/// приостановить или удалить с этого месяца.
class PaySheet extends StatefulWidget {
  const PaySheet({
    super.key,
    required this.row,
    required this.articleName,
    required this.sourceName,
    required this.monthKey,
    this.savedTotal = 0,
  });

  final PaymentRow row;

  /// Для накопления: всего отложено по этот месяц.
  final int savedTotal;
  final String? articleName;

  /// Источник пассивного дохода, из которого оплачивается платёж.
  final String? sourceName;
  final String monthKey;

  @override
  State<PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends State<PaySheet> {
  late final _amount =
      TextEditingController(text: widget.row.payment.amount.toString());
  bool _confirmDelete = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _done(PayAction action, {int amount = 0}) =>
      Navigator.pop(context, PaySheetResult(action, amount: amount));

  @override
  Widget build(BuildContext context) {
    final r = widget.row;
    final p = r.payment;
    final m = monthNum(widget.monthKey);
    final paid = r.tx != null;
    final saving = p.saving;

    final children = _confirmDelete
        ? [
            sheetHeader(context, 'Удалить «${p.title}»?'),
            const SizedBox(height: 4),
            Text(
              saving
                  ? 'Накопление исчезнет с ${monthsGen[m - 1]} и из будущих '
                      'месяцев. Уже отложенные суммы сохранятся в истории.'
                  : 'Платёж исчезнет с ${monthsGen[m - 1]} и из будущих '
                      'месяцев. Прошлые месяцы и сделанные оплаты '
                      'не изменятся.',
              style: TextStyle(
                  fontSize: 15, height: 1.45, color: AppColors.secondary),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => setState(() => _confirmDelete = false),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.ink,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14))),
                      child: const Text('Отмена'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: () => _done(PayAction.delete),
                      style: FilledButton.styleFrom(
                          backgroundColor: AppColors.red,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14))),
                      child: const Text('Удалить'),
                    ),
                  ),
                ),
              ],
            ),
          ]
        : [
            sheetHeader(context, p.title),
            Text(
              [
                if (widget.articleName != null && !saving) widget.articleName!,
                if (saving)
                  'накоплено ${money(widget.savedTotal)}'
                      '${p.goal > 0 ? ' из ${money(p.goal)}' : ''} $cur'
                else
                  p.cat,
                dueText(r, widget.monthKey),
                if (widget.sourceName != null) 'из «${widget.sourceName}»',
              ].join(' · '),
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            if (paid)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.okBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${saving ? 'Отложено' : 'Оплачено'} '
                  '${money(r.tx!.amount)} $cur · ${dayLabel(r.tx!.date)}',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.okFg),
                ),
              )
            else ...[
              fieldLabel(saving ? 'Сколько отложить' : 'Фактическая сумма'),
              moneyField(_amount),
              const SizedBox(height: 6),
              Text(
                'Изменение суммы касается только ${monthsGen[m - 1]}. '
                'Шаблон и прошлые месяцы не меняются.',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              children: [
                TextButton.icon(
                  onPressed: () => _done(PayAction.edit),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Изменить'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.ink),
                ),
                TextButton.icon(
                  onPressed: () => _done(PayAction.pause),
                  icon:
                      Icon(r.paused ? Icons.play_arrow : Icons.pause, size: 18),
                  label: Text(r.paused ? 'Возобновить' : 'Приостановить'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.ink),
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _confirmDelete = true),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Удалить'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.red),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (paid)
              dangerTextButton(saving ? 'Отменить взнос' : 'Отменить оплату',
                  () => _done(PayAction.unpay))
            else
              accentButton(saving ? 'Отложить' : 'Отметить оплату', () {
                final v = int.tryParse(_amount.text) ?? 0;
                if (v > 0) _done(PayAction.pay, amount: v);
              }),
          ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Center(child: sheetGrip()), ...children],
      ),
    );
  }
}

/// Предупреждение в шторке (тон warning из дизайн-системы).
Widget warningBox(String title, String text) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warnBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.warnFg)),
          const SizedBox(height: 2),
          Text(text,
              style: TextStyle(
                  fontSize: 13, height: 1.4, color: AppColors.warnFg)),
        ],
      ),
    );

/// Новое накопление или изменение шаблона.
class SavingDraft {
  SavingDraft({
    required this.title,
    required this.amount,
    required this.due,
    required this.goal,
  });

  final String title;
  final int amount;
  final int due;
  final int goal;
}

/// Накопление: название, взнос в месяц, день взноса и необязательная цель.
class SavingSheet extends StatefulWidget {
  const SavingSheet({
    super.key,
    this.existing,
    required this.monthKey,
    this.income = 0,
  });

  final Payment? existing;
  final String monthKey;

  /// Доход месяца — подсказка «10–20%».
  final int income;

  @override
  State<SavingSheet> createState() => _SavingSheetState();
}

class _SavingSheetState extends State<SavingSheet> {
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _amount =
      TextEditingController(text: widget.existing?.amount.toString());
  late final _goal = TextEditingController(
      text: (widget.existing?.goal ?? 0) > 0
          ? widget.existing!.goal.toString()
          : '');
  late int _due = widget.existing?.due ?? 10;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _goal.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    final amount = int.tryParse(_amount.text) ?? 0;
    if (title.isEmpty || amount <= 0) {
      setState(() => _error = 'Введите название и сумму взноса');
      return;
    }
    Navigator.pop(
      context,
      SavingDraft(
        title: title,
        amount: amount,
        due: _due,
        goal: int.tryParse(_goal.text) ?? 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gen = monthsGen[monthNum(widget.monthKey) - 1];
    final amount = int.tryParse(_amount.text) ?? 0;
    final goal = int.tryParse(_goal.text) ?? 0;
    final months = amount > 0 && goal > 0 ? (goal / amount).ceil() : 0;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: sheetGrip()),
          sheetHeader(
              context,
              widget.existing != null
                  ? 'Накопление «${widget.existing!.title}»'
                  : 'Новое накопление'),
          Text(
            widget.existing != null
                ? 'Уже отложенные суммы не меняются.'
                : 'Взнос будет напоминать о себе каждый месяц с $gen',
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          fieldLabel('Название'),
          TextField(
            controller: _title,
            autofocus: widget.existing == null,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            style: TextStyle(fontSize: 15, color: AppColors.ink),
            decoration: sheetInput(hint: 'Например, Финансовая подушка'),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    fieldLabel('Взнос в месяц'),
                    moneyField(_amount,
                        hint: '0', onChanged: (_) => setState(() {})),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    fieldLabel('День взноса'),
                    DropdownButtonFormField<int>(
                      initialValue: _due,
                      isExpanded: true,
                      decoration: sheetInput(),
                      items: [
                        for (var d = 1; d <= 28; d++)
                          DropdownMenuItem(value: d, child: Text('до $d-го')),
                      ],
                      onChanged: (v) => setState(() => _due = v ?? _due),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.income > 0) ...[
            const SizedBox(height: 6),
            Text(
              '10–20% дохода месяца — ${money(widget.income * .1)}–'
              '${money(widget.income * .2)} $cur',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
          const SizedBox(height: 14),
          fieldLabel('Цель (необязательно)'),
          moneyField(_goal,
              hint: 'без цели', onChanged: (_) => setState(() {})),
          if (months > 0) ...[
            const SizedBox(height: 6),
            Text(
              'При таком взносе цель соберётся примерно за $months мес.',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: TextStyle(fontSize: 13, color: AppColors.red)),
          ],
          const SizedBox(height: 18),
          accentButton(
              widget.existing != null ? 'Сохранить' : 'Добавить', _save),
        ],
      ),
    );
  }
}
