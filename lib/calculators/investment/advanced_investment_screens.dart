import 'package:flutter/material.dart';
import '../../core/utilities/formatters.dart';
import '../../core/widgets/calculator_shell.dart';
import '../../core/widgets/charts.dart';
import '../../data/database/db_helper.dart';
import '../../localization/app_localizations.dart';
import '../../models/app_models.dart';
import '../../services/calculation_engine/calculation_engine.dart';
import '../../services/pdf_service/pdf_report_service.dart';

// 1. CAGR Calculator
class CagrCalculatorScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const CagrCalculatorScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<CagrCalculatorScreen> createState() => _CagrCalculatorScreenState();
}

class _CagrCalculatorScreenState extends State<CagrCalculatorScreen> {
  final _engine = CalculationEngine.instance.investment;
  final _bvCtrl = TextEditingController(text: '100000');
  final _evCtrl = TextEditingController(text: '250000');
  final _yrsCtrl = TextEditingController(text: '5');

  double get _bv => double.tryParse(_bvCtrl.text) ?? 0;
  double get _ev => double.tryParse(_evCtrl.text) ?? 0;
  double get _yrs => double.tryParse(_yrsCtrl.text) ?? 0;

  String _money(double v) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: widget.settings.decimalPrecision,
      );

  CagrResult? get _result {
    try {
      return _engine.calculateCagr(
        beginningValue: _bv,
        endingValue: _ev,
        years: _yrs,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _bvCtrl.dispose();
    _evCtrl.dispose();
    _yrsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final res = _result;
    final cs = Theme.of(context).colorScheme;

    return FinancialCalculatorShell(
      calcId: 'cagr',
      title: loc.t('calc_cagr'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      onSaveHistory: res == null
          ? null
          : () async {
              await DbHelper.instance.insertHistory(
                CalculationHistoryItem(
                  calcId: 'cagr',
                  title: loc.t('calc_cagr'),
                  category: 'investment',
                  inputSummary: '${_money(_bv)} → ${_money(_ev)} in $_yrs yrs',
                  resultSummary: 'CAGR: ${res.cagrPercent.toStringAsFixed(2)}%',
                  primaryValue: _bv,
                  secondaryValue: _ev,
                  createdAt: DateTime.now().toIso8601String(),
                ),
              );
            },
      buildReportData: () {
        if (res == null) return null;
        return PdfReportData(
          title: 'CAGR Calculation',
          subtitle: 'Annualized Growth over $_yrs years',
          inputs: [
            ('Beginning Value', _money(_bv)),
            ('Ending Value', _money(_ev)),
            ('Duration', '$_yrs years'),
          ],
          results: [
            ('CAGR', '${res.cagrPercent.toStringAsFixed(2)}%'),
            ('Absolute Gain', _money(res.absoluteGain)),
            ('Absolute Return %', '${res.absoluteGainPercent.toStringAsFixed(2)}%'),
          ],
          formulaText: 'CAGR = (EV / BV)^(1 / t) − 1',
          explanation:
              'Compound Annual Growth Rate measures the smoothed annual rate of return between a starting and ending investment value.',
        );
      },
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _bvCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'Beginning Value (BV)'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _evCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'Ending Value (EV)'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _yrsCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'Duration (Years)'),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (res != null)
            SummaryHighlightCard(
              primaryTitle: 'Compound Annual Growth Rate (CAGR)',
              primaryValue: '${res.cagrPercent.toStringAsFixed(2)}% p.a.',
              metrics: [
                ('Absolute Gain', _money(res.absoluteGain), Colors.green),
                (
                  'Total Return %',
                  '${res.absoluteGainPercent.toStringAsFixed(2)}%',
                  cs.primary
                ),
              ],
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Beginning Value and Duration must be greater than 0.',
                  style: TextStyle(color: cs.error),
                ),
              ),
            ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'CAGR (Compound Annual Growth Rate) is the steady annual growth rate an investment would have needed to grow from its starting value to its ending value.',
        whyUseIt:
            'Use CAGR to compare mutual funds, stocks, real estate, or fixed deposits across different time periods fairly.',
        formula: 'CAGR = (EV / BV)^(1 / t) − 1',
        variables: [
          ('BV', 'Beginning Value (initial investment, must be > 0)'),
          ('EV', 'Ending Value (final value)'),
          ('t', 'Time duration in years (must be > 0)'),
        ],
        realWorldExample:
            'If ₹1,00,000 grows to ₹2,50,000 in 5 years, CAGR = (2.5)^(1/5) - 1 = 20.11% p.a.',
        commonMistakes: [
          'Using CAGR for regular monthly SIPs — use XIRR for multiple cashflows.',
          'Ignoring year-to-year volatility; CAGR smooths out ups and downs.',
        ],
      ),
      visualizeTab: res == null
          ? const Center(child: Text('Enter valid inputs'))
          : Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ComparisonBarPair(
                  labelA: 'Beginning Value',
                  valueA: _bv,
                  formattedA: _money(_bv),
                  colorA: cs.primary,
                  labelB: 'Ending Value',
                  valueB: _ev,
                  formattedB: _money(_ev),
                  colorB: Colors.green,
                ),
              ),
            ),
    );
  }
}

// 2. Retirement Planner
class RetirementPlannerScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const RetirementPlannerScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<RetirementPlannerScreen> createState() =>
      _RetirementPlannerScreenState();
}

class _RetirementPlannerScreenState extends State<RetirementPlannerScreen> {
  final _engine = CalculationEngine.instance.investment;
  int _currentAge = 28;
  int _retireAge = 60;
  int _lifeExp = 85;
  double _monthlyExp = 40000;
  double _inflation = 6;
  double _preReturn = 12;
  double _postReturn = 7.5;

  late final _expCtrl = TextEditingController(text: '40000');

  String _money(double v, {bool compact = false}) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: widget.settings.decimalPrecision,
        compact: compact,
      );

  RetirementResult? get _result {
    try {
      return _engine.calculateRetirement(
        currentAge: _currentAge,
        retirementAge: _retireAge,
        lifeExpectancy: _lifeExp,
        currentMonthlyExpense: _monthlyExp,
        inflationPercent: _inflation,
        preRetirementReturnPercent: _preReturn,
        postRetirementReturnPercent: _postReturn,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _expCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final res = _result;
    final cs = Theme.of(context).colorScheme;

    return FinancialCalculatorShell(
      calcId: 'retirement',
      title: loc.t('calc_retirement'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      onSaveHistory: res == null
          ? null
          : () async {
              await DbHelper.instance.insertHistory(
                CalculationHistoryItem(
                  calcId: 'retirement',
                  title: loc.t('calc_retirement'),
                  category: 'investment',
                  inputSummary:
                      'Age $_currentAge→$_retireAge, Exp ${_money(_monthlyExp)}/mo',
                  resultSummary:
                      'Corpus: ${_money(res.requiredCorpus, compact: true)} | SIP: ${_money(res.requiredMonthlySip)}/mo',
                  primaryValue: res.totalInvested,
                  secondaryValue: res.requiredCorpus,
                  createdAt: DateTime.now().toIso8601String(),
                ),
              );
            },
      buildReportData: () {
        if (res == null) return null;
        return PdfReportData(
          title: 'Retirement Plan',
          subtitle: 'Retire at age $_retireAge (Life expectancy $_lifeExp)',
          inputs: [
            ('Current / Retire Age', '$_currentAge → $_retireAge yrs'),
            ('Current Monthly Expense', _money(_monthlyExp)),
            ('Inflation Rate', '${_inflation.toStringAsFixed(1)}%'),
            ('Pre / Post Return', '$_preReturn% / $_postReturn%'),
          ],
          results: [
            ('Monthly Expense at Retirement', _money(res.monthlyExpenseAtRetirement)),
            ('Required Retirement Corpus', _money(res.requiredCorpus)),
            ('Required Monthly SIP', _money(res.requiredMonthlySip)),
          ],
          formulaText:
              'Future Expense = Current × (1 + inf)^t\nCorpus = PV of Inflation-Adjusted Annuity',
          explanation:
              'Estimates the corpus needed at retirement to sustain your inflation-adjusted lifestyle until life expectancy.',
        );
      },
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SliderNumberField(
                    label: 'Current Monthly Expenses',
                    controller: _expCtrl,
                    value: _monthlyExp,
                    min: 5000,
                    max: 300000,
                    onChanged: (v) => setState(() => _monthlyExp = v),
                  ),
                  const SizedBox(height: 8),
                  _intSlider('Current Age', _currentAge, 18, 65,
                      (v) => setState(() {
                            _currentAge = v;
                            if (_retireAge <= _currentAge) {
                              _retireAge = _currentAge + 1;
                            }
                          })),
                  _intSlider('Retirement Age', _retireAge, _currentAge + 1, 75,
                      (v) => setState(() {
                            _retireAge = v;
                            if (_lifeExp <= _retireAge) _lifeExp = _retireAge + 5;
                          })),
                  _intSlider('Life Expectancy', _lifeExp, _retireAge + 1, 100,
                      (v) => setState(() => _lifeExp = v)),
                  _doubleSlider('Expected Inflation (%)', _inflation, 2, 12,
                      (v) => setState(() => _inflation = v)),
                  _doubleSlider('Pre-Retirement Return (%)', _preReturn, 5, 20,
                      (v) => setState(() => _preReturn = v)),
                  _doubleSlider('Post-Retirement Return (%)', _postReturn, 4, 14,
                      (v) => setState(() => _postReturn = v)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (res != null)
            SummaryHighlightCard(
              primaryTitle: 'Required Retirement Corpus',
              primaryValue:
                  '${_money(res.requiredCorpus)} (${_money(res.requiredCorpus, compact: true)})',
              metrics: [
                (
                  'Required Monthly SIP',
                  '${_money(res.requiredMonthlySip)} / mo',
                  Colors.green
                ),
                (
                  'Expense at Age $_retireAge',
                  '${_money(res.monthlyExpenseAtRetirement)} / mo',
                  Colors.orange
                ),
                (
                  'Years to Build',
                  '${res.yearsToRetire} yrs',
                  cs.primary
                ),
              ],
            ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'The Retirement Planner calculates how much wealth you need at retirement so your inflation-adjusted monthly expenses are covered throughout your post-retirement years.',
        whyUseIt:
            'Because ₹40,000/month today will cost over ₹2.2 lakh/month in 30 years at 6% inflation.',
        formula:
            'Future Expense = E × (1 + i)^t\nReal Return = ((1 + r_post) / (1 + i)) − 1',
        variables: [
          ('E', 'Current monthly living expense'),
          ('i', 'Annual inflation rate'),
          ('t', 'Years remaining until retirement'),
        ],
        realWorldExample:
            'At age 28, retiring at 60 with ₹40,000 current monthly expense and 6% inflation requires a corpus of ~₹5+ Crore and a disciplined monthly SIP.',
        commonMistakes: [
          'Forgetting healthcare inflation in retirement.',
          'Assuming post-retirement equity-like returns when capital safety matters most.',
        ],
      ),
      visualizeTab: res == null
          ? const Center(child: Text('Enter valid inputs'))
          : Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: DonutBreakdownChart(
                  primaryLabel: 'Total SIP Invested',
                  primaryValue: res.totalInvested,
                  primaryColor: cs.primary,
                  secondaryLabel: 'Compounded Gains',
                  secondaryValue:
                      (res.requiredCorpus - res.totalInvested).clamp(0, double.infinity),
                  secondaryColor: Colors.green,
                  centerTitle: _money(res.requiredCorpus, compact: true),
                  centerSubtitle: 'Target Corpus',
                ),
              ),
            ),
    );
  }

  Widget _intSlider(
      String label, int val, int min, int max, ValueChanged<int> onChanged) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('$val yrs',
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        Slider(
          value: val.toDouble().clamp(min.toDouble(), max.toDouble()),
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: (max - min).clamp(1, 100),
          onChanged: (v) => onChanged(v.round()),
        ),
      ],
    );
  }

  Widget _doubleSlider(String label, double val, double min, double max,
      ValueChanged<double> onChanged) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('${val.toStringAsFixed(1)}%',
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        Slider(
          value: val.clamp(min, max),
          min: min,
          max: max,
          divisions: ((max - min) * 2).round(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

// 3. SWP Calculator
class SwpCalculatorScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const SwpCalculatorScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<SwpCalculatorScreen> createState() => _SwpCalculatorScreenState();
}

class _SwpCalculatorScreenState extends State<SwpCalculatorScreen> {
  final _engine = CalculationEngine.instance.investment;
  double _corpus = 2500000;
  double _withdrawal = 15000;
  double _rate = 9;
  int _years = 15;

  late final _corpusCtrl = TextEditingController(text: '2500000');
  late final _wdCtrl = TextEditingController(text: '15000');
  late final _rateCtrl = TextEditingController(text: '9');
  late final _yrsCtrl = TextEditingController(text: '15');

  String _money(double v, {bool compact = false}) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: widget.settings.decimalPrecision,
        compact: compact,
      );

  SwpResult? get _result {
    try {
      return _engine.calculateSwp(
        initialCorpus: _corpus,
        monthlyWithdrawal: _withdrawal,
        annualReturnPercent: _rate,
        years: _years,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _corpusCtrl.dispose();
    _wdCtrl.dispose();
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
      calcId: 'swp',
      title: loc.t('calc_swp'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      onSaveHistory: res == null
          ? null
          : () async {
              await DbHelper.instance.insertHistory(
                CalculationHistoryItem(
                  calcId: 'swp',
                  title: loc.t('calc_swp'),
                  category: 'investment',
                  inputSummary:
                      'Corpus ${_money(_corpus, compact: true)}, WD ${_money(_withdrawal)}/mo',
                  resultSummary:
                      'Final: ${_money(res.finalBalance)} | Withdrawn: ${_money(res.totalWithdrawn)}',
                  primaryValue: res.initialCorpus,
                  secondaryValue: res.finalBalance,
                  createdAt: DateTime.now().toIso8601String(),
                ),
              );
            },
      buildReportData: () {
        if (res == null) return null;
        return PdfReportData(
          title: 'SWP (Systematic Withdrawal Plan)',
          subtitle: '$_years years @ ${_rate.toStringAsFixed(1)}% return',
          inputs: [
            ('Initial Corpus', _money(_corpus)),
            ('Monthly Withdrawal', _money(_withdrawal)),
            ('Expected Return', '${_rate.toStringAsFixed(1)}%'),
            ('Duration', '$_years years'),
          ],
          results: [
            ('Total Withdrawn', _money(res.totalWithdrawn)),
            ('Final Balance', _money(res.finalBalance)),
            ('Net Returns Earned', _money(res.totalReturnsEarned)),
          ],
          formulaText: 'Balance(m) = Balance(m−1) × (1 + r) − Withdrawal',
          explanation:
              'SWP lets you draw regular monthly income from an invested corpus while the remaining amount stays invested.',
          scheduleHeadersAndRows: [
            ['Year', 'Total Withdrawn', 'Returns Earned', 'Year-End Balance'],
            ...res.yearlySchedule.map((r) => [
                  'Year ${r.year}',
                  _money(r.investedOrPaid),
                  _money(r.returnsOrInterest),
                  _money(r.balance),
                ]),
          ],
        );
      },
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SliderNumberField(
                    label: 'Initial Investment Corpus',
                    controller: _corpusCtrl,
                    value: _corpus,
                    min: 100000,
                    max: 20000000,
                    onChanged: (v) => setState(() => _corpus = v),
                  ),
                  SliderNumberField(
                    label: 'Monthly Withdrawal',
                    controller: _wdCtrl,
                    value: _withdrawal,
                    min: 1000,
                    max: 300000,
                    onChanged: (v) => setState(() => _withdrawal = v),
                  ),
                  SliderNumberField(
                    label: 'Expected Annual Return (%)',
                    controller: _rateCtrl,
                    value: _rate,
                    min: 1,
                    max: 20,
                    divisions: 38,
                    suffix: '%',
                    onChanged: (v) => setState(() => _rate = v),
                  ),
                  SliderNumberField(
                    label: 'Duration (Years)',
                    controller: _yrsCtrl,
                    value: _years.toDouble(),
                    min: 1,
                    max: 40,
                    divisions: 39,
                    suffix: 'yrs',
                    onChanged: (v) => setState(() => _years = v.round().clamp(1, 50)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (res != null) ...[
            SummaryHighlightCard(
              primaryTitle: 'Final Remaining Balance',
              primaryValue:
                  '${_money(res.finalBalance)} (${_money(res.finalBalance, compact: true)})',
              metrics: [
                ('Total Withdrawn', _money(res.totalWithdrawn), cs.primary),
                ('Returns Earned', _money(res.totalReturnsEarned), Colors.green),
              ],
            ),
            if (res.depletedAtMonth != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Card(
                  color: Colors.red.withOpacity(0.12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      '⚠️ Corpus depletes at Month ${res.depletedAtMonth} (~${(res.depletedAtMonth! / 12).toStringAsFixed(1)} years). Lower monthly withdrawal or increase corpus.',
                      style: const TextStyle(
                          color: Colors.redAccent, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'A Systematic Withdrawal Plan (SWP) lets you withdraw a fixed monthly income from a lump sum mutual fund corpus while the rest continues earning returns.',
        whyUseIt:
            'Popular for retirement income, pension replacement, or steady passive cash flow.',
        formula: 'B_m = B_{m-1} × (1 + r_monthly) − W',
        variables: [
          ('B', 'Corpus balance at month m'),
          ('r_monthly', 'Annual return / (12 × 100)'),
          ('W', 'Monthly withdrawal amount'),
        ],
        realWorldExample:
            'With ₹25 lakh earning 9% p.a., withdrawing ₹15,000/month for 15 years yields ₹27 lakh withdrawn while still leaving ~₹35+ lakh.',
        commonMistakes: [
          'Withdrawing more than 5–7% annually during market downturns (sequence-of-returns risk).',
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
                      primaryLabel: 'Total Withdrawn',
                      primaryValue: res.totalWithdrawn,
                      primaryColor: cs.primary,
                      secondaryLabel: 'Final Balance',
                      secondaryValue: res.finalBalance,
                      secondaryColor: Colors.teal,
                      centerTitle: _money(res.totalWithdrawn + res.finalBalance,
                          compact: true),
                      centerSubtitle: 'Total Value',
                    ),
                  ),
                ),
              ],
            ),
      scheduleTab: res == null
          ? null
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: res.yearlySchedule.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, idx) {
                final r = res.yearlySchedule[idx];
                return ListTile(
                  leading: CircleAvatar(child: Text('Y${r.year}')),
                  title: Text('Balance: ${_money(r.balance)}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('Total Withdrawn: ${_money(r.investedOrPaid)}'),
                );
              },
            ),
    );
  }
}

// 4. XIRR Calculator
class XirrCalculatorScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const XirrCalculatorScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<XirrCalculatorScreen> createState() => _XirrCalculatorScreenState();
}

class _XirrCalculatorScreenState extends State<XirrCalculatorScreen> {
  final _engine = CalculationEngine.instance.investment;
  final List<XirrCashFlow> _cashFlows = [
    XirrCashFlow(date: DateTime(2024, 1, 1), amount: -50000),
    XirrCashFlow(date: DateTime(2024, 7, 1), amount: -30000),
    XirrCashFlow(date: DateTime(2025, 1, 1), amount: -20000),
    XirrCashFlow(date: DateTime(2026, 1, 1), amount: 124000),
  ];

  double? get _xirr {
    try {
      return _engine.calculateXirr(_cashFlows);
    } catch (_) {
      return null;
    }
  }

  String _money(double v) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: widget.settings.decimalPrecision,
      );

  Future<void> _addCashFlowDialog() async {
    DateTime pickedDate = DateTime.now();
    final amtCtrl = TextEditingController();
    bool isOutflow = true;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Add Cash Flow'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('Invested (−)')),
                  ButtonSegment(value: false, label: Text('Received (+)')),
                ],
                selected: {isOutflow},
                onSelectionChanged: (v) => setDlg(() => isOutflow = v.first),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amtCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                    'Date: ${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: pickedDate,
                    firstDate: DateTime(1990),
                    lastDate: DateTime(2050),
                  );
                  if (d != null) setDlg(() => pickedDate = d);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final val = double.tryParse(amtCtrl.text);
                if (val != null && val > 0) {
                  setState(() {
                    _cashFlows.add(XirrCashFlow(
                      date: pickedDate,
                      amount: isOutflow ? -val : val,
                    ));
                  });
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final xirr = _xirr;
    final cs = Theme.of(context).colorScheme;
    final invested = _cashFlows
        .where((c) => c.amount < 0)
        .fold<double>(0, (s, c) => s + c.amount.abs());
    final received = _cashFlows
        .where((c) => c.amount > 0)
        .fold<double>(0, (s, c) => s + c.amount);

    return FinancialCalculatorShell(
      calcId: 'xirr',
      title: loc.t('calc_xirr'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      onSaveHistory: xirr == null
          ? null
          : () async {
              await DbHelper.instance.insertHistory(
                CalculationHistoryItem(
                  calcId: 'xirr',
                  title: loc.t('calc_xirr'),
                  category: 'investment',
                  inputSummary:
                      '${_cashFlows.length} cashflows | Out ${_money(invested)} → In ${_money(received)}',
                  resultSummary: 'XIRR: ${xirr.toStringAsFixed(2)}% p.a.',
                  primaryValue: invested,
                  secondaryValue: received,
                  createdAt: DateTime.now().toIso8601String(),
                ),
              );
            },
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (xirr != null)
            SummaryHighlightCard(
              primaryTitle: 'Annualized XIRR',
              primaryValue: '${xirr.toStringAsFixed(2)}% p.a.',
              metrics: [
                ('Total Invested', _money(invested), cs.primary),
                ('Total Received', _money(received), Colors.green),
                ('Net Gain', _money(received - invested),
                    received >= invested ? Colors.green : Colors.red),
              ],
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Include at least one investment (−) and one return/value (+) cashflow.',
                  style: TextStyle(color: cs.error),
                ),
              ),
            ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Cash Flows',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              FilledButton.tonalIcon(
                onPressed: _addCashFlowDialog,
                icon: const Icon(Icons.add),
                label: const Text('Add Entry'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._cashFlows.asMap().entries.map((entry) {
            final idx = entry.key;
            final cf = entry.value;
            final isNeg = cf.amount < 0;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: (isNeg ? Colors.red : Colors.green)
                      .withOpacity(0.14),
                  child: Icon(
                    isNeg ? Icons.arrow_upward : Icons.arrow_downward,
                    color: isNeg ? Colors.red : Colors.green,
                  ),
                ),
                title: Text(
                  '${isNeg ? 'Invested ' : 'Received '}${_money(cf.amount.abs())}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                    '${cf.date.year}-${cf.date.month.toString().padLeft(2, '0')}-${cf.date.day.toString().padLeft(2, '0')}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _cashFlows.length <= 2
                      ? null
                      : () => setState(() => _cashFlows.removeAt(idx)),
                ),
              ),
            );
          }),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'XIRR (Extended Internal Rate of Return) calculates the true annualized return when investments and withdrawals happen on irregular dates.',
        whyUseIt:
            'Unlike CAGR (which assumes a single lumpsum), XIRR accurately measures real mutual fund SIPs, top-ups, and partial redemptions.',
        formula: 'Σ [ CF_i / (1 + XIRR)^((d_i − d_0) / 365) ] = 0',
        variables: [
          ('CF_i', 'Cash flow at date i (negative for investments, positive for inflows)'),
          ('d_i − d_0', 'Number of days from the first transaction'),
        ],
        realWorldExample:
            'Investing ₹50,000 in Jan 2024, ₹30,000 in Jul 2024, ₹20,000 in Jan 2025, and redeeming ₹1,24,000 in Jan 2026 yields your exact annualized return.',
        commonMistakes: [
          'Forgetting to mark investments as negative (−) and current portfolio value/redemptions as positive (+).',
        ],
      ),
      visualizeTab: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ComparisonBarPair(
            labelA: 'Total Invested',
            valueA: invested,
            formattedA: _money(invested),
            colorA: cs.primary,
            labelB: 'Total Received / Value',
            valueB: received,
            formattedB: _money(received),
            colorB: Colors.green,
          ),
        ),
      ),
    );
  }
}

// 5. Inflation Calculator
class InflationCalculatorScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const InflationCalculatorScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<InflationCalculatorScreen> createState() =>
      _InflationCalculatorScreenState();
}

class _InflationCalculatorScreenState extends State<InflationCalculatorScreen> {
  final _engine = CalculationEngine.instance.investment;
  double _amount = 100000;
  double _rate = 6;
  int _years = 10;

  late final _amtCtrl = TextEditingController(text: '100000');
  late final _rateCtrl = TextEditingController(text: '6');
  late final _yrsCtrl = TextEditingController(text: '10');

  String _money(double v) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: widget.settings.decimalPrecision,
      );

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
    final res = _engine.calculateInflation(
      currentAmount: _amount <= 0 ? 1 : _amount,
      annualInflationPercent: _rate,
      years: _years,
    );
    final cs = Theme.of(context).colorScheme;

    return FinancialCalculatorShell(
      calcId: 'inflation',
      title: loc.t('calc_inflation'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      onSaveHistory: () async {
        await DbHelper.instance.insertHistory(
          CalculationHistoryItem(
            calcId: 'inflation',
            title: loc.t('calc_inflation'),
            category: 'investment',
            inputSummary: '${_money(_amount)} @ $_rate% for $_years yrs',
            resultSummary: 'Future Cost: ${_money(res.futureCost)}',
            primaryValue: _amount,
            secondaryValue: res.futureCost,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
      },
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SliderNumberField(
                    label: 'Current Cost / Money',
                    controller: _amtCtrl,
                    value: _amount,
                    min: 1000,
                    max: 5000000,
                    onChanged: (v) => setState(() => _amount = v),
                  ),
                  SliderNumberField(
                    label: 'Annual Inflation (%)',
                    controller: _rateCtrl,
                    value: _rate,
                    min: 1,
                    max: 15,
                    divisions: 28,
                    suffix: '%',
                    onChanged: (v) => setState(() => _rate = v),
                  ),
                  SliderNumberField(
                    label: 'Years',
                    controller: _yrsCtrl,
                    value: _years.toDouble(),
                    min: 1,
                    max: 40,
                    divisions: 39,
                    suffix: 'yrs',
                    onChanged: (v) => setState(() => _years = v.round().clamp(1, 50)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SummaryHighlightCard(
            primaryTitle: 'Future Equivalent Cost',
            primaryValue: _money(res.futureCost),
            metrics: [
              (
                'Purchasing Power in $_years yrs',
                _money(res.purchasingPowerTodayValue),
                Colors.orange
              ),
              ('Value Eroded', _money(res.valueLost), Colors.redAccent),
            ],
          ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'The Inflation Calculator shows how rising prices increase future costs and reduce the purchasing power of idle cash.',
        whyUseIt:
            'Essential when planning education, medical, or retirement goals years into the future.',
        formula: 'Future Cost = Current Cost × (1 + r)^t',
        variables: [
          ('r', 'Annual inflation rate in decimal'),
          ('t', 'Number of years'),
        ],
        realWorldExample:
            'At 6% inflation, something costing ₹1,00,000 today will cost ~₹1,79,085 after 10 years.',
        commonMistakes: [
          'Assuming idle savings in low-interest accounts keep up with 6–7% inflation.',
        ],
      ),
      visualizeTab: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ComparisonBarPair(
            labelA: 'Today\'s Cost',
            valueA: _amount,
            formattedA: _money(_amount),
            colorA: cs.primary,
            labelB: 'Cost After $_years Years',
            valueB: res.futureCost,
            formattedB: _money(res.futureCost),
            colorB: Colors.redAccent,
          ),
        ),
      ),
    );
  }
}

// 6. Stock Average & P&L Calculator
class StockAverageScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const StockAverageScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<StockAverageScreen> createState() => _StockAverageScreenState();
}

class _StockAverageScreenState extends State<StockAverageScreen> {
  final _engine = CalculationEngine.instance.investment;
  final List<(TextEditingController qty, TextEditingController price)> _rows = [
    (TextEditingController(text: '50'), TextEditingController(text: '240')),
    (TextEditingController(text: '50'), TextEditingController(text: '180')),
  ];
  final _cmpCtrl = TextEditingController(text: '230');

  String _money(double v) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: 2,
      );

  StockAverageResult? get _result {
    try {
      final tranches = _rows
          .map((r) => StockTranche(
                quantity: double.parse(r.$1.text),
                buyPrice: double.parse(r.$2.text),
              ))
          .toList();
      final cmp = double.tryParse(_cmpCtrl.text) ?? 0;
      return _engine.calculateStockAverage(
        tranches: tranches,
        currentMarketPrice: cmp,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.$1.dispose();
      r.$2.dispose();
    }
    _cmpCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final res = _result;
    final cs = Theme.of(context).colorScheme;

    return FinancialCalculatorShell(
      calcId: 'stock_avg',
      title: loc.t('calc_stock_avg'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ..._rows.asMap().entries.map((e) {
            final i = e.key;
            final (q, p) = e.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: q,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(labelText: 'Buy ${i + 1} Qty'),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: p,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration:
                            InputDecoration(labelText: 'Buy ${i + 1} Price'),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    if (_rows.length > 1)
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _rows.removeAt(i)),
                      ),
                  ],
                ),
              ),
            );
          }),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () => setState(() {
                  _rows.add((
                    TextEditingController(text: '25'),
                    TextEditingController(text: '200')
                  ));
                }),
                icon: const Icon(Icons.add),
                label: const Text('Add Purchase'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _cmpCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration:
                      const InputDecoration(labelText: 'Current Price (CMP)'),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (res != null)
            SummaryHighlightCard(
              primaryTitle: 'Average Buy Price',
              primaryValue: _money(res.averagePrice),
              metrics: [
                ('Total Shares', res.totalShares.toStringAsFixed(0), cs.primary),
                ('Total Invested', _money(res.totalInvested), null),
                (
                  'Net P&L',
                  '${_money(res.profitOrLoss)} (${res.returnPercent.toStringAsFixed(1)}%)',
                  res.profitOrLoss >= 0 ? Colors.green : Colors.redAccent
                ),
              ],
            ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'Calculates your weighted average buy price across multiple stock purchases and shows unrealized profit or loss.',
        whyUseIt:
            'Helps decide break-even price when averaging down or adding to winning positions.',
        formula: 'Avg Price = Σ(Qty_i × Price_i) / Σ Qty_i',
        variables: [
          ('Qty_i', 'Shares bought in tranche i'),
          ('Price_i', 'Purchase price in tranche i'),
        ],
        realWorldExample:
            '50 shares at ₹240 + 50 shares at ₹180 = 100 shares at ₹210 average.',
        commonMistakes: [
          'Averaging down into fundamentally broken companies without checking business health.',
        ],
      ),
      visualizeTab: res == null
          ? const Center(child: Text('Enter valid inputs'))
          : Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ComparisonBarPair(
                  labelA: 'Total Invested',
                  valueA: res.totalInvested,
                  formattedA: _money(res.totalInvested),
                  colorA: cs.primary,
                  labelB: 'Current Value',
                  valueB: res.currentValue,
                  formattedB: _money(res.currentValue),
                  colorB: res.profitOrLoss >= 0 ? Colors.green : Colors.redAccent,
                ),
              ),
            ),
    );
  }
}

// 7. DCF Valuation Calculator
class DcfValuationScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const DcfValuationScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<DcfValuationScreen> createState() => _DcfValuationScreenState();
}

class _DcfValuationScreenState extends State<DcfValuationScreen> {
  final _engine = CalculationEngine.instance.investment;
  final _fcfCtrl = TextEditingController(text: '100000000');
  final _growthCtrl = TextEditingController(text: '12');
  final _waccCtrl = TextEditingController(text: '12');
  final _termCtrl = TextEditingController(text: '4');
  final _yrsCtrl = TextEditingController(text: '5');
  final _sharesCtrl = TextEditingController(text: '1000000');

  String _money(double v, {bool compact = false}) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: 2,
        compact: compact,
      );

  DcfResult? get _result {
    try {
      return _engine.calculateDcf(
        initialFreeCashFlow: double.parse(_fcfCtrl.text),
        growthRatePercent: double.parse(_growthCtrl.text),
        discountRatePercent: double.parse(_waccCtrl.text),
        terminalGrowthPercent: double.parse(_termCtrl.text),
        projectionYears: int.parse(_yrsCtrl.text),
        sharesOutstanding: double.parse(_sharesCtrl.text),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _fcfCtrl.dispose();
    _growthCtrl.dispose();
    _waccCtrl.dispose();
    _termCtrl.dispose();
    _yrsCtrl.dispose();
    _sharesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final res = _result;
    final cs = Theme.of(context).colorScheme;

    return FinancialCalculatorShell(
      calcId: 'dcf',
      title: loc.t('calc_dcf'),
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
                    controller: _fcfCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Base Free Cash Flow (FCF)'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _growthCtrl,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'FCF Growth (%)'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _waccCtrl,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Discount / WACC (%)'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _termCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'Terminal Growth (%)'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _yrsCtrl,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Projection Years'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _sharesCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Shares Outstanding'),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (res != null)
            SummaryHighlightCard(
              primaryTitle: 'Intrinsic Value Per Share',
              primaryValue: _money(res.intrinsicValuePerShare),
              metrics: [
                (
                  'Enterprise Value',
                  _money(res.intrinsicEnterpriseValue, compact: true),
                  cs.primary
                ),
                ('PV of Cash Flows', _money(res.pvOfCashFlows, compact: true), null),
                (
                  'PV of Terminal Value',
                  _money(res.pvOfTerminalValue, compact: true),
                  Colors.teal
                ),
              ],
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Ensure Discount Rate (WACC) > Terminal Growth Rate and all values > 0.',
                  style: TextStyle(color: cs.error),
                ),
              ),
            ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'Discounted Cash Flow (DCF) estimates the intrinsic value of a business based on the present value of its projected future free cash flows.',
        whyUseIt:
            'Used by value investors to check whether a stock trades below or above its fundamental cash-generating worth.',
        formula:
            'Intrinsic Value = Σ [FCF_t / (1 + r)^t] + [TV / (1 + r)^n]\nTV = FCF_n × (1 + g_term) / (r − g_term)',
        variables: [
          ('FCF_t', 'Projected Free Cash Flow in year t'),
          ('r', 'Discount rate (WACC / required return)'),
          ('g_term', 'Perpetual terminal growth rate (< r)'),
        ],
        realWorldExample:
            'A company generating ₹10 Cr FCF growing 12% for 5 years with 12% WACC and 4% terminal growth has a computable intrinsic value per share.',
        commonMistakes: [
          'Setting terminal growth rate higher than GDP/inflation or equal to discount rate.',
        ],
      ),
      visualizeTab: res == null
          ? const Center(child: Text('Enter valid inputs'))
          : Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: DonutBreakdownChart(
                  primaryLabel: 'PV of FCFs',
                  primaryValue: res.pvOfCashFlows,
                  primaryColor: cs.primary,
                  secondaryLabel: 'PV of Terminal Value',
                  secondaryValue: res.pvOfTerminalValue,
                  secondaryColor: Colors.teal,
                  centerTitle: _money(res.intrinsicValuePerShare),
                  centerSubtitle: 'Per Share',
                ),
              ),
            ),
    );
  }
}
