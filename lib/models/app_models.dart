import 'package:flutter/material.dart';

class CalculationHistoryItem {
  final int? id;
  final String calcId;
  final String title;
  final String category;
  final String inputSummary;
  final String resultSummary;
  final double? primaryValue;
  final double? secondaryValue;
  final String createdAt;

  const CalculationHistoryItem({
    this.id,
    required this.calcId,
    required this.title,
    required this.category,
    required this.inputSummary,
    required this.resultSummary,
    this.primaryValue,
    this.secondaryValue,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'calc_id': calcId,
        'title': title,
        'category': category,
        'input_summary': inputSummary,
        'result_summary': resultSummary,
        'primary_value': primaryValue,
        'secondary_value': secondaryValue,
        'created_at': createdAt,
      };

  factory CalculationHistoryItem.fromMap(Map<String, dynamic> map) =>
      CalculationHistoryItem(
        id: map['id'] as int?,
        calcId: map['calc_id'] as String? ?? '',
        title: map['title'] as String? ?? '',
        category: map['category'] as String? ?? '',
        inputSummary: map['input_summary'] as String? ?? '',
        resultSummary: map['result_summary'] as String? ?? '',
        primaryValue: (map['primary_value'] as num?)?.toDouble(),
        secondaryValue: (map['secondary_value'] as num?)?.toDouble(),
        createdAt: map['created_at'] as String? ?? '',
      );
}

class FinancialGoal {
  final int? id;
  final String title;
  final String category;
  final double targetAmount;
  final double savedAmount;
  final int targetYears;
  final double expectedReturnPercent;
  final String createdAt;

  const FinancialGoal({
    this.id,
    required this.title,
    required this.category,
    required this.targetAmount,
    required this.savedAmount,
    required this.targetYears,
    required this.expectedReturnPercent,
    required this.createdAt,
  });

  double get progress =>
      targetAmount <= 0 ? 0.0 : (savedAmount / targetAmount).clamp(0.0, 1.0);

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'category': category,
        'target_amount': targetAmount,
        'saved_amount': savedAmount,
        'target_years': targetYears,
        'expected_return': expectedReturnPercent,
        'created_at': createdAt,
      };

  factory FinancialGoal.fromMap(Map<String, dynamic> map) => FinancialGoal(
        id: map['id'] as int?,
        title: map['title'] as String? ?? '',
        category: map['category'] as String? ?? 'Savings',
        targetAmount: (map['target_amount'] as num?)?.toDouble() ?? 0,
        savedAmount: (map['saved_amount'] as num?)?.toDouble() ?? 0,
        targetYears: map['target_years'] as int? ?? 5,
        expectedReturnPercent:
            (map['expected_return'] as num?)?.toDouble() ?? 10.0,
        createdAt: map['created_at'] as String? ?? '',
      );
}

class AppSettingsState {
  final String languageCode;
  final ThemeMode themeMode;
  final String currencyCode;
  final bool indianNumberFormat;
  final int decimalPrecision;
  final bool hapticEnabled;
  final bool soundEnabled;
  final bool isPremium;
  final bool onboardingCompleted;

  const AppSettingsState({
    this.languageCode = 'en',
    this.themeMode = ThemeMode.system,
    this.currencyCode = 'INR',
    this.indianNumberFormat = true,
    this.decimalPrecision = 0,
    this.hapticEnabled = true,
    this.soundEnabled = true,
    this.isPremium = false,
    this.onboardingCompleted = false,
  });

  AppSettingsState copyWith({
    String? languageCode,
    ThemeMode? themeMode,
    String? currencyCode,
    bool? indianNumberFormat,
    int? decimalPrecision,
    bool? hapticEnabled,
    bool? soundEnabled,
    bool? isPremium,
    bool? onboardingCompleted,
  }) {
    return AppSettingsState(
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
      currencyCode: currencyCode ?? this.currencyCode,
      indianNumberFormat: indianNumberFormat ?? this.indianNumberFormat,
      decimalPrecision: decimalPrecision ?? this.decimalPrecision,
      hapticEnabled: hapticEnabled ?? this.hapticEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      isPremium: isPremium ?? this.isPremium,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }
}

class CalculatorDefinition {
  final String id;
  final String titleKey;
  final String subtitle;
  final String categoryId;
  final IconData icon;
  final Color color;
  final bool isPopular;

  const CalculatorDefinition({
    required this.id,
    required this.titleKey,
    required this.subtitle,
    required this.categoryId,
    required this.icon,
    required this.color,
    this.isPopular = false,
  });
}
