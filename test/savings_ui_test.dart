import 'package:budget/data/article.dart';
import 'package:budget/services/capital.dart';
import 'package:budget/ui/savings_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Раздел сбережений и карточка подушки умещаются на узком телефоне.
void main() {
  Widget host(Widget child) => MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      );

  testWidgets('раздел «Сбережения» на 360 px', (tester) async {
    tester.view.physicalSize = const Size(360, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(SavingsSection(
      lines: [
        CapitalLine(
            source: CapitalSource.saving,
            id: 'a',
            title: 'Доллары дома, отложенные на чёрный день',
            bank: 'Сейф в шкафу',
            amount: 12500.5,
            currency: 'USD',
            base: 37502),
        CapitalLine(
            source: CapitalSource.deposit,
            id: 'b',
            title: 'Депозит Белагро',
            bank: 'Белагропромбанк',
            amount: 4000,
            base: 4000),
        CapitalLine(
            source: CapitalSource.saving,
            id: 'c',
            title: 'Евро',
            amount: 100,
            currency: 'EUR',
            base: 0,
            noRate: true),
      ],
      rates: const {'USD': 2.9876, 'EUR': 3.4512, 'RUB': 0.0321},
      budgetCode: 'BYN',
      deferArticle: Article(id: 'm', name: 'Ипотеки', icon: 'home', color: 0),
      onOpenSaving: (_) {},
      onAddSaving: () {},
      onOpenRates: () {},
      onOpenDefer: () {},
    )));
    expect(tester.takeException(), isNull);
    expect(find.text('Ипотеки'), findsOneWidget);
  });

  testWidgets('карточка подушки на 360 px', (tester) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(CushionCard(
      cushion: Cushion(
        capital: 4000,
        payments: 3487,
        living: 2913,
        livingMonths: 3,
        deferrable: 3000,
        noRate: true,
      ),
      deferArticle: 'Ипотеки и кредиты на жильё',
      onOpenSettings: () {},
    )));
    expect(tester.takeException(), isNull);
    expect(find.text('0,6 мес.'), findsOneWidget);
  });
}
