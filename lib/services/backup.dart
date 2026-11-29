import 'dart:convert';

import '../data/budget_data.dart';
import '../data/budget_tx.dart';
import '../data/passive.dart';
import 'budget_math.dart';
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
        'Записей: $txs'
            '${firstDate != null ? ' (${dateLabel(firstDate!)} — ${dateLabel(lastDate!)})' : ''}',
        'Ежемесячных платежей: $payments',
        'Накоплений: $savings',
        'Запланированных трат: $planned',
        'Источников дохода: $sources',
        'Категорий: $cats',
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
    ..writeln('БЮДЖЕТ — выгрузка от ${dateLabel(today)}, '
        '${_two(now.hour)}:${_two(now.minute)}')
    ..writeln('Валюта: ${data.currency}')
    ..writeln('Плановый доход в месяц: ${m(data.plan)}');

  if (data.cats.isNotEmpty) {
    section('Категории');
    for (final c in data.cats) {
      b.writeln('• ${c.name}${c.limit > 0 ? ' — лимит ${m(c.limit)}' : ''}');
    }
  }

  final payments = paymentRows(data, month, today);
  if (payments.isNotEmpty) {
    section('Ежемесячные платежи · ${monthTitle(month)}');
    for (final r in payments) {
      final p = r.payment;
      final article = data.articleById(p.articleId)?.name;
      final state = r.paused
          ? 'пауза'
          : r.tx != null
              ? 'оплачено ${dateLabel(r.tx!.date)}'
              : 'до ${p.due}-го';
      b.writeln('• ${p.title} — ${m(r.amount)} · ${[
        if (article != null) article,
        p.cat,
        state
      ].join(' · ')}');
    }
    b.writeln('Итого: ${m(monthlyTotals(payments).plan)}');
  }

  final stashes = stashRows(data, month);
  if (stashes.isNotEmpty) {
    section('Накопления');
    for (final r in stashes) {
      final st = r.stash;
      b.writeln('• ${st.title} (${st.kind.label.toLowerCase()}) — '
          'накоплено ${m(r.total)}'
          '${st.goal > 0 ? ' из ${m(st.goal)} (${(r.total * 100 / st.goal).round()}%)' : ''}'
          '${r.month > 0 ? ' · в этом месяце +${m(r.month)}' : ''}');
    }
  }

  final sources = [
    for (final s in data.passive)
      if (s.visibleIn(month)) s
  ];
  if (sources.isNotEmpty) {
    section('Источники дохода');
    for (final s in sources) {
      final type = PassiveType.of(s.type).label;
      String inCur(double v) => s.currency == baseCurrency
          ? m(v.round())
          : '${decimalText((v * 100).round() / 100)} ${s.currency}';
      final pause = s.pausedIn(month) ? ' · пауза' : '';
      if (s.capitalize) {
        // Проценты копятся во вкладе — доход придёт при закрытии.
        b.writeln('• ${s.title} — $type с капитализацией: ${inCur(s.capital)}'
            '${s.rate > 0 ? ' под ${decimalText(s.rate)}%' : ''}'
            '${s.closeDate != null ? ' до ${dateLabel(s.closeDate!)}, доход ${inCur(s.profitAtClose)}' : ''}'
            '$pause');
        continue;
      }
      final amount = s.currency == baseCurrency
          ? m(s.baseAmount)
          : '${inCur(s.amount)} (≈ ${m(s.baseAmount)})';
      b.writeln('• ${s.title} — $type, $amount в месяц'
          '${s.days.isNotEmpty ? ' · дни: ${s.days.join(', ')}' : ''}'
          '$pause');
    }
  }

  final planned = [...data.planned]..sort((a, b) => a.date.compareTo(b.date));
  if (planned.isNotEmpty) {
    section('Запланированные траты');
    for (final p in planned) {
      final rows =
          plannedRows(data, p.monthKey, today).where((r) => r.item.id == p.id);
      final bought = rows.isNotEmpty && rows.first.bought;
      b.writeln('• ${dateLabel(p.date)} — '
          '${p.title}, ${m(p.amount)} · ${p.cat}'
          '${bought ? ' · куплено за ${m(rows.first.amount)}' : ''}');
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
    b.writeln('Доход ${m(income)} · расход ${m(spent)}'
        '${saved > 0 ? ' · отложено ${m(saved)}' : ''}'
        ' · остаток ${m(income - spent - saved)}');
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
      'накопление'
    else if (!t.isIncome && t.cat.isNotEmpty)
      t.cat,
    if (t.isForeign) '${decimalText(t.orig)} ${t.currency}',
  ];
  return parts.isEmpty ? '' : ' · ${parts.join(' · ')}';
}
