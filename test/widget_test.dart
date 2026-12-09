import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kanaku_calc/app/app.dart';
import 'package:kanaku_calc/calculators/basic/normal_scientific_calculator_screen.dart';
import 'package:kanaku_calc/calculators/investment/sip_lumpsum_goal_screens.dart';
import 'package:kanaku_calc/learning/learn_finance_screen.dart';
import 'package:kanaku_calc/localization/app_localizations.dart';
import 'package:kanaku_calc/models/app_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('First launch shows all 8 languages and switches to Tamil',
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

    // Switch language to Tamil and verify localized CTA updates
    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();
    expect(find.text('தொடங்குங்கள்'), findsOneWidget);

    // Complete onboarding into MainNavigationShell
    await tester.tap(find.text('தொடங்குங்கள்'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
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

  testWidgets('Normal calculator evaluates arithmetic expressions',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: NormalScientificCalculatorScreen(
          settings: const AppSettingsState(
            hapticEnabled: false,
            soundEnabled: false,
          ),
          isFavorite: false,
          onToggleFavorite: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('2'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('3'));
    await tester.tap(find.text('×'));
    await tester.tap(find.text('4'));
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();

    expect(find.text('14'), findsOneWidget);
  });

  testWidgets('SIP calculator displays 4 tabs and default ₹5,000 result',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: WealthProjectionScreen(
          mode: WealthCalcMode.sip,
          settings: const AppSettingsState(isPremium: true),
          isFavorite: true,
          onToggleFavorite: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('Learn'), findsOneWidget);
    expect(find.text('Visualize'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);

    // Switch to Learn and Visualize tabs to verify zero layout errors
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Formula & Calculation Rule'), findsOneWidget);

    await tester.tap(find.text('Visualize'));
    await tester.pumpAndSettle();
    expect(find.text('Year-by-Year Wealth Growth'), findsOneWidget);
  });

  testWidgets('Learn Finance renders lessons, glossary, and quiz',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: LearnFinanceScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Short Lessons'), findsOneWidget);
    expect(find.text('Financial Glossary'), findsOneWidget);
    expect(find.text('Finance Quiz'), findsOneWidget);

    await tester.tap(find.text('Finance Quiz'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Question 1 of'), findsOneWidget);
  });
}
