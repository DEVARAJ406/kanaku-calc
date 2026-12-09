import 'package:flutter/material.dart';
import '../core/constants/calculator_catalog.dart';
import '../core/utilities/formatters.dart';
import '../data/database/db_helper.dart';
import '../localization/app_localizations.dart';
import '../models/app_models.dart';

class HomeScreen extends StatefulWidget {
  final AppSettingsState settings;
  final Set<String> favoriteIds;
  final int refreshTick;
  final ValueChanged<String> onOpenCalculator;
  final ValueChanged<String> onOpenCategory;
  final VoidCallback onOpenLearnTab;

  const HomeScreen({
    super.key,
    required this.settings,
    required this.favoriteIds,
    required this.refreshTick,
    required this.onOpenCalculator,
    required this.onOpenCategory,
    required this.onOpenLearnTab,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();
  List<CalculationHistoryItem> _recentHistory = [];
  List<FinancialGoal> _goals = [];

  @override
  void initState() {
    super.initState();
    _loadSnapshot();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTick != widget.refreshTick) {
      _loadSnapshot();
    }
  }

  Future<void> _loadSnapshot() async {
    final hist = await DbHelper.instance.getHistory();
    final goals = await DbHelper.instance.getGoals();
    if (mounted) {
      setState(() {
        _recentHistory = hist;
        _goals = goals;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _money(double v, {bool compact = true}) => AppFormatters.formatMoney(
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
    final query = _searchCtrl.text.trim().toLowerCase();

    final searchMatches = query.isEmpty
        ? const <CalculatorDefinition>[]
        : CalculatorCatalog.allCalculators.where((c) {
            final title = loc.t(c.titleKey).toLowerCase();
            return title.contains(query) ||
                c.subtitle.toLowerCase().contains(query) ||
                c.id.toLowerCase().contains(query);
          }).toList();

    final popular =
        CalculatorCatalog.allCalculators.where((c) => c.isPopular).toList();

    // Financial Health Snapshot computed strictly from user-saved entries
    double plannedInvestments = 0;
    double projectedWealth = 0;
    double loanCommitments = 0;
    double monthlyEmis = 0;

    for (final h in _recentHistory) {
      if (h.category == 'investment' || h.category == 'interest') {
        plannedInvestments += h.primaryValue ?? 0;
        projectedWealth += h.secondaryValue ?? 0;
      } else if (h.category == 'loans') {
        monthlyEmis += h.primaryValue ?? 0;
        loanCommitments += h.secondaryValue ?? 0;
      }
    }
    final goalSaved = _goals.fold<double>(0, (s, g) => s + g.savedAmount);
    plannedInvestments += goalSaved;

    final langOption = AppLocalizations.supportedLanguages.firstWhere(
      (l) => l.code == widget.settings.languageCode,
      orElse: () => AppLocalizations.supportedLanguages.first,
    );

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadSnapshot,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              // 1. App Logo & Greeting
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [cs.primary, cs.secondary],
                      ),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.calculate_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${langOption.greeting} 👋',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          loc.t('app_name'),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.translate_rounded, size: 16),
                    label: Text(langOption.nativeName,
                        style: const TextStyle(fontSize: 12)),
                    onPressed: () => widget.onOpenCategory('__settings__'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 2. Search Calculator
              TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: loc.t('search_hint'),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() => _searchCtrl.clear()),
                        )
                      : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (searchMatches.isNotEmpty) ...[
                const SizedBox(height: 10),
                Card(
                  child: Column(
                    children: searchMatches.take(8).map((c) {
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: c.color.withOpacity(0.15),
                          child: Icon(c.icon, color: c.color, size: 20),
                        ),
                        title: Text(loc.t(c.titleKey),
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(c.subtitle, maxLines: 1),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => widget.onOpenCalculator(c.id),
                      );
                    }).toList(),
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // 3. Normal & Scientific Calculator Hero Shortcut
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => widget.onOpenCalculator('normal'),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [cs.primary, const Color(0xFF0EA5E9)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.20),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.calculate_rounded,
                            color: Colors.white, size: 30),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.t('normal_calc_shortcut'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              loc.t('normal_calc_sub'),
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          color: Colors.white, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 4. Financial Health Snapshot (from user-entered saved data)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              loc.t('financial_dashboard'),
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Icon(Icons.insights_rounded, color: cs.secondary),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        loc.t('dashboard_note'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _snapshotTile(
                              loc.t('planned_investments'),
                              _money(plannedInvestments),
                              cs.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _snapshotTile(
                              loc.t('projected_wealth'),
                              _money(projectedWealth),
                              Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _snapshotTile(
                              loc.t('loan_commitments'),
                              _money(loanCommitments),
                              Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _snapshotTile(
                              loc.t('monthly_emi'),
                              _money(monthlyEmis),
                              Colors.redAccent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 5. Popular Calculators
              Text(
                loc.t('popular_calcs'),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 124,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: popular.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, idx) {
                    final item = popular[idx];
                    return SizedBox(
                      width: 142,
                      child: Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => widget.onOpenCalculator(item.id),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor:
                                      item.color.withOpacity(0.15),
                                  child: Icon(item.icon,
                                      color: item.color, size: 20),
                                ),
                                Text(
                                  loc.t(item.titleKey),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // 6. Categories Grid
              Text(
                loc.t('all_categories'),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 76,
                ),
                itemCount: CalculatorCatalog.categories.length + 1,
                itemBuilder: (_, idx) {
                  if (idx == CalculatorCatalog.categories.length) {
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: widget.onOpenLearnTab,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor:
                                    Colors.deepPurple.withOpacity(0.15),
                                child: const Icon(Icons.school_rounded,
                                    color: Colors.deepPurple, size: 20),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  loc.t('cat_learn'),
                                  maxLines: 2,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  final cat = CalculatorCatalog.categories[idx];
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => widget.onOpenCategory(cat.id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: cat.color.withOpacity(0.15),
                              child:
                                  Icon(cat.icon, color: cat.color, size: 20),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                loc.t(cat.titleKey),
                                maxLines: 2,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // 7. Quick Planning Actions
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => widget.onOpenCalculator('smart_compare'),
                      icon: const Icon(Icons.compare_arrows_rounded),
                      label: Text(loc.t('smart_compare')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => widget.onOpenCalculator('goal_tracker'),
                      icon: const Icon(Icons.flag_rounded),
                      label: Text(loc.t('goal_tracker')),
                    ),
                  ),
                ],
              ),

              // 8. Recent Calculations
              if (_recentHistory.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  loc.t('recent_calcs'),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                ..._recentHistory.take(4).map((h) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(h.title,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(h.inputSummary),
                      trailing: Text(
                        h.resultSummary,
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: cs.primary,
                            fontSize: 12.5),
                      ),
                      onTap: () => widget.onOpenCalculator(h.calcId),
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _snapshotTile(String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5)),
          const SizedBox(height: 3),
          Text(
            val,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
