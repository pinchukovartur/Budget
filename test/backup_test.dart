import 'dart:convert';

import 'package:budget/data/budget_data.dart';
import 'package:budget/data/budget_tx.dart';
import 'package:budget/data/category.dart';
import 'package:budget/data/payment.dart';
import 'package:budget/data/planned.dart';
import 'package:budget/data/stash.dart';
import 'package:budget/services/backup.dart';
import 'package:budget/services/fmt.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 12, 9, 5);

  BudgetData data() => BudgetData(
        cats: [Category(name: 'Еда', color: 0xFF2E6F55, limit: 500)],
        plan: 2000,
        currency: 'BYN',
        txs: [
          BudgetTx(
              id: 'i',
              date: '2026-11-02',
              title: 'Зарплата',
              cat: '',
              amount: 1500,
              isIncome: true),
          BudgetTx(
              id: 'e',
              date: '2026-11-06',
              title: 'Гиппо',
              cat: 'Еда',
              amount: 63),
          BudgetTx(
              id: 's',
              date: '2026-11-10',
              title: 'Подушка',
              cat: '',
              amount: 150,
              isSaving: true,
              stashId: 'c'),
          BudgetTx(
              id: 'o',
              date: '2026-10-20',
              title: 'Рынок',
              cat: 'Еда',
              amount: 40),
        ],
        payments: [
          Payment(
              id: 'r',
              title: 'Аренда',
              cat: 'Еда',
              amount: 300,
              due: 25,
              startMonth: '2026-01'),
        ],
        stashes: [
          Stash(
              id: 'c', kind: StashKind.reserve, title: 'Подушка', goal: 3000),
        ],
        planned: [
          PlannedExpense(
              id: 'p',
              title: 'Ноутбук',
              amount: 900,
              cat: 'Еда',
              date: '2026-12-01'),
        ],
      );

  test('копия: формат, полный круг без потерь', () {
    final text = backupJson(data(), now);
    final json = jsonDecode(text) as Map<String, dynamic>;
    expect(json['format'], backupFormat);
    expect(json['exportedAt'], '2026-11-12 09:05');
    final back = parseBackup(text)!;
    expect(jsonEncode(back.toJson()), jsonEncode(data().toJson()));
  });

  test('импорт: голый budget.json принимается, чужой файл — нет', () {
    final raw = jsonEncode(data().toJson());
    expect(parseBackup(raw)!.txs.length, 4);
    expect(parseBackup('{"format":"selflog-backup","settings":{}}'), isNull);
    expect(parseBackup('не json'), isNull);
    expect(parseBackup('[1,2]'), isNull);
    expect(
        parseBackup(jsonEncode({
          'txs': [
            {'id': 'x', 'date': '2026', 'amount': 1}
          ]
        })),
        isNull);
  });

  test('сводка копии', () {
    final s = BackupSummary(data());
    expect((s.txs, s.payments, s.savings, s.planned, s.cats), (4, 1, 1, 1, 1));
    expect(s.firstDate, '2026-10-20');
    expect(s.lastDate, '2026-11-10');
  });

  test('имена файлов', () {
    expect(exportFileName(now, 'json'), 'budget_backup_2026-11-12_0905.json');
    expect(exportFileName(now, 'txt', kind: 'export'),
        'budget_export_2026-11-12_0905.txt');
  });

  test('TXT: разделы и записи по месяцам', () {
    final t = budgetText(data(), now);
    expect(t, contains('БЮДЖЕТ — выгрузка от 12 ноября 2026, 09:05'));
    expect(t, contains('• Еда — лимит 500'));
    expect(t, contains('• Аренда — 300'));
    expect(t, contains('накоплено 150'));
    expect(t, contains('из ${money(3000)}'));
    expect(t, contains('Ноутбук, 900'));
    expect(t, contains('НОЯБРЬ 2026'));
    expect(t, contains('−63'));
    expect(t, contains('Гиппо · Еда'));
    // Ноябрь идёт раньше октября.
    expect(t.indexOf('НОЯБРЬ 2026'), lessThan(t.indexOf('ОКТЯБРЬ 2026')));
  });
}
