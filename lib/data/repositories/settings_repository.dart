import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/app_models.dart';

class SettingsRepository {
  SettingsRepository._();
  static final SettingsRepository instance = SettingsRepository._();

  static const _kLang = 'kc_language';
  static const _kTheme = 'kc_theme_mode';
  static const _kCurrency = 'kc_currency';
  static const _kIndianFmt = 'kc_indian_fmt';
  static const _kDecimals = 'kc_decimals';
  static const _kHaptic = 'kc_haptic';
  static const _kSound = 'kc_sound';
  static const _kPremium = 'kc_premium';
  static const _kOnboarded = 'kc_onboarded';

  Future<AppSettingsState> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeStr = prefs.getString(_kTheme) ?? 'system';
      final themeMode = switch (themeStr) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

      return AppSettingsState(
        languageCode: prefs.getString(_kLang) ?? 'en',
        themeMode: themeMode,
        currencyCode: prefs.getString(_kCurrency) ?? 'INR',
        indianNumberFormat: prefs.getBool(_kIndianFmt) ?? true,
        decimalPrecision: prefs.getInt(_kDecimals) ?? 0,
        hapticEnabled: prefs.getBool(_kHaptic) ?? true,
        soundEnabled: prefs.getBool(_kSound) ?? true,
        isPremium: prefs.getBool(_kPremium) ?? false,
        onboardingCompleted: prefs.getBool(_kOnboarded) ?? false,
      );
    } catch (_) {
      return const AppSettingsState();
    }
  }

  Future<void> save(AppSettingsState state) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeStr = switch (state.themeMode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };
      await prefs.setString(_kLang, state.languageCode);
      await prefs.setString(_kTheme, themeStr);
      await prefs.setString(_kCurrency, state.currencyCode);
      await prefs.setBool(_kIndianFmt, state.indianNumberFormat);
      await prefs.setInt(_kDecimals, state.decimalPrecision);
      await prefs.setBool(_kHaptic, state.hapticEnabled);
      await prefs.setBool(_kSound, state.soundEnabled);
      await prefs.setBool(_kPremium, state.isPremium);
      await prefs.setBool(_kOnboarded, state.onboardingCompleted);
    } catch (_) {}
  }
}
