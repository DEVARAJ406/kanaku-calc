import 'dart:math' as math;
import 'investment_engine.dart';

enum CompoundingFrequency {
  yearly(1),
  halfYearly(2),
  quarterly(4),
  monthly(12),
  daily(365);

  final int periodsPerYear;
  const CompoundingFrequency(this.periodsPerYear);
}

class InterestResult {
  final double principal;
  final double totalInterest;
  final double maturityAmount;
  final List<YearlyScheduleRow> yearlySchedule;

  const InterestResult({
    required this.principal,
    required this.totalInterest,
    required this.maturityAmount,
    required this.yearlySchedule,
  });
}

class ScssResult {
  final double depositAmount;
  final double quarterlyInterest;
  final double totalInterest;
  final double maturityValue;

  const ScssResult({
    required this.depositAmount,
    required this.quarterlyInterest,
    required this.totalInterest,
    required this.maturityValue,
  });
}

class EmiMonthRow {
  final int month;
  final double emiPaid;
  final double principalComponent;
  final double interestComponent;
  final double closingBalance;

  const EmiMonthRow({
    required this.month,
    required this.emiPaid,
    required this.principalComponent,
    required this.interestComponent,
    required this.closingBalance,
  });
}

class EmiResult {
  final double loanAmount;
  final double monthlyEmi;
  final double totalInterest;
  final double totalPayment;
  final List<EmiMonthRow> monthlySchedule;
  final List<YearlyScheduleRow> yearlySchedule;

  const EmiResult({
    required this.loanAmount,
    required this.monthlyEmi,
    required this.totalInterest,
    required this.totalPayment,
    required this.monthlySchedule,
    required this.yearlySchedule,
  });
}

class LoanPrepaymentResult {
  final double originalTotalInterest;
  final double newTotalInterest;
  final double interestSaved;
  final int originalMonths;
  final int newMonths;
  final int monthsSaved;
  final double revisedEmi;

  const LoanPrepaymentResult({
    required this.originalTotalInterest,
    required this.newTotalInterest,
    required this.interestSaved,
    required this.originalMonths,
    required this.newMonths,
    required this.monthsSaved,
    required this.revisedEmi,
  });
}

class LoanEligibilityResult {
  final double maxMonthlyEmi;
  final double maxEligibleLoan;
  final double totalPayable;
  final double totalInterest;

  const LoanEligibilityResult({
    required this.maxMonthlyEmi,
    required this.maxEligibleLoan,
    required this.totalPayable,
    required this.totalInterest,
  });
}

class EmiVsRentResult {
  final double totalLoanEmiPaid;
  final double homeValueAtEnd;
  final double netBuyingWealth;
  final double totalRentPaid;
  final double investmentCorpusFromSavings;
  final double netRentingWealth;
  final bool buyingBetter;

  const EmiVsRentResult({
    required this.totalLoanEmiPaid,
    required this.homeValueAtEnd,
    required this.netBuyingWealth,
    required this.totalRentPaid,
    required this.investmentCorpusFromSavings,
    required this.netRentingWealth,
    required this.buyingBetter,
  });
}

class InterestLoanEngine {
  const InterestLoanEngine();

  /// Simple Interest: I = P * R * T / 100
  InterestResult calculateSimpleInterest({
    required double principal,
    required double annualRatePercent,
    required double years,
  }) {
    if (principal <= 0) {
      throw ArgumentError('Principal must be greater than 0');
    }
    if (annualRatePercent < 0) {
      throw ArgumentError('Interest rate cannot be negative');
    }
    if (years <= 0) {
      throw ArgumentError('Time period must be greater than 0');
    }

    final annualInterest = principal * annualRatePercent / 100.0;
    final totalInterest = annualInterest * years;
    final maturity = principal + totalInterest;

    final schedule = <YearlyScheduleRow>[];
    final wholeYears = years.ceil();
    for (int y = 1; y <= wholeYears; y++) {
      final elapsed = y <= years ? y.toDouble() : years;
      final earned = annualInterest * elapsed;
      schedule.add(YearlyScheduleRow(
        year: y,
        investedOrPaid: principal,
        returnsOrInterest: earned,
        balance: principal + earned,
      ));
    }

    return InterestResult(
      principal: principal,
      totalInterest: totalInterest,
      maturityAmount: maturity,
      yearlySchedule: schedule,
    );
  }

  /// Compound Interest: A = P * (1 + r / n)^(n * t)
  InterestResult calculateCompoundInterest({
    required double principal,
    required double annualRatePercent,
    required double years,
    CompoundingFrequency frequency = CompoundingFrequency.yearly,
  }) {
    if (principal <= 0) {
      throw ArgumentError('Principal must be greater than 0');
    }
    if (annualRatePercent < 0) {
      throw ArgumentError('Interest rate cannot be negative');
    }
    if (years <= 0) {
      throw ArgumentError('Time period must be greater than 0');
    }

    final r = annualRatePercent / 100.0;
    final n = frequency.periodsPerYear;
    final amount =
        principal * math.pow(1.0 + r / n, n * years).toDouble();

    final schedule = <YearlyScheduleRow>[];
    final wholeYears = years.ceil();
    for (int y = 1; y <= wholeYears; y++) {
      final elapsed = y <= years ? y.toDouble() : years;
      final bal = principal * math.pow(1.0 + r / n, n * elapsed).toDouble();
      schedule.add(YearlyScheduleRow(
        year: y,
        investedOrPaid: principal,
        returnsOrInterest: bal - principal,
        balance: bal,
      ));
    }

    return InterestResult(
      principal: principal,
      totalInterest: amount - principal,
      maturityAmount: amount,
      yearlySchedule: schedule,
    );
  }

  /// Fixed Deposit (FD) Calculator (defaults to quarterly compounding per Indian banks).
  InterestResult calculateFd({
    required double depositAmount,
    required double annualRatePercent,
    required double years,
    CompoundingFrequency frequency = CompoundingFrequency.quarterly,
  }) {
    return calculateCompoundInterest(
      principal: depositAmount,
      annualRatePercent: annualRatePercent,
      years: years,
      frequency: frequency,
    );
  }

  /// Recurring Deposit (RD) Calculator with quarterly compounding standard.
  InterestResult calculateRd({
    required double monthlyDeposit,
    required double annualRatePercent,
    required int months,
  }) {
    if (monthlyDeposit <= 0) {
      throw ArgumentError('Monthly deposit must be greater than 0');
    }
    if (annualRatePercent < 0) {
      throw ArgumentError('Interest rate cannot be negative');
    }
    if (months <= 0) {
      throw ArgumentError('Tenure must be at least 1 month');
    }

    final r = annualRatePercent / 100.0;
    const n = 4; // Quarterly compounding
    double maturity = 0;

    // Each monthly installment i (1..months) stays invested for (months - i + 1) months
    for (int i = 1; i <= months; i++) {
      final remainingYears = (months - i + 1) / 12.0;
      maturity +=
          monthlyDeposit * math.pow(1.0 + r / n, n * remainingYears).toDouble();
    }

    final totalPrincipal = monthlyDeposit * months;
    final schedule = <YearlyScheduleRow>[];
    final totalYears = (months / 12.0).ceil();
    for (int y = 1; y <= totalYears; y++) {
      final mLimit = math.min(y * 12, months);
      double subMaturity = 0;
      for (int i = 1; i <= mLimit; i++) {
        final remYears = (mLimit - i + 1) / 12.0;
        subMaturity +=
            monthlyDeposit * math.pow(1.0 + r / n, n * remYears).toDouble();
      }
      final subPrincipal = monthlyDeposit * mLimit;
      schedule.add(YearlyScheduleRow(
        year: y,
        investedOrPaid: subPrincipal,
        returnsOrInterest: subMaturity - subPrincipal,
        balance: subMaturity,
      ));
    }

    return InterestResult(
      principal: totalPrincipal,
      totalInterest: maturity - totalPrincipal,
      maturityAmount: maturity,
      yearlySchedule: schedule,
    );
  }

  /// PPF (Public Provident Fund) Calculator (annual deposit compounded annually, 15+ years).
  InterestResult calculatePpf({
    required double yearlyDeposit,
    required double annualRatePercent,
    required int years,
  }) {
    if (yearlyDeposit <= 0) {
      throw ArgumentError('Yearly deposit must be greater than 0');
    }
    if (annualRatePercent < 0) {
      throw ArgumentError('Interest rate cannot be negative');
    }
    if (years < 1) {
      throw ArgumentError('Duration must be at least 1 year');
    }

    final r = annualRatePercent / 100.0;
    double balance = 0;
    double invested = 0;
    final schedule = <YearlyScheduleRow>[];

    for (int y = 1; y <= years; y++) {
      balance += yearlyDeposit;
      invested += yearlyDeposit;
      final interest = balance * r;
      balance += interest;
      schedule.add(YearlyScheduleRow(
        year: y,
        investedOrPaid: invested,
        returnsOrInterest: balance - invested,
        balance: balance,
      ));
    }

    return InterestResult(
      principal: invested,
      totalInterest: balance - invested,
      maturityAmount: balance,
      yearlySchedule: schedule,
    );
  }

  /// NSC (National Savings Certificate) - 5 year annual compounding.
  InterestResult calculateNsc({
    required double depositAmount,
    required double annualRatePercent,
    int years = 5,
  }) {
    return calculateCompoundInterest(
      principal: depositAmount,
      annualRatePercent: annualRatePercent,
      years: years.toDouble(),
      frequency: CompoundingFrequency.yearly,
    );
  }

  /// Senior Citizen Savings Scheme (SCSS) - quarterly interest payout, principal returned at maturity.
  ScssResult calculateScss({
    required double depositAmount,
    required double annualRatePercent,
    int years = 5,
  }) {
    if (depositAmount <= 0 || annualRatePercent < 0 || years <= 0) {
      throw ArgumentError('Invalid SCSS inputs');
    }
    final quarterlyInterest = depositAmount * (annualRatePercent / 100.0) / 4.0;
    final totalInterest = quarterlyInterest * 4 * years;
    return ScssResult(
      depositAmount: depositAmount,
      quarterlyInterest: quarterlyInterest,
      totalInterest: totalInterest,
      maturityValue: depositAmount + totalInterest,
    );
  }

  /// Loan / EMI Calculator with full monthly and yearly amortization schedules.
  /// Correctly handles 0% interest rate.
  EmiResult calculateEmi({
    required double loanAmount,
    required double annualRatePercent,
    required int tenureMonths,
  }) {
    if (loanAmount <= 0) {
      throw ArgumentError('Loan amount must be greater than 0');
    }
    if (annualRatePercent < 0) {
      throw ArgumentError('Interest rate cannot be negative');
    }
    if (tenureMonths <= 0) {
      throw ArgumentError('Tenure must be at least 1 month');
    }

    final monthlyRate = annualRatePercent / 12.0 / 100.0;
    final double emi;
    if (monthlyRate == 0) {
      emi = loanAmount / tenureMonths;
    } else {
      final factor = math.pow(1.0 + monthlyRate, tenureMonths).toDouble();
      emi = loanAmount * monthlyRate * factor / (factor - 1.0);
    }

    final monthlySchedule = <EmiMonthRow>[];
    final yearlySchedule = <YearlyScheduleRow>[];

    double balance = loanAmount;
    double cumulativeInterest = 0;
    double cumulativePrincipal = 0;

    for (int m = 1; m <= tenureMonths; m++) {
      final interestPart = balance * monthlyRate;
      double principalPart = emi - interestPart;
      if (m == tenureMonths || principalPart > balance) {
        principalPart = balance;
      }
      final actualEmi = principalPart + interestPart;
      balance = math.max(0.0, balance - principalPart);
      cumulativeInterest += interestPart;
      cumulativePrincipal += principalPart;

      monthlySchedule.add(EmiMonthRow(
        month: m,
        emiPaid: actualEmi,
        principalComponent: principalPart,
        interestComponent: interestPart,
        closingBalance: balance,
      ));

      if (m % 12 == 0 || m == tenureMonths) {
        yearlySchedule.add(YearlyScheduleRow(
          year: ((m - 1) ~/ 12) + 1,
          investedOrPaid: cumulativePrincipal,
          returnsOrInterest: cumulativeInterest,
          balance: balance,
        ));
      }
    }

    return EmiResult(
      loanAmount: loanAmount,
      monthlyEmi: emi,
      totalInterest: cumulativeInterest,
      totalPayment: loanAmount + cumulativeInterest,
      monthlySchedule: monthlySchedule,
      yearlySchedule: yearlySchedule,
    );
  }

  /// Loan Prepayment impact calculator.
  LoanPrepaymentResult calculateLoanPrepayment({
    required double loanAmount,
    required double annualRatePercent,
    required int tenureMonths,
    double extraMonthlyPayment = 0,
    double oneTimePrepayment = 0,
  }) {
    if (extraMonthlyPayment < 0 || oneTimePrepayment < 0) {
      throw ArgumentError('Prepayment cannot be negative');
    }

    final original = calculateEmi(
      loanAmount: loanAmount,
      annualRatePercent: annualRatePercent,
      tenureMonths: tenureMonths,
    );

    final monthlyRate = annualRatePercent / 12.0 / 100.0;
    double balance = math.max(0.0, loanAmount - oneTimePrepayment);
    double newTotalInterest = 0;
    int monthsTaken = 0;

    while (balance > 0.01 && monthsTaken < tenureMonths * 2) {
      monthsTaken++;
      final interest = balance * monthlyRate;
      final totalPayment = original.monthlyEmi + extraMonthlyPayment;
      final principalPaid = math.min(balance, totalPayment - interest);
      if (principalPaid <= 0 && monthlyRate > 0) {
        throw ArgumentError('Payment does not cover monthly interest');
      }
      newTotalInterest += interest;
      balance = math.max(0.0, balance - principalPaid);
    }

    return LoanPrepaymentResult(
      originalTotalInterest: original.totalInterest,
      newTotalInterest: newTotalInterest,
      interestSaved: math.max(0.0, original.totalInterest - newTotalInterest),
      originalMonths: tenureMonths,
      newMonths: monthsTaken,
      monthsSaved: math.max(0, tenureMonths - monthsTaken),
      revisedEmi: original.monthlyEmi + extraMonthlyPayment,
    );
  }

  /// Loan Eligibility Calculator based on FOIR (Fixed Obligation to Income Ratio).
  LoanEligibilityResult calculateLoanEligibility({
    required double monthlyIncome,
    required double existingMonthlyEmis,
    required double annualRatePercent,
    required int tenureYears,
    double foirPercent = 50.0,
  }) {
    if (monthlyIncome <= 0 || tenureYears <= 0 || annualRatePercent < 0) {
      throw ArgumentError('Invalid eligibility inputs');
    }
    final maxEmi =
        math.max(0.0, (monthlyIncome * foirPercent / 100.0) - existingMonthlyEmis);
    final months = tenureYears * 12;
    final monthlyRate = annualRatePercent / 12.0 / 100.0;

    final double eligibleLoan;
    if (monthlyRate == 0) {
      eligibleLoan = maxEmi * months;
    } else {
      final factor = math.pow(1.0 + monthlyRate, months).toDouble();
      eligibleLoan = maxEmi * (factor - 1.0) / (monthlyRate * factor);
    }

    final totalPayable = maxEmi * months;
    return LoanEligibilityResult(
      maxMonthlyEmi: maxEmi,
      maxEligibleLoan: eligibleLoan,
      totalPayable: totalPayable,
      totalInterest: math.max(0.0, totalPayable - eligibleLoan),
    );
  }

  /// Solve implied annual CAGR/return rate given principal, target, and years.
  double calculateImpliedReturnRate({
    required double principal,
    required double targetAmount,
    required double years,
  }) {
    if (principal <= 0 || targetAmount <= 0 || years <= 0) {
      throw ArgumentError('Principal, target, and years must be positive');
    }
    return (math.pow(targetAmount / principal, 1.0 / years).toDouble() - 1.0) *
        100.0;
  }

  /// EMI vs Rent comparison over [tenureYears].
  EmiVsRentResult calculateEmiVsRent({
    required double propertyPrice,
    required double downPayment,
    required double loanRatePercent,
    required int tenureYears,
    required double homeAppreciationPercent,
    required double monthlyRent,
    required double annualRentIncreasePercent,
    required double investmentReturnPercent,
  }) {
    if (propertyPrice <= downPayment || tenureYears <= 0) {
      throw ArgumentError('Property price must exceed down payment');
    }
    final loanAmount = propertyPrice - downPayment;
    final emiRes = calculateEmi(
      loanAmount: loanAmount,
      annualRatePercent: loanRatePercent,
      tenureMonths: tenureYears * 12,
    );

    final futureHomeValue = propertyPrice *
        math.pow(1.0 + homeAppreciationPercent / 100.0, tenureYears).toDouble();

    // Renting path: invest downPayment + monthly (EMI - rent) difference if positive
    final monthlyInvRate = investmentReturnPercent / 12.0 / 100.0;
    double corpus = downPayment;
    double totalRentPaid = 0;
    double currentRent = monthlyRent;

    for (int y = 1; y <= tenureYears; y++) {
      for (int m = 1; m <= 12; m++) {
        corpus *= (1.0 + monthlyInvRate);
        totalRentPaid += currentRent;
        final diff = emiRes.monthlyEmi - currentRent;
        corpus += diff;
      }
      currentRent *= (1.0 + annualRentIncreasePercent / 100.0);
    }

    final netBuyingWealth = futureHomeValue - (downPayment + emiRes.totalPayment) + propertyPrice;
    // Simpler intuitive metric: Asset Value at end vs Investment Corpus at end
    return EmiVsRentResult(
      totalLoanEmiPaid: downPayment + emiRes.totalPayment,
      homeValueAtEnd: futureHomeValue,
      netBuyingWealth: futureHomeValue,
      totalRentPaid: totalRentPaid,
      investmentCorpusFromSavings: math.max(0.0, corpus),
      netRentingWealth: math.max(0.0, corpus),
      buyingBetter: futureHomeValue >= math.max(0.0, corpus) &&
          netBuyingWealth >= 0,
    );
  }
}
