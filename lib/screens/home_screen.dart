import 'package:flutter/material.dart';
import 'package:moto_rent/moto_rent.dart';
import '../app_services.dart';
import '../main.dart';
import '../navigation.dart';
import 'common.dart';
import 'rental_detail_screen.dart';
import 'rental_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final services = AppServices.instance;

  Future<void> _openNewRental() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const RentalFormScreen()),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openRental(Rental rental) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => RentalDetailScreen(rental: rental)),
    );
    if (mounted) setState(() {});
  }

  Widget _statCard(String label, int value, {bool dark = false}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: dark ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(color: dark ? Colors.white70 : AppColors.text),
            ),
            const SizedBox(height: 4),
            Text(
              '$value',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: dark ? Colors.white : AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = services.rentals.activeRentals;

    return Scaffold(
      appBar: AppBar(title: const Text('MotoRent')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _statCard('Available Bikes', services.motorbikes.available.length, dark: true),
              const SizedBox(width: 10),
              _statCard('Rented Bikes', services.motorbikes.rented.length),
            ],
          ),
          const SizedBox(height: 16),
          AppButton(label: '+ New Rental', onPressed: _openNewRental),
          const SizedBox(height: 24),
          const Text(
            'Active Rentals',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (active.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No active rentals')),
            ),
          for (final rental in active)
            Card(
              color: AppColors.surface,
              child: ListTile(
                leading: const Icon(Icons.receipt_long, color: AppColors.primary),
                title: Text(rental.customer.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${rental.motorbike.plateNumber} | ${formatMoney(rental.totalFee)}'),
                trailing: StatusBadge(
                  label: rental.isPaid ? 'Paid' : 'Unpaid',
                  color: rental.isPaid ? AppColors.primary : AppColors.accent,
                  textColor: rental.isPaid ? Colors.white : AppColors.text,
                ),
                onTap: () => _openRental(rental),
              ),
            ),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 0,
        onTabSelected: (index) => goToTab(context, index),
      ),
    );
  }
}
