import 'dart:async';

import 'package:budget/l10n/strings.g.dart';
import 'package:pinch_l10n/pinch_l10n.dart';

/// Тесты пишутся под русский интерфейс: склонения и подписи сверяются
/// по-русски, поэтому таблица и язык выставляются до всех тестов.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  L10n.init(l10nTable, language: 'ru');
  await testMain();
}
