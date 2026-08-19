import 'package:flutter/material.dart';

/// Controls the active app locale (English / Hindi / Gujarati).
/// Full ARB-based translations are added in Phase 12; this provider wires
/// up the switching mechanism and drives MaterialApp.locale.
class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');
  String _languageLabel = 'English';

  Locale get locale => _locale;
  String get languageLabel => _languageLabel;

  static const Map<String, Locale> supported = {
    'English': Locale('en'),
    'हिन्दी (Hindi)': Locale('hi'),
    'ગુજરાતી (Gujarati)': Locale('gu'),
  };

  void setLanguage(String label) {
    if (!supported.containsKey(label)) return;
    _languageLabel = label;
    _locale = supported[label]!;
    notifyListeners();
  }
}
