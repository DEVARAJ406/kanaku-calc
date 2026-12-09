import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanaku_calc/app/app.dart';
import 'package:kanaku_calc/localization/app_localizations.dart';
import 'package:kanaku_calc/models/app_models.dart';

void main() {
  testWidgets('First launch shows 8-language onboarding screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const KanakuCalcApp(
        initialSettings: AppSettingsState(onboardingCompleted: false),
        initialFavorites: {},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Choose Your Language'), findsOneWidget);
    for (final lang in AppLocalizations.supportedLanguages) {
      expect(find.text(lang.nativeName), findsWidgets);
    }
  });

  testWidgets('Main shell renders 5 bottom navigation tabs when onboarded',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const KanakuCalcApp(
        initialSettings: AppSettingsState(onboardingCompleted: true),
        initialFavorites: {'sip', 'emi'},
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calc'), findsOneWidget);
    expect(find.text('Learn'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
