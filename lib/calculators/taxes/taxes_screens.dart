import 'package:flutter/material.dart';
import '../../core/utilities/formatters.dart';
import '../../core/widgets/calculator_shell.dart';
import '../../core/widgets/charts.dart';
import '../../data/database/db_helper.dart';
import '../../localization/app_localizations.dart';
import '../../models/app_models.dart';
import '../../services/calculation_engine/calculation_engine.dart';
import '../../services/pdf_service/pdf_report_service.dart';

// 1. GST Calculator
class GstCalculatorScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const GstCalculatorScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<GstCalculatorScreen> createState() => _GstCalculatorScreenState();
}

class _GstCalculatorScreenState extends State<GstCalculatorScreen> {
  final _engine = CalculationEngine.instance.taxEveryday;
  final _amtCtrl = TextEditingController(text: '100000');
  double _gstRate = 18;
  bool _isInclusive = false; // false = Add GST (Exclusive), true = Remove GST

  double get _amount => double.tryParse(_amtCtrl.text) ?? 0;

  String _money(double v) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: 2,
      );

  GstResult? get _result {
    try {
      return _engine.calculateGst(
        amount: _amount,
        gstRatePercent: _gstRate,
        isInclusive: _isInclusive,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _amtCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final res = _result;
    final cs = Theme.of(context).colorScheme;

    return FinancialCalculatorShell(
      calcId: 'gst',
      title: loc.t('calc_gst'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      onSaveHistory: res == null
          ? null
          : () async {
              await DbHelper.instance.insertHistory(
                CalculationHistoryItem(
                  calcId: 'gst',
                  title: loc.t('calc_gst'),
                  category: 'taxes',
                  inputSummary:
                      '${_money(_amount)} @ $_gstRate% (${_isInclusive ? 'Inclusive' : 'Exclusive'})',
                  resultSummary:
                      'GST: ${_money(res.gstAmount)} | Total: ${_money(res.totalOrGrossAmount)}',
                  primaryValue: res.originalOrNetAmount,
                  secondaryValue: res.totalOrGrossAmount,
                  createdAt: DateTime.now().toIso8601String(),
                ),
              );
            },
      buildReportData: () {
        if (res == null) return null;
        return PdfReportData(
          title: 'GST Tax Breakdown',
          subtitle:
              '${_isInclusive ? 'GST Inclusive (Remove GST)' : 'GST Exclusive (Add GST)'} @ $_gstRate%',
          inputs: [
            ('Entered Amount', _money(_amount)),
            ('GST Slab', '$_gstRate%'),
          ],
          results: [
            ('Net Amount (Pre-Tax)', _money(res.originalOrNetAmount)),
            ('Total GST / IGST', _money(res.igstAmount)),
            ('CGST (${(_gstRate / 2).toStringAsFixed(1)}%)', _money(res.cgstAmount)),
            ('SGST (${(_gstRate / 2).toStringAsFixed(1)}%)', _money(res.sgstAmount)),
            ('Gross Total Amount', _money(res.totalOrGrossAmount)),
          ],
          formulaText: _isInclusive
              ? 'Net = Gross / (1 + Rate/100)'
              : 'GST = Net × Rate/100 | Total = Net + GST',
          explanation:
              'Goods & Services Tax splits equally into CGST + SGST for intra-state supply, or IGST for inter-state supply.',
        );
      },
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Add GST (Exclusive)')),
              ButtonSegment(value: true, label: Text('Remove GST (Inclusive)')),
            ],
            selected: {_isInclusive},
            onSelectionChanged: (v) => setState(() => _isInclusive = v.first),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _amtCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: _isInclusive
                          ? 'Total Amount (Including GST)'
                          : 'Initial Net Amount (Before GST)',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  const Text('GST Slab Rate',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [0.0, 3.0, 5.0, 12.0, 18.0, 28.0].map((rate) {
                      return ChoiceChip(
                        label: Text('${rate.toStringAsFixed(0)}%'),
                        selected: _gstRate == rate,
                        onSelected: (_) => setState(() => _gstRate = rate),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (res != null)
            SummaryHighlightCard(
              primaryTitle:
                  _isInclusive ? 'Net Pre-Tax Amount' : 'Total Gross Amount',
              primaryValue: _isInclusive
                  ? _money(res.originalOrNetAmount)
                  : _money(res.totalOrGrossAmount),
              metrics: [
                ('Net Value', _money(res.originalOrNetAmount), cs.primary),
                ('Total GST / IGST', _money(res.igstAmount), Colors.pink),
                ('CGST (${_gstRate / 2}%)', _money(res.cgstAmount), null),
                ('SGST (${_gstRate / 2}%)', _money(res.sgstAmount), null),
              ],
            ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'The GST Calculator adds Goods & Services Tax to a net price (Exclusive) or extracts the base price and tax component from a MRP/inclusive bill (Inclusive).',
        whyUseIt: 'Essential for invoicing, retail billing, accounting, and checking tax splits.',
        formula:
            'Add GST: Total = Net × (1 + r/100)\nRemove GST: Net = Gross / (1 + r/100)',
        variables: [
          ('CGST', 'Central GST (half of GST rate for intra-state sales)'),
          ('SGST', 'State GST (half of GST rate for intra-state sales)'),
          ('IGST', 'Integrated GST (full GST rate for inter-state sales)'),
        ],
        realWorldExample:
            'On ₹1,00,000 net value at 18% GST: GST is ₹18,000 (CGST ₹9,000 + SGST ₹9,000) and total invoice is ₹1,18,000.',
        commonMistakes: [
          'Subtracting 18% directly from an inclusive bill (1,18,000 − 18% gives 96,760 instead of the true base 1,00,000).',
        ],
      ),
      visualizeTab: res == null
          ? const Center(child: Text('Enter valid amount'))
          : Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: DonutBreakdownChart(
                  primaryLabel: 'Net Amount',
                  primaryValue: res.originalOrNetAmount,
                  primaryColor: cs.primary,
                  secondaryLabel: 'GST Tax',
                  secondaryValue: res.gstAmount,
                  secondaryColor: Colors.pink,
                  centerTitle: _money(res.totalOrGrossAmount),
                  centerSubtitle: 'Gross Total',
                ),
              ),
            ),
    );
  }
}

// 2. India Income Tax Calculator (Old vs New Regime)
class IncomeTaxScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const IncomeTaxScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<IncomeTaxScreen> createState() => _IncomeTaxScreenState();
}

class _IncomeTaxScreenState extends State<IncomeTaxScreen> {
  final _engine = CalculationEngine.instance.taxEveryday;
  TaxFinancialYear _fy = TaxFinancialYear.fy2025_26;
  bool _isSalaried = true;
  double _income = 1400000;
  double _sec80C = 150000;
  double _sec80D = 25000;
  double _otherDed = 0;

  late final _incCtrl = TextEditingController(text: '1400000');
  late final _c80Ctrl = TextEditingController(text: '150000');
  late final _d80Ctrl = TextEditingController(text: '25000');
  late final _othCtrl = TextEditingController(text: '0');

  String _money(double v) => AppFormatters.formatMoney(
        v,
        currencyCode: 'INR',
        indianFormat: true,
        decimals: 0,
      );

  @override
  void dispose() {
    _incCtrl.dispose();
    _c80Ctrl.dispose();
    _d80Ctrl.dispose();
    _othCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final res = _engine.calculateIncomeTax(
      annualIncome: _income,
      section80CDeduction: _sec80C,
      section80DDeduction: _sec80D,
      otherExemptions: _otherDed,
      isSalaried: _isSalaried,
      financialYear: _fy,
    );
    final cs = Theme.of(context).colorScheme;

    return FinancialCalculatorShell(
      calcId: 'income_tax',
      title: loc.t('calc_income_tax'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      onSaveHistory: () async {
        await DbHelper.instance.insertHistory(
          CalculationHistoryItem(
            calcId: 'income_tax',
            title: 'Income Tax (${_fy.label})',
            category: 'taxes',
            inputSummary: 'Income: ${_money(_income)}',
            resultSummary:
                'Best: ${res.recommendedRegime} Regime (Saves ${_money(res.taxSavings)})',
            primaryValue: res.newRegime.totalTax,
            secondaryValue: res.oldRegime.totalTax,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
      },
      buildReportData: () => PdfReportData(
        title: 'Income Tax Comparison (${_fy.label})',
        subtitle: _isSalaried ? 'Salaried Individual' : 'Non-Salaried',
        inputs: [
          ('Gross Annual Income', _money(_income)),
          ('80C / 80D / Other (Old)',
              '${_money(_sec80C)} / ${_money(_sec80D)} / ${_money(_otherDed)}'),
        ],
        results: [
          ('New Regime Tax', _money(res.newRegime.totalTax)),
          ('Old Regime Tax', _money(res.oldRegime.totalTax)),
          ('Better Regime', '${res.recommendedRegime} (Saves ${_money(res.taxSavings)})'),
        ],
        formulaText:
            'Total Tax = (Slab Tax − Section 87A Rebate) + 4% Health & Education Cess',
        explanation:
            'Compares India\'s New Tax Regime (lower slabs, ₹75k salaried standard deduction, minimal exemptions) vs Old Tax Regime (80C, 80D, HRA exemptions).',
      ),
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<TaxFinancialYear>(
            value: _fy,
            decoration: const InputDecoration(labelText: 'Financial Year'),
            items: TaxFinancialYear.values
                .map((y) => DropdownMenuItem(value: y, child: Text(y.label)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _fy = v);
            },
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            title: const Text('Salaried Employee (Standard Deduction)'),
            value: _isSalaried,
            onChanged: (v) => setState(() => _isSalaried = v),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SliderNumberField(
                    label: 'Gross Annual Income',
                    controller: _incCtrl,
                    value: _income,
                    min: 200000,
                    max: 5000000,
                    onChanged: (v) => setState(() => _income = v),
                  ),
                  SliderNumberField(
                    label: 'Section 80C (Old Regime, max ₹1.5L)',
                    controller: _c80Ctrl,
                    value: _sec80C,
                    min: 0,
                    max: 150000,
                    onChanged: (v) => setState(() => _sec80C = v),
                  ),
                  SliderNumberField(
                    label: 'Section 80D Health Insurance (Old)',
                    controller: _d80Ctrl,
                    value: _sec80D,
                    min: 0,
                    max: 100000,
                    onChanged: (v) => setState(() => _sec80D = v),
                  ),
                  SliderNumberField(
                    label: 'HRA / Home Loan Interest / NPS (Old)',
                    controller: _othCtrl,
                    value: _otherDed,
                    min: 0,
                    max: 500000,
                    onChanged: (v) => setState(() => _otherDed = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SummaryHighlightCard(
            primaryTitle: 'Recommended: ${res.recommendedRegime} Tax Regime',
            primaryValue: 'Saves ${_money(res.taxSavings)}',
            metrics: [
              ('New Regime Tax', _money(res.newRegime.totalTax), Colors.green),
              ('Old Regime Tax', _money(res.oldRegime.totalTax), Colors.orange),
              (
                'New Effective Rate',
                '${res.newRegime.effectiveRatePercent.toStringAsFixed(1)}%',
                cs.primary
              ),
            ],
          ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'Compares your estimated Indian Income Tax liability under the New Tax Regime vs the Old Tax Regime for the selected Financial Year.',
        whyUseIt:
            'Helps decide whether claiming 80C/80D/HRA under the Old Regime saves more than the lower slabs and 87A rebate of the New Regime.',
        formula: 'Tax = (Slab Tax − 87A Rebate) × 1.04 (4% Cess)',
        variables: [
          ('Std Deduction', '₹75,000 in New Regime, ₹50,000 in Old Regime (Salaried)'),
          ('87A Rebate', 'Zero tax up to ₹12L taxable (FY 25-26 New) / ₹7L (FY 24-25 New)'),
        ],
        realWorldExample:
            'Under FY 2025-26 New Regime, a salaried person earning ₹12.75 lakh pays ₹0 tax after the ₹75,000 standard deduction and 87A rebate.',
        commonMistakes: [
          'Assuming surcharge or special capital gains rates are included — this estimates standard slab income tax.',
        ],
      ),
      visualizeTab: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ComparisonBarPair(
            labelA: 'New Regime Total Tax',
            valueA: res.newRegime.totalTax,
            formattedA: _money(res.newRegime.totalTax),
            colorA: Colors.green,
            labelB: 'Old Regime Total Tax',
            valueB: res.oldRegime.totalTax,
            formattedB: _money(res.oldRegime.totalTax),
            colorB: Colors.orange,
          ),
        ),
      ),
    );
  }
}

// 3. Discount & Profit Margin Calculator
class DiscountProfitScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const DiscountProfitScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<DiscountProfitScreen> createState() => _DiscountProfitScreenState();
}

class _DiscountProfitScreenState extends State<DiscountProfitScreen> {
  final _engine = CalculationEngine.instance.taxEveryday;
  final _mrpCtrl = TextEditingController(text: '2000');
  final _discCtrl = TextEditingController(text: '20');
  final _costCtrl = TextEditingController(text: '1200');

  String _money(double v) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: 2,
      );

  @override
  void dispose() {
    _mrpCtrl.dispose();
    _discCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final mrp = double.tryParse(_mrpCtrl.text) ?? 0;
    final disc = (double.tryParse(_discCtrl.text) ?? 0).clamp(0.0, 100.0);
    final cost = double.tryParse(_costCtrl.text) ?? 0;
    final res = _engine.calculateDiscountAndProfit(
      originalOrSellingPrice: mrp,
      discountPercent: disc,
      costPrice: cost,
    );
    final cs = Theme.of(context).colorScheme;

    return FinancialCalculatorShell(
      calcId: 'discount',
      title: loc.t('calc_discount'),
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
                    controller: _mrpCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Marked / Selling Price'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _discCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Discount (%)'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _costCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                        labelText: 'Cost Price (optional, for Profit/Margin)'),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SummaryHighlightCard(
            primaryTitle: 'Final Selling Price',
            primaryValue: _money(res.finalPrice),
            metrics: [
              ('You Save (Discount)', _money(res.discountAmount), cs.primary),
              (
                'Net Profit / Loss',
                _money(res.profitOrLoss),
                res.profitOrLoss >= 0 ? Colors.green : Colors.redAccent
              ),
              ('Profit Margin', '${res.marginPercent.toStringAsFixed(1)}%', Colors.teal),
              ('Markup', '${res.markupPercent.toStringAsFixed(1)}%', null),
            ],
          ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'Computes discounted selling price, savings, business profit/loss, margin %, and markup %.',
        whyUseIt: 'Useful both for shoppers checking sale discounts and sellers pricing products.',
        formula:
            'Final Price = MRP × (1 − Discount/100)\nMargin % = (Profit / Final Price) × 100',
        variables: [
          ('Margin', 'Profit as a % of selling price'),
          ('Markup', 'Profit as a % of cost price'),
        ],
        realWorldExample:
            'MRP ₹2,000 with 20% discount = ₹1,600 selling price. On ₹1,200 cost, profit is ₹400 (25% margin, 33.3% markup).',
        commonMistakes: ['Confusing profit margin (on selling price) with markup (on cost).'],
      ),
      visualizeTab: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ComparisonBarPair(
            labelA: 'Cost Price',
            valueA: cost,
            formattedA: _money(cost),
            colorA: cs.primary,
            labelB: 'Final Selling Price',
            valueB: res.finalPrice,
            formattedB: _money(res.finalPrice),
            colorB: Colors.green,
          ),
        ),
      ),
    );
  }
}
