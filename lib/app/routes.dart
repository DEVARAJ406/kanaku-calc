import 'package:flutter/material.dart';
import '../calculators/basic/normal_scientific_calculator_screen.dart';
import '../calculators/basic/percentage_calculator_screen.dart';
import '../calculators/everyday/everyday_screens.dart';
import '../calculators/interest/interest_deposits_screens.dart';
import '../calculators/investment/advanced_investment_screens.dart';
import '../calculators/investment/sip_lumpsum_goal_screens.dart';
import '../calculators/loans/loans_screens.dart';
import '../calculators/planning/goal_tracker_screen.dart';
import '../calculators/planning/smart_compare_screen.dart';
import '../calculators/taxes/taxes_screens.dart';
import '../models/app_models.dart';

class AppRoutes {
  static Future<void> openCalculator(
    BuildContext context, {
    required String calcId,
    required AppSettingsState settings,
    required Set<String> favoriteIds,
    required Future<void> Function(String calcId) onToggleFavorite,
    VoidCallback? onDataChanged,
  }) async {
    final screen = _buildScreen(
      calcId: calcId,
      settings: settings,
      favoriteIds: favoriteIds,
      onToggleFavorite: onToggleFavorite,
    );

    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
    onDataChanged?.call();
  }

  static Widget _buildScreen({
    required String calcId,
    required AppSettingsState settings,
    required Set<String> favoriteIds,
    required Future<void> Function(String calcId) onToggleFavorite,
  }) {
    final isFav = favoriteIds.contains(calcId);
    void toggle() => onToggleFavorite(calcId);

    switch (calcId) {
      case 'normal':
        return NormalScientificCalculatorScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'percentage':
        return PercentageCalculatorScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'sip':
        return WealthProjectionScreen(
          mode: WealthCalcMode.sip,
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'stepup_sip':
        return WealthProjectionScreen(
          mode: WealthCalcMode.stepUpSip,
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'lumpsum':
        return WealthProjectionScreen(
          mode: WealthCalcMode.lumpsum,
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'goal_planner':
        return WealthProjectionScreen(
          mode: WealthCalcMode.goalPlanner,
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'cagr':
        return CagrCalculatorScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'retirement':
        return RetirementPlannerScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'swp':
        return SwpCalculatorScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'xirr':
        return XirrCalculatorScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'inflation':
        return InflationCalculatorScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'stock_avg':
        return StockAverageScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'dcf':
        return DcfValuationScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'si':
        return InterestDepositScreen(
          mode: DepositMode.si,
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'ci':
        return InterestDepositScreen(
          mode: DepositMode.ci,
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'fd':
        return InterestDepositScreen(
          mode: DepositMode.fd,
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'rd':
        return InterestDepositScreen(
          mode: DepositMode.rd,
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'ppf':
        return InterestDepositScreen(
          mode: DepositMode.ppf,
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'nsc_scss':
        return InterestDepositScreen(
          mode: DepositMode.nscScss,
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'emi':
        return EmiLoanCalculatorScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'prepayment':
        return LoanPrepaymentScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'eligibility':
        return LoanEligibilityScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'implied_rate':
        return ImpliedRateScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'emi_vs_rent':
        return EmiVsRentScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'gst':
        return GstCalculatorScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'income_tax':
        return IncomeTaxScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'discount':
        return DiscountProfitScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'age':
        return AgeDateScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'unit':
        return UnitConverterScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'currency':
        return CurrencyConverterScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'bmi':
        return BmiCalculatorScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'fuel_tip':
        return FuelTipCalculatorScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'smart_compare':
        return SmartCompareScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      case 'goal_tracker':
        return GoalTrackerScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
      default:
        return NormalScientificCalculatorScreen(
          settings: settings,
          isFavorite: isFav,
          onToggleFavorite: toggle,
        );
    }
  }
}
