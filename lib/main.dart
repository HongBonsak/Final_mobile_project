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

class AppColors {
  AppColors._();

  static const Color navy = Color(0xFF1B3A6B);
  static const Color sky = Color(0xFF9CC3F5);
  static const Color ice = Color(0xFFEAF2FF);
  static const Color amber = Color(0xFFFFC145);

  static const Color primary = navy;
  static const Color background = sky;
  static const Color surface = ice;
  static const Color accent = amber;
  static const Color text = navy;
}
