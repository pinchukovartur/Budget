import 'package:flutter/material.dart';
import 'package:pinch_l10n/pinch_l10n.dart';

import 'app_colors.dart';
import 'sheets.dart';

/// Языки интерфейса в порядке списка, каждый — своим названием.
const languageNames = <String, String>{
  'en': 'English',
  'ru': 'Русский', // l10n-ignore: самоназвание языка
  'de': 'Deutsch',
  'fr': 'Français',
  'it': 'Italiano',
  'es': 'Español',
  'pt': 'Português',
  'ja': '日本語',
  'ko': '한국어',
  'zh': '简体中文',
  'zht': '繁體中文',
};

/// Название выбранного языка для строки настроек; null — язык устройства.
String languageLabel(String? code) =>
    code == null ? tr('Как на устройстве') : languageNames[code] ?? code;

/// Выбор языка: «Как на устройстве», затем все языки. Возвращает код,
/// '' — язык устройства, null — закрыли без выбора.
class LanguageSheet extends StatelessWidget {
  const LanguageSheet({super.key, required this.selected});

  /// Текущий выбор; null — язык устройства.
  final String? selected;

  Widget _option(BuildContext context, String? code, String name) {
    final on = code == selected;
    return InkWell(
      onTap: () => Navigator.pop(context, code ?? ''),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: on ? AppColors.card : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: on ? AppColors.accent : AppColors.inkA(.09)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(name,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.ink)),
            ),
            if (on) Icon(Icons.check, size: 18, color: AppColors.accent),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: sheetGrip()),
          sheetHeader(context, tr('Язык')),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _option(context, null, tr('Как на устройстве')),
                  for (final e in languageNames.entries)
                    _option(context, e.key, e.value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
