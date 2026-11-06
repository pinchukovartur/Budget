import 'package:flutter/material.dart';

import '../data/budget_tx.dart';
import '../data/passive.dart';
import '../services/fmt.dart';
import '../services/passive.dart';
import 'app_colors.dart';
import 'passive_screen.dart';
import 'widgets.dart';

/// Строка категории: ожидаемая выплата источника или приход-запись.
class _Line {
  _Line.expected(PassiveRow this.row, this.day, this.amount,
      {required this.next})
      : tx = null;

  _Line.tx(BudgetTx this.tx)
      : row = null,
        day = int.parse(tx.date.substring(8, 10)),
        amount = tx.amount,
        next = false;

  /// Источник ожидаемой выплаты; null — запись-приход.
  final PassiveRow? row;
  final BudgetTx? tx;
  final int day;
  final int amount;

  /// Ближайшая неполученная выплата источника: её можно отметить.
  final bool next;
}

/// «Доходы»: зарплата, разовый и пассивный доход. Выплата сама становится
/// полученной, когда наступает её день (см. autoCredit); до этого она в
/// «Ожидается». Дни выплат задаются в источниках, записи правятся вручную.
class IncomeScreen extends StatelessWidget {
  const IncomeScreen({
    super.key,
    required this.txs,
    required this.salary,
    required this.passive,
    required this.monthKey,
    required this.todayIso,
    required this.onOpenTx,
    required this.onAdd,
    required this.onEditSource,
    required this.onNewSource,
    required this.onRecord,
    this.salaryIds = const {},
  });

  /// Приходы выбранного месяца.
  final List<BudgetTx> txs;
  final List<PassiveRow> salary;
  final List<PassiveRow> passive;
  final String monthKey;
  final String todayIso;

  /// id источников-зарплат.
  final Set<String> salaryIds;
  final void Function(BudgetTx) onOpenTx;

  /// Добавить разовый приход; пустая строка — без названия.
  final void Function(String kind) onAdd;
  final void Function(PassiveSource) onEditSource;
  final void Function(PassiveType) onNewSource;

  /// Ввести фактическую сумму ожидаемой выплаты — как оплата в
  /// «Ежемесячных»: план из источника, факт — в записи.
  final void Function(PassiveRow row, int day) onRecord;

  bool _arrived(BudgetTx t) => t.date.compareTo(todayIso) <= 0;

  /// Выплаты категории: ожидаемые из источников и приходы-записи.
  (List<_Line>, List<_Line>) _lines(
      List<PassiveRow> rows, bool Function(BudgetTx) inCategory) {
    final expected = <_Line>[];
    final received = <_Line>[];
    for (final t in txs) {
      if (inCategory(t)) (_arrived(t) ? received : expected).add(_Line.tx(t));
    }
    for (final r in rows) {
      if (r.paused || !(r.closing || r.source.expect)) continue;
      for (final p in r.pending) {
        expected.add(_Line.expected(r, p.day, p.amount, next: false));
      }
    }
    expected.sort((a, b) => a.day.compareTo(b.day));
    received.sort((a, b) => b.tx!.date.compareTo(a.tx!.date));
    return (expected, received);
  }

  /// Плановая сумма выплаты, которой стала запись: id записи → план.
  Map<String, int> get _plans => {
        for (final r in [...salary, ...passive])
          for (final (i, t) in r.txs.indexed)
            if (i < r.payouts.length) t.id: r.payouts[i].amount,
      };

  @override
  Widget build(BuildContext context) {
    // Записи «Зарплата» и «Аванс» без источника тоже относятся к зарплате.
    bool isSalary(BudgetTx t) =>
        salaryIds.contains(t.passiveId) ||
        (t.passiveId.isEmpty && (t.title == 'Зарплата' || t.title == 'Аванс'));
    final (salExp, salRec) = _lines(salary, isSalary);
    final (oneExp, oneRec) =
        _lines(const [], (t) => t.passiveId.isEmpty && !isSalary(t));
    final (pasExp, pasRec) = _lines(passive,
        (t) => t.passiveId.isNotEmpty && !salaryIds.contains(t.passiveId));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      children: [
        _category(
          title: 'Зарплата',
          icon: Icons.work_outline,
          type: PassiveType.salary,
          sources: salary,
          expected: salExp,
          received: salRec,
          empty: 'Добавьте зарплату и аванс с днями выплат — они будут '
              'ожидаться каждый месяц.',
        ),
        const SizedBox(height: 14),
        _category(
          title: 'Разовый доход',
          icon: Icons.redeem_outlined,
          onNew: () => onAdd(''),
          sources: const [],
          expected: oneExp,
          received: oneRec,
          empty: 'Премия, подработка, подарок, продажа вещей — всё, что '
              'приходит не по графику.',
        ),
        const SizedBox(height: 14),
        _category(
          title: 'Пассивный доход',
          icon: Icons.account_balance_outlined,
          type: PassiveType.deposit,
          sources: passive,
          expected: pasExp,
          received: pasRec,
          empty: 'Вклады, аренда, кешбэк — доход, который не требует '
              'работы. Из него можно оплачивать ежемесячные платежи.',
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Выплата становится полученной в свой день и сразу входит в '
            'дневной лимит. Если сумма другая — нажмите на запись и '
            'исправьте.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ),
      ],
    );
  }

  Widget _category({
    required String title,
    required IconData icon,
    PassiveType? type,
    VoidCallback? onNew,
    required List<PassiveRow> sources,
    required List<_Line> expected,
    required List<_Line> received,
    required String empty,
    Widget? footer,
  }) {
    final plans = _plans;
    final recSum = received.fold<int>(0, (s, l) => s + l.amount);
    final expSum = expected.fold<int>(0, (s, l) => s + l.amount);
    final quiet = [
      for (final r in sources)
        if (r.paused || r.payouts.isEmpty || !(r.closing || r.source.expect)) r,
    ];
    final nothing = expected.isEmpty && received.isEmpty;

    return Container(
      decoration: cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 6, 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.income.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 21, color: AppColors.income),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              fontFamily: displayFont,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink)),
                      Text(
                        'получено ${money(recSum)} $cur'
                        '${expSum > 0 ? ' · ожидается ${money(expSum)}' : ''}',
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onNew ?? () => onNewSource(type!),
                  tooltip: 'Добавить источник',
                  icon: Icon(Icons.add_circle_outline,
                      color: AppColors.income, size: 26),
                ),
              ],
            ),
          ),
          if (sources.isEmpty && nothing)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Text(empty,
                  style: TextStyle(
                      fontSize: 13, height: 1.4, color: AppColors.secondary)),
            ),
          if (expected.isNotEmpty) ...[
            _sub('Ожидается'),
            for (final l in expected) _line(l, plans),
          ],
          if (received.isNotEmpty) ...[
            _sub('Получено'),
            for (final l in received) _line(l, plans),
          ],
          if (quiet.isNotEmpty) ...[
            _sub('Без выплат в этом месяце'),
            for (final r in quiet) _quietLine(r),
          ],
          if (sources.length > quiet.length)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Настроить:',
                      style: TextStyle(fontSize: 12.5, color: AppColors.muted)),
                  for (final r in sources)
                    if (!quiet.contains(r))
                      ActionChip(
                        avatar: Icon(Icons.tune,
                            size: 16, color: AppColors.secondary),
                        label: Text(r.source.title),
                        onPressed: () => onEditSource(r.source),
                        visualDensity: VisualDensity.compact,
                      ),
                ],
              ),
            ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 6, 4),
              child: Align(alignment: Alignment.centerLeft, child: footer),
            )
          else
            const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _sub(String text) => Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.inkA(.07))),
        ),
        child: Text(text.toUpperCase(),
            style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                letterSpacing: .6,
                color: AppColors.muted)),
      );

  Widget _line(_Line l, Map<String, int> plans) {
    final tx = l.tx;
    final r = l.row;
    final isReceived = tx != null && _arrived(tx);
    final String title;
    final String sub;
    final VoidCallback onTap;
    var late = false;

    if (r != null) {
      final s = r.source;
      title = r.payouts.length > 1 ? '${s.title} · ${l.day}-го' : s.title;
      final day = l.day.clamp(1, daysInMonth(monthKey));
      final date = r.closing
          ? s.closeDate!
          : '$monthKey-${day.toString().padLeft(2, '0')}';
      late = date.compareTo(todayIso) < 0;
      sub = r.closing
          ? 'закрытие вклада ${dateLabel(date)}'
          : late
              ? 'должна была прийти ${dateLabel(date)}'
              : 'ожидается ${dateLabel(date)}';
      onTap = () => onRecord(r, l.day);
    } else {
      title = tx!.title;
      final plan = plans[tx.id];
      sub = [
        isReceived
            ? 'получено ${dateLabel(tx.date)}'
            : 'записан на ${dateLabel(tx.date)}',
        if (tx.isForeign)
          '${decimalText(tx.orig)} ${tx.currency} по ${decimalText(tx.fx)}',
        if (plan != null && plan != tx.amount)
          'план ${money(plan)}, факт ${tx.amount > plan ? '+' : '−'}'
              '${money((tx.amount - plan).abs())}'
        else if (plan != null)
          'по плану',
      ].join(' · ');
      onTap = () => onOpenTx(tx);
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 10, 8),
        child: Row(
          children: [
            Icon(
              isReceived ? Icons.check_circle : Icons.schedule,
              size: 20,
              color: isReceived
                  ? AppColors.income
                  : late
                      ? AppColors.warnFg
                      : AppColors.muted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.ink)),
                  Text(sub,
                      maxLines: 2,
                      style: TextStyle(
                          fontSize: 12,
                          color: late ? AppColors.warnFg : AppColors.muted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${isReceived ? '+' : ''}${money(l.amount)} $cur',
                    style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: isReceived
                            ? AppColors.income
                            : AppColors.secondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Источник без выплат в месяце: пауза, капитализация, не ожидается.
  Widget _quietLine(PassiveRow r) {
    final s = r.source;
    final sub = r.paused
        ? 'на паузе'
        : s.capitalize && s.closeDate != null
            ? 'копится до ${dateLabel(s.closeDate!)} · '
                '+${sourceAmount(s, s.profitAtClose)}'
            : 'не ожидается каждый месяц';
    return InkWell(
      onTap: () => onEditSource(s),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(
          children: [
            Icon(Icons.more_horiz, size: 20, color: AppColors.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.secondary)),
                  Text(sub,
                      style: TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.chevron),
          ],
        ),
      ),
    );
  }
}
