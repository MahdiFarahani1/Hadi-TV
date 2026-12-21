import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'app_localizations.dart';

const haditvLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizationsDelegate(),
  _FrameworkLocalizations<MaterialLocalizations>(
    GlobalMaterialLocalizations.delegate,
  ),
  _FrameworkLocalizations<WidgetsLocalizations>(
    GlobalWidgetsLocalizations.delegate,
  ),
  _FrameworkLocalizations<CupertinoLocalizations>(
    GlobalCupertinoLocalizations.delegate,
  ),
];

class _FrameworkLocalizations<T> extends LocalizationsDelegate<T> {
  const _FrameworkLocalizations(this.delegate);

  final LocalizationsDelegate<T> delegate;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<T> load(Locale locale) {
    if (delegate.isSupported(locale)) return delegate.load(locale);
    final fallback = const {'fd', 'ps'}.contains(locale.languageCode)
        ? const Locale('fa')
        : const Locale('en');
    return delegate.load(fallback);
  }

  @override
  bool shouldReload(_FrameworkLocalizations<T> old) => delegate != old.delegate;
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return [
      'fa', // Persian
      'en', // English
      'ar', // Arabic
      'ur', // Urdu
      'az', // Azerbaijani
      'id', // Indonesian
      'ps', // Pashto
      'fr', // French
      'th', // Thai
      'tr', // Turkish
      'ha', // Hausa
      'ku', // Kurdish
      'sw', // Swahili
      'de', // German
      'es', // Spanish
      'fd', // dari persian
      'ru', // Russian
      'ff', // Fulfulde
      'ma', // Mandingue
    ].contains(locale.languageCode.toLowerCase());
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
