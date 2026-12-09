import 'package:flutter/material.dart';
import '../core/constants/calculator_catalog.dart';
import '../localization/app_localizations.dart';

class CalculatorsDirectoryScreen extends StatefulWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;
  final Set<String> favoriteIds;
  final ValueChanged<String> onOpenCalculator;
  final Future<void> Function(String calcId) onToggleFavorite;

  const CalculatorsDirectoryScreen({
    super.key,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.favoriteIds,
    required this.onOpenCalculator,
    required this.onToggleFavorite,
  });

  @override
  State<CalculatorsDirectoryScreen> createState() =>
      _CalculatorsDirectoryScreenState();
}

class _CalculatorsDirectoryScreenState
    extends State<CalculatorsDirectoryScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final q = _searchCtrl.text.trim().toLowerCase();

    final list = CalculatorCatalog.allCalculators.where((c) {
      final matchesCat = widget.selectedCategory == 'all' ||
          c.categoryId == widget.selectedCategory;
      final title = loc.t(c.titleKey).toLowerCase();
      final matchesQ = q.isEmpty ||
          title.contains(q) ||
          c.subtitle.toLowerCase().contains(q);
      return matchesCat && matchesQ;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('nav_calc')),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: loc.t('search_hint'),
                suffixIcon: q.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _searchCtrl.clear()),
                      )
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: widget.selectedCategory == 'all',
                    onSelected: (_) => widget.onCategoryChanged('all'),
                  ),
                ),
                ...CalculatorCatalog.categories.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(loc.t(cat.titleKey)),
                      selected: widget.selectedCategory == cat.id,
                      onSelected: (_) => widget.onCategoryChanged(cat.id),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
              itemCount: list.length,
              itemBuilder: (_, idx) {
                final c = list[idx];
                final isFav = widget.favoriteIds.contains(c.id);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: c.color.withOpacity(0.15),
                      child: Icon(c.icon, color: c.color),
                    ),
                    title: Text(
                      loc.t(c.titleKey),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(c.subtitle),
                    trailing: IconButton(
                      icon: Icon(
                        isFav ? Icons.star_rounded : Icons.star_border_rounded,
                        color: isFav ? Colors.amber : null,
                      ),
                      onPressed: () => widget.onToggleFavorite(c.id),
                    ),
                    onTap: () => widget.onOpenCalculator(c.id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
