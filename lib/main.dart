import 'package:flutter/material.dart';
import 'service/customer_service.dart';
import 'service/motorbike_service.dart';
import 'service/rental_service.dart';
import 'screens/home_screen.dart';

// Shared data objects so every screen uses the exact same lists.
final CustomerService customerService = CustomerService();
final MotorbikeService motorbikeService = MotorbikeService();
final RentalService rentalService = RentalService();

// App starting point: loads sample data and opens HomeScreen.
void main() {
  final sokha = customerService.add('Sokha', '012345678');
  final bike1 = motorbikeService.add('1A-1234', 8.0);
  motorbikeService.add('2B-5678', 10.0);

  final today = DateTime.now();
  rentalService.createRental(sokha, bike1, today, today.add(const Duration(days: 3)));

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
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// Turns a DateTime into simple text like "24/12/2026".
String formatDate(DateTime date) {
  return '${date.day}/${date.month}/${date.year}';
}

// Turns a number into money text like "$8.00".
String formatMoney(double amount) {
  return '\$${amount.toStringAsFixed(2)}';
}

// App color palette used by all screens.
class AppColors {
  static const Color primary = Color(0xFF1B3A6B);    // dark blue
  static const Color background = Color(0xFF9CC3F5); // light blue
  static const Color surface = Color(0xFFEAF2FF);    // card color
  static const Color accent = Color(0xFFFFC145);     // yellow/amber
  static const Color text = Color(0xFF1B3A6B);       // dark blue text
}
