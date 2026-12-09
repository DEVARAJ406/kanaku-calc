import 'package:flutter_test/flutter_test.dart';
import 'package:kanaku_calc/services/calculation_engine/calculation_engine.dart';

void main() {
  final engine = CalculationEngine.instance;

  group('ExpressionEvaluator', () {
    test('evaluates BODMAS and implicit multiplication', () {
      expect(engine.expression.evaluate('2+3*4'), closeTo(14, 1e-9));
      expect(engine.expression.evaluate('(2+3)*4'), closeTo(20, 1e-9));
      expect(engine.expression.evaluate('2(3+4)'), closeTo(14, 1e-9));
      expect(engine.expression.evaluate('2^3 + sqrt(16)'), closeTo(12, 1e-9));
      expect(engine.expression.evaluate('5!'), closeTo(120, 1e-9));
    });

    test('evaluates trigonometry in DEG and RAD modes', () {
      expect(
        engine.expression.evaluate('sin(30) + cos(60)', isDegreeMode: true),
        closeTo(1.0, 1e-9),
      );
      expect(
        engine.expression.evaluate('sin(pi/2)', isDegreeMode: false),
        closeTo(1.0, 1e-9),
      );
    });

    test('throws on division by zero and negative sqrt', () {
      expect(
        () => engine.expression.evaluate('10/0'),
        throwsFormatException,
      );
      expect(
        () => engine.expression.evaluate('sqrt(-9)'),
        throwsFormatException,
      );
    });
  });

  group('InvestmentEngine', () {
    test('SIP beginning and end of month calculations match standard formula',
        () {
      // PDF example: Monthly 5,000, 12% p.a., 10 years
      final bom = engine.investment.calculateSip(
        monthlyInvestment: 5000,
        annualReturnPercent: 12,
        years: 10,
        timing: SipTiming.beginningOfMonth,
      );
      expect(bom.totalInvested, closeTo(600000, 1e-6));
      expect(bom.maturityValue, closeTo(1161695.38, 1.0));
      expect(bom.yearlySchedule.length, 10);

      final eom = engine.investment.calculateSip(
        monthlyInvestment: 5000,
        annualReturnPercent: 12,
        years: 10,
        timing: SipTiming.endOfMonth,
      );
      expect(eom.totalInvested, closeTo(600000, 1e-6));
      expect(eom.maturityValue, closeTo(1150193.45, 1.0));
    });

    test('Step-up SIP exceeds standard SIP', () {
      final regular = engine.investment.calculateSip(
        monthlyInvestment: 5000,
        annualReturnPercent: 12,
        years: 10,
      );
      final stepUp = engine.investment.calculateStepUpSip(
        initialMonthlyInvestment: 5000,
        annualStepUpPercent: 10,
        annualReturnPercent: 12,
        years: 10,
      );
      expect(stepUp.totalInvested, greaterThan(regular.totalInvested));
      expect(stepUp.maturityValue, greaterThan(regular.maturityValue));
    });

    test('Lumpsum and CAGR are consistent inverses', () {
      final lump = engine.investment.calculateLumpsum(
        principal: 100000,
        annualReturnPercent: 15,
        years: 5,
      );
      expect(lump.maturityValue, closeTo(201135.72, 0.5));

      final cagr = engine.investment.calculateCagr(
        beginningValue: 100000,
        endingValue: lump.maturityValue,
        years: 5,
      );
      expect(cagr.cagrPercent, closeTo(15.0, 1e-4));
    });

    test('CAGR rejects invalid starting values and time periods', () {
      expect(
        () => engine.investment
            .calculateCagr(beginningValue: 0, endingValue: 100, years: 5),
        throwsArgumentError,
      );
      expect(
        () => engine.investment
            .calculateCagr(beginningValue: 100, endingValue: 200, years: 0),
        throwsArgumentError,
      );
    });

    test('Goal Planner, SWP, XIRR, Inflation, Stock Avg, and DCF work accurately',
        () {
      final goal = engine.investment.calculateGoalPlanner(
        targetAmount: 5000000,
        annualReturnPercent: 12,
        years: 10,
      );
      final verifySip = engine.investment.calculateSip(
        monthlyInvestment: goal.requiredMonthlySip,
        annualReturnPercent: 12,
        years: 10,
        timing: SipTiming.beginningOfMonth,
      );
      expect(verifySip.maturityValue, closeTo(5000000, 1.0));

      final swp = engine.investment.calculateSwp(
        initialCorpus: 1000000,
        monthlyWithdrawal: 8000,
        annualReturnPercent: 8,
        years: 10,
      );
      expect(swp.totalWithdrawn, closeTo(960000, 1.0));
      expect(swp.finalBalance, greaterThan(0));

      final xirr = engine.investment.calculateXirr([
        XirrCashFlow(date: DateTime(2024, 1, 1), amount: -100000),
        XirrCashFlow(date: DateTime(2025, 1, 1), amount: 112000),
      ]);
      expect(xirr, closeTo(12.0, 0.2));

      final inf = engine.investment.calculateInflation(
        currentAmount: 100000,
        annualInflationPercent: 6,
        years: 10,
      );
      expect(inf.futureCost, closeTo(179084.77, 1.0));

      final avg = engine.investment.calculateStockAverage(
        tranches: const [
          StockTranche(quantity: 10, buyPrice: 100),
          StockTranche(quantity: 10, buyPrice: 200),
        ],
        currentMarketPrice: 180,
      );
      expect(avg.averagePrice, closeTo(150, 1e-6));
      expect(avg.profitOrLoss, closeTo(600, 1e-6));

      final dcf = engine.investment.calculateDcf(
        initialFreeCashFlow: 1000,
        growthRatePercent: 10,
        discountRatePercent: 12,
        terminalGrowthPercent: 4,
        projectionYears: 5,
        sharesOutstanding: 100,
      );
      expect(dcf.intrinsicValuePerShare, greaterThan(0));
    });
  });

  group('InterestLoanEngine', () {
    test('Simple & Compound Interest, FD, RD, PPF', () {
      final si = engine.interestLoan.calculateSimpleInterest(
        principal: 100000,
        annualRatePercent: 8,
        years: 3,
      );
      expect(si.totalInterest, closeTo(24000, 1e-6));
      expect(si.maturityAmount, closeTo(124000, 1e-6));

      // Matches PDF page 21 screenshot: 1,00,000 at 7% for 5 yrs quarterly -> 1,41,478
      final fd = engine.interestLoan.calculateFd(
        depositAmount: 100000,
        annualRatePercent: 7,
        years: 5,
        frequency: CompoundingFrequency.quarterly,
      );
      expect(fd.maturityAmount, closeTo(141477.82, 1.0));

      final rd = engine.interestLoan.calculateRd(
        monthlyDeposit: 5000,
        annualRatePercent: 7,
        months: 60,
      );
      expect(rd.principal, closeTo(300000, 1e-6));
      expect(rd.maturityAmount, greaterThan(350000));

      final ppf = engine.interestLoan.calculatePpf(
        yearlyDeposit: 150000,
        annualRatePercent: 7.1,
        years: 15,
      );
      expect(ppf.principal, closeTo(2250000, 1e-6));
      expect(ppf.maturityAmount, closeTo(4068209, 5.0));
    });

    test('EMI matches PDF screenshot and handles 0% rate cleanly', () {
      // PDF page 23 screenshot: 55,00,000 at 9% for 20 years -> EMI 49,485
      final emi = engine.interestLoan.calculateEmi(
        loanAmount: 5500000,
        annualRatePercent: 9,
        tenureMonths: 240,
      );
      expect(emi.monthlyEmi, closeTo(49484.93, 1.0));
      expect(emi.monthlySchedule.length, 240);
      expect(emi.monthlySchedule.last.closingBalance, closeTo(0, 1e-2));

      final zeroEmi = engine.interestLoan.calculateEmi(
        loanAmount: 120000,
        annualRatePercent: 0,
        tenureMonths: 12,
      );
      expect(zeroEmi.monthlyEmi, closeTo(10000, 1e-6));
      expect(zeroEmi.totalInterest, closeTo(0, 1e-6));
    });

    test('Loan prepayment saves interest and months', () {
      final prepay = engine.interestLoan.calculateLoanPrepayment(
        loanAmount: 2000000,
        annualRatePercent: 8.5,
        tenureMonths: 240,
        extraMonthlyPayment: 5000,
        oneTimePrepayment: 100000,
      );
      expect(prepay.interestSaved, greaterThan(0));
      expect(prepay.monthsSaved, greaterThan(0));
    });
  });

  group('TaxEverydayEngine', () {
    test('GST inclusive and exclusive match PDF page 25', () {
      final addGst = engine.taxEveryday.calculateGst(
        amount: 100000,
        gstRatePercent: 18,
        isInclusive: false,
      );
      expect(addGst.gstAmount, closeTo(18000, 1e-6));
      expect(addGst.cgstAmount, closeTo(9000, 1e-6));
      expect(addGst.totalOrGrossAmount, closeTo(118000, 1e-6));

      final removeGst = engine.taxEveryday.calculateGst(
        amount: 118000,
        gstRatePercent: 18,
        isInclusive: true,
      );
      expect(removeGst.originalOrNetAmount, closeTo(100000, 1e-6));
      expect(removeGst.gstAmount, closeTo(18000, 1e-6));
    });

    test('Income tax FY 2025-26 New Regime zero tax up to 12.75L salaried', () {
      final res = engine.taxEveryday.calculateIncomeTax(
        annualIncome: 1275000,
        section80CDeduction: 150000,
        section80DDeduction: 25000,
        otherExemptions: 0,
        isSalaried: true,
        financialYear: TaxFinancialYear.fy2025_26,
      );
      expect(res.newRegime.totalTax, closeTo(0, 1e-6));
      expect(res.oldRegime.totalTax, greaterThan(0));
      expect(res.recommendedRegime, 'New');
    });

    test('Age, BMI, and Unit Converter', () {
      final age = engine.taxEveryday.calculateAgeOrDateDiff(
        startDate: DateTime(2000, 1, 1),
        endDate: DateTime(2026, 12, 9),
      );
      expect(age.years, 26);
      expect(age.months, 11);
      expect(age.days, 8);

      final bmi = engine.taxEveryday.calculateBmi(weightKg: 70, heightCm: 175);
      expect(bmi.bmi, closeTo(22.86, 0.05));
      expect(bmi.categoryKey, 'normal');

      final tempF = engine.taxEveryday.convertUnit(
        category: 'Temperature',
        fromUnit: 'Celsius (°C)',
        toUnit: 'Fahrenheit (°F)',
        value: 100,
      );
      expect(tempF, closeTo(212, 1e-6));
    });
  });
}
