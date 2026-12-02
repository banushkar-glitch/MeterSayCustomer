import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleService {
  static final LocaleService instance = LocaleService();
  static const String _prefKey = 'preferred_language';

  final ValueNotifier<Locale> localeNotifier =
      ValueNotifier<Locale>(const Locale('en'));

  String get currentLanguageCode => localeNotifier.value.languageCode;

  Locale get currentLocale => localeNotifier.value;

  static String normalizeCode(String? value) {
    if (value == null) return 'en';
    final normalized = value.trim().toLowerCase();
    if (normalized == 'hi' ||
        normalized == 'hindi' ||
        normalized == 'हिन्दी' ||
        normalized == 'हिंदी') {
      return 'hi';
    }
    if (normalized == 'mr' ||
        normalized == 'marathi' ||
        normalized == 'मराठी') {
      return 'mr';
    }
    return 'en';
  }

  static String displayNameForCode(String code) {
    switch (normalizeCode(code)) {
      case 'hi':
        return 'हिन्दी';
      case 'mr':
        return 'मराठी';
      default:
        return 'English';
    }
  }

  Future<void> loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    final code = normalizeCode(saved);
    if (localeNotifier.value.languageCode != code) {
      localeNotifier.value = Locale(code);
    }
  }

  Future<void> setLocale(String languageOrCode) async {
    final code = normalizeCode(languageOrCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, code);
    if (localeNotifier.value.languageCode != code) {
      localeNotifier.value = Locale(code);
    }
  }
}
