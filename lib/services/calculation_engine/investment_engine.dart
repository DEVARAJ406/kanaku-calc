import 'dart:math' as math;

enum SipTiming { beginningOfMonth, endOfMonth }

class YearlyScheduleRow {
  final int year;
  final double investedOrPaid;
  final double returnsOrInterest;
  final double balance;

  const YearlyScheduleRow({
    required this.year,
    required this.investedOrPaid,
    required this.returnsOrInterest,
    required this.balance,
  });
}

class SipResult {
  final double totalInvested;
  final double estimatedReturns;
  final double maturityValue;
  final List<YearlyScheduleRow> yearlySchedule;

  const SipResult({
    required this.totalInvested,
    required this.estimatedReturns,
    required this.maturityValue,
    required this.yearlySchedule,
  });
}

class CagrResult {
  final double cagrPercent;
  final double absoluteGain;
  final double absoluteGainPercent;

  const CagrResult({
    required this.cagrPercent,
    required this.absoluteGain,
    required this.absoluteGainPercent,
  });
}

class GoalPlannerResult {
  final double targetAmount;
  final double requiredMonthlySip;
  final double requiredLumpsum;
  final double totalSipInvested;
  final double estimatedReturns;
  final List<YearlyScheduleRow> yearlySchedule;

  const GoalPlannerResult({
    required this.targetAmount,
    required this.requiredMonthlySip,
    required this.requiredLumpsum,
    required this.totalSipInvested,
    required this.estimatedReturns,
    required this.yearlySchedule,
  });
}

class RetirementResult {
  final double monthlyExpenseAtRetirement;
  final double requiredCorpus;
  final double requiredMonthlySip;
  final double totalInvested;
  final int yearsToRetire;
  final int yearsInRetirement;

  const RetirementResult({
    required this.monthlyExpenseAtRetirement,
    required this.requiredCorpus,
    required this.requiredMonthlySip,
    required this.totalInvested,
    required this.yearsToRetire,
    required this.yearsInRetirement,
  });
}

class SwpResult {
  final double initialCorpus;
  final double totalWithdrawn;
  final double finalBalance;
  final double totalReturnsEarned;
  final int? depletedAtMonth;
  final List<YearlyScheduleRow> yearlySchedule;

  const SwpResult({
    required this.initialCorpus,
    required this.totalWithdrawn,
    required this.finalBalance,
    required this.totalReturnsEarned,
    required this.depletedAtMonth,
    required this.yearlySchedule,
  });
}

class InflationResult {
  final double currentAmount;
  final double futureCost;
  final double purchasingPowerTodayValue;
  final double valueLost;

  const InflationResult({
    required this.currentAmount,
    required this.futureCost,
    required this.purchasingPowerTodayValue,
    required this.valueLost,
  });
}

class StockTranche {
  final double quantity;
  final double buyPrice;

  const StockTranche({required this.quantity, required this.buyPrice});
}

class StockAverageResult {
  final double totalShares;
  final double totalInvested;
  final double averagePrice;
  final double currentValue;
  final double profitOrLoss;
  final double returnPercent;

  const StockAverageResult({
    required this.totalShares,
    required this.totalInvested,
    required this.averagePrice,
    required this.currentValue,
    required this.profitOrLoss,
    required this.returnPercent,
  });
}

class DcfResult {
  final double pvOfCashFlows;
  final double terminalValue;
  final double pvOfTerminalValue;
  final double intrinsicEnterpriseValue;
  final double intrinsicValuePerShare;

  const DcfResult({
    required this.pvOfCashFlows,
    required this.terminalValue,
    required this.pvOfTerminalValue,
    required this.intrinsicEnterpriseValue,
    required this.intrinsicValuePerShare,
  });
}

class XirrCashFlow {
  final DateTime date;
  final double amount; // Negative = outflow/investment, Positive = inflow

  const XirrCashFlow({required this.date, required this.amount});
}

class InvestmentEngine {
  const InvestmentEngine();

  /// SIP Calculator supporting both Beginning-of-Month and End-of-Month contributions.
  /// Full double precision is maintained internally; round only for UI display.
  SipResult calculateSip({
    required double monthlyInvestment,
    required double annualReturnPercent,
    required int years,
    SipTiming timing = SipTiming.beginningOfMonth,
  }) {
    if (monthlyInvestment <= 0) {
      throw ArgumentError('Monthly investment must be greater than 0');
    }
    if (annualReturnPercent < 0) {
      throw ArgumentError('Expected return rate cannot be negative');
    }
    if (years <= 0) {
      throw ArgumentError('Duration must be at least 1 year');
    }

    final months = years * 12;
    final monthlyRate = annualReturnPercent / 12.0 / 100.0;

    double balance = 0;
    double invested = 0;
    final schedule = <YearlyScheduleRow>[];

    for (int m = 1; m <= months; m++) {
      if (timing == SipTiming.beginningOfMonth) {
        balance += monthlyInvestment;
        invested += monthlyInvestment;
        balance *= (1.0 + monthlyRate);
      } else {
        balance *= (1.0 + monthlyRate);
        balance += monthlyInvestment;
        invested += monthlyInvestment;
      }

      if (m % 12 == 0) {
        schedule.add(YearlyScheduleRow(
          year: m ~/ 12,
          investedOrPaid: invested,
          returnsOrInterest: balance - invested,
          balance: balance,
        ));
      }
    }

    return SipResult(
      totalInvested: invested,
      estimatedReturns: balance - invested,
      maturityValue: balance,
      yearlySchedule: schedule,
    );
  }

  /// Step-Up / Top-Up SIP: investment increases by [annualStepUpPercent] each year.
  SipResult calculateStepUpSip({
    required double initialMonthlyInvestment,
    required double annualStepUpPercent,
    required double annualReturnPercent,
    required int years,
    SipTiming timing = SipTiming.beginningOfMonth,
  }) {
    if (initialMonthlyInvestment <= 0) {
      throw ArgumentError('Monthly investment must be greater than 0');
    }
    if (annualStepUpPercent < 0) {
      throw ArgumentError('Step-up percentage cannot be negative');
    }
    if (annualReturnPercent < 0) {
      throw ArgumentError('Expected return rate cannot be negative');
    }
    if (years <= 0) {
      throw ArgumentError('Duration must be at least 1 year');
    }

    final monthlyRate = annualReturnPercent / 12.0 / 100.0;
    double balance = 0;
    double totalInvested = 0;
    double currentMonthly = initialMonthlyInvestment;
    final schedule = <YearlyScheduleRow>[];

    for (int y = 1; y <= years; y++) {
      for (int m = 1; m <= 12; m++) {
        if (timing == SipTiming.beginningOfMonth) {
          balance += currentMonthly;
          totalInvested += currentMonthly;
          balance *= (1.0 + monthlyRate);
        } else {
          balance *= (1.0 + monthlyRate);
          balance += currentMonthly;
          totalInvested += currentMonthly;
        }
      }
      schedule.add(YearlyScheduleRow(
        year: y,
        investedOrPaid: totalInvested,
        returnsOrInterest: balance - totalInvested,
        balance: balance,
      ));
      currentMonthly *= (1.0 + annualStepUpPercent / 100.0);
    }

    return SipResult(
      totalInvested: totalInvested,
      estimatedReturns: balance - totalInvested,
      maturityValue: balance,
      yearlySchedule: schedule,
    );
  }

  /// One-time Lumpsum investment compounded annually.
  SipResult calculateLumpsum({
    required double principal,
    required double annualReturnPercent,
    required int years,
  }) {
    if (principal <= 0) {
      throw ArgumentError('Investment amount must be greater than 0');
    }
    if (annualReturnPercent < 0) {
      throw ArgumentError('Expected return rate cannot be negative');
    }
    if (years <= 0) {
      throw ArgumentError('Duration must be at least 1 year');
    }

    final r = annualReturnPercent / 100.0;
    final schedule = <YearlyScheduleRow>[];
    for (int y = 1; y <= years; y++) {
      final bal = principal * math.pow(1.0 + r, y).toDouble();
      schedule.add(YearlyScheduleRow(
        year: y,
        investedOrPaid: principal,
        returnsOrInterest: bal - principal,
        balance: bal,
      ));
    }

    final maturity = schedule.last.balance;
    return SipResult(
      totalInvested: principal,
      estimatedReturns: maturity - principal,
      maturityValue: maturity,
      yearlySchedule: schedule,
    );
  }

  /// CAGR = (EV / BV)^(1 / t) - 1
  CagrResult calculateCagr({
    required double beginningValue,
    required double endingValue,
    required double years,
  }) {
    if (beginningValue <= 0) {
      throw ArgumentError('Beginning value must be greater than 0');
    }
    if (endingValue < 0) {
      throw ArgumentError('Ending value cannot be negative');
    }
    if (years <= 0) {
      throw ArgumentError('Time period must be greater than 0');
    }

    final ratio = endingValue / beginningValue;
    final cagr = (math.pow(ratio, 1.0 / years).toDouble() - 1.0) * 100.0;
    final gain = endingValue - beginningValue;
    final gainPct = (gain / beginningValue) * 100.0;

    return CagrResult(
      cagrPercent: cagr,
      absoluteGain: gain,
      absoluteGainPercent: gainPct,
    );
  }

  /// Goal Planner: work backward from target corpus to monthly SIP and lumpsum needed.
  GoalPlannerResult calculateGoalPlanner({
    required double targetAmount,
    required double annualReturnPercent,
    required int years,
  }) {
    if (targetAmount <= 0) {
      throw ArgumentError('Target amount must be greater than 0');
    }
    if (annualReturnPercent < 0) {
      throw ArgumentError('Return rate cannot be negative');
    }
    if (years <= 0) {
      throw ArgumentError('Duration must be at least 1 year');
    }

    final months = years * 12;
    final monthlyRate = annualReturnPercent / 12.0 / 100.0;
    final annualRate = annualReturnPercent / 100.0;

    double requiredSip;
    if (monthlyRate == 0) {
      requiredSip = targetAmount / months;
    } else {
      final factor = ((math.pow(1.0 + monthlyRate, months) - 1.0) / monthlyRate) *
          (1.0 + monthlyRate);
      requiredSip = targetAmount / factor;
    }

    final requiredLumpsum = annualRate == 0
        ? targetAmount
        : targetAmount / math.pow(1.0 + annualRate, years).toDouble();

    final sipProjection = calculateSip(
      monthlyInvestment: requiredSip,
      annualReturnPercent: annualReturnPercent,
      years: years,
      timing: SipTiming.beginningOfMonth,
    );

    return GoalPlannerResult(
      targetAmount: targetAmount,
      requiredMonthlySip: requiredSip,
      requiredLumpsum: requiredLumpsum,
      totalSipInvested: sipProjection.totalInvested,
      estimatedReturns: sipProjection.estimatedReturns,
      yearlySchedule: sipProjection.yearlySchedule,
    );
  }

  /// Retirement Planner: estimates corpus needed at retirement and monthly SIP to reach it.
  RetirementResult calculateRetirement({
    required int currentAge,
    required int retirementAge,
    required int lifeExpectancy,
    required double currentMonthlyExpense,
    required double inflationPercent,
    required double preRetirementReturnPercent,
    required double postRetirementReturnPercent,
  }) {
    if (currentAge < 18 || retirementAge <= currentAge) {
      throw ArgumentError('Retirement age must be greater than current age');
    }
    if (lifeExpectancy <= retirementAge) {
      throw ArgumentError('Life expectancy must be greater than retirement age');
    }
    if (currentMonthlyExpense <= 0) {
      throw ArgumentError('Monthly expense must be greater than 0');
    }

    final yearsToRetire = retirementAge - currentAge;
    final yearsInRetirement = lifeExpectancy - retirementAge;
    final inf = inflationPercent / 100.0;

    final expenseAtRetirement =
        currentMonthlyExpense * math.pow(1.0 + inf, yearsToRetire).toDouble();

    // Real monthly return in retirement adjusted for inflation
    final realAnnual =
        ((1.0 + postRetirementReturnPercent / 100.0) / (1.0 + inf)) - 1.0;
    final realMonthly = realAnnual / 12.0;
    final retirementMonths = yearsInRetirement * 12;

    double requiredCorpus;
    if (realMonthly.abs() < 1e-9) {
      requiredCorpus = expenseAtRetirement * retirementMonths;
    } else {
      requiredCorpus = expenseAtRetirement *
          ((1.0 - math.pow(1.0 + realMonthly, -retirementMonths).toDouble()) /
              realMonthly) *
          (1.0 + realMonthly);
    }

    final goal = calculateGoalPlanner(
      targetAmount: requiredCorpus,
      annualReturnPercent: preRetirementReturnPercent,
      years: yearsToRetire,
    );

    return RetirementResult(
      monthlyExpenseAtRetirement: expenseAtRetirement,
      requiredCorpus: requiredCorpus,
      requiredMonthlySip: goal.requiredMonthlySip,
      totalInvested: goal.totalSipInvested,
      yearsToRetire: yearsToRetire,
      yearsInRetirement: yearsInRetirement,
    );
  }

  /// SWP (Systematic Withdrawal Plan): simulates monthly returns & withdrawals.
  SwpResult calculateSwp({
    required double initialCorpus,
    required double monthlyWithdrawal,
    required double annualReturnPercent,
    required int years,
  }) {
    if (initialCorpus <= 0) {
      throw ArgumentError('Initial corpus must be greater than 0');
    }
    if (monthlyWithdrawal <= 0) {
      throw ArgumentError('Monthly withdrawal must be greater than 0');
    }
    if (annualReturnPercent < 0) {
      throw ArgumentError('Return rate cannot be negative');
    }
    if (years <= 0) {
      throw ArgumentError('Duration must be at least 1 year');
    }

    final monthlyRate = annualReturnPercent / 12.0 / 100.0;
    final totalMonths = years * 12;

    double balance = initialCorpus;
    double totalWithdrawn = 0;
    int? depletedAtMonth;
    final schedule = <YearlyScheduleRow>[];

    for (int m = 1; m <= totalMonths; m++) {
      balance *= (1.0 + monthlyRate);
      if (balance >= monthlyWithdrawal) {
        balance -= monthlyWithdrawal;
        totalWithdrawn += monthlyWithdrawal;
      } else {
        totalWithdrawn += balance;
        balance = 0;
        depletedAtMonth ??= m;
      }

      if (m % 12 == 0) {
        schedule.add(YearlyScheduleRow(
          year: m ~/ 12,
          investedOrPaid: totalWithdrawn,
          returnsOrInterest: (balance + totalWithdrawn) - initialCorpus,
          balance: balance,
        ));
      }
    }

    return SwpResult(
      initialCorpus: initialCorpus,
      totalWithdrawn: totalWithdrawn,
      finalBalance: balance,
      totalReturnsEarned: (balance + totalWithdrawn) - initialCorpus,
      depletedAtMonth: depletedAtMonth,
      yearlySchedule: schedule,
    );
  }

  /// XIRR solver using Newton-Raphson with fallback bisection.
  double calculateXirr(List<XirrCashFlow> cashFlows) {
    if (cashFlows.length < 2) {
      throw ArgumentError('At least 2 cash flows are required');
    }
    final hasPositive = cashFlows.any((c) => c.amount > 0);
    final hasNegative = cashFlows.any((c) => c.amount < 0);
    if (!hasPositive || !hasNegative) {
      throw ArgumentError(
          'Cash flows must include both investments (negative) and returns (positive)');
    }

    final sorted = [...cashFlows]..sort((a, b) => a.date.compareTo(b.date));
    final d0 = sorted.first.date;

    double npv(double rate) {
      double sum = 0;
      for (final cf in sorted) {
        final days = cf.date.difference(d0).inDays;
        final years = days / 365.0;
        sum += cf.amount / math.pow(1.0 + rate, years);
      }
      return sum;
    }

    double dNpv(double rate) {
      double sum = 0;
      for (final cf in sorted) {
        final days = cf.date.difference(d0).inDays;
        final years = days / 365.0;
        if (years == 0) continue;
        sum -= years * cf.amount / math.pow(1.0 + rate, years + 1.0);
      }
      return sum;
    }

    double guess = 0.1;
    for (int i = 0; i < 100; i++) {
      final f = npv(guess);
      if (f.abs() < 1e-7) return guess * 100.0;
      final df = dNpv(guess);
      if (df.abs() < 1e-10) break;
      final next = guess - f / df;
      if (next <= -0.99 || next.isNaN || next.isInfinite) break;
      if ((next - guess).abs() < 1e-7) return next * 100.0;
      guess = next;
    }

    // Bisection fallback in [-0.95, 10.0]
    double low = -0.95;
    double high = 10.0;
    double fLow = npv(low);
    for (int i = 0; i < 120; i++) {
      final mid = (low + high) / 2.0;
      final fMid = npv(mid);
      if (fMid.abs() < 1e-7) return mid * 100.0;
      if ((fLow > 0 && fMid > 0) || (fLow < 0 && fMid < 0)) {
        low = mid;
        fLow = fMid;
      } else {
        high = mid;
      }
    }
    return ((low + high) / 2.0) * 100.0;
  }

  /// Inflation impact calculator.
  InflationResult calculateInflation({
    required double currentAmount,
    required double annualInflationPercent,
    required int years,
  }) {
    if (currentAmount <= 0) {
      throw ArgumentError('Amount must be greater than 0');
    }
    if (annualInflationPercent < 0) {
      throw ArgumentError('Inflation rate cannot be negative');
    }
    if (years <= 0) {
      throw ArgumentError('Years must be at least 1');
    }

    final factor = math.pow(1.0 + annualInflationPercent / 100.0, years).toDouble();
    final futureCost = currentAmount * factor;
    final purchasingPower = currentAmount / factor;

    return InflationResult(
      currentAmount: currentAmount,
      futureCost: futureCost,
      purchasingPowerTodayValue: purchasingPower,
      valueLost: currentAmount - purchasingPower,
    );
  }

  /// Stock Average & Returns Calculator.
  StockAverageResult calculateStockAverage({
    required List<StockTranche> tranches,
    required double currentMarketPrice,
  }) {
    if (tranches.isEmpty) {
      throw ArgumentError('Add at least one purchase tranche');
    }
    double totalShares = 0;
    double totalCost = 0;
    for (final t in tranches) {
      if (t.quantity <= 0 || t.buyPrice < 0) {
        throw ArgumentError('Quantity must be > 0 and price >= 0');
      }
      totalShares += t.quantity;
      totalCost += t.quantity * t.buyPrice;
    }
    final avg = totalCost / totalShares;
    final currentValue = totalShares * currentMarketPrice;
    final pnl = currentValue - totalCost;
    final retPct = totalCost == 0 ? 0.0 : (pnl / totalCost) * 100.0;

    return StockAverageResult(
      totalShares: totalShares,
      totalInvested: totalCost,
      averagePrice: avg,
      currentValue: currentValue,
      profitOrLoss: pnl,
      returnPercent: retPct,
    );
  }

  /// Discounted Cash Flow (DCF) intrinsic valuation calculator.
  DcfResult calculateDcf({
    required double initialFreeCashFlow,
    required double growthRatePercent,
    required double discountRatePercent,
    required double terminalGrowthPercent,
    required int projectionYears,
    required double sharesOutstanding,
  }) {
    if (initialFreeCashFlow <= 0) {
      throw ArgumentError('Free cash flow must be greater than 0');
    }
    if (discountRatePercent <= terminalGrowthPercent) {
      throw ArgumentError(
          'Discount rate (WACC) must exceed terminal growth rate');
    }
    if (projectionYears <= 0 || sharesOutstanding <= 0) {
      throw ArgumentError('Years and shares must be greater than 0');
    }

    final g = growthRatePercent / 100.0;
    final r = discountRatePercent / 100.0;
    final tg = terminalGrowthPercent / 100.0;

    double pvCashFlows = 0;
    double fcf = initialFreeCashFlow;
    for (int y = 1; y <= projectionYears; y++) {
      fcf *= (1.0 + g);
      pvCashFlows += fcf / math.pow(1.0 + r, y).toDouble();
    }

    final terminalValue = (fcf * (1.0 + tg)) / (r - tg);
    final pvTerminal =
        terminalValue / math.pow(1.0 + r, projectionYears).toDouble();
    final totalIntrinsic = pvCashFlows + pvTerminal;

    return DcfResult(
      pvOfCashFlows: pvCashFlows,
      terminalValue: terminalValue,
      pvOfTerminalValue: pvTerminal,
      intrinsicEnterpriseValue: totalIntrinsic,
      intrinsicValuePerShare: totalIntrinsic / sharesOutstanding,
    );
  }
}
