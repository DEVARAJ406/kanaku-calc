import 'dart:math' as math;

class GstResult {
  final double originalOrNetAmount;
  final double gstAmount;
  final double totalOrGrossAmount;
  final double cgstAmount;
  final double sgstAmount;
  final double igstAmount;
  final double gstRatePercent;
  final bool isInclusive;

  const GstResult({
    required this.originalOrNetAmount,
    required this.gstAmount,
    required this.totalOrGrossAmount,
    required this.cgstAmount,
    required this.sgstAmount,
    required this.igstAmount,
    required this.gstRatePercent,
    required this.isInclusive,
  });
}

enum TaxFinancialYear {
  fy2024_25('FY 2024-25 (AY 2025-26)'),
  fy2025_26('FY 2025-26 (AY 2026-27)');

  final String label;
  const TaxFinancialYear(this.label);
}

class RegimeTaxBreakdown {
  final double grossIncome;
  final double standardDeduction;
  final double chapterViADeductions;
  final double taxableIncome;
  final double slabTax;
  final double rebate87A;
  final double cess;
  final double totalTax;
  final double effectiveRatePercent;

  const RegimeTaxBreakdown({
    required this.grossIncome,
    required this.standardDeduction,
    required this.chapterViADeductions,
    required this.taxableIncome,
    required this.slabTax,
    required this.rebate87A,
    required this.cess,
    required this.totalTax,
    required this.effectiveRatePercent,
  });
}

class IncomeTaxComparisonResult {
  final TaxFinancialYear financialYear;
  final RegimeTaxBreakdown oldRegime;
  final RegimeTaxBreakdown newRegime;
  final String recommendedRegime; // 'New' or 'Old'
  final double taxSavings;

  const IncomeTaxComparisonResult({
    required this.financialYear,
    required this.oldRegime,
    required this.newRegime,
    required this.recommendedRegime,
    required this.taxSavings,
  });
}

class AgeDifferenceResult {
  final int years;
  final int months;
  final int days;
  final int totalDays;
  final int totalWeeks;
  final int daysUntilNextBirthday;

  const AgeDifferenceResult({
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
    required this.totalWeeks,
    required this.daysUntilNextBirthday,
  });
}

class BmiResult {
  final double bmi;
  final String categoryKey;
  final double minHealthyWeightKg;
  final double maxHealthyWeightKg;

  const BmiResult({
    required this.bmi,
    required this.categoryKey,
    required this.minHealthyWeightKg,
    required this.maxHealthyWeightKg,
  });
}

class DiscountProfitResult {
  final double discountAmount;
  final double finalPrice;
  final double profitOrLoss;
  final double marginPercent;
  final double markupPercent;

  const DiscountProfitResult({
    required this.discountAmount,
    required this.finalPrice,
    required this.profitOrLoss,
    required this.marginPercent,
    required this.markupPercent,
  });
}

class TaxEverydayEngine {
  const TaxEverydayEngine();

  /// GST Calculator (supports Exclusive: Add GST, and Inclusive: Remove GST).
  GstResult calculateGst({
    required double amount,
    required double gstRatePercent,
    required bool isInclusive,
  }) {
    if (amount < 0) {
      throw ArgumentError('Amount cannot be negative');
    }
    if (gstRatePercent < 0) {
      throw ArgumentError('GST rate cannot be negative');
    }

    final double netAmount;
    final double gstAmount;
    final double totalAmount;

    if (isInclusive) {
      netAmount = amount / (1.0 + gstRatePercent / 100.0);
      gstAmount = amount - netAmount;
      totalAmount = amount;
    } else {
      netAmount = amount;
      gstAmount = amount * gstRatePercent / 100.0;
      totalAmount = amount + gstAmount;
    }

    return GstResult(
      originalOrNetAmount: netAmount,
      gstAmount: gstAmount,
      totalOrGrossAmount: totalAmount,
      cgstAmount: gstAmount / 2.0,
      sgstAmount: gstAmount / 2.0,
      igstAmount: gstAmount,
      gstRatePercent: gstRatePercent,
      isInclusive: isInclusive,
    );
  }

  /// India Income Tax Calculator (Old vs New Regime) with FY-specific rules.
  IncomeTaxComparisonResult calculateIncomeTax({
    required double annualIncome,
    required double section80CDeduction,
    required double section80DDeduction,
    required double otherExemptions,
    required bool isSalaried,
    TaxFinancialYear financialYear = TaxFinancialYear.fy2025_26,
  }) {
    if (annualIncome < 0) {
      throw ArgumentError('Annual income cannot be negative');
    }

    // OLD REGIME (FY 2024-25 & 2025-26 for <60 yrs individual)
    final oldStdDed = isSalaried ? math.min(50000.0, annualIncome) : 0.0;
    final capped80C = math.min(150000.0, math.max(0.0, section80CDeduction));
    final capped80D = math.min(100000.0, math.max(0.0, section80DDeduction));
    final chap6A = capped80C + capped80D + math.max(0.0, otherExemptions);
    final oldTaxable = math.max(0.0, annualIncome - oldStdDed - chap6A);

    double oldSlabTax = 0;
    if (oldTaxable > 1000000) {
      oldSlabTax += (oldTaxable - 1000000) * 0.30;
      oldSlabTax += 500000 * 0.20;
      oldSlabTax += 250000 * 0.05;
    } else if (oldTaxable > 500000) {
      oldSlabTax += (oldTaxable - 500000) * 0.20;
      oldSlabTax += 250000 * 0.05;
    } else if (oldTaxable > 250000) {
      oldSlabTax += (oldTaxable - 250000) * 0.05;
    }

    final oldRebate = oldTaxable <= 500000 ? math.min(12500.0, oldSlabTax) : 0.0;
    final oldAfterRebate = math.max(0.0, oldSlabTax - oldRebate);
    final oldCess = oldAfterRebate * 0.04;
    final oldTotal = oldAfterRebate + oldCess;

    final oldBreakdown = RegimeTaxBreakdown(
      grossIncome: annualIncome,
      standardDeduction: oldStdDed,
      chapterViADeductions: chap6A,
      taxableIncome: oldTaxable,
      slabTax: oldSlabTax,
      rebate87A: oldRebate,
      cess: oldCess,
      totalTax: oldTotal,
      effectiveRatePercent:
          annualIncome == 0 ? 0.0 : (oldTotal / annualIncome) * 100.0,
    );

    // NEW REGIME
    final newStdDed = isSalaried ? math.min(75000.0, annualIncome) : 0.0;
    final newTaxable = math.max(0.0, annualIncome - newStdDed);
    double newSlabTax = 0;
    double newRebate = 0;

    if (financialYear == TaxFinancialYear.fy2025_26) {
      // Budget 2025-26 Slabs:
      // 0-4L: 0%, 4-8L: 5%, 8-12L: 10%, 12-16L: 15%, 16-20L: 20%, 20-24L: 25%, >24L: 30%
      newSlabTax = _computeProgressiveTax(newTaxable, const [
        (400000.0, 0.0),
        (800000.0, 0.05),
        (1200000.0, 0.10),
        (1600000.0, 0.15),
        (2000000.0, 0.20),
        (2400000.0, 0.25),
        (double.infinity, 0.30),
      ]);
      if (newTaxable <= 1200000) {
        newRebate = math.min(60000.0, newSlabTax);
      } else {
        // Marginal relief above 12L
        final excessIncome = newTaxable - 1200000;
        if (newSlabTax > excessIncome) {
          newRebate = newSlabTax - excessIncome;
        }
      }
    } else {
      // FY 2024-25 New Regime Slabs:
      // 0-3L: 0%, 3-7L: 5%, 7-10L: 10%, 10-12L: 15%, 12-15L: 20%, >15L: 30%
      newSlabTax = _computeProgressiveTax(newTaxable, const [
        (300000.0, 0.0),
        (700000.0, 0.05),
        (1000000.0, 0.10),
        (1200000.0, 0.15),
        (1500000.0, 0.20),
        (double.infinity, 0.30),
      ]);
      if (newTaxable <= 700000) {
        newRebate = math.min(25000.0, newSlabTax);
      }
    }

    final newAfterRebate = math.max(0.0, newSlabTax - newRebate);
    final newCess = newAfterRebate * 0.04;
    final newTotal = newAfterRebate + newCess;

    final newBreakdown = RegimeTaxBreakdown(
      grossIncome: annualIncome,
      standardDeduction: newStdDed,
      chapterViADeductions: 0,
      taxableIncome: newTaxable,
      slabTax: newSlabTax,
      rebate87A: newRebate,
      cess: newCess,
      totalTax: newTotal,
      effectiveRatePercent:
          annualIncome == 0 ? 0.0 : (newTotal / annualIncome) * 100.0,
    );

    final recommendNew = newTotal <= oldTotal;
    return IncomeTaxComparisonResult(
      financialYear: financialYear,
      oldRegime: oldBreakdown,
      newRegime: newBreakdown,
      recommendedRegime: recommendNew ? 'New' : 'Old',
      taxSavings: (oldTotal - newTotal).abs(),
    );
  }

  double _computeProgressiveTax(
    double taxable,
    List<(double upperLimit, double rate)> slabs,
  ) {
    double tax = 0;
    double prevLimit = 0;
    for (final (upper, rate) in slabs) {
      if (taxable <= prevLimit) break;
      final portion = math.min(taxable, upper) - prevLimit;
      tax += portion * rate;
      prevLimit = upper;
    }
    return tax;
  }

  /// Discount, Profit & Loss, Margin & Markup calculator.
  DiscountProfitResult calculateDiscountAndProfit({
    required double originalOrSellingPrice,
    required double discountPercent,
    double costPrice = 0,
  }) {
    if (originalOrSellingPrice < 0 || discountPercent < 0 || discountPercent > 100) {
      throw ArgumentError('Invalid price or discount percentage');
    }
    final discountAmt = originalOrSellingPrice * discountPercent / 100.0;
    final finalPrice = originalOrSellingPrice - discountAmt;
    final pnl = finalPrice - costPrice;
    final marginPct = finalPrice == 0 ? 0.0 : (pnl / finalPrice) * 100.0;
    final markupPct = costPrice == 0 ? 0.0 : (pnl / costPrice) * 100.0;

    return DiscountProfitResult(
      discountAmount: discountAmt,
      finalPrice: finalPrice,
      profitOrLoss: pnl,
      marginPercent: marginPct,
      markupPercent: markupPct,
    );
  }

  /// Percentage calculations:
  /// mode 0: X% of Y
  /// mode 1: X is what % of Y
  /// mode 2: % change from X to Y
  double calculatePercentage({
    required double x,
    required double y,
    required int mode,
  }) {
    switch (mode) {
      case 0:
        return y * x / 100.0;
      case 1:
        if (y == 0) throw ArgumentError('Base value cannot be zero');
        return (x / y) * 100.0;
      case 2:
        if (x == 0) throw ArgumentError('Initial value cannot be zero');
        return ((y - x) / x) * 100.0;
      default:
        throw ArgumentError('Unsupported percentage mode');
    }
  }

  /// Exact Age & Date Difference calculator.
  AgeDifferenceResult calculateAgeOrDateDiff({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    if (end.isBefore(start)) {
      throw ArgumentError('End date must be on or after start date');
    }

    int years = end.year - start.year;
    int months = end.month - start.month;
    int days = end.day - start.day;

    if (days < 0) {
      months -= 1;
      final prevMonth = DateTime(end.year, end.month, 0);
      days += prevMonth.day;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }

    final totalDays = end.difference(start).inDays;
    final totalWeeks = totalDays ~/ 7;

    var nextBirthday = DateTime(end.year, start.month, start.day);
    if (!nextBirthday.isAfter(end)) {
      nextBirthday = DateTime(end.year + 1, start.month, start.day);
    }
    final daysUntilNextBirthday = nextBirthday.difference(end).inDays;

    return AgeDifferenceResult(
      years: years,
      months: months,
      days: days,
      totalDays: totalDays,
      totalWeeks: totalWeeks,
      daysUntilNextBirthday: daysUntilNextBirthday,
    );
  }

  /// BMI Calculator.
  BmiResult calculateBmi({
    required double weightKg,
    required double heightCm,
  }) {
    if (weightKg <= 0 || heightCm <= 0) {
      throw ArgumentError('Weight and height must be greater than 0');
    }
    final heightM = heightCm / 100.0;
    final bmi = weightKg / (heightM * heightM);

    String categoryKey;
    if (bmi < 18.5) {
      categoryKey = 'underweight';
    } else if (bmi < 25.0) {
      categoryKey = 'normal';
    } else if (bmi < 30.0) {
      categoryKey = 'overweight';
    } else {
      categoryKey = 'obese';
    }

    return BmiResult(
      bmi: bmi,
      categoryKey: categoryKey,
      minHealthyWeightKg: 18.5 * heightM * heightM,
      maxHealthyWeightKg: 24.9 * heightM * heightM,
    );
  }

  /// Unit Converter across Length, Weight, Temperature, Area, Volume.
  double convertUnit({
    required String category,
    required String fromUnit,
    required String toUnit,
    required double value,
  }) {
    if (fromUnit == toUnit) return value;

    if (category == 'Temperature') {
      double celsius;
      switch (fromUnit) {
        case 'Celsius (°C)':
          celsius = value;
          break;
        case 'Fahrenheit (°F)':
          celsius = (value - 32.0) * 5.0 / 9.0;
          break;
        case 'Kelvin (K)':
          celsius = value - 273.15;
          break;
        default:
          throw ArgumentError('Unknown temperature unit');
      }
      switch (toUnit) {
        case 'Celsius (°C)':
          return celsius;
        case 'Fahrenheit (°F)':
          return celsius * 9.0 / 5.0 + 32.0;
        case 'Kelvin (K)':
          return celsius + 273.15;
        default:
          throw ArgumentError('Unknown temperature unit');
      }
    }

    final factors = unitFactors[category];
    if (factors == null ||
        !factors.containsKey(fromUnit) ||
        !factors.containsKey(toUnit)) {
      throw ArgumentError('Invalid unit conversion');
    }
    final baseValue = value * factors[fromUnit]!;
    return baseValue / factors[toUnit]!;
  }

  static const Map<String, Map<String, double>> unitFactors = {
    'Length': {
      'Meter (m)': 1.0,
      'Kilometer (km)': 1000.0,
      'Centimeter (cm)': 0.01,
      'Millimeter (mm)': 0.001,
      'Mile (mi)': 1609.344,
      'Yard (yd)': 0.9144,
      'Foot (ft)': 0.3048,
      'Inch (in)': 0.0254,
    },
    'Weight': {
      'Kilogram (kg)': 1.0,
      'Gram (g)': 0.001,
      'Milligram (mg)': 0.000001,
      'Metric Ton (t)': 1000.0,
      'Pound (lb)': 0.45359237,
      'Ounce (oz)': 0.028349523125,
    },
    'Area': {
      'Square Meter (m²)': 1.0,
      'Square Foot (ft²)': 0.09290304,
      'Square Yard (yd²)': 0.83612736,
      'Acre': 4046.8564224,
      'Hectare (ha)': 10000.0,
      'Cent (India)': 40.468564224,
    },
    'Volume': {
      'Liter (L)': 1.0,
      'Milliliter (mL)': 0.001,
      'Cubic Meter (m³)': 1000.0,
      'Gallon (US)': 3.785411784,
      'Fluid Ounce (fl oz)': 0.0295735295625,
    },
  };

  /// Fuel cost calculator.
  ({double fuelNeededLiters, double totalCost, double costPerKm})
      calculateFuelCost({
    required double distanceKm,
    required double mileageKmPerLiter,
    required double fuelPricePerLiter,
  }) {
    if (distanceKm < 0 || mileageKmPerLiter <= 0 || fuelPricePerLiter < 0) {
      throw ArgumentError('Invalid fuel trip inputs');
    }
    final liters = distanceKm / mileageKmPerLiter;
    final cost = liters * fuelPricePerLiter;
    final perKm = distanceKm == 0 ? 0.0 : cost / distanceKm;
    return (fuelNeededLiters: liters, totalCost: cost, costPerKm: perKm);
  }

  /// Tip & Split Bill calculator.
  ({double tipAmount, double totalBill, double perPersonAmount})
      calculateTipSplit({
    required double billAmount,
    required double tipPercent,
    required int people,
  }) {
    if (billAmount < 0 || tipPercent < 0 || people <= 0) {
      throw ArgumentError('Invalid bill split inputs');
    }
    final tip = billAmount * tipPercent / 100.0;
    final total = billAmount + tip;
    return (tipAmount: tip, totalBill: total, perPersonAmount: total / people);
  }
}
