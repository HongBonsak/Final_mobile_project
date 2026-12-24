import 'package:flutter/material.dart';
import '../main.dart';

// Shared 3-tab bottom bar used by Home, Bikes, and Customers.
class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabSelected;

  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.primary,
      currentIndex: currentIndex,
      selectedItemColor: AppColors.accent,
      unselectedItemColor: AppColors.surface,
      onTap: onTabSelected,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.two_wheeler), label: 'Bikes'),
        BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Customers'),
      ],
    );
  }
}

// Shared yellow circle "+" button at the bottom-right corner.
class AddFab extends StatelessWidget {
  final VoidCallback onPressed;

  const AddFab({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      backgroundColor: AppColors.accent,
      foregroundColor: AppColors.text,
      shape: const CircleBorder(),
      child: const Icon(Icons.add),
    );
  }
}

// Shared full-width dark blue button.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        child: Text(label),
      ),
    );
  }
}
