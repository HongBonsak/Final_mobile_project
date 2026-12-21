import 'package:flutter/material.dart';
import 'package:moto_rent/moto_rent.dart';
import '../app_services.dart';
import '../main.dart';
import 'common.dart';

class RentalFormScreen extends StatefulWidget {
  const RentalFormScreen({super.key});

  @override
  State<RentalFormScreen> createState() => _RentalFormScreenState();
}

class _RentalFormScreenState extends State<RentalFormScreen> {
  final AppServices services = AppServices.instance;
  Customer? _customer;
  Motorbike? _bike;
  DateTime? _start;
  DateTime? _end;
  String? _error;

  void _create() {
    final customer = _customer;
    final bike = _bike;
    final start = _start;
    final end = _end;
    if (customer == null || bike == null || start == null || end == null) {
      setState(() => _error = 'Select a customer, a motorbike and both dates');
      return;
    }
    try {
      final rental = services.rentals.createRental(customer, bike, start, end);
      services.save();
      Navigator.of(context).pop('Rental ${rental.id} created');
    } catch (error) {
      setState(() => _error = errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final customers = services.customers.all;
    final availableBikes = services.motorbikes.list(status: MotorbikeStatus.available);

    // The fee is calculated with the real rules (nothing is saved yet).
    FeeQuote? quote;
    String? quoteError;
    final bike = _bike;
    final start = _start;
    final end = _end;
    if (bike != null && start != null && end != null) {
      try {
        quote = services.rentals.calculateFee(bike, start, end);
      } catch (error) {
        quoteError = errorMessage(error);
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('New Rental')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppDropdown<Customer>(
            label: 'Customer',
            hintText: customers.isEmpty ? 'Add a customer first' : 'Select customer',
            value: _customer,
            items: customers,
            itemLabel: (item) => '${item.name} (${item.phone})',
            onChanged: (value) => setState(() => _customer = value),
          ),
          const SizedBox(height: 16),
          AppDropdown<Motorbike>(
            label: 'Motorbike',
            hintText: availableBikes.isEmpty ? 'No motorbike available' : 'Select motorbike',
            value: _bike,
            items: availableBikes,
            itemLabel: (item) =>
                '${item.plateNumber} (${formatCents(item.dailyPriceCents)} / day)',
            onChanged: (value) => setState(() => _bike = value),
          ),
          const SizedBox(height: 16),
          DateField(
            label: 'Start date',
            value: _start,
            onChanged: (date) => setState(() => _start = date),
          ),
          const SizedBox(height: 16),
          DateField(
            label: 'End date',
            value: _end,
            onChanged: (date) => setState(() => _end = date),
          ),
          const SizedBox(height: 16),
          TotalFeeBox(quote: quote, message: quoteError),
          ErrorMessage(message: _error),
          const SizedBox(height: 8),
          AppButton(label: 'Create Rental', onPressed: _create),
        ],
      ),
    );
  }
}

/// Shows the total fee before the rental is created.
class TotalFeeBox extends StatelessWidget {
  const TotalFeeBox({super.key, this.quote, this.message});

  final FeeQuote? quote;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final current = quote;
    final lines = <String>[];
    var total = '';
    if (current != null) {
      final days = current.rentalDays;
      lines.add(
        '$days day${days == 1 ? '' : 's'} × ${formatCents(current.dailyPriceCents)} / day',
      );
      if (current.discountPercent > 0) {
        lines.add(
          'Discount ${current.discountPercent}%: -${formatCents(current.discountCents)}',
        );
      }
      total = formatCents(current.rentalFeeCents);
    } else {
      lines.add(message ?? 'Select a motorbike and both dates');
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total fee',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent),
                ),
                const SizedBox(height: 4),
                for (final line in lines)
                  Text(line, style: const TextStyle(fontSize: 12, color: AppColors.surface)),
              ],
            ),
          ),
          Text(
            total,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}
