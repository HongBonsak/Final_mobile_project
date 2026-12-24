import 'package:flutter/material.dart';
import '../main.dart';
import '../model/helpers.dart';
import 'customer_list_screen.dart';
import 'home_screen.dart';

class MotorbikeListScreen extends StatefulWidget {
  const MotorbikeListScreen({super.key});

  @override
  State<MotorbikeListScreen> createState() => _MotorbikeListScreenState();
}

class _MotorbikeListScreenState extends State<MotorbikeListScreen> {
  // Opens popup to add a new motorbike.
  void showAddBikeDialog() {
    final plateController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Motorbike'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: plateController,
                decoration: const InputDecoration(labelText: 'Plate (e.g. 3C-9012)'),
              ),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Daily Price (\$)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                // Convert text to number and check that inputs are valid.
                double? price = double.tryParse(priceController.text.trim());
                if (plateController.text.trim().isNotEmpty && price != null && price > 0) {
                  setState(() {
                    motorbikeService.add(plateController.text, price);
                  });
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // Switches between the 3 bottom tabs: 0 = Home, 1 = Bikes, 2 = Customers.
  void goToTab(int index) {
    if (index == 0) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else if (index == 2) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const CustomerListScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bikes = motorbikeService.motorbikes;

    return Scaffold(
      appBar: AppBar(title: const Text('Motorbikes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (bikes.isEmpty) const Text('No motorbikes'),

          // Show one card for each motorbike.
          for (final bike in bikes)
            Card(
              color: AppColors.surface,
              child: ListTile(
                title: Text(
                  bike.plateNumber,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('${formatMoney(bike.dailyPrice)} / day'),
                trailing: Text(
                  bike.isAvailable ? 'Available' : 'Rented',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: bike.isAvailable ? Colors.green : Colors.orange,
                  ),
                ),
              ),
            ),
        ],
      ),
      // Yellow circle "+" button.
      floatingActionButton: FloatingActionButton(
        onPressed: showAddBikeDialog,
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.text,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
      // Bottom tab bar (tab 1 = Bikes).
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.primary,
        currentIndex: 1,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.surface,
        onTap: goToTab,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.two_wheeler), label: 'Bikes'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Customers'),
        ],
      ),
    );
  }
}
