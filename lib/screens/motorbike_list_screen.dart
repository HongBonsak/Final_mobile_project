import 'package:flutter/material.dart';
import '../app_services.dart';
import '../main.dart';
import '../model/helpers.dart';
import '../navigation.dart';
import 'common.dart';

class MotorbikeListScreen extends StatefulWidget {
  const MotorbikeListScreen({super.key});

  @override
  State<MotorbikeListScreen> createState() => _MotorbikeListScreenState();
}

class _MotorbikeListScreenState extends State<MotorbikeListScreen> {
  // Connect to shared app data.
  final AppServices services = AppServices.instance;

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
                    services.motorbikes.add(plateController.text, price);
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

  @override
  Widget build(BuildContext context) {
    final bikes = services.motorbikes.motorbikes;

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
      floatingActionButton: AddFab(onPressed: showAddBikeDialog),
      // Bottom tab bar (tab 1 = Bikes).
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 1,
        onTabSelected: (index) {
          goToTab(context, index);
        },
      ),
    );
  }
}
