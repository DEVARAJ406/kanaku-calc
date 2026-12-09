import 'package:flutter/material.dart';
import '../../core/utilities/formatters.dart';
import '../../core/widgets/calculator_shell.dart';
import '../../core/widgets/charts.dart';
import '../../localization/app_localizations.dart';
import '../../models/app_models.dart';
import '../../services/calculation_engine/calculation_engine.dart';
import '../../services/currency_service/currency_service.dart';

// 1. Age & Date Difference Calculator
class AgeDateScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const AgeDateScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<AgeDateScreen> createState() => _AgeDateScreenState();
}

class _AgeDateScreenState extends State<AgeDateScreen> {
  final _engine = CalculationEngine.instance.taxEveryday;
  DateTime _birthDate = DateTime(1998, 6, 15);
  DateTime _targetDate = DateTime.now();

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    AgeDifferenceResult? res;
    try {
      res = _engine.calculateAgeOrDateDiff(
        startDate: _birthDate,
        endDate: _targetDate,
      );
    } catch (_) {}

    return FinancialCalculatorShell(
      calcId: 'age',
      title: loc.t('calc_age'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.cake_outlined),
                  title: const Text('Start / Birth Date'),
                  subtitle: Text(_fmtDate(_birthDate),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  trailing: const Icon(Icons.edit_calendar),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _birthDate,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100),
                    );
                    if (d != null) setState(() => _birthDate = d);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.event_available),
                  title: const Text('End / Target Date'),
                  subtitle: Text(_fmtDate(_targetDate),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  trailing: const Icon(Icons.edit_calendar),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _targetDate,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100),
                    );
                    if (d != null) setState(() => _targetDate = d);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (res != null)
            SummaryHighlightCard(
              primaryTitle: 'Exact Age / Duration',
              primaryValue:
                  '${res.years} yrs, ${res.months} mos, ${res.days} days',
              metrics: [
                ('Total Days', '${res.totalDays}', Colors.purple),
                ('Total Weeks', '${res.totalWeeks}', null),
                ('Next Birthday In', '${res.daysUntilNextBirthday} days', Colors.teal),
              ],
            )
          else
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('End date must be on or after start date.',
                    style: TextStyle(color: Colors.redAccent)),
              ),
            ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'Computes exact calendar years, months, and days between two dates, accounting for leap years and varying month lengths.',
        whyUseIt: 'Handy for age verification, tenure tracking, maturity dates, and countdowns.',
        formula: 'Calendar Difference accounting for 28/29/30/31-day months',
        variables: [],
        realWorldExample: 'From Jan 1, 2000 to Dec 9, 2026 is 26 years, 11 months, and 8 days.',
        commonMistakes: ['Dividing total days by 365 without considering leap years.'],
      ),
      visualizeTab: res == null
          ? const Center(child: Text('Select valid dates'))
          : Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ComparisonBarPair(
                  labelA: 'Total Weeks',
                  valueA: res.totalWeeks.toDouble(),
                  formattedA: '${res.totalWeeks} weeks',
                  colorA: Colors.purple,
                  labelB: 'Days Until Next Birthday',
                  valueB: res.daysUntilNextBirthday.toDouble(),
                  formattedB: '${res.daysUntilNextBirthday} days',
                  colorB: Colors.teal,
                ),
              ),
            ),
    );
  }
}

// 2. Unit Converter
class UnitConverterScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const UnitConverterScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  final _engine = CalculationEngine.instance.taxEveryday;
  String _category = 'Length';
  String _fromUnit = 'Meter (m)';
  String _toUnit = 'Foot (ft)';
  final _valCtrl = TextEditingController(text: '10');

  List<String> _unitsFor(String cat) {
    if (cat == 'Temperature') {
      return const ['Celsius (°C)', 'Fahrenheit (°F)', 'Kelvin (K)'];
    }
    return TaxEverydayEngine.unitFactors[cat]!.keys.toList();
  }

  @override
  void dispose() {
    _valCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final units = _unitsFor(_category);
    final input = double.tryParse(_valCtrl.text) ?? 0;
    final output = _engine.convertUnit(
      category: _category,
      fromUnit: _fromUnit,
      toUnit: _toUnit,
      value: input,
    );

    return FinancialCalculatorShell(
      calcId: 'unit',
      title: loc.t('calc_unit'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['Length', 'Weight', 'Temperature', 'Area', 'Volume']
                  .map((c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(c),
                          selected: _category == c,
                          onSelected: (_) {
                            final u = _unitsFor(c);
                            setState(() {
                              _category = c;
                              _fromUnit = u.first;
                              _toUnit = u.length > 1 ? u[1] : u.first;
                            });
                          },
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _valCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true, signed: true),
                    decoration: const InputDecoration(labelText: 'Value to Convert'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _fromUnit,
                    decoration: const InputDecoration(labelText: 'From Unit'),
                    items: units
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _fromUnit = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  IconButton.filledTonal(
                    onPressed: () {
                      setState(() {
                        final tmp = _fromUnit;
                        _fromUnit = _toUnit;
                        _toUnit = tmp;
                      });
                    },
                    icon: const Icon(Icons.swap_vert_rounded),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _toUnit,
                    decoration: const InputDecoration(labelText: 'To Unit'),
                    items: units
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _toUnit = v);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SummaryHighlightCard(
            primaryTitle: 'Converted Result',
            primaryValue:
                '${AppFormatters.formatDisplayResult(output)} $_toUnit',
            metrics: [
              ('Input', '${_valCtrl.text} $_fromUnit', null),
            ],
          ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'Converts everyday measurement units across Length, Weight, Temperature, Area (including Indian Cent/Acre), and Volume.',
        whyUseIt: 'Useful for construction, land measurement, cooking, travel, and school math.',
        formula: 'Output = Input × (FromFactor / ToFactor)',
        variables: [],
        realWorldExample: '10 meters = 32.8084 feet; 100°C = 212°F.',
        commonMistakes: ['Mixing up US gallons with liters or square feet with square meters.'],
      ),
      visualizeTab: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ComparisonBarPair(
            labelA: _fromUnit,
            valueA: input.abs(),
            formattedA: AppFormatters.formatDisplayResult(input),
            colorA: Colors.deepPurple,
            labelB: _toUnit,
            valueB: output.abs(),
            formattedB: AppFormatters.formatDisplayResult(output),
            colorB: Colors.teal,
          ),
        ),
      ),
    );
  }
}

// 3. Currency Converter
class CurrencyConverterScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const CurrencyConverterScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<CurrencyConverterScreen> createState() =>
      _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState extends State<CurrencyConverterScreen> {
  final _service = CurrencyService.instance;
  final _amtCtrl = TextEditingController(text: '1000');
  String _from = 'USD';
  String _to = 'INR';
  bool _loading = false;

  @override
  void dispose() {
    _amtCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final amt = double.tryParse(_amtCtrl.text) ?? 0;
    final converted = _service.convert(amount: amt, from: _from, to: _to);
    final state = _service.current;
    final codes = CurrencyService.defaultRatesFromUsd.keys.toList();

    return FinancialCalculatorShell(
      calcId: 'currency',
      title: loc.t('calc_currency'),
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
                    controller: _amtCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Amount'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _from,
                          decoration: const InputDecoration(labelText: 'From'),
                          items: codes
                              .map((c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _from = v);
                          },
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            final tmp = _from;
                            _from = _to;
                            _to = tmp;
                          });
                        },
                        icon: const Icon(Icons.swap_horiz_rounded),
                      ),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _to,
                          decoration: const InputDecoration(labelText: 'To'),
                          items: codes
                              .map((c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _to = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          state.isLive
                              ? 'Live rates updated ${state.lastUpdated.hour.toString().padLeft(2, '0')}:${state.lastUpdated.minute.toString().padLeft(2, '0')}'
                              : 'Using offline reference rates (rates may be delayed)',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _loading
                            ? null
                            : () async {
                                setState(() => _loading = true);
                                await _service.refreshLiveRates();
                                if (mounted) setState(() => _loading = false);
                              },
                        icon: _loading
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.sync),
                        label: const Text('Update'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SummaryHighlightCard(
            primaryTitle: 'Converted Value',
            primaryValue:
                '${AppFormatters.formatNumber(converted, indianFormat: widget.settings.indianNumberFormat, decimals: 2)} $_to',
            metrics: [
              (
                '1 $_from =',
                '${_service.convert(amount: 1, from: _from, to: _to).toStringAsFixed(4)} $_to',
                Colors.deepPurple
              ),
            ],
          ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'Converts major currencies offline using reference rates, with optional live exchange rate sync when internet is available.',
        whyUseIt: 'Useful for international remittances, SaaS pricing, travel, and AdMob earnings conversion.',
        formula: 'Converted = (Amount / Rate_from_USD) × Rate_to_USD',
        variables: [],
        realWorldExample: 'USD 1,000 converted to INR at ~85.20 equals ₹85,200.',
        commonMistakes: ['Forgetting bank FX markups and card conversion fees (2–3.5%).'],
      ),
      visualizeTab: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: codes.map((c) {
              final val = _service.convert(amount: amt, from: _from, to: c);
              return ListTile(
                dense: true,
                title: Text(CurrencyService.currencyNames[c] ?? c),
                trailing: Text(
                  '${val.toStringAsFixed(2)} $c',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// 4. BMI Calculator
class BmiCalculatorScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const BmiCalculatorScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<BmiCalculatorScreen> createState() => _BmiCalculatorScreenState();
}

class _BmiCalculatorScreenState extends State<BmiCalculatorScreen> {
  final _engine = CalculationEngine.instance.taxEveryday;
  double _weight = 70;
  double _height = 172;
  late final _wCtrl = TextEditingController(text: '70');
  late final _hCtrl = TextEditingController(text: '172');

  @override
  void dispose() {
    _wCtrl.dispose();
    _hCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final res = _engine.calculateBmi(
      weightKg: _weight <= 0 ? 1 : _weight,
      heightCm: _height <= 0 ? 1 : _height,
    );
    final categoryLabel = switch (res.categoryKey) {
      'underweight' => 'Underweight (<18.5)',
      'normal' => 'Normal / Healthy (18.5–24.9)',
      'overweight' => 'Overweight (25.0–29.9)',
      _ => 'Obese (≥30.0)',
    };
    final catColor = switch (res.categoryKey) {
      'underweight' => Colors.amber,
      'normal' => Colors.green,
      'overweight' => Colors.orange,
      _ => Colors.redAccent,
    };

    return FinancialCalculatorShell(
      calcId: 'bmi',
      title: loc.t('calc_bmi'),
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
                    label: 'Weight (kg)',
                    controller: _wCtrl,
                    value: _weight,
                    min: 20,
                    max: 180,
                    suffix: 'kg',
                    onChanged: (v) => setState(() => _weight = v),
                  ),
                  SliderNumberField(
                    label: 'Height (cm)',
                    controller: _hCtrl,
                    value: _height,
                    min: 100,
                    max: 220,
                    suffix: 'cm',
                    onChanged: (v) => setState(() => _height = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SummaryHighlightCard(
            primaryTitle: 'Body Mass Index (BMI)',
            primaryValue: res.bmi.toStringAsFixed(1),
            metrics: [
              ('Category', categoryLabel, catColor),
              (
                'Healthy Range',
                '${res.minHealthyWeightKg.toStringAsFixed(1)} – ${res.maxHealthyWeightKg.toStringAsFixed(1)} kg',
                Colors.teal
              ),
            ],
          ),
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'Body Mass Index (BMI) is a quick screening indicator comparing weight against height squared.',
        whyUseIt: 'Helps track general weight trends alongside diet and exercise.',
        formula: 'BMI = Weight (kg) / (Height (m))²',
        variables: [],
        realWorldExample: '70 kg at 175 cm (1.75 m) = 70 / 3.0625 = 22.9 (Normal).',
        commonMistakes: ['Relying on BMI alone for athletic or muscular body types.'],
      ),
      visualizeTab: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ComparisonBarPair(
            labelA: 'Your Weight',
            valueA: _weight,
            formattedA: '${_weight.toStringAsFixed(1)} kg',
            colorA: catColor,
            labelB: 'Ideal Upper Limit',
            valueB: res.maxHealthyWeightKg,
            formattedB: '${res.maxHealthyWeightKg.toStringAsFixed(1)} kg',
            colorB: Colors.green,
          ),
        ),
      ),
    );
  }
}

// 5. Fuel Cost & Tip / Bill Split Calculator
class FuelTipCalculatorScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const FuelTipCalculatorScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<FuelTipCalculatorScreen> createState() =>
      _FuelTipCalculatorScreenState();
}

class _FuelTipCalculatorScreenState extends State<FuelTipCalculatorScreen> {
  final _engine = CalculationEngine.instance.taxEveryday;
  bool _isBillSplit = false;

  // Fuel fields
  final _distCtrl = TextEditingController(text: '250');
  final _milCtrl = TextEditingController(text: '18');
  final _priceCtrl = TextEditingController(text: '102');

  // Bill split fields
  final _billCtrl = TextEditingController(text: '2400');
  final _tipCtrl = TextEditingController(text: '10');
  final _peopleCtrl = TextEditingController(text: '4');

  String _money(double v) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: 2,
      );

  @override
  void dispose() {
    _distCtrl.dispose();
    _milCtrl.dispose();
    _priceCtrl.dispose();
    _billCtrl.dispose();
    _tipCtrl.dispose();
    _peopleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final fuelRes = _engine.calculateFuelCost(
      distanceKm: (double.tryParse(_distCtrl.text) ?? 0).clamp(0, 100000),
      mileageKmPerLiter:
          (double.tryParse(_milCtrl.text) ?? 15).clamp(0.1, 200),
      fuelPricePerLiter: (double.tryParse(_priceCtrl.text) ?? 0).clamp(0, 1000),
    );
    final billRes = _engine.calculateTipSplit(
      billAmount: (double.tryParse(_billCtrl.text) ?? 0).clamp(0, 10000000),
      tipPercent: (double.tryParse(_tipCtrl.text) ?? 0).clamp(0, 100),
      people: (int.tryParse(_peopleCtrl.text) ?? 1).clamp(1, 500),
    );

    return FinancialCalculatorShell(
      calcId: 'fuel_tip',
      title: loc.t('calc_fuel_tip'),
      isFavorite: widget.isFavorite,
      onToggleFavorite: widget.onToggleFavorite,
      settings: widget.settings,
      calculateTab: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Fuel Trip Cost')),
              ButtonSegment(value: true, label: Text('Tip & Split Bill')),
            ],
            selected: {_isBillSplit},
            onSelectionChanged: (v) => setState(() => _isBillSplit = v.first),
          ),
          const SizedBox(height: 14),
          if (!_isBillSplit) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _distCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Trip Distance (km)'),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _milCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Vehicle Mileage (km/L)'),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Fuel Price / Liter'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SummaryHighlightCard(
              primaryTitle: 'Total Fuel Trip Cost',
              primaryValue: _money(fuelRes.totalCost),
              metrics: [
                (
                  'Fuel Needed',
                  '${fuelRes.fuelNeededLiters.toStringAsFixed(2)} L',
                  Colors.purple
                ),
                ('Cost per km', _money(fuelRes.costPerKm), Colors.teal),
              ],
            ),
          ] else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _billCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Bill Amount'),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _tipCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Tip (%)'),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _peopleCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Number of People'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SummaryHighlightCard(
              primaryTitle: 'Per Person Share',
              primaryValue: _money(billRes.perPersonAmount),
              metrics: [
                ('Tip Amount', _money(billRes.tipAmount), Colors.purple),
                ('Total Bill', _money(billRes.totalBill), Colors.teal),
              ],
            ),
          ],
        ],
      ),
      learnContent: const LearnGuideContent(
        whatIsIt:
            'Everyday utility calculators for road-trip fuel budgeting and group restaurant bill splitting.',
        whyUseIt: 'Quickly estimate travel expenses or split group dinners fairly.',
        formula:
            'Fuel Cost = (Distance / Mileage) × Fuel Price\nPer Person = Bill × (1 + Tip/100) / People',
        variables: [],
        realWorldExample:
            '250 km at 18 km/L and ₹102/L requires 13.89 L costing ₹1,416.67.',
        commonMistakes: ['Using highway mileage estimates for heavy city traffic.'],
      ),
      visualizeTab: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _isBillSplit
              ? ComparisonBarPair(
                  labelA: 'Per Person',
                  valueA: billRes.perPersonAmount,
                  formattedA: _money(billRes.perPersonAmount),
                  colorA: Colors.purple,
                  labelB: 'Total Bill',
                  valueB: billRes.totalBill,
                  formattedB: _money(billRes.totalBill),
                  colorB: Colors.teal,
                )
              : ComparisonBarPair(
                  labelA: 'Fuel Needed (L)',
                  valueA: fuelRes.fuelNeededLiters,
                  formattedA: '${fuelRes.fuelNeededLiters.toStringAsFixed(2)} L',
                  colorA: Colors.purple,
                  labelB: 'Total Cost',
                  valueB: fuelRes.totalCost,
                  formattedB: _money(fuelRes.totalCost),
                  colorB: Colors.teal,
                ),
        ),
      ),
    );
  }
}
