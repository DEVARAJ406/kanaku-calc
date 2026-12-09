import 'package:flutter/material.dart';
import '../../core/utilities/formatters.dart';
import '../../core/widgets/calculator_shell.dart';
import '../../core/widgets/charts.dart';
import '../../data/database/db_helper.dart';
import '../../localization/app_localizations.dart';
import '../../models/app_models.dart';
import '../../services/calculation_engine/calculation_engine.dart';
import '../../services/pdf_service/pdf_report_service.dart';

class PercentageCalculatorScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const PercentageCalculatorScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<PercentageCalculatorScreen> createState() =>
      _PercentageCalculatorScreenState();
}

class _PercentageCalculatorScreenState
    extends State<PercentageCalculatorScreen> {
  final _engine = CalculationEngine.instance.taxEveryday;
  final _xCtrl = TextEditingController(text: '18');
  final _yCtrl = TextEditingController(text: '2500');
  int _mode = 0; // 0: X% of Y, 1: X is what % of Y, 2: % change from X to Y

  double get _x => double.tryParse(_xCtrl.text) ?? 0;
  double get _y => double.tryParse(_yCtrl.text) ?? 0;

  double? get _result {
    try {
      return _engine.calculatePercentage(x: _x, y: _y, mode: _mode);
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _xCtrl.dispose();
    _yCtrl.dispose();
    super.dispose();
  }

  String _modeLabel(int m) {
    return switch (m) {
      0 => 'What is X% of Y?',
      1 => 'X is what % of Y?',
      _ => '% Change (X to Y)',
    };
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final res = _result;
    final cs = Theme.of(context).colorScheme;

    return FinancialCalculatorShell(
      calcId: 'percentage',
      title: loc.t('calc_percentage'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      onSaveHistory: res == null
          ? null
          : () async {
              await DbHelper.instance.insertHistory(
                CalculationHistoryItem(
                  calcId: 'percentage',
                  title: loc.t('calc_percentage'),
                  category: 'basic',
                  inputSummary: '${_modeLabel(_mode)}: X=$_x, Y=$_y',
                  resultSummary: AppFormatters.formatNumber(res,
                      indianFormat: widget.settings.indianNumberFormat,
                      decimals: 2),
                  primaryValue: res,
                  createdAt: DateTime.now().toIso8601String(),
                ),
              );
            },
      buildReportData: () {
        if (res == null) return null;
        return PdfReportData(
          title: 'Percentage Calculation',
          subtitle: _modeLabel(_mode),
          inputs: [('X', '$_x'), ('Y', '$_y')],
          results: [
            (
              'Result',
              _mode == 0
                  ? AppFormatters.formatNumber(res, decimals: 2)
                  : '${res.toStringAsFixed(2)}%'
            ),
          ],
          formulaText: _mode == 0
              ? 'Result = Y × (X / 100)'
              : _mode == 1
                  ? 'Percentage = (X / Y) × 100'
                  : 'Change % = ((Y - X) / X) × 100',
          explanation:
              'Percentage expresses a ratio out of 100. Useful for discounts, tax rates, exam marks, and growth tracking.',
        );
      },
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('X% of Y')),
              ButtonSegment(value: 1, label: Text('X / Y %')),
              ButtonSegment(value: 2, label: Text('% Change')),
            ],
            selected: {_mode},
            onSelectionChanged: (v) => setState(() => _mode = v.first),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _xCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: _mode == 0
                          ? 'Percentage (X %)'
                          : _mode == 1
                              ? 'Part Value (X)'
                              : 'Initial Value (X)',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _yCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: _mode == 0
                          ? 'Total Value (Y)'
                          : _mode == 1
                              ? 'Total Base Value (Y)'
                              : 'New Value (Y)',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _xCtrl.text = '18';
                          _yCtrl.text = '2500';
                        });
                      },
                      icon: const Icon(Icons.refresh),
                      label: Text(loc.t('reset')),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (res != null)
            SummaryHighlightCard(
              primaryTitle: _modeLabel(_mode),
              primaryValue: _mode == 0
                  ? AppFormatters.formatNumber(res,
                      indianFormat: widget.settings.indianNumberFormat,
                      decimals: 2)
                  : '${res.toStringAsFixed(2)}%',
              metrics: [
                if (_mode == 0) ...[
                  (
                    'Y + X%',
                    AppFormatters.formatNumber(_y + res,
                        indianFormat: widget.settings.indianNumberFormat,
                        decimals: 2),
                    Colors.green,
                  ),
                  (
                    'Y - X%',
                    AppFormatters.formatNumber(_y - res,
                        indianFormat: widget.settings.indianNumberFormat,
                        decimals: 2),
                    Colors.redAccent,
                  ),
                ] else if (_mode == 2) ...[
                  (
                    'Absolute Difference',
                    AppFormatters.formatNumber(_y - _x,
                        indianFormat: widget.settings.indianNumberFormat,
                        decimals: 2),
                    res >= 0 ? Colors.green : Colors.redAccent,
                  ),
                ],
              ],
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Enter valid non-zero base values to calculate.',
                  style: TextStyle(color: cs.error),
                ),
              ),
            ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'A Percentage Calculator helps you compute percentages, find what percent one number is of another, and measure percentage growth or decline.',
        whyUseIt:
            'Used daily for shopping discounts, exam scores, salary hikes, investment returns, GST/tax splits, and price inflation.',
        formula: 'X% of Y = Y × (X / 100)\n% Change = ((New - Old) / Old) × 100',
        variables: [
          ('X', 'Percentage rate or starting/part value depending on mode.'),
          ('Y', 'Total base value or final value.'),
        ],
        realWorldExample:
            'If a product costs ₹2,500 and has an 18% GST/discount, 18% of 2,500 = 2,500 × 18 / 100 = ₹450.',
        commonMistakes: [
          'A 20% increase followed by a 20% decrease does NOT return to the original value (100 -> 120 -> 96).',
          'Dividing by the new value instead of the original value when computing % change.',
        ],
      ),
      visualizeTab: res == null
          ? const Center(child: Text('Enter valid inputs to visualize'))
          : Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ComparisonBarPair(
                  labelA: 'Input X ($_x)',
                  valueA: _x.abs(),
                  formattedA: _x.toStringAsFixed(2),
                  colorA: cs.primary,
                  labelB: _mode == 0 ? 'Calculated Result' : 'Input Y ($_y)',
                  valueB: (_mode == 0 ? res : _y).abs(),
                  formattedB: (_mode == 0 ? res : _y).toStringAsFixed(2),
                  colorB: cs.secondary,
                ),
              ),
            ),
    );
  }
}
