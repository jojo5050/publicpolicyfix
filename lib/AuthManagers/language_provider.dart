import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {

  final SharedPreferences _preferences;
  Locale _locale = const Locale('en');

  LanguageProvider(this._preferences,) {
    final savedLocale = _preferences.getString('locale');
    if (savedLocale != null) {
      _locale = Locale(savedLocale);
    } else {
      _locale = const Locale('en'); // Default language
    }
  }

  Locale get locale => _locale;

  Future<void> changeLanguage(Locale newLocale) async {
    _locale = newLocale;
    notifyListeners();

    await _preferences.setString('locale', newLocale.languageCode);
  }

}