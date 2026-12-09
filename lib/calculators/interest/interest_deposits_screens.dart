import 'package:flutter/material.dart';
import '../../core/utilities/formatters.dart';
import '../../core/widgets/calculator_shell.dart';
import '../../core/widgets/charts.dart';
import '../../data/database/db_helper.dart';
import '../../localization/app_localizations.dart';
import '../../models/app_models.dart';
import '../../services/calculation_engine/calculation_engine.dart';
import '../../services/pdf_service/pdf_report_service.dart';

enum DepositMode { si, ci, fd, rd, ppf, nscScss }

class InterestDepositScreen extends StatefulWidget {
  final DepositMode mode;
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const InterestDepositScreen({
    super.key,
    required this.mode,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<InterestDepositScreen> createState() => _InterestDepositScreenState();
}

class _InterestDepositScreenState extends State<InterestDepositScreen> {
  final _engine = CalculationEngine.instance.interestLoan;

  late double _amount;
  late double _rate;
  late int _years;
  CompoundingFrequency _freq = CompoundingFrequency.quarterly;
  bool _isScss = false; // For nscScss toggle

  late final TextEditingController _amtCtrl;
  late final TextEditingController _rateCtrl;
  late final TextEditingController _yrsCtrl;

  @override
  void initState() {
    super.initState();
    switch (widget.mode) {
      case DepositMode.si:
      case DepositMode.ci:
      case DepositMode.fd:
        _amount = 100000;
        _rate = 7.0;
        _years = 5;
        _freq = widget.mode == DepositMode.fd
            ? CompoundingFrequency.quarterly
            : CompoundingFrequency.yearly;
        break;
      case DepositMode.rd:
        _amount = 5000;
        _rate = 7.0;
        _years = 5;
        break;
      case DepositMode.ppf:
        _amount = 150000;
        _rate = 7.1;
        _years = 15;
        break;
      case DepositMode.nscScss:
        _amount = 200000;
        _rate = 7.7;
        _years = 5;
        break;
    }
    _amtCtrl = TextEditingController(text: _amount.round().toString());
    _rateCtrl = TextEditingController(text: _rate.toStringAsFixed(1));
    _yrsCtrl = TextEditingController(text: _years.toString());
  }

  @override
  void dispose() {
    _amtCtrl.dispose();
    _rateCtrl.dispose();
    _yrsCtrl.dispose();
    super.dispose();
  }

  String _calcId() => switch (widget.mode) {
        DepositMode.si => 'si',
        DepositMode.ci => 'ci',
        DepositMode.fd => 'fd',
        DepositMode.rd => 'rd',
        DepositMode.ppf => 'ppf',
        DepositMode.nscScss => 'nsc_scss',
      };

  String _title(AppLocalizations loc) => switch (widget.mode) {
        DepositMode.si => loc.t('calc_si'),
        DepositMode.ci => loc.t('calc_ci'),
        DepositMode.fd => loc.t('calc_fd'),
        DepositMode.rd => loc.t('calc_rd'),
        DepositMode.ppf => loc.t('calc_ppf'),
        DepositMode.nscScss => loc.t('calc_nsc_scss'),
      };

  String _money(double v, {bool compact = false}) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: widget.settings.decimalPrecision,
        compact: compact,
      );

  InterestResult? _compute() {
    try {
      switch (widget.mode) {
        case DepositMode.si:
          return _engine.calculateSimpleInterest(
            principal: _amount,
            annualRatePercent: _rate,
            years: _years.toDouble(),
          );
        case DepositMode.ci:
          return _engine.calculateCompoundInterest(
            principal: _amount,
            annualRatePercent: _rate,
            years: _years.toDouble(),
            frequency: _freq,
          );
        case DepositMode.fd:
          return _engine.calculateFd(
            depositAmount: _amount,
            annualRatePercent: _rate,
            years: _years.toDouble(),
            frequency: _freq,
          );
        case DepositMode.rd:
          return _engine.calculateRd(
            monthlyDeposit: _amount,
            annualRatePercent: _rate,
            months: _years * 12,
          );
        case DepositMode.ppf:
          return _engine.calculatePpf(
            yearlyDeposit: _amount,
            annualRatePercent: _rate,
            years: _years,
          );
        case DepositMode.nscScss:
          if (_isScss) {
            final scss = _engine.calculateScss(
              depositAmount: _amount,
              annualRatePercent: _rate,
              years: _years,
            );
            return InterestResult(
              principal: scss.depositAmount,
              totalInterest: scss.totalInterest,
              maturityAmount: scss.maturityValue,
              yearlySchedule: [
                for (int y = 1; y <= _years; y++)
                  YearlyScheduleRow(
                    year: y,
                    investedOrPaid: scss.depositAmount,
                    returnsOrInterest: scss.quarterlyInterest * 4 * y,
                    balance: scss.depositAmount + scss.quarterlyInterest * 4 * y,
                  ),
              ],
            );
          }
          return _engine.calculateNsc(
            depositAmount: _amount,
            annualRatePercent: _rate,
            years: _years,
          );
      }
    } catch (_) {
      return null;
    }
  }

  LearnGuideContent _learnContent() {
    switch (widget.mode) {
      case DepositMode.si:
        return const LearnGuideContent(
          whatIsIt:
              'Simple Interest calculates interest strictly on the original principal without compounding previous interest.',
          whyUseIt: 'Used for short-term loans, simple notes, and quick comparisons.',
          formula: 'SI = (P × R × T) / 100\nMaturity = P + SI',
          variables: [
            ('P', 'Original Principal'),
            ('R', 'Annual Interest Rate (%)'),
            ('T', 'Time in years'),
          ],
          realWorldExample:
              '₹1,00,000 at 8% simple interest for 3 years earns ₹24,000 interest (Total ₹1,24,000).',
          commonMistakes: ['Confusing bank FD compounding with simple interest.'],
        );
      case DepositMode.ci:
        return const LearnGuideContent(
          whatIsIt:
              'Compound Interest earns interest on both the original principal and previously accumulated interest.',
          whyUseIt: 'Demonstrates the exponential power of compounding over time.',
          formula: 'A = P × (1 + r / n)^(n × t)',
          variables: [
            ('P', 'Principal'),
            ('r', 'Annual rate in decimal'),
            ('n', 'Compounding periods per year (1, 2, 4, 12, 365)'),
            ('t', 'Time in years'),
          ],
          realWorldExample:
              '₹1,00,000 at 8% compounded quarterly for 5 years grows to ₹1,48,595.',
          commonMistakes: ['Ignoring compounding frequency differences.'],
        );
      case DepositMode.fd:
        return const LearnGuideContent(
          whatIsIt:
              'A Fixed Deposit (FD) locks in a lump sum at a guaranteed bank interest rate, typically compounded quarterly in India.',
          whyUseIt: 'Great for capital preservation and predictable short-to-medium term goals.',
          formula: 'A = P × (1 + r / 4)^(4 × t)',
          variables: [
            ('P', 'Fixed Deposit Amount'),
            ('r', 'Annual Interest Rate'),
            ('t', 'Deposit tenure in years'),
          ],
          realWorldExample:
              '₹1,00,000 FD at 7% compounded quarterly for 5 years matures at ₹1,41,478.',
          commonMistakes: [
            'Forgetting that FD interest is taxable per your income slab.',
          ],
        );
      case DepositMode.rd:
        return const LearnGuideContent(
          whatIsIt:
              'A Recurring Deposit (RD) lets you deposit a fixed amount every month and earn bank FD-like interest compounded quarterly.',
          whyUseIt: 'Helps salaried earners build an emergency fund systematically.',
          formula: 'M = Σ [ Monthly × (1 + r / 4)^(4 × (m_rem / 12)) ]',
          variables: [
            ('Monthly', 'Fixed monthly deposit'),
            ('r', 'Annual interest rate'),
            ('m_rem', 'Remaining months for each installment'),
          ],
          realWorldExample:
              '₹5,000/month RD at 7% for 5 years deposits ₹3,00,000 and matures around ₹3,59,664.',
          commonMistakes: ['Missing monthly installments which can trigger bank penalties.'],
        );
      case DepositMode.ppf:
        return const LearnGuideContent(
          whatIsIt:
              'Public Provident Fund (PPF) is a government-backed 15-year tax-saving scheme with EEE (Exempt-Exempt-Exempt) tax status in India.',
          whyUseIt:
              'Ideal for risk-free long-term retirement or children\'s education savings (up to ₹1.5L/year).',
          formula: 'Balance_y = (Balance_{y-1} + Deposit) × (1 + r)',
          variables: [
            ('Deposit', 'Annual contribution (max ₹1,50,000/yr)'),
            ('r', 'Government-declared annual PPF rate (compounded yearly)'),
          ],
          realWorldExample:
              'Investing ₹1,50,000 every year for 15 years at 7.1% builds ~₹40.68 lakh tax-free.',
          commonMistakes: [
            'Depositing after the 5th of the month — PPF interest is calculated on the lowest balance between the 5th and end of the month.',
          ],
        );
      case DepositMode.nscScss:
        return const LearnGuideContent(
          whatIsIt:
              'NSC (National Savings Certificate) is a 5-year compounding Post Office deposit. SCSS (Senior Citizen Savings Scheme) pays quarterly interest to senior citizens.',
          whyUseIt:
              'Government-backed fixed income options with Section 80C tax benefits (Old Regime).',
          formula:
              'NSC: A = P × (1 + r)^t\nSCSS: Quarterly Payout = P × r / 4',
          variables: [
            ('P', 'Deposit amount'),
            ('r', 'Scheme annual interest rate'),
          ],
          realWorldExample:
              '₹2,00,000 in SCSS at 8.2% pays ₹4,100 every quarter directly to your bank account.',
          commonMistakes: ['Not updating rates when quarterly government notifications change.'],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final res = _compute();
    final cs = Theme.of(context).colorScheme;
    final title = _title(loc);

    final amtLabel = switch (widget.mode) {
      DepositMode.rd => 'Monthly Deposit',
      DepositMode.ppf => 'Yearly Contribution',
      _ => 'Deposit / Principal Amount',
    };

    return FinancialCalculatorShell(
      calcId: _calcId(),
      title: title,
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      onSaveHistory: res == null
          ? null
          : () async {
              await DbHelper.instance.insertHistory(
                CalculationHistoryItem(
                  calcId: _calcId(),
                  title: title,
                  category: 'interest',
                  inputSummary:
                      '$amtLabel: ${_money(_amount)}, $_rate%, $_years yrs',
                  resultSummary: 'Maturity: ${_money(res.maturityAmount)}',
                  primaryValue: res.principal,
                  secondaryValue: res.maturityAmount,
                  createdAt: DateTime.now().toIso8601String(),
                ),
              );
            },
      buildReportData: () {
        if (res == null) return null;
        return PdfReportData(
          title: title,
          subtitle: '$_years years @ ${_rate.toStringAsFixed(2)}% p.a.',
          inputs: [
            (amtLabel, _money(_amount)),
            ('Interest Rate', '${_rate.toStringAsFixed(2)}%'),
            ('Tenure', '$_years years'),
          ],
          results: [
            ('Principal / Deposited', _money(res.principal)),
            ('Total Interest Earned', _money(res.totalInterest)),
            ('Maturity Value', _money(res.maturityAmount)),
          ],
          formulaText: _learnContent().formula,
          explanation: _learnContent().whatIsIt,
          scheduleHeadersAndRows: [
            ['Year', 'Deposited', 'Interest', 'Balance'],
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
          if (widget.mode == DepositMode.nscScss) ...[
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('NSC (5-Yr)')),
                ButtonSegment(value: true, label: Text('SCSS (Senior)')),
              ],
              selected: {_isScss},
              onSelectionChanged: (v) => setState(() {
                _isScss = v.first;
                _rate = _isScss ? 8.2 : 7.7;
                _rateCtrl.text = _rate.toStringAsFixed(1);
              }),
            ),
            const SizedBox(height: 12),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SliderNumberField(
                    label: amtLabel,
                    controller: _amtCtrl,
                    value: _amount,
                    min: 500,
                    max: widget.mode == DepositMode.ppf ? 150000 : 5000000,
                    onChanged: (v) => setState(() => _amount = v),
                  ),
                  SliderNumberField(
                    label: 'Annual Interest Rate (%)',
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
                    max: widget.mode == DepositMode.ppf ? 30 : 25,
                    divisions: widget.mode == DepositMode.ppf ? 29 : 24,
                    suffix: 'yrs',
                    onChanged: (v) => setState(() => _years = v.round().clamp(1, 50)),
                  ),
                  if (widget.mode == DepositMode.ci ||
                      widget.mode == DepositMode.fd) ...[
                    const SizedBox(height: 8),
                    DropdownButtonFormField<CompoundingFrequency>(
                      value: _freq,
                      decoration: const InputDecoration(
                          labelText: 'Compounding Frequency'),
                      items: const [
                        DropdownMenuItem(
                            value: CompoundingFrequency.yearly,
                            child: Text('Yearly (1/yr)')),
                        DropdownMenuItem(
                            value: CompoundingFrequency.halfYearly,
                            child: Text('Half-Yearly (2/yr)')),
                        DropdownMenuItem(
                            value: CompoundingFrequency.quarterly,
                            child: Text('Quarterly (4/yr)')),
                        DropdownMenuItem(
                            value: CompoundingFrequency.monthly,
                            child: Text('Monthly (12/yr)')),
                        DropdownMenuItem(
                            value: CompoundingFrequency.daily,
                            child: Text('Daily (365/yr)')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _freq = v);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (res != null)
            SummaryHighlightCard(
              primaryTitle: loc.t('maturity_value'),
              primaryValue:
                  '${_money(res.maturityAmount)} (${_money(res.maturityAmount, compact: true)})',
              metrics: [
                (loc.t('principal_amount'), _money(res.principal), cs.primary),
                (loc.t('total_interest'), _money(res.totalInterest), Colors.green),
                if (widget.mode == DepositMode.nscScss && _isScss)
                  (
                    'Quarterly Payout',
                    _money(_amount * (_rate / 100.0) / 4.0),
                    Colors.teal
                  ),
              ],
            ),
        ],
      ),
      learnContent: _learnContent(),
      visualizeTab: res == null
          ? const Center(child: Text('Enter valid inputs'))
          : Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: DonutBreakdownChart(
                      primaryLabel: loc.t('principal_amount'),
                      primaryValue: res.principal,
                      primaryColor: cs.primary,
                      secondaryLabel: loc.t('total_interest'),
                      secondaryValue: res.totalInterest,
                      secondaryColor: Colors.green,
                      centerTitle: _money(res.maturityAmount, compact: true),
                      centerSubtitle: loc.t('maturity_value'),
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
                      secondaryColor: Colors.green,
                      primaryLabel: loc.t('principal_amount'),
                      secondaryLabel: loc.t('total_interest'),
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
              itemBuilder: (_, i) {
                final r = res.yearlySchedule[i];
                return ListTile(
                  leading: CircleAvatar(child: Text('Y${r.year}')),
                  title: Text(_money(r.balance),
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(
                    'Deposited: ${_money(r.investedOrPaid)} • Interest: ${_money(r.returnsOrInterest)}',
                  ),
                );
              },
            ),
    );
  }
}
