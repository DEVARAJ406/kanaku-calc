import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';

class OnboardingLanguageScreen extends StatefulWidget {
  final String initialLanguageCode;
  final ThemeMode initialThemeMode;
  final ValueChanged<String> onSelectLanguage;
  final ValueChanged<ThemeMode> onSelectTheme;
  final VoidCallback onComplete;

  const OnboardingLanguageScreen({
    super.key,
    required this.initialLanguageCode,
    required this.initialThemeMode,
    required this.onSelectLanguage,
    required this.onSelectTheme,
    required this.onComplete,
  });

  @override
  State<OnboardingLanguageScreen> createState() =>
      _OnboardingLanguageScreenState();
}

class _OnboardingLanguageScreenState extends State<OnboardingLanguageScreen> {
  late String _selectedLang;
  late ThemeMode _selectedTheme;

  @override
  void initState() {
    super.initState();
    _selectedLang = widget.initialLanguageCode;
    _selectedTheme = widget.initialThemeMode;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(Locale(_selectedLang));
    final cs = Theme.of(context).colorScheme;
    final langs = AppLocalizations.supportedLanguages;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [cs.primary, cs.secondary],
                      ),
                      borderRadius: BorderRadius.circular(14),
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
                          loc.t('app_name'),
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          loc.t('tagline'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                loc.t('choose_language'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                loc.t('choose_language_sub'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (int i = 0; i < langs.length; i += 2)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Expanded(child: _buildLangCard(context, langs[i], cs)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: i + 1 < langs.length
                                    ? _buildLangCard(context, langs[i + 1], cs)
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                loc.t('settings_theme'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(
                        loc.t('theme_light'),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(
                        loc.t('theme_dark'),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(
                        loc.t('theme_system'),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  selected: {_selectedTheme},
                  onSelectionChanged: (v) {
                    setState(() => _selectedTheme = v.first);
                    widget.onSelectTheme(v.first);
                  },
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: widget.onComplete,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(loc.t('get_started')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLangCard(
    BuildContext context,
    LanguageOption lang,
    ColorScheme cs,
  ) {
    final selected = lang.code == _selectedLang;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        setState(() => _selectedLang = lang.code);
        widget.onSelectLanguage(lang.code);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? cs.primary.withOpacity(0.14)
              : Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? cs.primary
                : Theme.of(context).dividerColor.withOpacity(0.25),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lang.nativeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: selected ? cs.primary : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    lang.englishName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, color: cs.primary, size: 20),
          ],
        ),
      ),
    );
  }
}
