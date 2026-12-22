import 'package:flutter/material.dart';
import 'package:moto_rent/moto_rent.dart';
import '../app_services.dart';
import '../main.dart';
import '../navigation.dart';
import 'common.dart';
import 'rental_detail_screen.dart';
import 'rental_form_screen.dart';

class RentalListScreen extends StatefulWidget {
  const RentalListScreen({super.key});

  @override
  State<RentalListScreen> createState() => _RentalListScreenState();
}

class _RentalListScreenState extends State<RentalListScreen> {
  final services = AppServices.instance;

  Future<void> _openForm() async {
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

  @override
  Widget build(BuildContext context) {
    final rentals = services.rentals.all.reversed.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Rentals')),
      body: rentals.isEmpty
          ? const Center(child: Text('No rentals'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: rentals.length,
              itemBuilder: (context, index) {
                final rental = rentals[index];
                final label = rental.isReturned
                    ? 'Returned'
                    : (rental.isPaid ? 'Paid' : 'Unpaid');
                final color = rental.isReturned
                    ? AppColors.background
                    : (rental.isPaid ? AppColors.primary : AppColors.accent);
                final textColor = (!rental.isReturned && rental.isPaid)
                    ? Colors.white
                    : AppColors.text;

                return Card(
                  color: AppColors.surface,
                  child: ListTile(
                    leading: const Icon(Icons.receipt_long, color: AppColors.primary),
                    title: Text(rental.customer.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${rental.motorbike.plateNumber} | ${formatMoney(rental.totalFee)}'),
                    trailing: StatusBadge(label: label, color: color, textColor: textColor),
                    onTap: () => _openRental(rental),
                  ),
                );
              },
            ),
      floatingActionButton: AddFab(onPressed: _openForm),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 3,
        onTabSelected: (index) => goToTab(context, index),
      ),
    );
  }
}
