import 'package:flutter/material.dart';
import 'screens/customer_list_screen.dart';
import 'screens/home_screen.dart';
import 'screens/motorbike_list_screen.dart';
import 'screens/rental_list_screen.dart';

/// Bottom navigation: 0 Home, 1 Bikes, 2 Customers, 3 Rentals.
/// Replaces the current screen (no animation) so the tabs do not pile up.
void goToTab(BuildContext context, int index) {
  final Widget screen = switch (index) {
    0 => const HomeScreen(),
    1 => const MotorbikeListScreen(),
    2 => const CustomerListScreen(),
    _ => const RentalListScreen(),
  };
  Navigator.of(context).pushReplacement(
    PageRouteBuilder<void>(
      pageBuilder: (context, animation, secondaryAnimation) => screen,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}
