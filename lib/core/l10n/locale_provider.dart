import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/theme_mode_provider.dart';

class SupportedLanguage {
  const SupportedLanguage({
    required this.code,
    required this.name,
    required this.nativeName,
  });

  final String code;
  final String name;
  final String nativeName;

  Locale get locale => Locale(code);
}

abstract final class AppLanguages {
  static const spanish = SupportedLanguage(
    code: 'es',
    name: 'Spanish',
    nativeName: 'Español',
  );

  static const english = SupportedLanguage(
    code: 'en',
    name: 'English',
    nativeName: 'English',
  );

  /// Add new languages here in the future and register their translations
  /// in [AppLocalizations].
  static const List<SupportedLanguage> supported = [
    spanish,
    english,
  ];

  static SupportedLanguage fromCode(String? code) {
    return supported.firstWhere(
      (lang) => lang.code == code,
      orElse: () => spanish,
    );
  }
}

final localeProvider =
    NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);

class LocaleNotifier extends Notifier<Locale> {
  static const _localeKey = 'app_locale_code';

  @override
  Locale build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedCode = prefs.getString(_localeKey);
    return AppLanguages.fromCode(savedCode).locale;
  }

  Future<void> setLocale(Locale locale) async {
    final supported = AppLanguages.fromCode(locale.languageCode);
    state = supported.locale;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_localeKey, supported.code);
  }
}
