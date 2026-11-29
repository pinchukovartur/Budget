import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../data/budget_data.dart';

/// Хранилище: один JSON-файл <documents>/BudgetApp/budget.json,
/// атомарная запись через .tmp → rename.
class Store {
  Store(this._file);

  final File _file;

  static Future<Store> open() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}${Platform.pathSeparator}BudgetApp');
    await dir.create(recursive: true);
    return Store(File('${dir.path}${Platform.pathSeparator}budget.json'));
  }

  Future<BudgetData> load() async {
    try {
      if (!await _file.exists()) return BudgetData.initial();
      final json = jsonDecode(await _file.readAsString());
      if (json is Map<String, dynamic>) return BudgetData.fromJson(json);
    } catch (e) {
      debugPrint('Не удалось прочитать ${_file.path}: $e'); // l10n-ignore
    }
    return BudgetData.initial();
  }

  Future<void> save(BudgetData data) async {
    final tmp = File('${_file.path}.tmp');
    await tmp.writeAsString(
        const JsonEncoder.withIndent('  ').convert(data.toJson()),
        flush: true);
    await tmp.rename(_file.path);
  }
}
