import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ui/app_colors.dart';
import 'ui/shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BudgetApp());
}

class BudgetApp extends StatelessWidget {
  const BudgetApp({super.key});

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
          title: 'Бюджет',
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
