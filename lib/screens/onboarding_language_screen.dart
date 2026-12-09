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

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [cs.primary, cs.secondary],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.calculate_rounded,
                      color: Colors.white,
                      size: 28,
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
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          loc.t('tagline'),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                loc.t('choose_language'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                loc.t('choose_language_sub'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.1,
                  ),
                  itemCount: AppLocalizations.supportedLanguages.length,
                  itemBuilder: (_, idx) {
                    final lang = AppLocalizations.supportedLanguages[idx];
                    final selected = lang.code == _selectedLang;
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        setState(() => _selectedLang = lang.code);
                        widget.onSelectLanguage(lang.code);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? cs.primary.withOpacity(0.14)
                              : Theme.of(context).cardTheme.color,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: selected
                                ? cs.primary
                                : Theme.of(context)
                                    .dividerColor
                                    .withOpacity(0.25),
                            width: selected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    lang.nativeName,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: selected ? cs.primary : null,
                                    ),
                                  ),
                                  Text(
                                    lang.englishName,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (selected)
                              Icon(Icons.check_circle_rounded,
                                  color: cs.primary, size: 20),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(loc.t('settings_theme'),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  SegmentedButton<ThemeMode>(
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
                    selected: {_selectedTheme},
                    onSelectionChanged: (v) {
                      setState(() => _selectedTheme = v.first);
                      widget.onSelectTheme(v.first);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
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
}
