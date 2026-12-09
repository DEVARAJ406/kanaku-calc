import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../localization/app_localizations.dart';
import '../../models/app_models.dart';
import '../../services/ads_service/ad_service.dart';
import '../../services/pdf_service/pdf_report_service.dart';

class LearnGuideContent {
  final String whatIsIt;
  final String whyUseIt;
  final String formula;
  final List<(String symbol, String meaning)> variables;
  final String realWorldExample;
  final List<String> commonMistakes;

  const LearnGuideContent({
    required this.whatIsIt,
    required this.whyUseIt,
    required this.formula,
    required this.variables,
    required this.realWorldExample,
    required this.commonMistakes,
  });
}

class FinancialCalculatorShell extends StatelessWidget {
  final String calcId;
  final String title;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final AppSettingsState settings;
  final Widget calculateTab;
  final LearnGuideContent learnContent;
  final Widget visualizeTab;
  final Widget? scheduleTab;
  final VoidCallback? onSaveHistory;
  final PdfReportData? Function()? buildReportData;

  const FinancialCalculatorShell({
    super.key,
    required this.calcId,
    required this.title,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.settings,
    required this.calculateTab,
    required this.learnContent,
    required this.visualizeTab,
    this.scheduleTab,
    this.onSaveHistory,
    this.buildReportData,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final hasSchedule = scheduleTab != null;
    final tabCount = hasSchedule ? 4 : 3;

    return DefaultTabController(
      length: tabCount,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: [
            if (onSaveHistory != null)
              IconButton(
                tooltip: loc.t('save_history'),
                icon: const Icon(Icons.bookmark_add_outlined),
                onPressed: () {
                  onSaveHistory!();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Saved to History'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            if (buildReportData != null)
              IconButton(
                tooltip: loc.t('share'),
                icon: const Icon(Icons.share_outlined),
                onPressed: () {
                  final data = buildReportData!();
                  if (data != null) {
                    PdfReportService.instance.shareSummaryText(data);
                  }
                },
              ),
            if (buildReportData != null)
              IconButton(
                tooltip: loc.t('export_pdf'),
                icon: const Icon(Icons.picture_as_pdf_outlined),
                onPressed: () {
                  final data = buildReportData!();
                  if (data == null) return;
                  AdService.instance.showRewardedOrProceed(
                    isPremium: settings.isPremium,
                    onProceed: () {
                      PdfReportService.instance.generateAndSharePdf(data);
                    },
                  );
                },
              ),
            IconButton(
              tooltip: loc.t('favorites'),
              icon: Icon(
                isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                color: isFavorite ? Colors.amber : null,
              ),
              onPressed: onToggleFavorite,
            ),
          ],
          bottom: TabBar(
            isScrollable: false,
            tabs: [
              Tab(
                icon: const Icon(Icons.calculate_outlined, size: 18),
                text: loc.t('tab_calculate'),
              ),
              Tab(
                icon: const Icon(Icons.school_outlined, size: 18),
                text: loc.t('tab_learn'),
              ),
              Tab(
                icon: const Icon(Icons.pie_chart_outline, size: 18),
                text: loc.t('tab_visualize'),
              ),
              if (hasSchedule)
                Tab(
                  icon: const Icon(Icons.table_chart_outlined, size: 18),
                  text: loc.t('tab_schedule'),
                ),
            ],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: TabBarView(
                children: [
                  calculateTab,
                  _LearnGuideView(content: learnContent),
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: visualizeTab,
                  ),
                  if (scheduleTab != null) scheduleTab!,
                ],
              ),
            ),
            SmartBannerAdWidget(isPremium: settings.isPremium),
          ],
        ),
      ),
    );
  }
}

class _LearnGuideView extends StatelessWidget {
  final LearnGuideContent content;
  const _LearnGuideView({required this.content});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _learnCard(
          context,
          icon: Icons.help_outline_rounded,
          color: cs.primary,
          title: loc.t('what_is_it'),
          body: content.whatIsIt,
        ),
        const SizedBox(height: 12),
        _learnCard(
          context,
          icon: Icons.lightbulb_outline_rounded,
          color: Colors.amber.shade700,
          title: loc.t('why_use_it'),
          body: content.whyUseIt,
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.functions_rounded, color: cs.secondary),
                    const SizedBox(width: 8),
                    Text(
                      loc.t('formula_rule'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cs.primary.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cs.primary.withOpacity(0.25)),
                  ),
                  child: Text(
                    content.formula,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: cs.primary,
                    ),
                  ),
                ),
                if (content.variables.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ...content.variables.map(
                    (v) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: cs.secondary.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              v.$1,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                color: cs.secondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(v.$2)),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _learnCard(
          context,
          icon: Icons.calculate_rounded,
          color: Colors.teal,
          title: loc.t('real_example'),
          body: content.realWorldExample,
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        color: Colors.orange.shade700),
                    const SizedBox(width: 8),
                    Text(
                      loc.t('common_mistakes'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...content.commonMistakes.map(
                  (m) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Expanded(child: Text(m)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, size: 18, color: Colors.amber),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  loc.t('disclaimer_banner'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _learnCard(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String body,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(body, style: const TextStyle(height: 1.45)),
          ],
        ),
      ),
    );
  }
}

class SliderNumberField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String suffix;
  final ValueChanged<double> onChanged;

  const SliderNumberField({
    super.key,
    required this.label,
    required this.controller,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    this.suffix = '',
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(min, max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ),
            SizedBox(
              width: 138,
              child: TextField(
                controller: controller,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                textAlign: TextAlign.right,
                style: const TextStyle(fontWeight: FontWeight.w700),
                decoration: InputDecoration(
                  isDense: true,
                  suffixText: suffix.isEmpty ? null : ' $suffix',
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                ),
                onChanged: (txt) {
                  final parsed = double.tryParse(txt);
                  if (parsed != null && parsed >= 0) {
                    onChanged(parsed);
                  }
                },
              ),
            ),
          ],
        ),
        Slider(
          value: clamped,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: (v) {
            final clean = v == v.roundToDouble()
                ? v.round().toString()
                : v.toStringAsFixed(1);
            controller.value = TextEditingValue(
              text: clean,
              selection: TextSelection.collapsed(offset: clean.length),
            );
            onChanged(v);
          },
        ),
      ],
    );
  }
}

class SummaryHighlightCard extends StatelessWidget {
  final String primaryTitle;
  final String primaryValue;
  final List<(String label, String value, Color? color)> metrics;

  const SummaryHighlightCard({
    super.key,
    required this.primaryTitle,
    required this.primaryValue,
    required this.metrics,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cs.primary.withOpacity(0.14),
            cs.secondary.withOpacity(0.10),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.primary.withOpacity(0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            primaryTitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            primaryValue,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: cs.primary,
                ),
          ),
          const Divider(height: 22),
          Wrap(
            spacing: 18,
            runSpacing: 10,
            children: metrics.map((m) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.$1, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(
                    m.$2,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: m.$3,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
