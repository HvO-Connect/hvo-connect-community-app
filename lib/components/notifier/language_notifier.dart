import 'package:app/components/app_logger.dart';
import 'package:flutter/material.dart';
import 'package:app/src/secure_store.dart';

class LocaleManager with ChangeNotifier {
  Locale _locale = const Locale('en');
  static const String _localeKey = 'selected-language';

  Locale get locale => _locale;

  LocaleManager() {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final savedLocaleCode = await SecureStore.read(key: _localeKey);
    AppLogger.d('Gespeicherte sprache: $savedLocaleCode');
    if (savedLocaleCode != null) {
      _locale = Locale(savedLocaleCode);
    }else{
      final deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;
      if (deviceLocale.languageCode == 'de' || deviceLocale.languageCode == 'en' || deviceLocale.languageCode == 'uk') {
        _locale = Locale(deviceLocale.languageCode);
      } else {
        _locale = const Locale('en');
      }
      await _saveLocale(_locale);
    }
    notifyListeners();
  }

  Future<void> _saveLocale(Locale locale) async {
    AppLogger.d('Neue Spracheinstellung: ${locale.languageCode}');
    await SecureStore.write(key: _localeKey, value: locale.languageCode);
  }

  void setLocale(Locale locale) async {
    if (_locale != locale) {
      _locale = locale;
      notifyListeners();
      await _saveLocale(locale);
    }
  }
}
