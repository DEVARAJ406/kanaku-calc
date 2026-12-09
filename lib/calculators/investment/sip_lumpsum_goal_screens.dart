import 'package:flutter/material.dart';
import '../../core/utilities/formatters.dart';
import '../../core/widgets/calculator_shell.dart';
import '../../core/widgets/charts.dart';
import '../../data/database/db_helper.dart';
import '../../localization/app_localizations.dart';
import '../../models/app_models.dart';
import '../../services/calculation_engine/calculation_engine.dart';
import '../../services/pdf_service/pdf_report_service.dart';

enum WealthCalcMode { sip, stepUpSip, lumpsum, goalPlanner }

class WealthProjectionScreen extends StatefulWidget {
  final WealthCalcMode mode;
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const WealthProjectionScreen({
    super.key,
    required this.mode,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<WealthProjectionScreen> createState() => _WealthProjectionScreenState();
}

class _WealthProjectionScreenState extends State<WealthProjectionScreen> {
  final _engine = CalculationEngine.instance.investment;

  late double _amount;
  late double _rate;
  late int _years;
  double _stepUpPercent = 10;
  SipTiming _timing = SipTiming.beginningOfMonth;

  late final TextEditingController _amountCtrl;
  late final TextEditingController _rateCtrl;
  late final TextEditingController _yearsCtrl;
  late final TextEditingController _stepUpCtrl;

  @override
  void initState() {
    super.initState();
    _initDefaults();
  }

  void _initDefaults() {
    switch (widget.mode) {
      case WealthCalcMode.sip:
      case WealthCalcMode.stepUpSip:
        _amount = 5000;
        _rate = 12;
        _years = 10;
        break;
      case WealthCalcMode.lumpsum:
        _amount = 100000;
        _rate = 12;
        _years = 10;
        break;
      case WealthCalcMode.goalPlanner:
        _amount = 5000000;
        _rate = 12;
        _years = 10;
        break;
    }
    _amountCtrl = TextEditingController(text: _amount.round().toString());
    _rateCtrl = TextEditingController(text: _rate.toStringAsFixed(0));
    _yearsCtrl = TextEditingController(text: _years.toString());
    _stepUpCtrl = TextEditingController(text: _stepUpPercent.toStringAsFixed(0));
  }

  void _reset() {
    setState(() {
      switch (widget.mode) {
        case WealthCalcMode.sip:
        case WealthCalcMode.stepUpSip:
          _amount = 5000;
          break;
        case WealthCalcMode.lumpsum:
          _amount = 100000;
          break;
        case WealthCalcMode.goalPlanner:
          _amount = 5000000;
          break;
      }
      _rate = 12;
      _years = 10;
      _stepUpPercent = 10;
      _timing = SipTiming.beginningOfMonth;
      _amountCtrl.text = _amount.round().toString();
      _rateCtrl.text = '12';
      _yearsCtrl.text = '10';
      _stepUpCtrl.text = '10';
    });
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _rateCtrl.dispose();
    _yearsCtrl.dispose();
    _stepUpCtrl.dispose();
    super.dispose();
  }

  String _calcId() => switch (widget.mode) {
        WealthCalcMode.sip => 'sip',
        WealthCalcMode.stepUpSip => 'stepup_sip',
        WealthCalcMode.lumpsum => 'lumpsum',
        WealthCalcMode.goalPlanner => 'goal_planner',
      };

  String _title(AppLocalizations loc) => switch (widget.mode) {
        WealthCalcMode.sip => loc.t('calc_sip'),
        WealthCalcMode.stepUpSip => loc.t('calc_stepup_sip'),
        WealthCalcMode.lumpsum => loc.t('calc_lumpsum'),
        WealthCalcMode.goalPlanner => loc.t('calc_goal'),
      };

  String _money(double val, {bool compact = false}) =>
      AppFormatters.formatMoney(
        val,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: widget.settings.decimalPrecision,
        compact: compact,
      );

  SipResult? _computeSipLike() {
    try {
      switch (widget.mode) {
        case WealthCalcMode.sip:
          return _engine.calculateSip(
            monthlyInvestment: _amount,
            annualReturnPercent: _rate,
            years: _years,
            timing: _timing,
          );
        case WealthCalcMode.stepUpSip:
          return _engine.calculateStepUpSip(
            initialMonthlyInvestment: _amount,
            annualStepUpPercent: _stepUpPercent,
            annualReturnPercent: _rate,
            years: _years,
            timing: _timing,
          );
        case WealthCalcMode.lumpsum:
          return _engine.calculateLumpsum(
            principal: _amount,
            annualReturnPercent: _rate,
            years: _years,
          );
        case WealthCalcMode.goalPlanner:
          final g = _engine.calculateGoalPlanner(
            targetAmount: _amount,
            annualReturnPercent: _rate,
            years: _years,
          );
          return SipResult(
            totalInvested: g.totalSipInvested,
            estimatedReturns: g.estimatedReturns,
            maturityValue: g.targetAmount,
            yearlySchedule: g.yearlySchedule,
          );
      }
    } catch (_) {
      return null;
    }
  }

  GoalPlannerResult? _computeGoal() {
    if (widget.mode != WealthCalcMode.goalPlanner) return null;
    try {
      return _engine.calculateGoalPlanner(
        targetAmount: _amount,
        annualReturnPercent: _rate,
        years: _years,
      );
    } catch (_) {
      return null;
    }
  }

  LearnGuideContent _learnContent() {
    switch (widget.mode) {
      case WealthCalcMode.sip:
        return const LearnGuideContent(
          whatIsIt:
              'A Systematic Investment Plan (SIP) lets you invest a fixed amount every month in mutual funds or index funds, harnessing rupee-cost averaging and compounding.',
          whyUseIt:
              'Use it to estimate how regular monthly savings grow over 5–30 years for wealth creation, education, or retirement.',
          formula: 'FV = P × [((1 + r)^n − 1) / r] × (1 + r)',
          variables: [
            ('P', 'Monthly SIP investment amount'),
            ('r', 'Monthly rate of return = Annual Return / (12 × 100)'),
            ('n', 'Total number of monthly instalments (Years × 12)'),
          ],
          realWorldExample:
              'Investing ₹5,000/month for 10 years at an assumed 12% annual return invests ₹6,00,000 and grows to ~₹11.62 lakh (beginning-of-month) or ~₹11.50 lakh (end-of-month).',
          commonMistakes: [
            'Stopping SIPs during market dips when rupee-cost averaging works best.',
            'Ignoring inflation — always compare future value against real purchasing power.',
            'Treating expected equity return as guaranteed; actual mutual fund returns fluctuate.',
          ],
        );
      case WealthCalcMode.stepUpSip:
        return const LearnGuideContent(
          whatIsIt:
              'A Step-Up (Top-Up) SIP automatically increases your monthly SIP by a fixed percentage every year as your salary or business income grows.',
          whyUseIt:
              'Even a modest 10% annual step-up can nearly double your final corpus compared to a flat SIP over 15–20 years.',
          formula: 'Monthly SIP(Year y) = Initial SIP × (1 + s)^(y − 1)',
          variables: [
            ('Initial SIP', 'Starting monthly investment in Year 1'),
            ('s', 'Annual step-up rate in decimal (e.g., 10% = 0.10)'),
            ('r', 'Expected monthly compounding return'),
          ],
          realWorldExample:
              'Starting with ₹5,000/month and stepping up 10% yearly at 12% return for 10 years builds significantly more than a flat ₹5,000 SIP.',
          commonMistakes: [
            'Choosing an unrealistic step-up % that outpaces your expected income growth.',
          ],
        );
      case WealthCalcMode.lumpsum:
        return const LearnGuideContent(
          whatIsIt:
              'A Lumpsum Calculator projects the future value of a single one-time investment compounded annually over a chosen tenure.',
          whyUseIt:
              'Ideal when investing a bonus, inheritance, property sale proceeds, or maturing deposit.',
          formula: 'FV = P × (1 + r)^t',
          variables: [
            ('P', 'One-time principal invested today'),
            ('r', 'Expected annual return in decimal'),
            ('t', 'Investment duration in years'),
          ],
          realWorldExample:
              '₹1,00,000 invested once at 12% p.a. for 10 years grows to ₹3,10,585.',
          commonMistakes: [
            'Investing 100% of cash in volatile equity without an emergency fund.',
          ],
        );
      case WealthCalcMode.goalPlanner:
        return const LearnGuideContent(
          whatIsIt:
              'The Goal Planner works backward from a target financial goal (home, wedding, education, corpus) to tell you how much monthly SIP or one-time lumpsum you need.',
          whyUseIt:
              'Turns vague savings wishes into concrete monthly targets.',
          formula: 'Required SIP = Target / [(((1 + r)^n − 1) / r) × (1 + r)]',
          variables: [
            ('Target', 'Future corpus needed at the end of tenure'),
            ('r', 'Expected monthly rate of return'),
            ('n', 'Months until goal date'),
          ],
          realWorldExample:
              'To build ₹50 lakh in 10 years at 12% assumed return, you need ~₹21,517/month via SIP or ~₹16.10 lakh lumpsum today.',
          commonMistakes: [
            'Forgetting to inflation-adjust the target cost before setting the goal.',
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final result = _computeSipLike();
    final goalResult = _computeGoal();
    final cs = Theme.of(context).colorScheme;
    final title = _title(loc);

    final amountLabel = switch (widget.mode) {
      WealthCalcMode.sip => 'Monthly Investment',
      WealthCalcMode.stepUpSip => 'Starting Monthly SIP',
      WealthCalcMode.lumpsum => 'Lumpsum Amount',
      WealthCalcMode.goalPlanner => 'Target Goal Amount',
    };

    final maxSliderAmount = switch (widget.mode) {
      WealthCalcMode.sip || WealthCalcMode.stepUpSip => 200000.0,
      WealthCalcMode.lumpsum => 5000000.0,
      WealthCalcMode.goalPlanner => 20000000.0,
    };

    return FinancialCalculatorShell(
      calcId: _calcId(),
      title: title,
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      onSaveHistory: result == null
          ? null
          : () async {
              await DbHelper.instance.insertHistory(
                CalculationHistoryItem(
                  calcId: _calcId(),
                  title: title,
                  category: 'investment',
                  inputSummary:
                      '$amountLabel: ${_money(_amount)}, Return: ${_rate.toStringAsFixed(1)}%, Years: $_years',
                  resultSummary: goalResult != null
                      ? 'Req SIP: ${_money(goalResult.requiredMonthlySip)}/mo'
                      : 'Future Value: ${_money(result.maturityValue)}',
                  primaryValue: goalResult != null
                      ? goalResult.totalSipInvested
                      : result.totalInvested,
                  secondaryValue: goalResult != null
                      ? result.maturityValue
                      : result.maturityValue,
                  createdAt: DateTime.now().toIso8601String(),
                ),
              );
            },
      buildReportData: () {
        if (result == null) return null;
        return PdfReportData(
          title: title,
          subtitle: 'Projection for $_years years @ ${_rate.toStringAsFixed(1)}% p.a.',
          inputs: [
            (amountLabel, _money(_amount)),
            if (widget.mode == WealthCalcMode.stepUpSip)
              ('Annual Step-Up', '${_stepUpPercent.toStringAsFixed(1)}%'),
            ('Expected Annual Return', '${_rate.toStringAsFixed(1)}%'),
            ('Duration', '$_years years'),
            if (widget.mode == WealthCalcMode.sip ||
                widget.mode == WealthCalcMode.stepUpSip)
              (
                'Contribution Timing',
                _timing == SipTiming.beginningOfMonth
                    ? 'Beginning of Month'
                    : 'End of Month'
              ),
          ],
          results: [
            if (goalResult != null) ...[
              ('Required Monthly SIP', _money(goalResult.requiredMonthlySip)),
              ('Or Required Lumpsum', _money(goalResult.requiredLumpsum)),
              ('Total SIP Invested', _money(goalResult.totalSipInvested)),
              ('Estimated Returns', _money(goalResult.estimatedReturns)),
            ] else ...[
              ('Invested Amount', _money(result.totalInvested)),
              ('Estimated Returns', _money(result.estimatedReturns)),
              ('Maturity / Future Value', _money(result.maturityValue)),
            ],
          ],
          formulaText: _learnContent().formula,
          explanation: _learnContent().whatIsIt,
          scheduleHeadersAndRows: [
            ['Year', 'Invested', 'Est. Returns', 'Total Value'],
            ...result.yearlySchedule.map((r) => [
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
                    label: amountLabel,
                    controller: _amountCtrl,
                    value: _amount,
                    min: widget.mode == WealthCalcMode.goalPlanner ? 50000 : 500,
                    max: maxSliderAmount,
                    onChanged: (v) => setState(() => _amount = v),
                  ),
                  if (widget.mode == WealthCalcMode.stepUpSip) ...[
                    const SizedBox(height: 8),
                    SliderNumberField(
                      label: 'Annual Step-Up (%)',
                      controller: _stepUpCtrl,
                      value: _stepUpPercent,
                      min: 0,
                      max: 50,
                      divisions: 50,
                      suffix: '%',
                      onChanged: (v) => setState(() => _stepUpPercent = v),
                    ),
                  ],
                  const SizedBox(height: 8),
                  SliderNumberField(
                    label: 'Expected Annual Return (%)',
                    controller: _rateCtrl,
                    value: _rate,
                    min: 1,
                    max: 30,
                    divisions: 58,
                    suffix: '%',
                    onChanged: (v) => setState(() => _rate = v),
                  ),
                  const SizedBox(height: 8),
                  SliderNumberField(
                    label: 'Duration (Years)',
                    controller: _yearsCtrl,
                    value: _years.toDouble(),
                    min: 1,
                    max: 40,
                    divisions: 39,
                    suffix: 'yrs',
                    onChanged: (v) => setState(() => _years = v.round().clamp(1, 50)),
                  ),
                  if (widget.mode == WealthCalcMode.sip ||
                      widget.mode == WealthCalcMode.stepUpSip) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Contribution Timing',
                            style: TextStyle(fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        SegmentedButton<SipTiming>(
                          segments: const [
                            ButtonSegment(
                              value: SipTiming.beginningOfMonth,
                              label: Text('Start'),
                            ),
                            ButtonSegment(
                              value: SipTiming.endOfMonth,
                              label: Text('End'),
                            ),
                          ],
                          selected: {_timing},
                          onSelectionChanged: (v) =>
                              setState(() => _timing = v.first),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.refresh),
                      label: Text(loc.t('reset')),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (result != null) ...[
            if (goalResult != null)
              SummaryHighlightCard(
                primaryTitle: 'Required Monthly SIP',
                primaryValue: '${_money(goalResult.requiredMonthlySip)} / mo',
                metrics: [
                  (
                    'Or Lumpsum Today',
                    _money(goalResult.requiredLumpsum),
                    cs.secondary,
                  ),
                  (
                    'Total Invested',
                    _money(goalResult.totalSipInvested),
                    null,
                  ),
                  (
                    'Target Goal',
                    _money(goalResult.targetAmount, compact: true),
                    Colors.teal,
                  ),
                ],
              )
            else
              SummaryHighlightCard(
                primaryTitle: loc.t('maturity_value'),
                primaryValue:
                    '${_money(result.maturityValue)} (${_money(result.maturityValue, compact: true)})',
                metrics: [
                  (
                    loc.t('invested_amount'),
                    _money(result.totalInvested),
                    cs.primary,
                  ),
                  (
                    loc.t('estimated_returns'),
                    _money(result.estimatedReturns),
                    Colors.green,
                  ),
                ],
              ),
            const SizedBox(height: 12),
            Text(
              loc.t('disclaimer_banner'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
      learnContent: _learnContent(),
      visualizeTab: result == null
          ? const Center(child: Text('Enter valid inputs'))
          : Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: DonutBreakdownChart(
                      primaryLabel: loc.t('invested_amount'),
                      primaryValue: result.totalInvested,
                      primaryColor: cs.primary,
                      secondaryLabel: loc.t('estimated_returns'),
                      secondaryValue: result.estimatedReturns,
                      secondaryColor: Colors.green,
                      centerTitle: _money(result.maturityValue, compact: true),
                      centerSubtitle: loc.t('maturity_value'),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Year-by-Year Wealth Growth',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                        const SizedBox(height: 14),
                        YearlyGrowthBarChart(
                          rows: result.yearlySchedule,
                          primaryColor: cs.primary,
                          secondaryColor: Colors.green,
                          primaryLabel: loc.t('invested_amount'),
                          secondaryLabel: loc.t('estimated_returns'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      scheduleTab: result == null
          ? null
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: result.yearlySchedule.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, idx) {
                final row = result.yearlySchedule[idx];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: cs.primary.withOpacity(0.14),
                    child: Text('Y${row.year}',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: cs.primary)),
                  ),
                  title: Text(_money(row.balance),
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(
                    'Invested: ${_money(row.investedOrPaid)} • Gain: ${_money(row.returnsOrInterest)}',
                  ),
                );
              },
            ),
    );
  }
}
