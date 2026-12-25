import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/language_notifier.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  static const _options = [
    (locale: Locale('en'), label: 'English'),
    (locale: Locale('de'), label: 'Deutsch'),
    (locale: Locale('uk'), label: 'Українська'),
  ];

  @override
  Widget build(BuildContext context) {
    final localeManager = context.watch<LocaleManager>();
    final currentLocale = localeManager.locale;
    final colorScheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _options.map((option) {
        final selected = currentLocale == option.locale;
        return ChoiceChip(
          label: Text(option.label),
          selected: selected,
          showCheckmark: false,
          labelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            color: selected ? colorScheme.onPrimary : null,
          ),
          selectedColor: colorScheme.primary,
          onSelected: (_) => localeManager.setLocale(option.locale),
        );
      }).toList(),
    );
  }
}
