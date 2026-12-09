import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../core/constants/calculator_catalog.dart';
import '../data/database/db_helper.dart';
import '../localization/app_localizations.dart';
import '../models/app_models.dart';

class HistoryFavoritesScreen extends StatefulWidget {
  final Set<String> favoriteIds;
  final int refreshTick;
  final ValueChanged<String> onOpenCalculator;
  final Future<void> Function(String calcId) onToggleFavorite;

  const HistoryFavoritesScreen({
    super.key,
    required this.favoriteIds,
    required this.refreshTick,
    required this.onOpenCalculator,
    required this.onToggleFavorite,
  });

  @override
  State<HistoryFavoritesScreen> createState() => _HistoryFavoritesScreenState();
}

class _HistoryFavoritesScreenState extends State<HistoryFavoritesScreen> {
  List<CalculationHistoryItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant HistoryFavoritesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTick != widget.refreshTick) {
      _load();
    }
  }

  Future<void> _load() async {
    final items = await DbHelper.instance.getHistory();
    if (mounted) {
      setState(() {
        _items = items;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final favDefs = widget.favoriteIds
        .map(CalculatorCatalog.findById)
        .whereType<CalculatorDefinition>()
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(loc.t('nav_history')),
          actions: [
            if (_items.isNotEmpty)
              IconButton(
                tooltip: loc.t('settings_clear_history'),
                icon: const Icon(Icons.delete_sweep_outlined),
                onPressed: () async {
                  await DbHelper.instance.clearHistory();
                  await _load();
                },
              ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: '${loc.t('nav_history')} (${_items.length})'),
              Tab(text: '${loc.t('favorites')} (${favDefs.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _loading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? Center(child: Text(loc.t('no_history')))
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _items.length,
                          itemBuilder: (_, i) {
                            final item = _items[i];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                title: Text(item.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                                subtitle: Text(
                                    '${item.inputSummary}\n${item.resultSummary}'),
                                isThreeLine: true,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.share_outlined),
                                      onPressed: () => Share.share(
                                          '${item.title}\n${item.inputSummary}\n${item.resultSummary} — Kanaku Calc'),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () async {
                                        if (item.id != null) {
                                          await DbHelper.instance
                                              .deleteHistoryItem(item.id!);
                                          await _load();
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                onTap: () =>
                                    widget.onOpenCalculator(item.calcId),
                              ),
                            );
                          },
                        ),
                      ),
            favDefs.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(loc.t('no_favorites'),
                          textAlign: TextAlign.center),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: favDefs.length,
                    itemBuilder: (_, i) {
                      final c = favDefs[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: c.color.withOpacity(0.15),
                            child: Icon(c.icon, color: c.color),
                          ),
                          title: Text(loc.t(c.titleKey),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(c.subtitle),
                          trailing: IconButton(
                            icon: const Icon(Icons.star_rounded,
                                color: Colors.amber),
                            onPressed: () => widget.onToggleFavorite(c.id),
                          ),
                          onTap: () => widget.onOpenCalculator(c.id),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
