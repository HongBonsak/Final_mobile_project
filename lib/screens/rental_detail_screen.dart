import 'package:flutter/material.dart';
import 'package:moto_rent/moto_rent.dart';
import '../app_services.dart';
import '../main.dart';
import 'common.dart';

class RentalDetailScreen extends StatefulWidget {
  final Rental rental;

  const RentalDetailScreen({super.key, required this.rental});

  @override
  State<RentalDetailScreen> createState() => _RentalDetailScreenState();
}

class _RentalDetailScreenState extends State<RentalDetailScreen> {
  final AppServices services = AppServices.instance;

  void _markPaid() {
    setState(() {
      services.rentals.markPaid(widget.rental);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Marked as paid')),
    );
  }

  void _returnBike() {
    try {
      setState(() {
        services.rentals.returnMotorbike(widget.rental);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Motorbike returned')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final rental = widget.rental;

    return Scaffold(
      appBar: AppBar(title: Text('Rental ${rental.id}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: AppColors.surface,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customer: ${rental.customer.name}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text('Phone: ${rental.customer.phone}'),
                  Text('Motorbike: ${rental.motorbike.plateNumber}'),
                  Text(
                    'Dates: ${formatDate(rental.startDate)} - ${formatDate(rental.endDate)} (${rental.rentalDays} days)',
                  ),
                  const Divider(height: 24),
                  Text(
                    'Total Fee: ${formatMoney(rental.totalFee)}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text('Payment: ${rental.isPaid ? 'Paid' : 'Unpaid'}'),
                  Text('Status: ${rental.isReturned ? 'Returned' : 'Active'}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (rental.isActive) ...[
            if (!rental.isPaid)
              AppButton(label: 'Mark as Paid', onPressed: _markPaid),
            const SizedBox(height: 12),
            AppButton(
              label: 'Return Motorbike',
              isOutlined: true,
              onPressed: rental.isPaid ? _returnBike : null,
            ),
            if (!rental.isPaid)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Mark as paid first to return the motorbike.'),
              ),
          ] else
            const Text('This rental is completed.'),
        ],
      ),
    );
  }
}
