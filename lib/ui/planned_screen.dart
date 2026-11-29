import 'package:flutter/material.dart';
import 'package:pinch_l10n/pinch_l10n.dart';

import '../data/budget_data.dart';
import '../data/category.dart';
import '../data/planned.dart';
import '../services/fmt.dart';
import '../services/planned.dart';
import '../services/stash.dart';
import 'app_colors.dart';
import 'monthly_screen.dart';
import 'sheets.dart';
import 'stash_screen.dart';
import 'widgets.dart';

/// «Запланированные» в «Расходах»: крупные разовые траты месяца
/// (не купленные резервируются из свободных денег на Главной)
/// и накопления — копилки, кубышка, депозиты.
class PlannedView extends StatelessWidget {
  const PlannedView({
    super.key,
    required this.data,
    required this.monthKey,
    required this.todayIso,
    required this.onOpen,
    required this.onAdd,
    required this.stashes,
    required this.onOpenStash,
    required this.onAddStash,
  });

  final BudgetData data;
  final String monthKey;
  final String todayIso;
  final void Function(PlannedRow row) onOpen;
  final VoidCallback onAdd;
  final List<StashRow> stashes;
  final void Function(StashRow row) onOpenStash;
  final VoidCallback onAddStash;

  @override
  Widget build(BuildContext context) {
    final rows = plannedRows(data, monthKey, todayIso);
    final totals = plannedTotals(rows);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(),
          child: Row(
            children: [
              for (final (label, value) in [
                (tr('Запланировано'), totals.plan),
                (tr('Куплено'), totals.bought),
                (tr('В резерве'), totals.open),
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
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 14),
            child: Column(
              children: [
                Icon(Icons.event_available_outlined,
                    size: 36, color: AppColors.muted),
                const SizedBox(height: 10),
                Text(tr('Крупных трат пока нет'),
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink)),
                const SizedBox(height: 6),
                Text(
                  tr('Отпуск, техника, подарки, ремонт — запланируйте заранее. '
                      'Сумма зарезервируется, и дневной лимит на Главной '
                      'учтёт её сразу.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 13, height: 1.5, color: AppColors.muted),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: cardDecoration(),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++)
                  _row(rows[i], divider: i > 0),
              ],
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add, size: 20),
            label: Text(tr('Запланировать трату'),
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.ink,
              backgroundColor: AppColors.card,
              side: BorderSide(color: AppColors.inkA(.12)),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        const SizedBox(height: 20),
        StashSection(rows: stashes, onOpen: onOpenStash, onAdd: onAddStash),
      ],
    );
  }

  Widget _row(PlannedRow r, {required bool divider}) {
    final st = plannedStatusStyle(r);
    return InkWell(
      onTap: () => onOpen(r),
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
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: Color(data.colorOf(r.item.cat)),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.ink)),
                  Text(
                    '${r.item.cat} · '
                    '${r.bought ? 'куплено ${dateLabel(r.tx!.date)}' : dateLabel(r.item.date)}',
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
                        color: r.bought ? AppColors.muted : AppColors.ink)),
                const SizedBox(height: 4),
                statusBadge(st),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

({String label, Color fg, Color bg}) plannedStatusStyle(PlannedRow r) =>
    switch (r.status) {
      PlannedStatus.bought => (
          label: tr('Куплено'),
          fg: AppColors.okFg,
          bg: AppColors.okBg
        ),
      PlannedStatus.upcoming => (
          label: tr('В плане'),
          fg: AppColors.waitFg,
          bg: AppColors.waitBg
        ),
      PlannedStatus.missed => (
          label: tr('Не куплено'),
          fg: AppColors.warnFg,
          bg: AppColors.warnBg
        ),
    };

/// Новая запланированная трата или изменение.
class PlannedDraft {
  PlannedDraft(
      {required this.title,
      required this.amount,
      required this.cat,
      required this.date});

  final String title;
  final int amount;
  final String cat;
  final String date;
}

class PlannedSheet extends StatefulWidget {
  const PlannedSheet({
    super.key,
    this.existing,
    required this.cats,
    required this.date,
  });

  final PlannedExpense? existing;
  final List<Category> cats;

  /// Дата по умолчанию для новой траты.
  final String date;

  @override
  State<PlannedSheet> createState() => _PlannedSheetState();
}

class _PlannedSheetState extends State<PlannedSheet> {
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _amount =
      TextEditingController(text: widget.existing?.amount.toString());
  late String _date = widget.existing?.date ?? widget.date;
  late String _cat = widget.existing?.cat ?? _defaultCat();
  String? _error;

  String _defaultCat() {
    final names = widget.cats.map((c) => c.name).toList();
    if (names.contains('Прочее')) return 'Прочее'; // l10n-ignore
    final other = tr('Прочее');
    if (names.contains(other)) return other;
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
      setState(() => _error = tr('Введите название и сумму'));
      return;
    }
    Navigator.pop(context,
        PlannedDraft(title: title, amount: amount, cat: _cat, date: _date));
  }

  @override
  Widget build(BuildContext context) {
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
                  ? '«${widget.existing!.title}»'
                  : tr('Запланировать трату')),
          Text(
            tr('Пока не куплено, сумма резервируется из свободных денег месяца.'),
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          fieldLabel(tr('Название')),
          TextField(
            controller: _title,
            autofocus: widget.existing == null,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            style: TextStyle(fontSize: 15, color: AppColors.ink),
            decoration: sheetInput(hint: tr('Например, Новый ноутбук')),
          ),
          const SizedBox(height: 14),
          fieldLabel(tr('Сумма')),
          moneyField(_amount, hint: '0'),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    fieldLabel(tr('Когда')),
                    InkWell(
                      onTap: () async {
                        FocusScope.of(context).unfocus();
                        final picked = await pickDate(context, _date);
                        if (picked != null) setState(() => _date = picked);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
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
                            Text(dateLabel(_date),
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.ink)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    fieldLabel(tr('Категория')),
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
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: TextStyle(fontSize: 13, color: AppColors.red)),
          ],
          const SizedBox(height: 18),
          accentButton(
              widget.existing != null ? tr('Сохранить') : tr('Запланировать'),
              _save),
        ],
      ),
    );
  }
}

enum PlannedAction { buy, unbuy, edit, postpone, delete }

class PlannedActionResult {
  PlannedActionResult(this.action, {this.amount = 0});

  final PlannedAction action;

  /// Фактическая сумма для [PlannedAction.buy].
  final int amount;
}

/// Запланированная трата: отметить покупку с фактической суммой, отменить,
/// перенести на следующий месяц, изменить или удалить.
class PlannedActionSheet extends StatefulWidget {
  const PlannedActionSheet({super.key, required this.row});

  final PlannedRow row;

  @override
  State<PlannedActionSheet> createState() => _PlannedActionSheetState();
}

class _PlannedActionSheetState extends State<PlannedActionSheet> {
  late final _amount =
      TextEditingController(text: widget.row.item.amount.toString());

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _done(PlannedAction a, {int amount = 0}) =>
      Navigator.pop(context, PlannedActionResult(a, amount: amount));

  @override
  Widget build(BuildContext context) {
    final r = widget.row;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: sheetGrip()),
          sheetHeader(context, r.item.title),
          Text(
            tr('{category} · план на {date} · {amount}', {
              'category': r.item.cat,
              'date': dateLabel(r.item.date),
              'amount': '${money(r.item.amount)} $cur',
            }),
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          if (r.bought)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.okBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                tr('Куплено {amount} · {date}', {
                  'amount': '${money(r.tx!.amount)} $cur',
                  'date': dayLabel(r.tx!.date),
                }),
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.okFg),
              ),
            )
          else ...[
            fieldLabel(tr('Фактическая сумма')),
            moneyField(_amount),
          ],
          const SizedBox(height: 10),
          Wrap(
            children: [
              TextButton.icon(
                onPressed: () => _done(PlannedAction.edit),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(tr('Изменить')),
                style: TextButton.styleFrom(foregroundColor: AppColors.ink),
              ),
              if (!r.bought) ...[
                TextButton.icon(
                  onPressed: () => _done(PlannedAction.postpone),
                  icon: const Icon(Icons.redo, size: 18),
                  label: Text(tr('На месяц позже')),
                  style: TextButton.styleFrom(foregroundColor: AppColors.ink),
                ),
                TextButton.icon(
                  onPressed: () => _done(PlannedAction.delete),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(tr('Удалить')),
                  style: TextButton.styleFrom(foregroundColor: AppColors.red),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          if (r.bought)
            dangerTextButton(
                tr('Отменить покупку'), () => _done(PlannedAction.unbuy))
          else
            accentButton(tr('Куплено'), () {
              final v = int.tryParse(_amount.text) ?? 0;
              if (v > 0) _done(PlannedAction.buy, amount: v);
            }),
        ],
      ),
    );
  }
}
