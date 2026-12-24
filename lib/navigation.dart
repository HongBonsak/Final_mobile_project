import 'package:flutter/material.dart';
import 'screens/customer_list_screen.dart';
import 'screens/home_screen.dart';
import 'screens/motorbike_list_screen.dart';

// Switches between the 3 bottom tabs: 0 = Home, 1 = Bikes, 2 = Customers.
void goToTab(BuildContext context, int index) {
  Widget screen;
  if (index == 0) {
    screen = const HomeScreen();
  } else if (index == 1) {
    screen = const MotorbikeListScreen();
  } else {
    screen = const CustomerListScreen();
  }

  // pushReplacement replaces the current tab so pages don't stack up.
  Navigator.of(context).pushReplacement(
    MaterialPageRoute(builder: (context) => screen),
  );
}
