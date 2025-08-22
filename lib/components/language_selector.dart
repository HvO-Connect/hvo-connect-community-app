import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/components/notifier/language_notifier.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final localeManager = context.watch<LocaleManager>();
    final currentLocale = localeManager.locale;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          AppLocalizations.of(context)!.language,
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        DropdownButton<Locale>(
          value: currentLocale,
          icon: const Icon(Icons.language),
          isExpanded: true,
          items: const [
            DropdownMenuItem(
              value: Locale('en'),
              child: Text('English'),
            ),
            DropdownMenuItem(
              value: Locale('de'),
              child: Text('Deutsch'),
            ),
            DropdownMenuItem(
              value: Locale('uk'),
              child: Text('Українська'),
            ),
          ],
          onChanged: (Locale? newLocale) {
            if (newLocale != null) {
              localeManager.setLocale(newLocale);
            }
          },
        ),
      ],
    );
  }
}
