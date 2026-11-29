import 'package:flutter_test/flutter_test.dart';
import 'package:pinch_l10n/testing.dart';

/// Весь текст интерфейса — через tr(), каждый ключ есть в таблице и
/// переведён на все языки с теми же подстановками.
void main() => test('локализация', () => expect(l10nProblems(), isEmpty));
