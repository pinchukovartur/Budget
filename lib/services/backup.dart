import 'dart:convert';

import 'package:pinch_l10n/pinch_l10n.dart';

import '../data/budget_data.dart';
import '../data/budget_tx.dart';
import '../data/passive.dart';
import 'budget_math.dart';
import 'capital.dart';
import 'fmt.dart';
import 'passive.dart';
import 'payments.dart';
import 'planned.dart';
import 'stash.dart';

/// Метка формата резервной копии — по ней узнаём свой файл при импорте.
const backupFormat = 'budget-backup';
const backupVersion = 1;

String _two(int n) => n.toString().padLeft(2, '0');

String _stamp(DateTime now) =>
    '${now.year}-${_two(now.month)}-${_two(now.day)}';

/// Имя файла копии: budget_backup_2026-11-12_1006.json (или .txt).
String exportFileName(DateTime now, String ext, {String kind = 'backup'}) =>
    'budget_${kind}_${_stamp(now)}_${_two(now.hour)}${_two(now.minute)}.$ext';

/// Резервная копия в JSON: точный слепок всех данных — восстанавливается
/// без потерь.
String backupJson(BudgetData data, DateTime now) =>
    const JsonEncoder.withIndent('  ').convert({
      'format': backupFormat,
      'version': backupVersion,
      'exportedAt': '${_stamp(now)} ${_two(now.hour)}:${_two(now.minute)}',
      'data': data.toJson(),
    });

/// Разбор копии. Принимает и файл копии, и «голый» budget.json из папки
/// приложения. null — файл не похож на данные бюджета.
BudgetData? parseBackup(String text) {
  try {
    final json = jsonDecode(text);
    if (json is! Map<String, dynamic>) return null;
    final Map<String, dynamic> body;
    if (json['format'] == backupFormat) {
      final d = json['data'];
      if (d is! Map<String, dynamic>) return null;
      body = d;
    } else if (json['txs'] is List || json['cats'] is List) {
      body = json;
    } else {
      return null;
    }
    final data = BudgetData.fromJson(body);
    // Записи без нормальной даты — признак битого файла.
    if (data.txs.any((t) => t.date.length != 10)) return null;
    return data;
  } catch (_) {
    return null;
  }
}

/// Сводка содержимого — для окна подтверждения перед восстановлением.
class BackupSummary {
  BackupSummary(BudgetData d)
      : txs = d.txs.length,
        payments = d.payments.length,
        savings = d.stashes.where((s) => !s.archived).length,
        planned = d.planned.length,
        sources = d.passive.length,
        cats = d.cats.length,
        firstDate = d.txs.isEmpty
            ? null
            : d.txs
                .map((t) => t.date)
                .reduce((a, b) => a.compareTo(b) <= 0 ? a : b),
        lastDate = d.txs.isEmpty
            ? null
            : d.txs
                .map((t) => t.date)
                .reduce((a, b) => a.compareTo(b) >= 0 ? a : b);

  final int txs;
  final int payments;
  final int savings;
  final int planned;
  final int sources;
  final int cats;
  final String? firstDate;
  final String? lastDate;

  /// «128 записей · 6 платежей · 2 накопления …» построчно.
  List<String> get lines => [
        firstDate != null
            ? tr('Записей: {n} ({from} — {to})', {
                'n': txs,
                'from': dateLabel(firstDate!),
                'to': dateLabel(lastDate!),
              })
            : tr('Записей: {n}', {'n': txs}),
        tr('Ежемесячных платежей: {n}', {'n': payments}),
        tr('Накоплений: {n}', {'n': savings}),
        tr('Запланированных трат: {n}', {'n': planned}),
        tr('Источников дохода: {n}', {'n': sources}),
        tr('Категорий: {n}', {'n': cats}),
      ];
}

/// Читаемая выгрузка в TXT: настройки, платежи, накопления, доходы,
/// планы и все записи по месяцам — для просмотра и печати, не для
/// восстановления.
String budgetText(BudgetData data, DateTime now) {
  final b = StringBuffer();
  final today = _stamp(now);
  final month = monthKeyOf(today);
  String m(int v) => '${money(v)} $cur';
  String monthTitle(String key) =>
      '${monthsNom[monthNum(key) - 1]} ${yearNum(key)}';
  void section(String title) {
    b
      ..writeln()
      ..writeln(title.toUpperCase())
      ..writeln('─' * title.length);
  }

  b
    ..writeln(tr('БЮДЖЕТ — выгрузка от {date}, {time}', {
      'date': dateLabel(today),
      'time': '${_two(now.hour)}:${_two(now.minute)}',
    }))
    ..writeln(tr('Валюта: {currency}', {'currency': data.currency}))
    ..writeln(tr('Плановый доход в месяц: {amount}', {'amount': m(data.plan)}));

  if (data.cats.isNotEmpty) {
    section(tr('Категории'));
    for (final c in data.cats) {
      b.writeln(c.limit > 0
          ? tr('• {name} — лимит {amount}',
              {'name': c.name, 'amount': m(c.limit)})
          : '• ${c.name}');
    }
  }

  final payments = paymentRows(data, month, today);
  if (payments.isNotEmpty) {
    section(tr('Ежемесячные платежи · {month}', {'month': monthTitle(month)}));
    for (final r in payments) {
      final p = r.payment;
      final article = data.articleById(p.articleId)?.name;
      final state = r.paused
          ? tr('пауза')
          : r.tx != null
              ? tr('оплачено {date}', {'date': dateLabel(r.tx!.date)})
              : tr('до {day}-го', {'day': p.due});
      b.writeln('• ${p.title} — ${m(r.amount)} · ${[
        if (article != null) article,
        p.cat,
        state
      ].join(' · ')}');
    }
    b.writeln(
        tr('Итого: {amount}', {'amount': m(monthlyTotals(payments).plan)}));
  }

  final stashes = stashRows(data, month);
  if (stashes.isNotEmpty) {
    section(tr('Накопления'));
    for (final r in stashes) {
      final st = r.stash;
      final total = st.goal > 0
          ? tr('накоплено {amount} из {goal} ({percent}%)', {
              'amount': m(r.total),
              'goal': m(st.goal),
              'percent': (r.total * 100 / st.goal).round(),
            })
          : tr('накоплено {amount}', {'amount': m(r.total)});
      final thisMonth = r.month > 0
          ? ' · ${tr('в этом месяце +{amount}', {'amount': m(r.month)})}'
          : '';
      b.writeln('• ${st.title} (${inSentence(st.kind.label)}) — '
          '$total$thisMonth');
    }
  }

  final capital = capitalLines(data, today);
  if (capital.isNotEmpty) {
    section(tr('Капитал и подушка'));
    for (final l in capital) {
      final where = l.bank.isNotEmpty ? ' (${l.bank})' : '';
      final value = l.noRate
          ? tr('нет курса')
          : l.foreign
              ? '${decimalText((l.amount * 100).round() / 100)} ${l.currency} '
                  '(≈ ${m(l.base)})'
              : m(l.base);
      b.writeln('• ${l.title}$where — $value');
    }
    final c = cushionOf(data, today);
    b.writeln(tr('Итого: {amount}', {'amount': m(c.capital)}));
    if (c.months != null) {
      b.writeln(tr('Нужно в месяц {amount} — хватит на {n} мес.', {
        'amount': m(c.monthly),
        'n': ((c.months! * 10).floor() / 10)
            .toStringAsFixed(1)
            .replaceAll('.', ','),
      }));
    }
    if (c.monthsDeferred != null) {
      b.writeln(tr('С отсрочкой «{article}»: {amount} в месяц — {n} мес.', {
        'article': data.articleById(data.deferArticleId)?.name ?? '',
        'amount': m(c.monthlyDeferred),
        'n': ((c.monthsDeferred! * 10).floor() / 10)
            .toStringAsFixed(1)
            .replaceAll('.', ','),
      }));
    }
    final known = [
      for (final e in data.rates.entries) '${e.key} ${decimalText(e.value)}',
    ];
    if (known.isNotEmpty) {
      b.writeln(tr('Курсы: {rates}', {'rates': known.join(', ')}));
    }
  }

  final sources = [
    for (final s in data.passive)
      if (s.visibleIn(month)) s
  ];
  if (sources.isNotEmpty) {
    section(tr('Источники дохода'));
    for (final s in sources) {
      final type = PassiveType.of(s.type).label;
      String inCur(double v) => s.currency == baseCurrency
          ? m(v.round())
          : '${decimalText((v * 100).round() / 100)} ${s.currency}';
      final pause = s.pausedIn(month) ? ' · ${tr('пауза')}' : '';
      if (s.capitalize) {
        // Проценты копятся во вкладе — доход придёт при закрытии.
        final rate = s.rate > 0
            ? ' ${tr('под {rate}%', {'rate': decimalText(s.rate)})}'
            : '';
        final close = s.closeDate != null
            ? ' ${tr('до {date}, доход {amount}', {
                    'date': dateLabel(s.closeDate!),
                    'amount': inCur(s.profitAtClose),
                  })}'
            : '';
        b.writeln('• ${s.title} — '
            '${tr('{type} с капитализацией: {amount}', {
              'type': type,
              'amount': inCur(s.capital),
            })}'
            '$rate$close$pause');
        continue;
      }
      final amount = s.currency == baseCurrency
          ? m(s.baseAmount)
          : '${inCur(s.amount)} (≈ ${m(s.baseAmount)})';
      final days = s.days.isNotEmpty
          ? ' · ${tr('дни: {days}', {'days': s.days.join(', ')})}'
          : '';
      b.writeln('• ${s.title} — '
          '${tr('{type}, {amount} в месяц', {'type': type, 'amount': amount})}'
          '$days$pause');
    }
  }

  final planned = [...data.planned]..sort((a, b) => a.date.compareTo(b.date));
  if (planned.isNotEmpty) {
    section(tr('Запланированные траты'));
    for (final p in planned) {
      final rows =
          plannedRows(data, p.monthKey, today).where((r) => r.item.id == p.id);
      final bought = rows.isNotEmpty && rows.first.bought;
      b.writeln('• ${dateLabel(p.date)} — '
          '${p.title}, ${m(p.amount)} · ${p.cat}'
          '${bought ? ' · ${tr('куплено за {amount}', {
                  'amount': m(rows.first.amount)
                })}' : ''}');
    }
  }

  final months = {for (final t in data.txs) t.monthKey}.toList()
    ..sort((a, b) => b.compareTo(a));
  for (final key in months) {
    final txs = txsOfMonth(data, key)..sort((a, b) => b.date.compareTo(a.date));
    final income = sumOf(txs, income: true);
    final spent = sumOf(txs, income: false);
    final saved = sumSaved(txs);
    section(monthTitle(key));
    b.writeln([
      tr('Доход {amount}', {'amount': m(income)}),
      tr('расход {amount}', {'amount': m(spent)}),
      if (saved > 0) tr('отложено {amount}', {'amount': m(saved)}),
      tr('остаток {amount}', {'amount': m(income - spent - saved)}),
    ].join(' · '));
    String? day;
    for (final t in txs) {
      if (t.date != day) {
        day = t.date;
        b
          ..writeln()
          ..writeln(dateLabel(t.date));
      }
      b.writeln('  ${_sign(t)}${m(t.amount)}  ${t.title}${_note(t)}');
    }
  }

  return b.toString();
}

String _sign(BudgetTx t) => t.isIncome ? '+' : '−';

String _note(BudgetTx t) {
  final parts = <String>[
    if (t.isSaving)
      tr('накопление')
    else if (!t.isIncome && t.cat.isNotEmpty)
      t.cat,
    if (t.isForeign) '${decimalText(t.orig)} ${t.currency}',
  ];
  return parts.isEmpty ? '' : ' · ${parts.join(' · ')}';
}
