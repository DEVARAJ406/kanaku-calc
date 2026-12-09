import 'package:flutter/material.dart';
import '../../core/utilities/formatters.dart';
import '../../core/widgets/calculator_shell.dart';
import '../../core/widgets/charts.dart';
import '../../localization/app_localizations.dart';
import '../../models/app_models.dart';
import '../../services/ads_service/ad_service.dart';
import '../../services/calculation_engine/calculation_engine.dart';

class SmartCompareScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const SmartCompareScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<SmartCompareScreen> createState() => _SmartCompareScreenState();
}

class _SmartCompareScreenState extends State<SmartCompareScreen> {
  final _inv = CalculationEngine.instance.investment;
  final _loan = CalculationEngine.instance.interestLoan;

  int _mode = 0; // 0: SIP vs FD, 1: SIP A vs SIP B, 2: Loan Tenure A vs B
  double _amountA = 5000;
  double _amountB = 10000;
  double _rateA = 12;
  double _rateB = 7;
  int _yearsA = 10;
  int _yearsB = 20;

  String _money(double v, {bool compact = false}) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: widget.settings.decimalPrecision,
        compact: compact,
      );

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    String titleA = '';
    String titleB = '';
    double valA = 0;
    double valB = 0;
    String detailA = '';
    String detailB = '';
    String diffSummary = '';

    if (_mode == 0) {
      // SIP vs RD/FD equivalent
      final sip = _inv.calculateSip(
        monthlyInvestment: _amountA,
        annualReturnPercent: _rateA,
        years: _yearsA,
      );
      final rd = _loan.calculateRd(
        monthlyDeposit: _amountA,
        annualRatePercent: _rateB,
        months: _yearsA * 12,
      );
      titleA = 'Mutual Fund SIP (${_rateA.toStringAsFixed(1)}%)';
      titleB = 'Bank RD / FD (${_rateB.toStringAsFixed(1)}%)';
      valA = sip.maturityValue;
      valB = rd.maturityAmount;
      detailA = 'Invested: ${_money(sip.totalInvested)}';
      detailB = 'Deposited: ${_money(rd.principal)}';
      diffSummary =
          'SIP creates ${_money((valA - valB).abs())} ${valA >= valB ? 'more' : 'less'} wealth';
    } else if (_mode == 1) {
      final sipA = _inv.calculateSip(
        monthlyInvestment: _amountA,
        annualReturnPercent: _rateA,
        years: _yearsA,
      );
      final sipB = _inv.calculateSip(
        monthlyInvestment: _amountB,
        annualReturnPercent: _rateA,
        years: _yearsA,
      );
      titleA = 'SIP ${_money(_amountA)}/mo';
      titleB = 'SIP ${_money(_amountB)}/mo';
      valA = sipA.maturityValue;
      valB = sipB.maturityValue;
      detailA = 'Invested: ${_money(sipA.totalInvested)}';
      detailB = 'Invested: ${_money(sipB.totalInvested)}';
      diffSummary = 'Difference in Future Value: ${_money((valB - valA).abs())}';
    } else {
      final loanAmt = _amountA < 100000 ? 3000000.0 : _amountA;
      final emiA = _loan.calculateEmi(
        loanAmount: loanAmt,
        annualRatePercent: _rateA,
        tenureMonths: _yearsA * 12,
      );
      final emiB = _loan.calculateEmi(
        loanAmount: loanAmt,
        annualRatePercent: _rateA,
        tenureMonths: _yearsB * 12,
      );
      titleA = '$_yearsA-Year Loan (Total Interest)';
      titleB = '$_yearsB-Year Loan (Total Interest)';
      valA = emiA.totalInterest;
      valB = emiB.totalInterest;
      detailA = 'EMI: ${_money(emiA.monthlyEmi)}/mo';
      detailB = 'EMI: ${_money(emiB.monthlyEmi)}/mo';
      diffSummary =
          'Shorter tenure saves ${_money((valB - valA).abs())} in interest';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('smart_compare')),
        actions: [
          IconButton(
            icon: Icon(
              widget.isFavorite
                  ? Icons.star_rounded
                  : Icons.star_border_rounded,
              color: widget.isFavorite ? Colors.amber : null,
            ),
            onPressed: widget.onToggleFavorite,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('SIP vs FD/RD')),
                    ButtonSegment(value: 1, label: Text('SIP A vs B')),
                    ButtonSegment(value: 2, label: Text('Loan Tenures')),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (v) {
                    setState(() {
                      _mode = v.first;
                      if (_mode == 2 && _amountA < 100000) {
                        _amountA = 3000000;
                        _rateA = 8.75;
                        _yearsA = 15;
                        _yearsB = 25;
                      } else if (_mode != 2 && _amountA > 500000) {
                        _amountA = 5000;
                        _amountB = 10000;
                        _rateA = 12;
                        _rateB = 7;
                        _yearsA = 10;
                      }
                    });
                  },
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _slider(
                          _mode == 2
                              ? 'Loan Principal'
                              : _mode == 1
                                  ? 'Plan A Monthly SIP'
                                  : 'Monthly Amount',
                          _amountA,
                          _mode == 2 ? 500000 : 1000,
                          _mode == 2 ? 10000000 : 100000,
                          (v) => setState(() => _amountA = v),
                          labelFmt: _money(_amountA),
                        ),
                        if (_mode == 1)
                          _slider(
                            'Plan B Monthly SIP',
                            _amountB,
                            1000,
                            100000,
                            (v) => setState(() => _amountB = v),
                            labelFmt: _money(_amountB),
                          ),
                        _slider(
                          _mode == 2 ? 'Loan Rate (%)' : 'SIP Return (%)',
                          _rateA,
                          4,
                          20,
                          (v) => setState(() => _rateA = v),
                          labelFmt: '${_rateA.toStringAsFixed(1)}%',
                        ),
                        if (_mode == 0)
                          _slider(
                            'FD / RD Rate (%)',
                            _rateB,
                            3,
                            12,
                            (v) => setState(() => _rateB = v),
                            labelFmt: '${_rateB.toStringAsFixed(1)}%',
                          ),
                        _slider(
                          _mode == 2 ? 'Tenure A (Years)' : 'Duration (Years)',
                          _yearsA.toDouble(),
                          1,
                          30,
                          (v) => setState(() => _yearsA = v.round()),
                          labelFmt: '$_yearsA yrs',
                        ),
                        if (_mode == 2)
                          _slider(
                            'Tenure B (Years)',
                            _yearsB.toDouble(),
                            1,
                            30,
                            (v) => setState(() => _yearsB = v.round()),
                            labelFmt: '$_yearsB yrs',
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SummaryHighlightCard(
                  primaryTitle: 'Comparison Insight',
                  primaryValue: diffSummary,
                  metrics: [
                    (titleA, '${_money(valA, compact: true)} ($detailA)', cs.primary),
                    (titleB, '${_money(valB, compact: true)} ($detailB)', Colors.teal),
                  ],
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ComparisonBarPair(
                      labelA: titleA,
                      valueA: valA,
                      formattedA: _money(valA),
                      colorA: cs.primary,
                      labelB: titleB,
                      valueB: valB,
                      formattedB: _money(valB),
                      colorB: Colors.teal,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SmartBannerAdWidget(isPremium: widget.settings.isPremium),
        ],
      ),
    );
  }

  Widget _slider(
    String label,
    double val,
    double min,
    double max,
    ValueChanged<double> onChanged, {
    required String labelFmt,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(labelFmt, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        Slider(
          value: val.clamp(min, max),
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
