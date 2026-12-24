import 'package:flutter/material.dart';
import '../app_services.dart';
import '../main.dart';
import '../navigation.dart';
import 'common.dart';

// Bikes tab: list of all motorbikes.
class MotorbikeListScreen extends StatefulWidget {
  const MotorbikeListScreen({super.key});

  @override
  State<MotorbikeListScreen> createState() => _MotorbikeListScreenState();
}

class _MotorbikeListScreenState extends State<MotorbikeListScreen> {
  final AppServices services = AppServices.instance;

  // Popup form to add a new bike.
  void _showAddBikeDialog() {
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
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                // Save only if plate is filled and price is above 0.
                double? price = double.tryParse(priceController.text.trim());
                if (plateController.text.trim().isNotEmpty && price != null && price > 0) {
                  setState(() {
                    services.motorbikes.add(
                      plateNumber: plateController.text,
                      dailyPrice: price,
                    );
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

  // Build the bike list.
  @override
  Widget build(BuildContext context) {
    final bikes = services.motorbikes.all;

    return Scaffold(
      appBar: AppBar(title: const Text('Motorbikes')),
      body: bikes.isEmpty
          ? const Center(child: Text('No motorbikes'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: bikes.length,
              itemBuilder: (context, index) {
                final bike = bikes[index];
                return Card(
                  color: AppColors.surface,
                  child: ListTile(
                    leading: const Icon(Icons.two_wheeler, color: AppColors.primary),
                    title: Text(
                      bike.plateNumber,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('\$${bike.dailyPrice.toStringAsFixed(2)} / day'),
                    trailing: StatusBadge(
                      label: bike.isAvailable ? 'Available' : 'Rented',
                      color: bike.isAvailable ? AppColors.primary : AppColors.accent,
                      textColor: bike.isAvailable ? Colors.white : AppColors.text,
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: AddFab(onPressed: _showAddBikeDialog),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 1,
        onTabSelected: (index) => goToTab(context, index),
      ),
    );
  }
}
