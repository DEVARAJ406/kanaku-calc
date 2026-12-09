import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../core/utilities/formatters.dart';
import '../data/database/db_helper.dart';
import '../localization/app_localizations.dart';
import '../models/app_models.dart';

class SettingsScreen extends StatelessWidget {
  final AppSettingsState settings;
  final ValueChanged<AppSettingsState> onUpdateSettings;
  final VoidCallback onHistoryCleared;

  const SettingsScreen({
    super.key,
    required this.settings,
    required this.onUpdateSettings,
    required this.onHistoryCleared,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(loc.t('nav_settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Language
          Card(
            child: ListTile(
              leading: Icon(Icons.translate_rounded, color: cs.primary),
              title: Text(loc.t('settings_language')),
              subtitle: Text(loc.currentNativeLanguage),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickLanguage(context),
            ),
          ),
          const SizedBox(height: 10),

          // Theme
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(loc.t('settings_theme'),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: [
                        ButtonSegment(
                            value: ThemeMode.light,
                            label: Text(loc.t('theme_light'))),
                        ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text(loc.t('theme_dark'))),
                        ButtonSegment(
                            value: ThemeMode.system,
                            label: Text(loc.t('theme_system'))),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (v) {
                        onUpdateSettings(settings.copyWith(themeMode: v.first));
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Currency, Number Formatting & Precision
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.currency_rupee_rounded, color: cs.primary),
                  title: Text(loc.t('settings_currency')),
                  trailing: DropdownButton<String>(
                    value: settings.currencyCode,
                    underline: const SizedBox.shrink(),
                    items: AppFormatters.currencies
                        .map((c) => DropdownMenuItem(
                              value: c.code,
                              child: Text('${c.code} (${c.symbol.trim()})'),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        onUpdateSettings(settings.copyWith(currencyCode: v));
                      }
                    },
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(loc.t('settings_number_format')),
                  subtitle: Text(settings.indianNumberFormat
                      ? loc.t('format_indian')
                      : loc.t('format_intl')),
                  value: settings.indianNumberFormat,
                  onChanged: (v) => onUpdateSettings(
                    settings.copyWith(indianNumberFormat: v),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  title: Text(loc.t('settings_decimals')),
                  trailing: DropdownButton<int>(
                    value: settings.decimalPrecision,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 0, child: Text('0 decimals')),
                      DropdownMenuItem(value: 2, child: Text('2 decimals')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        onUpdateSettings(
                            settings.copyWith(decimalPrecision: v));
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Haptic & Sound
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(loc.t('settings_haptic')),
                  value: settings.hapticEnabled,
                  onChanged: (v) =>
                      onUpdateSettings(settings.copyWith(hapticEnabled: v)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(loc.t('settings_sound')),
                  value: settings.soundEnabled,
                  onChanged: (v) =>
                      onUpdateSettings(settings.copyWith(soundEnabled: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Data, Backup & History
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: Text(loc.t('settings_backup')),
                  subtitle: const Text('Export or restore JSON backup offline'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showBackupDialog(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: Text(loc.t('settings_clear_history')),
                  onTap: () async {
                    await DbHelper.instance.clearHistory();
                    onHistoryCleared();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Calculation history cleared')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Compliance, Privacy & About
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(loc.t('settings_privacy')),
                  onTap: () => _showInfoDialog(
                    context,
                    loc.t('settings_privacy'),
                    'Kanaku Calc works offline-first without requiring any login. '
                        'Your calculation history, favorites, and savings goals are stored locally on your device in SQLite. '
                        'When online, optional currency rate updates and Google AdMob advertising SDK may access network connectivity according to Google Play Data Safety disclosures.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.gavel_outlined),
                  title: Text(loc.t('settings_terms')),
                  onTap: () => _showInfoDialog(
                    context,
                    loc.t('settings_terms'),
                    '• Investment projections (SIP, Step-Up SIP, Lumpsum, CAGR, Retirement, DCF) are illustrative mathematical estimates and not guaranteed returns.\n'
                        '• Income tax & GST calculations are estimates for educational planning; consult a qualified CA/tax advisor for statutory filings.\n'
                        '• Loan EMI figures exclude bank processing fees, stamp duty, or insurance charges.\n'
                        '• Currency exchange rates may be delayed.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(loc.t('settings_about')),
                  subtitle: const Text('Kanaku Calc v1.0.0 • Calculate, Learn & Visualize'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickLanguage(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: AppLocalizations.supportedLanguages.map((lang) {
            final selected = lang.code == settings.languageCode;
            return ListTile(
              title: Text(lang.nativeName,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(lang.englishName),
              trailing: selected
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : null,
              onTap: () {
                onUpdateSettings(settings.copyWith(languageCode: lang.code));
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> _showBackupDialog(BuildContext context) async {
    final importCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Backup & Restore'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                  'Export your history, favorites, and goals as JSON, or paste a backup JSON below to restore.'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final json = await DbHelper.instance.exportBackupJson();
                        await Clipboard.setData(ClipboardData(text: json));
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                                content: Text('Backup JSON copied to clipboard')),
                          );
                        }
                      },
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy JSON'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final json = await DbHelper.instance.exportBackupJson();
                        await Share.share(json, subject: 'Kanaku Calc Backup');
                      },
                      icon: const Icon(Icons.share),
                      label: const Text('Share'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: importCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Paste Backup JSON to Restore',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          FilledButton(
            onPressed: () async {
              try {
                final count =
                    await DbHelper.instance.importBackupJson(importCtrl.text);
                onHistoryCleared();
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Restored $count items')),
                  );
                }
              } catch (_) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Invalid backup JSON')),
                  );
                }
              }
            },
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String body) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Text(body, style: const TextStyle(height: 1.45)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
