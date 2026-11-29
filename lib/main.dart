import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinch_l10n/pinch_l10n.dart';

import 'l10n/strings.g.dart';
import 'ui/app_colors.dart';
import 'ui/shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Язык устройства (английский, если такого нет); выбранный в настройках
  // применит оболочка, когда прочитает данные.
  L10n.init(l10nTable);
  runApp(const BudgetApp());
}

class BudgetApp extends StatefulWidget {
  const BudgetApp({super.key});

  @override
  State<BudgetApp> createState() => _BudgetAppState();
}

class _BudgetAppState extends State<BudgetApp> {
  @override
  void initState() {
    super.initState();
    L10n.language.addListener(_relabel);
  }

  @override
  void dispose() {
    L10n.language.removeListener(_relabel);
    super.dispose();
  }

  /// Смена языка: перестроить всё дерево — tr() вызываются в build().
  void _relabel() {
    void rebuild(Element e) {
      e.markNeedsBuild();
      e.visitChildren(rebuild);
    }

    setState(() {});
    (context as Element).visitChildren(rebuild);
  }

  ThemeData _theme(Palette p) {
    final dark = p.brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      scaffoldBackgroundColor: p.bg,
      canvasColor: p.bg,
      dividerColor: p.border,
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.accent,
        brightness: p.brightness,
      ).copyWith(
        primary: p.accent,
        onPrimary: AppColors.onAccent,
        surface: p.sheet,
        onSurface: p.ink,
        error: p.red,
      ),
      dialogTheme: DialogThemeData(backgroundColor: p.sheet),
      chipTheme: ChipThemeData(
        backgroundColor: p.card,
        selectedColor: p.accent.withValues(alpha: dark ? .28 : .16),
        side: BorderSide(color: p.border),
        labelStyle: TextStyle(color: p.ink),
        checkmarkColor: p.ink,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.accent,
        selectionColor: p.accent.withValues(alpha: .25),
        selectionHandleColor: p.accent,
      ),
      splashFactory: NoSplash.splashFactory,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: themeDark,
      builder: (context, dark, _) {
        final p = dark ? darkPalette : lightPalette;
        return MaterialApp(
          title: tr('Бюджет'),
          locale: L10n.localeOf(L10n.language.value),
          debugShowCheckedModeBanner: false,
          theme: _theme(p),
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value:
                (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                    .copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: p.tabBar,
              systemNavigationBarIconBrightness:
                  dark ? Brightness.light : Brightness.dark,
            ),
            child: child!,
          ),
          home: const Shell(),
        );
      },
    );
  }
}
