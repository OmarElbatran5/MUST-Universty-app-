// lib/models/app_state.dart
import 'package:flutter/material.dart';

class AppState {
  // This is the "Radio Station" broadcasting the theme
  static ValueNotifier<ThemeMode> themeNotifier =
      ValueNotifier(ThemeMode.light);
  static ValueNotifier<Locale> localeNotifier =
      ValueNotifier(const Locale('en'));
  static String userPassword = "123";
}
