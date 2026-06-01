import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum DietaryPreference { veg, nonVeg }

class ThemeProvider extends ChangeNotifier {
  DietaryPreference _preference = DietaryPreference.veg;

  DietaryPreference get preference => _preference;

  ThemeData get currentTheme {
    return _preference == DietaryPreference.veg
        ? AppTheme.vegTheme
        : AppTheme.nonVegTheme;
  }

  void setPreference(DietaryPreference newPref) {
    _preference = newPref;
    notifyListeners();
  }
}
