// main.dart — optimized
import 'package:flutter/material.dart';
import 'package:uni/screens/login_screen.dart';
import 'package:uni/models/app_state.dart';

// Pre-build themes once at startup — not on every rebuild
final _lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.indigo,
    primary: const Color(0xFF1A237E),
  ),
  scaffoldBackgroundColor: const Color(0xFFF4F7FA),
  cardColor: Colors.white,
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF1A237E),
    foregroundColor: Colors.white,
    elevation: 0,
    centerTitle: true,
  ),
);

final _darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.indigo,
    brightness: Brightness.dark,
    primary: const Color(0xFF1A237E),
  ),
  scaffoldBackgroundColor: const Color(0xFF000000),
  cardColor: const Color(0xFF121212),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF1A237E),
    foregroundColor: Colors.white,
    elevation: 0,
    centerTitle: true,
  ),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Colors.white),
    bodyMedium: TextStyle(color: Colors.white),
  ),
);

void main() {
  runApp(const MusterApp());
}

class MusterApp extends StatelessWidget {
  const MusterApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Single ListenableBuilder listening to both notifiers at once
    return ListenableBuilder(
      listenable: Listenable.merge([
        AppState.themeNotifier,
        AppState.localeNotifier,
      ]),
      builder: (context, _) {
        return MaterialApp(
          title: 'MUSTER',
          debugShowCheckedModeBanner: false,
          themeMode: AppState.themeNotifier.value,
          locale: AppState.localeNotifier.value,
          theme: _lightTheme,
          darkTheme: _darkTheme,
          home: const LoginScreen(),
        );
      },
    );
  }
}