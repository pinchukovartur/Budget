import 'package:flutter/material.dart';

/// Набор цветов одной темы.
class Palette {
  const Palette({
    required this.brightness,
    required this.canvas,
    required this.bg,
    required this.card,
    required this.border,
    required this.sheet,
    required this.tabBar,
    required this.ink,
    required this.secondary,
    required this.muted,
    required this.faint,
    required this.hint,
    required this.chevron,
    required this.accent,
    required this.homeButton,
    required this.banner,
    required this.income,
    required this.teal,
    required this.red,
    required this.okFg,
    required this.okBg,
    required this.warnFg,
    required this.warnBg,
    required this.badFg,
    required this.badBg,
    required this.waitFg,
    required this.waitBg,
  });

  final Brightness brightness;
  final Color canvas, bg, card, border, sheet, tabBar;
  final Color ink, secondary, muted, faint, hint, chevron;
  final Color accent, homeButton, banner, income, teal, red;
  final Color okFg, okBg, warnFg, warnBg, badFg, badBg, waitFg, waitBg;
}

/// Тёмная тема — по умолчанию.
const darkPalette = Palette(
  brightness: Brightness.dark,
  canvas: Color(0xFF1B1C22),
  bg: Color(0xFF24252D),
  card: Color(0xFF3A4155),
  border: Color(0xFF4E5A75),
  sheet: Color(0xFF2E3242),
  tabBar: Color(0xFF3E4459),
  ink: Color(0xFFFFFFFF),
  secondary: Color(0xFFC9D3EA),
  muted: Color(0xFF98A3BE),
  faint: Color(0xFF7F8AA6),
  hint: Color(0xFF6F7A95),
  chevron: Color(0xFF8E9DC0),
  accent: Color(0xFF5DBE7E),
  homeButton: Color(0xFF5DBE7E),
  banner: Color(0xFF2F7A4D),
  income: Color(0xFF5DBE7E),
  teal: Color(0xFF1EBFA3),
  red: Color(0xFFCF5B56),
  okFg: Color(0xFF5DBE7E),
  okBg: Color(0x335DBE7E),
  warnFg: Color(0xFFF2C219),
  warnBg: Color(0x33F2C219),
  badFg: Color(0xFFE77A75),
  badBg: Color(0x33CF5B56),
  waitFg: Color(0xFFC9D3EA),
  waitBg: Color(0xFF4E5A75),
);

/// Светлая тема.
const lightPalette = Palette(
  brightness: Brightness.light,
  canvas: Color(0xFFB7C4E0),
  bg: Color(0xFFC9D4EC),
  card: Color(0xFFFFFFFF),
  border: Color(0xFFAEBBD6),
  sheet: Color(0xFFDCE4F5),
  tabBar: Color(0xFFB7C4E0),
  ink: Color(0xFF000000),
  secondary: Color(0xFF2E3A5C),
  muted: Color(0xFF5B6788),
  faint: Color(0xFF7B87A6),
  hint: Color(0xFF8E9DC0),
  chevron: Color(0xFF8E9DC0),
  accent: Color(0xFF2F7A4D),
  homeButton: Color(0xFF1EBFA3),
  banner: Color(0xFF2F7A4D),
  income: Color(0xFF2F7A4D),
  teal: Color(0xFF1EBFA3),
  red: Color(0xFFCF5B56),
  okFg: Color(0xFF2F7A4D),
  okBg: Color(0xFFD3EEDC),
  warnFg: Color(0xFF8A6A00),
  warnBg: Color(0xFFFBEDB8),
  badFg: Color(0xFF8E3733),
  badBg: Color(0xFFF6D9D7),
  waitFg: Color(0xFF2E3A5C),
  waitBg: Color(0xFFDCE4F5),
);

/// Тема приложения. Значения читаются при построении виджетов, поэтому после
/// смены темы дерево перестраивается (см. [themeDark]).
final themeDark = ValueNotifier<bool>(true);

/// Шрифт заголовков и крупных сумм (как в QuizExcellence).
const displayFont = 'Akrobat';

/// Цвета текущей темы.
abstract class AppColors {
  static Palette get p => themeDark.value ? darkPalette : lightPalette;

  static Color get canvas => p.canvas;
  static Color get bg => p.bg;
  static Color get card => p.card;
  static Color get border => p.border;
  static Color get sheet => p.sheet;
  static Color get tabBar => p.tabBar;
  static Color get ink => p.ink;
  static Color get muted => p.muted;
  static Color get secondary => p.secondary;
  static Color get faint => p.faint;
  static Color get hint => p.hint;
  static Color get chevron => p.chevron;
  static Color get red => p.red;
  static Color get accent => p.accent;
  static Color get homeButton => p.homeButton;
  static Color get banner => p.banner;
  static Color get income => p.income;
  static Color get teal => p.teal;
  static Color get okFg => p.okFg;
  static Color get okBg => p.okBg;
  static Color get warnFg => p.warnFg;
  static Color get warnBg => p.warnBg;
  static Color get badFg => p.badFg;
  static Color get badBg => p.badBg;
  static Color get waitFg => p.waitFg;
  static Color get waitBg => p.waitBg;

  /// Текст и иконки на залитых акцентом кнопках и баннере.
  static const onAccent = Colors.white;

  /// Полупрозрачный чернильный — фоны кнопок, разделители.
  static Color inkA(double alpha) => ink.withValues(alpha: alpha);
}
