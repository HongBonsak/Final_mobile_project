import 'package:flutter/material.dart';
import '../app_services.dart';
import '../main.dart';
import '../navigation.dart';
import 'common.dart';
import 'motorbike_form_screen.dart';

class MotorbikeListScreen extends StatefulWidget {
  const MotorbikeListScreen({super.key});

  @override
  State<MotorbikeListScreen> createState() => _MotorbikeListScreenState();
}

class _MotorbikeListScreenState extends State<MotorbikeListScreen> {
  final AppServices services = AppServices.instance;

  Future<void> _openForm() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const MotorbikeFormScreen()),
    );
    setState(() {});
  }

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
      floatingActionButton: AddFab(onPressed: _openForm),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 1,
        onTabSelected: (index) => goToTab(context, index),
      ),
    );
  }
}
