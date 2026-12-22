import 'package:flutter/material.dart';
import 'app_services.dart';
import 'screens/home_screen.dart';

void main() {
  AppServices.instance.loadDemoData();
  runApp(const MotoRentApp());
}

class MotoRentApp extends StatelessWidget {
  const MotoRentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MotoRent',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          surface: AppColors.surface,
          onSurface: AppColors.text,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// App colors kept in one place so they are easy to change.
class AppColors {
  static const Color primary = Color(0xFF1B3A6B);    // dark blue
  static const Color background = Color(0xFF9CC3F5); // light blue
  static const Color surface = Color(0xFFEAF2FF);    // very light blue (cards)
  static const Color accent = Color(0xFFFFC145);     // yellow/amber
  static const Color text = Color(0xFF1B3A6B);       // dark blue text
}
