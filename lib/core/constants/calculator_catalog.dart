import 'package:flutter/material.dart';
import '../../models/app_models.dart';

class CalculatorCatalog {
  static const List<({String id, String titleKey, IconData icon, Color color})>
      categories = [
    (
      id: 'basic',
      titleKey: 'cat_basic',
      icon: Icons.calculate_rounded,
      color: Color(0xFF4F46E5),
    ),
    (
      id: 'investment',
      titleKey: 'cat_investment',
      icon: Icons.trending_up_rounded,
      color: Color(0xFF10B981),
    ),
    (
      id: 'interest',
      titleKey: 'cat_interest',
      icon: Icons.account_balance_rounded,
      color: Color(0xFF0EA5E9),
    ),
    (
      id: 'loans',
      titleKey: 'cat_loans',
      icon: Icons.home_work_rounded,
      color: Color(0xFFF59E0B),
    ),
    (
      id: 'taxes',
      titleKey: 'cat_taxes',
      icon: Icons.receipt_long_rounded,
      color: Color(0xFFEC4899),
    ),
    (
      id: 'everyday',
      titleKey: 'cat_everyday',
      icon: Icons.build_circle_rounded,
      color: Color(0xFF8B5CF6),
    ),
    (
      id: 'planning',
      titleKey: 'cat_planning',
      icon: Icons.flag_rounded,
      color: Color(0xFF14B8A6),
    ),
  ];

  static const List<CalculatorDefinition> allCalculators = [
    // 01. Normal & Scientific
    CalculatorDefinition(
      id: 'normal',
      titleKey: 'calc_normal',
      subtitle: 'BODMAS, Scientific Trig/Log, Memory & History',
      categoryId: 'basic',
      icon: Icons.calculate_rounded,
      color: Color(0xFF4F46E5),
      isPopular: true,
    ),
    CalculatorDefinition(
      id: 'percentage',
      titleKey: 'calc_percentage',
      subtitle: 'Find %, % increase/decrease & share',
      categoryId: 'basic',
      icon: Icons.percent_rounded,
      color: Color(0xFF6366F1),
      isPopular: true,
    ),

    // 02. Investments & Wealth
    CalculatorDefinition(
      id: 'sip',
      titleKey: 'calc_sip',
      subtitle: 'Mutual fund SIP returns + BOM/EOM + Schedule',
      categoryId: 'investment',
      icon: Icons.show_chart_rounded,
      color: Color(0xFF10B981),
      isPopular: true,
    ),
    CalculatorDefinition(
      id: 'stepup_sip',
      titleKey: 'calc_stepup_sip',
      subtitle: 'Top-up SIP with annual % increase',
      categoryId: 'investment',
      icon: Icons.stacked_line_chart_rounded,
      color: Color(0xFF059669),
      isPopular: true,
    ),
    CalculatorDefinition(
      id: 'lumpsum',
      titleKey: 'calc_lumpsum',
      subtitle: 'One-time investment future value',
      categoryId: 'investment',
      icon: Icons.savings_rounded,
      color: Color(0xFF16A34A),
    ),
    CalculatorDefinition(
      id: 'cagr',
      titleKey: 'calc_cagr',
      subtitle: 'Compound Annual Growth Rate',
      categoryId: 'investment',
      icon: Icons.speed_rounded,
      color: Color(0xFF0D9488),
    ),
    CalculatorDefinition(
      id: 'goal_planner',
      titleKey: 'calc_goal',
      subtitle: 'Target corpus to required monthly SIP',
      categoryId: 'investment',
      icon: Icons.track_changes_rounded,
      color: Color(0xFF14B8A6),
    ),
    CalculatorDefinition(
      id: 'retirement',
      titleKey: 'calc_retirement',
      subtitle: 'Inflation-adjusted retirement corpus & SIP',
      categoryId: 'investment',
      icon: Icons.elderly_rounded,
      color: Color(0xFF0F766E),
    ),
    CalculatorDefinition(
      id: 'swp',
      titleKey: 'calc_swp',
      subtitle: 'Systematic Withdrawal Plan & sustainability',
      categoryId: 'investment',
      icon: Icons.currency_exchange_rounded,
      color: Color(0xFF22C55E),
    ),
    CalculatorDefinition(
      id: 'xirr',
      titleKey: 'calc_xirr',
      subtitle: 'Extended IRR for irregular cashflows',
      categoryId: 'investment',
      icon: Icons.date_range_rounded,
      color: Color(0xFF047857),
    ),
    CalculatorDefinition(
      id: 'inflation',
      titleKey: 'calc_inflation',
      subtitle: 'Future cost & purchasing power impact',
      categoryId: 'investment',
      icon: Icons.trending_down_rounded,
      color: Color(0xFFE11D48),
    ),
    CalculatorDefinition(
      id: 'stock_avg',
      titleKey: 'calc_stock_avg',
      subtitle: 'Average buy price across tranches & P&L',
      categoryId: 'investment',
      icon: Icons.candlestick_chart_rounded,
      color: Color(0xFF2563EB),
    ),
    CalculatorDefinition(
      id: 'dcf',
      titleKey: 'calc_dcf',
      subtitle: 'Intrinsic business & per-share valuation',
      categoryId: 'investment',
      icon: Icons.analytics_rounded,
      color: Color(0xFF4338CA),
    ),

    // 03. Interest & Deposits
    CalculatorDefinition(
      id: 'si',
      titleKey: 'calc_si',
      subtitle: 'Simple Interest P × R × T / 100',
      categoryId: 'interest',
      icon: Icons.money_rounded,
      color: Color(0xFF0284C7),
    ),
    CalculatorDefinition(
      id: 'ci',
      titleKey: 'calc_ci',
      subtitle: 'Yearly, Quarterly, Monthly & Daily compounding',
      categoryId: 'interest',
      icon: Icons.auto_graph_rounded,
      color: Color(0xFF0EA5E9),
      isPopular: true,
    ),
    CalculatorDefinition(
      id: 'fd',
      titleKey: 'calc_fd',
      subtitle: 'Fixed Deposit maturity & compounding',
      categoryId: 'interest',
      icon: Icons.account_balance_rounded,
      color: Color(0xFF0369A1),
      isPopular: true,
    ),
    CalculatorDefinition(
      id: 'rd',
      titleKey: 'calc_rd',
      subtitle: 'Recurring Deposit maturity & interest',
      categoryId: 'interest',
      icon: Icons.repeat_rounded,
      color: Color(0xFF0891B2),
    ),
    CalculatorDefinition(
      id: 'ppf',
      titleKey: 'calc_ppf',
      subtitle: 'Public Provident Fund 15+ year projection',
      categoryId: 'interest',
      icon: Icons.verified_user_rounded,
      color: Color(0xFF0D9488),
      isPopular: true,
    ),
    CalculatorDefinition(
      id: 'nsc_scss',
      titleKey: 'calc_nsc_scss',
      subtitle: 'NSC 5-year & Senior Citizen Savings (SCSS)',
      categoryId: 'interest',
      icon: Icons.assured_workload_rounded,
      color: Color(0xFF0284C7),
    ),

    // 04. Loans & Rates
    CalculatorDefinition(
      id: 'emi',
      titleKey: 'calc_emi',
      subtitle: 'Home, Car, Personal & Education Loan EMI',
      categoryId: 'loans',
      icon: Icons.home_work_rounded,
      color: Color(0xFFF59E0B),
      isPopular: true,
    ),
    CalculatorDefinition(
      id: 'prepayment',
      titleKey: 'calc_prepayment',
      subtitle: 'Interest & months saved with extra payments',
      categoryId: 'loans',
      icon: Icons.fast_forward_rounded,
      color: Color(0xFFD97706),
    ),
    CalculatorDefinition(
      id: 'eligibility',
      titleKey: 'calc_eligibility',
      subtitle: 'Maximum loan eligibility by income & FOIR',
      categoryId: 'loans',
      icon: Icons.fact_check_rounded,
      color: Color(0xFFB45309),
    ),
    CalculatorDefinition(
      id: 'implied_rate',
      titleKey: 'calc_implied_rate',
      subtitle: 'Find implied annual rate from target & tenure',
      categoryId: 'loans',
      icon: Icons.find_in_page_rounded,
      color: Color(0xFFEA580C),
    ),
    CalculatorDefinition(
      id: 'emi_vs_rent',
      titleKey: 'calc_emi_vs_rent',
      subtitle: 'Compare buying on EMI vs renting & investing',
      categoryId: 'loans',
      icon: Icons.balance_rounded,
      color: Color(0xFFCA8A04),
    ),

    // 05. Taxes & Valuation
    CalculatorDefinition(
      id: 'gst',
      titleKey: 'calc_gst',
      subtitle: 'Inclusive / Exclusive + CGST / SGST / IGST',
      categoryId: 'taxes',
      icon: Icons.receipt_long_rounded,
      color: Color(0xFFEC4899),
      isPopular: true,
    ),
    CalculatorDefinition(
      id: 'income_tax',
      titleKey: 'calc_income_tax',
      subtitle: 'India FY 2024-25 & 2025-26 Old vs New Regime',
      categoryId: 'taxes',
      icon: Icons.account_balance_wallet_rounded,
      color: Color(0xFFDB2777),
      isPopular: true,
    ),
    CalculatorDefinition(
      id: 'discount',
      titleKey: 'calc_discount',
      subtitle: 'Discount, Profit & Loss, Margin & Markup',
      categoryId: 'taxes',
      icon: Icons.local_offer_rounded,
      color: Color(0xFFE11D48),
    ),

    // 06. Everyday Tools
    CalculatorDefinition(
      id: 'age',
      titleKey: 'calc_age',
      subtitle: 'Exact age, date difference & next birthday',
      categoryId: 'everyday',
      icon: Icons.cake_rounded,
      color: Color(0xFF8B5CF6),
    ),
    CalculatorDefinition(
      id: 'unit',
      titleKey: 'calc_unit',
      subtitle: 'Length, Weight, Temperature, Area & Volume',
      categoryId: 'everyday',
      icon: Icons.straighten_rounded,
      color: Color(0xFF7C3AED),
    ),
    CalculatorDefinition(
      id: 'currency',
      titleKey: 'calc_currency',
      subtitle: 'Offline + optional live currency conversion',
      categoryId: 'everyday',
      icon: Icons.currency_rupee_rounded,
      color: Color(0xFF6D28D9),
    ),
    CalculatorDefinition(
      id: 'bmi',
      titleKey: 'calc_bmi',
      subtitle: 'Body Mass Index & healthy weight range',
      categoryId: 'everyday',
      icon: Icons.monitor_weight_rounded,
      color: Color(0xFF9333EA),
    ),
    CalculatorDefinition(
      id: 'fuel_tip',
      titleKey: 'calc_fuel_tip',
      subtitle: 'Trip fuel cost & group bill splitter',
      categoryId: 'everyday',
      icon: Icons.local_gas_station_rounded,
      color: Color(0xFFA855F7),
    ),

    // 07. Financial Planning Tools
    CalculatorDefinition(
      id: 'smart_compare',
      titleKey: 'smart_compare',
      subtitle: 'SIP vs FD, Loan A vs B, SIP 5k vs 10k',
      categoryId: 'planning',
      icon: Icons.compare_arrows_rounded,
      color: Color(0xFF14B8A6),
      isPopular: true,
    ),
    CalculatorDefinition(
      id: 'goal_tracker',
      titleKey: 'goal_tracker',
      subtitle: 'Track savings targets offline in SQLite',
      categoryId: 'planning',
      icon: Icons.flag_circle_rounded,
      color: Color(0xFF0D9488),
    ),
  ];

  static CalculatorDefinition? findById(String id) {
    for (final c in allCalculators) {
      if (c.id == id) return c;
    }
    return null;
  }
}
