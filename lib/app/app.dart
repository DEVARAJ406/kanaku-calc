import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../data/database/db_helper.dart';
import '../data/repositories/settings_repository.dart';
import '../learning/learn_finance_screen.dart';
import '../localization/app_localizations.dart';
import '../models/app_models.dart';
import '../screens/calculators_directory_screen.dart';
import '../screens/history_favorites_screen.dart';
import '../screens/home_screen.dart';
import '../screens/onboarding_language_screen.dart';
import '../screens/settings_screen.dart';
import 'routes.dart';
import 'theme/app_theme.dart';

class KanakuCalcApp extends StatefulWidget {
  final AppSettingsState initialSettings;
  final Set<String> initialFavorites;

  const KanakuCalcApp({
    super.key,
    required this.initialSettings,
    required this.initialFavorites,
  });

  @override
  State<KanakuCalcApp> createState() => _KanakuCalcAppState();
}

class _KanakuCalcAppState extends State<KanakuCalcApp> {
  late AppSettingsState _settings;
  late Set<String> _favoriteIds;

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
    _favoriteIds = widget.initialFavorites;
  }

  Future<void> _updateSettings(AppSettingsState next) async {
    setState(() => _settings = next);
    await SettingsRepository.instance.save(next);
  }

  Future<void> _toggleFavorite(String calcId) async {
    final added = await DbHelper.instance.toggleFavorite(calcId);
    setState(() {
      final updated = Set<String>.from(_favoriteIds);
      if (added) {
        updated.add(calcId);
      } else {
        updated.remove(calcId);
      }
      _favoriteIds = updated;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kanaku Calc',
      debugShowCheckedModeBanner: false,
      locale: Locale(_settings.languageCode),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.buildTheme(isDark: false),
      darkTheme: AppTheme.buildTheme(isDark: true),
      themeMode: _settings.themeMode,
      home: _settings.onboardingCompleted
          ? MainNavigationShell(
              settings: _settings,
              favoriteIds: _favoriteIds,
              onUpdateSettings: _updateSettings,
              onToggleFavorite: _toggleFavorite,
            )
          : OnboardingLanguageScreen(
              initialLanguageCode: _settings.languageCode,
              initialThemeMode: _settings.themeMode,
              onSelectLanguage: (code) =>
                  _updateSettings(_settings.copyWith(languageCode: code)),
              onSelectTheme: (mode) =>
                  _updateSettings(_settings.copyWith(themeMode: mode)),
              onComplete: () => _updateSettings(
                  _settings.copyWith(onboardingCompleted: true)),
            ),
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  final AppSettingsState settings;
  final Set<String> favoriteIds;
  final ValueChanged<AppSettingsState> onUpdateSettings;
  final Future<void> Function(String calcId) onToggleFavorite;

  const MainNavigationShell({
    super.key,
    required this.settings,
    required this.favoriteIds,
    required this.onUpdateSettings,
    required this.onToggleFavorite,
  });

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _tabIndex = 0;
  String _selectedCategory = 'all';
  int _refreshTick = 0;

  void _triggerRefresh() {
    setState(() => _refreshTick++);
  }

  Future<void> _openCalc(String calcId) async {
    await AppRoutes.openCalculator(
      context,
      calcId: calcId,
      settings: widget.settings,
      favoriteIds: widget.favoriteIds,
      onToggleFavorite: widget.onToggleFavorite,
      onDataChanged: _triggerRefresh,
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    final pages = [
      HomeScreen(
        settings: widget.settings,
        favoriteIds: widget.favoriteIds,
        refreshTick: _refreshTick,
        onOpenCalculator: _openCalc,
        onOpenCategory: (catId) {
          if (catId == '__settings__') {
            setState(() => _tabIndex = 4);
          } else {
            setState(() {
              _selectedCategory = catId;
              _tabIndex = 1;
            });
          }
        },
        onOpenLearnTab: () => setState(() => _tabIndex = 2),
      ),
      CalculatorsDirectoryScreen(
        selectedCategory: _selectedCategory,
        onCategoryChanged: (c) => setState(() => _selectedCategory = c),
        favoriteIds: widget.favoriteIds,
        onOpenCalculator: _openCalc,
        onToggleFavorite: widget.onToggleFavorite,
      ),
      const LearnFinanceScreen(),
      HistoryFavoritesScreen(
        favoriteIds: widget.favoriteIds,
        refreshTick: _refreshTick,
        onOpenCalculator: _openCalc,
        onToggleFavorite: widget.onToggleFavorite,
      ),
      SettingsScreen(
        settings: widget.settings,
        onUpdateSettings: widget.onUpdateSettings,
        onHistoryCleared: _triggerRefresh,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) {
          setState(() => _tabIndex = idx);
          if (idx == 0 || idx == 3) {
            _triggerRefresh();
          }
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: loc.t('nav_home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.apps_outlined),
            selectedIcon: const Icon(Icons.apps_rounded),
            label: loc.t('nav_calc'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.school_outlined),
            selectedIcon: const Icon(Icons.school_rounded),
            label: loc.t('nav_learn'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history_rounded),
            label: loc.t('nav_history'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: loc.t('nav_settings'),
          ),
        ],
      ),
    );
  }
}
