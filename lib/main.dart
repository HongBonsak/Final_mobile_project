import 'package:flutter/material.dart';
import 'app_services.dart';
import 'screens/home_screen.dart';

/// true  = the first time the app starts, it has sample data (like the wireframes)
/// false = the first time the app starts, the shop is empty
const bool useDemoData = true;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppServices.instance.load(useDemoData: useDemoData);
  runApp(const MotoRentApp());
}

class MotoRentApp extends StatelessWidget {
  const MotoRentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MotoRent',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const HomeScreen(),
    );
  }
}

// ---------- from theme/app_colors.dart ----------
/// The whole app uses only these 4 colors (plus white text on the dark blue).
/// Change a color here and the whole app changes.
class AppColors {
  AppColors._();

  static const Color navy = Color(0xFF1B3A6B); // app bar, buttons, bottom bar, text
  static const Color sky = Color(0xFF9CC3F5); // page background
  static const Color ice = Color(0xFFEAF2FF); // cards and input fields
  static const Color amber = Color(0xFFFFC145); // + button, selected tab, warnings, "Due"

  // Names by job, so the code is easy to read.
  static const Color primary = navy;
  static const Color background = sky;
  static const Color surface = ice;
  static const Color accent = amber;
  static const Color text = navy;
}

// ---------- from theme/app_theme.dart ----------
ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.primary,
      onSecondary: Colors.white,
      surface: AppColors.surface,
      onSurface: AppColors.text,
      error: AppColors.primary,
    ),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
  );
}

/// The same input look for every field: white, rounded, blue when selected.
InputDecoration appInputDecoration({
  String? label,
  String? hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
  EdgeInsetsGeometry? contentPadding,
}) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
  );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: AppColors.surface,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    contentPadding: contentPadding,
    border: border,
    enabledBorder: border,
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.primary, width: 2.5),
    ),
  );
}
