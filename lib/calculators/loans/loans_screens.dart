import 'package:flutter/material.dart';
import '../../core/utilities/formatters.dart';
import '../../core/widgets/calculator_shell.dart';
import '../../core/widgets/charts.dart';
import '../../data/database/db_helper.dart';
import '../../localization/app_localizations.dart';
import '../../models/app_models.dart';
import '../../services/calculation_engine/calculation_engine.dart';
import '../../services/pdf_service/pdf_report_service.dart';

// 1. EMI / Loan Calculator (Home, Car, Personal, Education) + Amortization Schedule
class EmiLoanCalculatorScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const EmiLoanCalculatorScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<EmiLoanCalculatorScreen> createState() =>
      _EmiLoanCalculatorScreenState();
}

class _EmiLoanCalculatorScreenState extends State<EmiLoanCalculatorScreen> {
  final _engine = CalculationEngine.instance.interestLoan;
  String _loanType = 'Home';
  double _loanAmount = 5500000;
  double _rate = 9.0;
  int _years = 20;
  bool _monthlyScheduleMode = true;

  late final _amtCtrl = TextEditingController(text: '5500000');
  late final _rateCtrl = TextEditingController(text: '9');
  late final _yrsCtrl = TextEditingController(text: '20');

  void _applyPreset(String type) {
    setState(() {
      _loanType = type;
      switch (type) {
        case 'Home':
          _loanAmount = 5500000;
          _rate = 8.75;
          _years = 20;
          break;
        case 'Car':
          _loanAmount = 900000;
          _rate = 9.5;
          _years = 5;
          break;
        case 'Personal':
          _loanAmount = 500000;
          _rate = 12.5;
          _years = 3;
          break;
        case 'Education':
          _loanAmount = 1500000;
          _rate = 9.2;
          _years = 7;
          break;
      }
      _amtCtrl.text = _loanAmount.round().toString();
      _rateCtrl.text = _rate.toString();
      _yrsCtrl.text = _years.toString();
    });
  }

  String _money(double v, {bool compact = false}) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: widget.settings.decimalPrecision,
        compact: compact,
      );

  EmiResult? get _result {
    try {
      return _engine.calculateEmi(
        loanAmount: _loanAmount,
        annualRatePercent: _rate,
        tenureMonths: _years * 12,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _amtCtrl.dispose();
    _rateCtrl.dispose();
    _yrsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final res = _result;
    final cs = Theme.of(context).colorScheme;

    return FinancialCalculatorShell(
      calcId: 'emi',
      title: loc.t('calc_emi'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      onSaveHistory: res == null
          ? null
          : () async {
              await DbHelper.instance.insertHistory(
                CalculationHistoryItem(
                  calcId: 'emi',
                  title: '$_loanType Loan EMI',
                  category: 'loans',
                  inputSummary:
                      '${_money(_loanAmount, compact: true)} @ $_rate% for $_years yrs',
                  resultSummary: 'EMI: ${_money(res.monthlyEmi)}/mo',
                  primaryValue: res.monthlyEmi,
                  secondaryValue: res.loanAmount,
                  createdAt: DateTime.now().toIso8601String(),
                ),
              );
            },
      buildReportData: () {
        if (res == null) return null;
        return PdfReportData(
          title: '$_loanType Loan EMI Report',
          subtitle: '$_years years (${_years * 12} months) @ $_rate% p.a.',
          inputs: [
            ('Loan Principal', _money(_loanAmount)),
            ('Annual Interest Rate', '$_rate%'),
            ('Loan Tenure', '$_years years'),
          ],
          results: [
            ('Monthly EMI', _money(res.monthlyEmi)),
            ('Total Interest Payable', _money(res.totalInterest)),
            ('Total Amount Payable', _money(res.totalPayment)),
          ],
          formulaText: 'EMI = P × i × (1 + i)^n / ((1 + i)^n − 1)',
          explanation:
              'Equated Monthly Installment (EMI) combines principal repayment and monthly reducing-balance interest into a fixed monthly payment.',
          scheduleHeadersAndRows: [
            ['Month', 'EMI', 'Principal', 'Interest', 'Closing Bal'],
            ...res.monthlySchedule.take(60).map((m) => [
                  'M${m.month}',
                  _money(m.emiPaid),
                  _money(m.principalComponent),
                  _money(m.interestComponent),
                  _money(m.closingBalance),
                ]),
          ],
        );
      },
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['Home', 'Car', 'Personal', 'Education'].map((t) {
                final selected = _loanType == t;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('$t Loan'),
                    selected: selected,
                    onSelected: (_) => _applyPreset(t),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SliderNumberField(
                    label: 'Loan Amount',
                    controller: _amtCtrl,
                    value: _loanAmount,
                    min: 25000,
                    max: 20000000,
                    onChanged: (v) => setState(() => _loanAmount = v),
                  ),
                  SliderNumberField(
                    label: 'Interest Rate (% p.a.)',
                    controller: _rateCtrl,
                    value: _rate,
                    min: 0,
                    max: 24,
                    divisions: 48,
                    suffix: '%',
                    onChanged: (v) => setState(() => _rate = v),
                  ),
                  SliderNumberField(
                    label: 'Loan Tenure (Years)',
                    controller: _yrsCtrl,
                    value: _years.toDouble(),
                    min: 1,
                    max: 35,
                    divisions: 34,
                    suffix: 'yrs',
                    onChanged: (v) => setState(() => _years = v.round().clamp(1, 40)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (res != null)
            SummaryHighlightCard(
              primaryTitle: 'Monthly EMI',
              primaryValue: '${_money(res.monthlyEmi)} / mo',
              metrics: [
                ('Principal', _money(res.loanAmount), cs.primary),
                ('Total Interest', _money(res.totalInterest), Colors.orange),
                ('Total Payment', _money(res.totalPayment), null),
              ],
            ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'An EMI (Equated Monthly Installment) Calculator computes your fixed monthly loan payment, separating principal repayment from interest cost.',
        whyUseIt:
            'Helps compare bank offers, check monthly affordability, and see how tenure drastically changes total interest paid.',
        formula: 'EMI = P × i × (1 + i)^n / ((1 + i)^n − 1)',
        variables: [
          ('P', 'Loan Principal Amount'),
          ('i', 'Monthly Interest Rate = Annual Rate / (12 × 100)'),
          ('n', 'Total monthly installments (Years × 12)'),
        ],
        realWorldExample:
            'A ₹55,00,000 home loan at 9% for 20 years has an EMI of ₹49,485, with ₹63,76,383 total interest.',
        commonMistakes: [
          'Choosing the longest tenure just for a lower EMI — it often doubles total interest.',
          'Forgetting processing fees, insurance, and stamp duty costs.',
        ],
      ),
      visualizeTab: res == null
          ? const Center(child: Text('Enter valid inputs'))
          : Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: DonutBreakdownChart(
                      primaryLabel: 'Principal',
                      primaryValue: res.loanAmount,
                      primaryColor: cs.primary,
                      secondaryLabel: 'Total Interest',
                      secondaryValue: res.totalInterest,
                      secondaryColor: Colors.orange,
                      centerTitle: _money(res.monthlyEmi),
                      centerSubtitle: 'Monthly EMI',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: YearlyGrowthBarChart(
                      rows: res.yearlySchedule,
                      primaryColor: cs.primary,
                      secondaryColor: Colors.orange,
                      primaryLabel: 'Cumulative Principal',
                      secondaryLabel: 'Cumulative Interest',
                    ),
                  ),
                ),
              ],
            ),
      scheduleTab: res == null
          ? null
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Amortization Schedule',
                          style: TextStyle(fontWeight: FontWeight.w700),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: true, label: Text('Monthly')),
                          ButtonSegment(value: false, label: Text('Yearly')),
                        ],
                        selected: {_monthlyScheduleMode},
                        onSelectionChanged: (v) =>
                            setState(() => _monthlyScheduleMode = v.first),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _monthlyScheduleMode
                      ? ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: res.monthlySchedule.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, i) {
                            final m = res.monthlySchedule[i];
                            return ListTile(
                              dense: true,
                              leading: CircleAvatar(
                                radius: 18,
                                child: Text('${m.month}',
                                    style: const TextStyle(fontSize: 11)),
                              ),
                              title: Text(
                                  'Principal: ${_money(m.principalComponent)} • Interest: ${_money(m.interestComponent)}'),
                              subtitle: Text(
                                  'Closing Balance: ${_money(m.closingBalance)}'),
                            );
                          },
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: res.yearlySchedule.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, i) {
                            final y = res.yearlySchedule[i];
                            return ListTile(
                              leading: CircleAvatar(child: Text('Y${y.year}')),
                              title: Text(
                                  'Remaining Balance: ${_money(y.balance)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              subtitle: Text(
                                  'Paid Principal: ${_money(y.investedOrPaid)} • Interest: ${_money(y.returnsOrInterest)}'),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

// 2. Loan Prepayment Calculator
class LoanPrepaymentScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const LoanPrepaymentScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<LoanPrepaymentScreen> createState() => _LoanPrepaymentScreenState();
}

class _LoanPrepaymentScreenState extends State<LoanPrepaymentScreen> {
  final _engine = CalculationEngine.instance.interestLoan;
  double _loan = 3000000;
  double _rate = 8.75;
  int _years = 20;
  double _extraMonthly = 5000;
  double _oneTime = 100000;

  late final _loanCtrl = TextEditingController(text: '3000000');
  late final _rateCtrl = TextEditingController(text: '8.75');
  late final _yrsCtrl = TextEditingController(text: '20');
  late final _extraCtrl = TextEditingController(text: '5000');
  late final _oneTimeCtrl = TextEditingController(text: '100000');

  String _money(double v, {bool compact = false}) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: widget.settings.decimalPrecision,
        compact: compact,
      );

  LoanPrepaymentResult? get _result {
    try {
      return _engine.calculateLoanPrepayment(
        loanAmount: _loan,
        annualRatePercent: _rate,
        tenureMonths: _years * 12,
        extraMonthlyPayment: _extraMonthly,
        oneTimePrepayment: _oneTime,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _loanCtrl.dispose();
    _rateCtrl.dispose();
    _yrsCtrl.dispose();
    _extraCtrl.dispose();
    _oneTimeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final res = _result;
    final cs = Theme.of(context).colorScheme;

    return FinancialCalculatorShell(
      calcId: 'prepayment',
      title: loc.t('calc_prepayment'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SliderNumberField(
                    label: 'Loan Balance',
                    controller: _loanCtrl,
                    value: _loan,
                    min: 50000,
                    max: 20000000,
                    onChanged: (v) => setState(() => _loan = v),
                  ),
                  SliderNumberField(
                    label: 'Interest Rate (%)',
                    controller: _rateCtrl,
                    value: _rate,
                    min: 1,
                    max: 22,
                    divisions: 42,
                    suffix: '%',
                    onChanged: (v) => setState(() => _rate = v),
                  ),
                  SliderNumberField(
                    label: 'Remaining Tenure (Years)',
                    controller: _yrsCtrl,
                    value: _years.toDouble(),
                    min: 1,
                    max: 30,
                    divisions: 29,
                    suffix: 'yrs',
                    onChanged: (v) => setState(() => _years = v.round().clamp(1, 35)),
                  ),
                  SliderNumberField(
                    label: 'Extra Monthly Prepayment',
                    controller: _extraCtrl,
                    value: _extraMonthly,
                    min: 0,
                    max: 100000,
                    onChanged: (v) => setState(() => _extraMonthly = v),
                  ),
                  SliderNumberField(
                    label: 'One-Time Lump Sum Prepayment',
                    controller: _oneTimeCtrl,
                    value: _oneTime,
                    min: 0,
                    max: 2000000,
                    onChanged: (v) => setState(() => _oneTime = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (res != null)
            SummaryHighlightCard(
              primaryTitle: 'Total Interest Saved',
              primaryValue:
                  '${_money(res.interestSaved)} (${_money(res.interestSaved, compact: true)})',
              metrics: [
                ('Tenure Reduced By', '${res.monthsSaved} months', Colors.green),
                ('New Tenure', '${res.newMonths} months', cs.primary),
                ('Revised Outflow', '${_money(res.revisedEmi)}/mo', null),
              ],
            ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'Shows how paying a little extra each month or making a one-time lump-sum prepayment slashes total loan interest and shortens tenure.',
        whyUseIt:
            'In the early years of a loan, most of your EMI goes toward interest; early prepayments directly reduce principal.',
        formula: 'Principal_new = Balance − (EMI + Extra − Monthly Interest)',
        variables: [
          ('Extra', 'Additional monthly principal payment'),
          ('One-time', 'Immediate lump sum reduction of principal'),
        ],
        realWorldExample:
            'Adding ₹5,000/month extra on a ₹30L 20-year home loan at 8.75% can save several lakhs in interest and cut years off the loan.',
        commonMistakes: ['Not checking if your lender charges prepayment penalties on fixed-rate loans.'],
      ),
      visualizeTab: res == null
          ? const Center(child: Text('Enter valid inputs'))
          : Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ComparisonBarPair(
                  labelA: 'Original Interest',
                  valueA: res.originalTotalInterest,
                  formattedA: _money(res.originalTotalInterest),
                  colorA: Colors.orange,
                  labelB: 'New Interest After Prepayment',
                  valueB: res.newTotalInterest,
                  formattedB: _money(res.newTotalInterest),
                  colorB: Colors.green,
                ),
              ),
            ),
    );
  }
}

// 3. Loan Eligibility Calculator
class LoanEligibilityScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const LoanEligibilityScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<LoanEligibilityScreen> createState() => _LoanEligibilityScreenState();
}

class _LoanEligibilityScreenState extends State<LoanEligibilityScreen> {
  final _engine = CalculationEngine.instance.interestLoan;
  double _income = 100000;
  double _existingEmi = 10000;
  double _rate = 8.75;
  int _years = 20;
  double _foir = 50;

  late final _incCtrl = TextEditingController(text: '100000');
  late final _exCtrl = TextEditingController(text: '10000');

  String _money(double v, {bool compact = false}) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: widget.settings.decimalPrecision,
        compact: compact,
      );

  @override
  void dispose() {
    _incCtrl.dispose();
    _exCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final res = _engine.calculateLoanEligibility(
      monthlyIncome: _income <= 0 ? 1 : _income,
      existingMonthlyEmis: _existingEmi,
      annualRatePercent: _rate,
      tenureYears: _years,
      foirPercent: _foir,
    );
    final cs = Theme.of(context).colorScheme;

    return FinancialCalculatorShell(
      calcId: 'eligibility',
      title: loc.t('calc_eligibility'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SliderNumberField(
                    label: 'Net Monthly Income',
                    controller: _incCtrl,
                    value: _income,
                    min: 10000,
                    max: 1000000,
                    onChanged: (v) => setState(() => _income = v),
                  ),
                  SliderNumberField(
                    label: 'Existing Monthly EMIs',
                    controller: _exCtrl,
                    value: _existingEmi,
                    min: 0,
                    max: 300000,
                    onChanged: (v) => setState(() => _existingEmi = v),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Rate (%)',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      Text('${_rate.toStringAsFixed(2)}%',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  Slider(
                    value: _rate,
                    min: 5,
                    max: 18,
                    divisions: 52,
                    onChanged: (v) => setState(() => _rate = v),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Tenure (Years)',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      Text('$_years yrs',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  Slider(
                    value: _years.toDouble(),
                    min: 1,
                    max: 30,
                    divisions: 29,
                    onChanged: (v) => setState(() => _years = v.round()),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Bank FOIR Limit (%)',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      Text('${_foir.round()}%',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  Slider(
                    value: _foir,
                    min: 30,
                    max: 65,
                    divisions: 7,
                    onChanged: (v) => setState(() => _foir = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SummaryHighlightCard(
            primaryTitle: 'Estimated Eligible Loan',
            primaryValue:
                '${_money(res.maxEligibleLoan)} (${_money(res.maxEligibleLoan, compact: true)})',
            metrics: [
              ('Max Affordable EMI', '${_money(res.maxMonthlyEmi)}/mo', cs.primary),
              ('Total Interest', _money(res.totalInterest, compact: true), Colors.orange),
            ],
          ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'Estimates the maximum loan amount banks typically approve based on your net monthly income, existing EMIs, and FOIR (Fixed Obligation to Income Ratio).',
        whyUseIt: 'Helps set realistic budgets before house or car hunting.',
        formula:
            'Max EMI = (Income × FOIR%) − Existing EMIs\nLoan = Max EMI × ((1+i)^n − 1) / (i × (1+i)^n)',
        variables: [
          ('FOIR', 'Share of income banks allow for total EMIs (typically 45%–55%)'),
        ],
        realWorldExample:
            'With ₹1,00,000 monthly income, ₹10,000 existing EMI, and 50% FOIR, max new EMI is ₹40,000.',
        commonMistakes: ['Borrowing up to 100% of eligibility without leaving emergency cash buffer.'],
      ),
      visualizeTab: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: DonutBreakdownChart(
            primaryLabel: 'Loan Principal',
            primaryValue: res.maxEligibleLoan,
            primaryColor: cs.primary,
            secondaryLabel: 'Total Interest',
            secondaryValue: res.totalInterest,
            secondaryColor: Colors.orange,
            centerTitle: _money(res.maxEligibleLoan, compact: true),
            centerSubtitle: 'Max Loan',
          ),
        ),
      ),
    );
  }
}

// 4. Interest / Implied Return Rate Finder
class ImpliedRateScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const ImpliedRateScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<ImpliedRateScreen> createState() => _ImpliedRateScreenState();
}

class _ImpliedRateScreenState extends State<ImpliedRateScreen> {
  final _engine = CalculationEngine.instance.interestLoan;
  final _pCtrl = TextEditingController(text: '100000');
  final _tCtrl = TextEditingController(text: '200000');
  final _yCtrl = TextEditingController(text: '6');

  double? get _rate {
    try {
      return _engine.calculateImpliedReturnRate(
        principal: double.parse(_pCtrl.text),
        targetAmount: double.parse(_tCtrl.text),
        years: double.parse(_yCtrl.text),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _pCtrl.dispose();
    _tCtrl.dispose();
    _yCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final rate = _rate;
    final cs = Theme.of(context).colorScheme;

    return FinancialCalculatorShell(
      calcId: 'implied_rate',
      title: loc.t('calc_implied_rate'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _pCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Starting Principal'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _tCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Target / Final Value'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _yCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Duration (Years)'),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (rate != null)
            SummaryHighlightCard(
              primaryTitle: 'Implied Annual Yield / Rate',
              primaryValue: '${rate.toStringAsFixed(2)}% p.a.',
              metrics: [
                ('Rule of 72 Est.', '${(72 / (rate == 0 ? 1 : rate)).toStringAsFixed(1)} yrs to 2x', cs.primary),
              ],
            ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'Solves for the implied annual interest or return rate needed to turn a starting principal into a target amount in a given time.',
        whyUseIt:
            'Useful for evaluating endowment policies, chit funds, or investment offers that quote a final maturity amount instead of an interest rate.',
        formula: 'Rate = ((Target / Principal)^(1 / t) − 1) × 100',
        variables: [
          ('Target', 'Final maturity amount promised'),
          ('Principal', 'Initial amount invested'),
          ('t', 'Years'),
        ],
        realWorldExample:
            'Doubling ₹1,00,000 to ₹2,00,000 in 6 years equals an implied annual return of 12.25% p.a.',
        commonMistakes: ['Evaluating offers by absolute payout instead of annualized % yield.'],
      ),
      visualizeTab: rate == null
          ? const Center(child: Text('Enter valid inputs'))
          : Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ComparisonBarPair(
                  labelA: 'Principal',
                  valueA: double.tryParse(_pCtrl.text) ?? 0,
                  formattedA: _pCtrl.text,
                  colorA: cs.primary,
                  labelB: 'Target Value',
                  valueB: double.tryParse(_tCtrl.text) ?? 0,
                  formattedB: _tCtrl.text,
                  colorB: Colors.green,
                ),
              ),
            ),
    );
  }
}

// 5. EMI vs Rent Calculator
class EmiVsRentScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const EmiVsRentScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<EmiVsRentScreen> createState() => _EmiVsRentScreenState();
}

class _EmiVsRentScreenState extends State<EmiVsRentScreen> {
  final _engine = CalculationEngine.instance.interestLoan;
  double _price = 7500000;
  double _down = 1500000;
  final double _loanRate = 8.75;
  double _rent = 25000;
  final double _invReturn = 11.0;
  int _years = 15;

  late final _priceCtrl = TextEditingController(text: '7500000');
  late final _downCtrl = TextEditingController(text: '1500000');
  late final _rentCtrl = TextEditingController(text: '25000');

  String _money(double v, {bool compact = false}) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: widget.settings.decimalPrecision,
        compact: compact,
      );

  @override
  void dispose() {
    _priceCtrl.dispose();
    _downCtrl.dispose();
    _rentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final res = _engine.calculateEmiVsRent(
      propertyPrice: _price <= _down ? _down + 100000 : _price,
      downPayment: _down,
      loanRatePercent: _loanRate,
      tenureYears: _years,
      homeAppreciationPercent: 6.0,
      monthlyRent: _rent,
      annualRentIncreasePercent: 5.0,
      investmentReturnPercent: _invReturn,
    );
    final cs = Theme.of(context).colorScheme;

    return FinancialCalculatorShell(
      calcId: 'emi_vs_rent',
      title: loc.t('calc_emi_vs_rent'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SliderNumberField(
                    label: 'Property Price',
                    controller: _priceCtrl,
                    value: _price,
                    min: 1000000,
                    max: 30000000,
                    onChanged: (v) => setState(() => _price = v),
                  ),
                  SliderNumberField(
                    label: 'Down Payment',
                    controller: _downCtrl,
                    value: _down,
                    min: 100000,
                    max: 10000000,
                    onChanged: (v) => setState(() => _down = v),
                  ),
                  SliderNumberField(
                    label: 'Monthly Rent Today',
                    controller: _rentCtrl,
                    value: _rent,
                    min: 5000,
                    max: 150000,
                    onChanged: (v) => setState(() => _rent = v),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Horizon (Years)',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      Text('$_years yrs',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  Slider(
                    value: _years.toDouble(),
                    min: 5,
                    max: 30,
                    divisions: 25,
                    onChanged: (v) => setState(() => _years = v.round()),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SummaryHighlightCard(
            primaryTitle: 'Projected End-of-Period Wealth',
            primaryValue: res.buyingBetter
                ? 'Buying Leads (${_money(res.homeValueAtEnd, compact: true)})'
                : 'Rent + Invest Leads (${_money(res.netRentingWealth, compact: true)})',
            metrics: [
              ('Home Value (@6% app.)', _money(res.homeValueAtEnd, compact: true), cs.primary),
              ('Rent+Invest Corpus', _money(res.netRentingWealth, compact: true), Colors.green),
              ('Total Rent Paid', _money(res.totalRentPaid, compact: true), Colors.orange),
            ],
          ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'Compares buying a house with a home loan against renting a house and investing the down payment plus monthly EMI-minus-rent surplus.',
        whyUseIt: 'Helps make objective housing decisions beyond emotional pressure.',
        formula:
            'Buy Wealth = Property × (1 + app)^t\nRent Corpus = Down Payment + Surplus Invested at r_inv',
        variables: [
          ('app', 'Assumed annual property appreciation (6% default)'),
          ('r_inv', 'Assumed investment return on savings (11% default)'),
        ],
        realWorldExample:
            'In high-price, low-rental-yield cities, renting and investing the EMI surplus can sometimes build a larger liquid corpus.',
        commonMistakes: ['Ignoring maintenance, property tax, and stamp duty when buying.'],
      ),
      visualizeTab: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ComparisonBarPair(
            labelA: 'Projected Home Value',
            valueA: res.homeValueAtEnd,
            formattedA: _money(res.homeValueAtEnd, compact: true),
            colorA: cs.primary,
            labelB: 'Rent + Invest Corpus',
            valueB: res.netRentingWealth,
            formattedB: _money(res.netRentingWealth, compact: true),
            colorB: Colors.green,
          ),
        ),
      ),
    );
  }
}
