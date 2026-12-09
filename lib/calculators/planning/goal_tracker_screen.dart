import 'package:flutter/material.dart';
import '../../core/utilities/formatters.dart';
import '../../data/database/db_helper.dart';
import '../../localization/app_localizations.dart';
import '../../models/app_models.dart';
import '../../services/calculation_engine/calculation_engine.dart';

class GoalTrackerScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const GoalTrackerScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<GoalTrackerScreen> createState() => _GoalTrackerScreenState();
}

class _GoalTrackerScreenState extends State<GoalTrackerScreen> {
  final _inv = CalculationEngine.instance.investment;
  List<FinancialGoal> _goals = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final goals = await DbHelper.instance.getGoals();
    if (mounted) {
      setState(() {
        _goals = goals;
        _loading = false;
      });
    }
  }

  String _money(double v, {bool compact = false}) => AppFormatters.formatMoney(
        v,
        currencyCode: widget.settings.currencyCode,
        indianFormat: widget.settings.indianNumberFormat,
        decimals: widget.settings.decimalPrecision,
        compact: compact,
      );

  Future<void> _addGoalDialog() async {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '1000000');
    final savedCtrl = TextEditingController(text: '150000');
    final yrsCtrl = TextEditingController(text: '5');
    final retCtrl = TextEditingController(text: '10');
    String cat = 'House';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('New Financial Goal'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Goal Name (e.g., Home Down Payment)'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: cat,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: ['House', 'Education', 'Emergency Fund', 'Retirement', 'Car', 'Other']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDlg(() => cat = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Target Amount'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: savedCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Saved So Far'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: yrsCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Years'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: retCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Est. Return %'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final t = double.tryParse(targetCtrl.text) ?? 0;
                final s = double.tryParse(savedCtrl.text) ?? 0;
                final y = int.tryParse(yrsCtrl.text) ?? 5;
                final r = double.tryParse(retCtrl.text) ?? 10;
                if (titleCtrl.text.trim().isEmpty || t <= 0) return;

                await DbHelper.instance.insertGoal(
                  FinancialGoal(
                    title: titleCtrl.text.trim(),
                    category: cat,
                    targetAmount: t,
                    savedAmount: s,
                    targetYears: y.clamp(1, 50),
                    expectedReturnPercent: r.clamp(0, 30),
                    createdAt: DateTime.now().toIso8601String(),
                  ),
                );
                if (ctx.mounted) Navigator.pop(ctx);
                await _load();
              },
              child: const Text('Save Goal'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateSavedDialog(FinancialGoal goal) async {
    final ctrl =
        TextEditingController(text: goal.savedAmount.round().toString());
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Update "${goal.title}"'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Current Saved Amount'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final v = double.tryParse(ctrl.text);
              if (v != null && v >= 0 && goal.id != null) {
                await DbHelper.instance.updateGoalSavedAmount(goal.id!, v);
                if (ctx.mounted) Navigator.pop(ctx);
                await _load();
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final totalTarget =
        _goals.fold<double>(0, (s, g) => s + g.targetAmount);
    final totalSaved = _goals.fold<double>(0, (s, g) => s + g.savedAmount);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('goal_tracker')),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addGoalDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Goal'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                if (_goals.isNotEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Overall Goal Progress',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text(
                            '${_money(totalSaved, compact: true)} / ${_money(totalTarget, compact: true)}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: cs.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: totalTarget <= 0
                                  ? 0
                                  : (totalSaved / totalTarget).clamp(0, 1),
                              minHeight: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                if (_goals.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(Icons.flag_outlined, size: 48, color: Colors.grey),
                          SizedBox(height: 12),
                          Text(
                            'No financial goals yet',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Tap "Add Goal" to create targets for Home, Education, Emergency Fund, or Retirement.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ..._goals.map((g) {
                    final remaining =
                        (g.targetAmount - g.savedAmount).clamp(0.0, double.infinity);
                    final reqSip = remaining <= 0
                        ? 0.0
                        : _inv
                            .calculateGoalPlanner(
                              targetAmount: remaining,
                              annualReturnPercent: g.expectedReturnPercent,
                              years: g.targetYears,
                            )
                            .requiredMonthlySip;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(g.title,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 16)),
                                      Text(
                                        '${g.category} • ${g.targetYears} yrs • ${g.expectedReturnPercent}% est. return',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => _updateSavedDialog(g),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () async {
                                    if (g.id != null) {
                                      await DbHelper.instance.deleteGoal(g.id!);
                                      await _load();
                                    }
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            LinearProgressIndicator(
                              value: g.progress,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${_money(g.savedAmount)} of ${_money(g.targetAmount)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  '${(g.progress * 100).toStringAsFixed(1)}%',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: cs.primary),
                                ),
                              ],
                            ),
                            if (remaining > 0) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Suggested Monthly SIP for remaining: ${_money(reqSip)}/mo',
                                style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.teal.shade600,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}
