import 'package:flutter/material.dart';
import 'package:pinch_l10n/pinch_l10n.dart';

import '../data/budget_tx.dart';
import '../data/passive.dart';
import '../data/stash.dart';
import '../services/fmt.dart';
import '../services/stash.dart';
import 'app_colors.dart';
import 'monthly_screen.dart';
import 'passive_screen.dart';
import 'sheets.dart';
import 'widgets.dart';

IconData stashIcon(StashKind k) => switch (k) {
      StashKind.goal => Icons.savings_outlined,
      StashKind.reserve => Icons.shield_outlined,
      StashKind.deposit => Icons.account_balance_outlined,
    };

/// Блок «Накопления» в «Запланированных»: копилки, кубышка, депозиты.
/// Взносы разовые — из месяца в месяц не повторяются.
class StashSection extends StatelessWidget {
  const StashSection({
    super.key,
    required this.rows,
    required this.onOpen,
    required this.onAdd,
  });

  final List<StashRow> rows;
  final void Function(StashRow row) onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final total = rows.fold(0, (s, r) => s + r.total);
    final month = rows.fold(0, (s, r) => s + r.month);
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
                      Text(tr('Накопления'),
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink)),
                      Text(
                        rows.isEmpty
                            ? tr('откладывайте 10–20% дохода')
                            : month > 0
                                ? tr(
                                    'всего {amount} · в этом месяце +{month}', {
                                    'amount': '${money(total)} $cur',
                                    'month': money(month),
                                  })
                                : tr('всего {amount}',
                                    {'amount': '${money(total)} $cur'}),
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          for (final r in rows) _row(r),
          if (rows.isEmpty)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(border: Border(top: divider)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final k in StashKind.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Icon(stashIcon(k), size: 16, color: AppColors.muted),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text('${k.label} — ${k.hint}',
                                style: TextStyle(
                                    fontSize: 13, color: AppColors.muted)),
                          ),
                        ],
                      ),
                    ),
                  Text(
                    tr('Откладывайте, когда есть возможность: взнос не расход, '
                        'но уменьшает свободные деньги месяца.'),
                    style: TextStyle(
                        fontSize: 13, height: 1.4, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(border: Border(top: divider)),
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 18),
              label: Text(tr('Добавить накопление'),
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w600)),
              style: TextButton.styleFrom(
                  foregroundColor: const Color(savingColor)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(StashRow r) {
    final s = r.stash;
    final sub = [
      s.kind.label,
      if (s.kind == StashKind.deposit && r.deposit == null) tr('вклад удалён'),
      if (r.deposit != null)
        tr('на вкладе {amount}',
            {'amount': sourceAmount(r.deposit!, r.deposit!.capital)}),
      if (r.month > 0)
        tr('в этом месяце +{amount}', {'amount': money(r.month)}),
    ].join(' · ');
    return InkWell(
      onTap: () => onOpen(r),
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
                iconTile(stashIcon(s.kind), savingColor, size: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: AppColors.ink)),
                      Text(sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              TextStyle(fontSize: 13, color: AppColors.muted)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${money(r.total)} $cur',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink)),
                    if (s.goal > 0)
                      Text(tr('из {amount}', {'amount': money(s.goal)}),
                          style:
                              TextStyle(fontSize: 12, color: AppColors.muted)),
                  ],
                ),
              ],
            ),
            if (r.progress != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: r.progress,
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
}

// ---------------------------------------------------------------------------
// Создание и изменение

enum StashSheetAction { save, archive, newDeposit }

class StashSheetResult {
  StashSheetResult.save({
    required this.kind,
    required this.title,
    required this.goal,
    required this.depositId,
  }) : action = StashSheetAction.save;

  StashSheetResult.archive()
      : action = StashSheetAction.archive,
        kind = StashKind.goal,
        title = '',
        goal = 0,
        depositId = '';

  StashSheetResult.newDeposit()
      : action = StashSheetAction.newDeposit,
        kind = StashKind.deposit,
        title = '',
        goal = 0,
        depositId = '';

  final StashSheetAction action;
  final StashKind kind;
  final String title;
  final int goal;
  final String depositId;
}

/// Новое накопление или изменение: вид, название, цель; для депозита —
/// какой вклад пополнять.
class StashSheet extends StatefulWidget {
  const StashSheet({
    super.key,
    this.existing,
    this.kind = StashKind.goal,
    this.depositId = '',
    required this.deposits,
    this.paymentsPlan = 0,
  });

  final Stash? existing;

  /// Вид и вклад по умолчанию для нового накопления.
  final StashKind kind;
  final String depositId;

  /// Вклады из «Доходов».
  final List<PassiveSource> deposits;

  /// План ежемесячных платежей — подсказка размера кубышки.
  final int paymentsPlan;

  @override
  State<StashSheet> createState() => _StashSheetState();
}

class _StashSheetState extends State<StashSheet> {
  late StashKind _kind = widget.existing?.kind ?? widget.kind;
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _goal = TextEditingController(
      text: (widget.existing?.goal ?? 0) > 0
          ? widget.existing!.goal.toString()
          : '');
  late String _depositId = _initialDeposit();
  bool _confirmDelete = false;
  String? _error;

  String _initialDeposit() {
    final id = widget.existing?.depositId ?? widget.depositId;
    if (widget.deposits.any((d) => d.id == id)) return id;
    return widget.deposits.isEmpty ? '' : widget.deposits.first.id;
  }

  @override
  void dispose() {
    _title.dispose();
    _goal.dispose();
    super.dispose();
  }

  void _save() {
    final goal = int.tryParse(_goal.text) ?? 0;
    if (_kind == StashKind.deposit) {
      final d = widget.deposits.where((d) => d.id == _depositId).firstOrNull;
      if (d == null) {
        setState(() => _error = tr('Выберите вклад'));
        return;
      }
      final title = _title.text.trim();
      Navigator.pop(
          context,
          StashSheetResult.save(
              kind: _kind,
              title: title.isEmpty ? d.title : title,
              goal: goal,
              depositId: d.id));
      return;
    }
    final title = _title.text.trim().isEmpty && _kind == StashKind.reserve
        ? tr('Кубышка')
        : _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = tr('Введите название'));
      return;
    }
    Navigator.pop(
        context,
        StashSheetResult.save(
            kind: _kind, title: title, goal: goal, depositId: ''));
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    if (_confirmDelete) {
      return _sheet([
        sheetHeader(
            context, tr('Удалить «{title}»?', {'title': existing!.title})),
        const SizedBox(height: 4),
        Text(
          existing.kind == StashKind.deposit
              ? tr('Накопление пропадёт из списка. Уже отложенные суммы '
                  'останутся в истории и итогах, капитал вклада не изменится.')
              : tr('Накопление пропадёт из списка. Уже отложенные суммы '
                  'останутся в истории и итогах.'),
          style:
              TextStyle(fontSize: 15, height: 1.45, color: AppColors.secondary),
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
                  child: Text(tr('Отмена')),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: () =>
                      Navigator.pop(context, StashSheetResult.archive()),
                  style: FilledButton.styleFrom(
                      backgroundColor: AppColors.red,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))),
                  child: Text(tr('Удалить')),
                ),
              ),
            ),
          ],
        ),
      ]);
    }

    final plan = widget.paymentsPlan;
    return _sheet([
      sheetHeader(
          context,
          existing != null
              ? tr('Накопление «{title}»', {'title': existing.title})
              : tr('Новое накопление')),
      Text(
        existing != null
            ? tr('Уже отложенные суммы не меняются.')
            : tr('Взносы разовые: откладывайте, когда получится.'),
        style: TextStyle(fontSize: 13, color: AppColors.muted),
      ),
      const SizedBox(height: 14),
      SizedBox(
        width: double.infinity,
        child: SegmentedButton<StashKind>(
          showSelectedIcon: false,
          segments: [
            for (final k in StashKind.values)
              ButtonSegment(
                value: k,
                icon: Icon(stashIcon(k), size: 18),
                label: FittedBox(fit: BoxFit.scaleDown, child: Text(k.label)),
              ),
          ],
          selected: {_kind},
          onSelectionChanged: (s) => setState(() {
            _kind = s.first;
            _error = null;
          }),
          style: segmentStyle(),
        ),
      ),
      const SizedBox(height: 6),
      Text(_kind.hint, style: TextStyle(fontSize: 12, color: AppColors.muted)),
      const SizedBox(height: 14),
      if (_kind == StashKind.deposit) ...[
        fieldLabel(tr('Вклад')),
        if (widget.deposits.isEmpty) ...[
          Text(
            tr('Вкладов пока нет. Откройте вклад — он появится в «Доходах», '
                'а взносы будут пополнять его капитал.'),
            style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () =>
                  Navigator.pop(context, StashSheetResult.newDeposit()),
              icon: const Icon(Icons.add, size: 18),
              label: Text(tr('Открыть вклад')),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                side: BorderSide(color: AppColors.inkA(.12)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ] else
          DropdownButtonFormField<String>(
            initialValue: _depositId.isEmpty ? null : _depositId,
            isExpanded: true,
            decoration: sheetInput(),
            items: [
              for (final d in widget.deposits)
                DropdownMenuItem(
                  value: d.id,
                  child: Text('${d.title} · ${sourceAmount(d, d.capital)}',
                      overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) => setState(() => _depositId = v ?? _depositId),
          ),
        if (widget.deposits.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () =>
                  Navigator.pop(context, StashSheetResult.newDeposit()),
              icon: const Icon(Icons.add, size: 18),
              label: Text(tr('Открыть новый вклад')),
              style: TextButton.styleFrom(
                  foregroundColor: const Color(savingColor)),
            ),
          ),
        const SizedBox(height: 14),
        fieldLabel(tr('Название (необязательно)')),
        TextField(
          controller: _title,
          style: TextStyle(fontSize: 15, color: AppColors.ink),
          decoration: sheetInput(hint: tr('как у вклада')),
        ),
      ] else ...[
        fieldLabel(tr('Название')),
        TextField(
          controller: _title,
          autofocus: existing == null,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          style: TextStyle(fontSize: 15, color: AppColors.ink),
          decoration: sheetInput(
              hint: _kind == StashKind.reserve
                  ? tr('Кубышка')
                  : tr('Например, Отпуск')),
        ),
      ],
      const SizedBox(height: 14),
      fieldLabel(tr('Цель (необязательно)')),
      moneyField(_goal, hint: tr('без цели')),
      if (_kind == StashKind.reserve && plan > 0) ...[
        const SizedBox(height: 6),
        Text(
          tr('Подушка на 3–6 месяцев платежей — {from}–{to}', {
            'from': money(plan * 3),
            'to': '${money(plan * 6)} $cur',
          }),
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
        dangerTextButton(tr('Удалить накопление'),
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
// Взнос

enum StashAction { put, undo, edit }

class StashActionResult {
  StashActionResult(this.action,
      {this.amount = 0, this.tx, this.toCapital = false});

  final StashAction action;

  /// Сумма взноса для [StashAction.put].
  final int amount;

  /// Взнос в депозит увеличивает капитал вклада.
  final bool toCapital;

  /// Отменяемый взнос для [StashAction.undo].
  final BudgetTx? tx;
}

/// Накопление: отложить сумму, отменить взнос этого месяца, изменить.
class StashActionSheet extends StatefulWidget {
  const StashActionSheet(
      {super.key, required this.row, required this.monthKey});

  final StashRow row;
  final String monthKey;

  @override
  State<StashActionSheet> createState() => _StashActionSheetState();
}

class _StashActionSheetState extends State<StashActionSheet> {
  final _amount = TextEditingController();

  /// Вклад открыт в этом месяце — скорее всего, отложенное и есть сумма
  /// открытия, которая уже в капитале.
  late bool _toCapital = () {
    final open = widget.row.deposit?.openDate;
    return open == null || open.substring(0, 7) != widget.monthKey;
  }();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _done(StashAction a, {int amount = 0, BudgetTx? tx}) => Navigator.pop(
      context,
      StashActionResult(a,
          amount: amount,
          tx: tx,
          toCapital: widget.row.deposit != null && _toCapital));

  @override
  Widget build(BuildContext context) {
    final r = widget.row;
    final s = r.stash;
    final deposit = r.deposit;
    final isDeposit = s.kind == StashKind.deposit && deposit != null;
    final month = inSentence(monthsNom[monthNum(widget.monthKey) - 1]);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: sheetGrip()),
          sheetHeader(context, s.title),
          Text(
            [
              s.kind.label,
              s.goal > 0
                  ? tr('накоплено {amount} из {goal}', {
                      'amount': money(r.total),
                      'goal': '${money(s.goal)} $cur',
                    })
                  : tr('накоплено {amount}',
                      {'amount': '${money(r.total)} $cur'}),
              if (isDeposit)
                tr('на вкладе {amount}',
                    {'amount': sourceAmount(deposit, deposit.capital)}),
            ].join(' · '),
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          if (r.progress != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: r.progress,
                minHeight: 6,
                backgroundColor: AppColors.inkA(.07),
                color: const Color(savingColor),
              ),
            ),
          ],
          const SizedBox(height: 16),
          fieldLabel(tr('Сколько отложить')),
          moneyField(_amount, hint: '0', autofocus: true),
          if (isDeposit) ...[
            const SizedBox(height: 8),
            SwitchListTile(
              value: _toCapital,
              onChanged: (v) => setState(() => _toCapital = v),
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.onAccent,
              activeTrackColor: AppColors.accent,
              title: Text(tr('Пополнить капитал вклада'),
                  style: TextStyle(fontSize: 15, color: AppColors.ink)),
              subtitle: Text(
                _toCapital
                    ? deposit.capitalize
                        ? tr('Капитал «{title}» вырастет на эту сумму.',
                            {'title': deposit.title})
                        : tr(
                            'Капитал «{title}» вырастет на эту сумму, '
                            'доход пересчитается.',
                            {'title': deposit.title})
                    : tr('Деньги уже на вкладе (например, сумма открытия) — '
                        'только учесть, что отложено. Капитал не изменится.'),
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ),
          ],
          const SizedBox(height: 14),
          accentButton(
              isDeposit && _toCapital ? tr('Пополнить') : tr('Отложить'), () {
            final v = int.tryParse(_amount.text) ?? 0;
            if (v > 0) _done(StashAction.put, amount: v);
          }),
          if (r.monthTxs.isNotEmpty) ...[
            const SizedBox(height: 18),
            fieldLabel(tr('Взносы за {month}', {'month': month})),
            for (final t in r.monthTxs)
              Container(
                margin: const EdgeInsets.only(bottom: 4),
                padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(dayLabel(t.date),
                          style: TextStyle(
                              fontSize: 14, color: AppColors.secondary)),
                    ),
                    if (t.toCapital)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Text(tr('на вклад'),
                            style: TextStyle(
                                fontSize: 12, color: AppColors.muted)),
                      ),
                    Text('+${money(t.amount)} $cur',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink)),
                    IconButton(
                      tooltip: tr('Отменить взнос'),
                      onPressed: () => _done(StashAction.undo, tx: t),
                      icon: Icon(Icons.undo, size: 18, color: AppColors.red),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: () => _done(StashAction.edit),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: Text(tr('Изменить или удалить')),
            style: TextButton.styleFrom(foregroundColor: AppColors.ink),
          ),
        ],
      ),
    );
  }
}
