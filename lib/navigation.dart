import 'package:flutter/material.dart';
import 'screens/customer_list_screen.dart';
import 'screens/home_screen.dart';
import 'screens/motorbike_list_screen.dart';

// Switches the screen when the user taps a bottom bar tab.
// 0 = Home, 1 = Bikes, 2 = Customers
void goToTab(BuildContext context, int index) {
  Widget screen;
  if (index == 0) {
    screen = const HomeScreen();
  } else if (index == 1) {
    screen = const MotorbikeListScreen();
  } else {
    screen = const CustomerListScreen();
  }

  Navigator.of(context).pushReplacement(
    MaterialPageRoute(builder: (context) => screen),
  );
}