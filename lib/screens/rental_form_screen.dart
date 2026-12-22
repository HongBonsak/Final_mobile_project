import 'package:flutter/material.dart';
import 'package:moto_rent/moto_rent.dart';
import '../app_services.dart';
import 'common.dart';

class RentalFormScreen extends StatefulWidget {
  const RentalFormScreen({super.key});

  @override
  State<RentalFormScreen> createState() => _RentalFormScreenState();
}

class _RentalFormScreenState extends State<RentalFormScreen> {
  final services = AppServices.instance;
  Customer? _customer;
  Motorbike? _bike;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 1));
  String? _error;

  int get _days {
    final diff = _endDate.difference(_startDate).inDays;
    return diff < 1 ? 1 : diff;
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
    });
  }

  void _create() {
    if (_customer == null || _bike == null) {
      setState(() => _error = 'Select a customer and a motorbike');
      return;
    }
    try {
      services.rentals.createRental(_customer!, _bike!, _startDate, _endDate);
      Navigator.of(context).pop();
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final customers = services.customers.all;
    final availableBikes = services.motorbikes.available;
    final total = _bike == null ? 0.0 : _days * _bike!.dailyPrice;

    return Scaffold(
      appBar: AppBar(title: const Text('New Rental')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<Customer>(
            value: _customer,
            decoration: const InputDecoration(labelText: 'Customer', filled: true),
            items: customers
                .map((c) => DropdownMenuItem(value: c, child: Text('${c.name} (${c.phone})')))
                .toList(),
            onChanged: (value) => setState(() => _customer = value),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<Motorbike>(
            value: _bike,
            decoration: const InputDecoration(labelText: 'Motorbike', filled: true),
            items: availableBikes
                .map((b) => DropdownMenuItem(
                      value: b,
                      child: Text('${b.plateNumber} (${formatMoney(b.dailyPrice)}/day)'),
                    ))
                .toList(),
            onChanged: (value) => setState(() => _bike = value),
          ),
          const SizedBox(height: 16),
          ListTile(
            tileColor: Colors.white,
            title: const Text('Start date'),
            subtitle: Text(formatDate(_startDate)),
            trailing: const Icon(Icons.calendar_today),
            onTap: () => _pickDate(isStart: true),
          ),
          const SizedBox(height: 8),
          ListTile(
            tileColor: Colors.white,
            title: const Text('End date'),
            subtitle: Text(formatDate(_endDate)),
            trailing: const Icon(Icons.calendar_today),
            onTap: () => _pickDate(isStart: false),
          ),
          const SizedBox(height: 16),
          Text(
            'Total ($_days day(s)): ${formatMoney(total)}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ],
          const SizedBox(height: 20),
          AppButton(label: 'Create Rental', onPressed: _create),
        ],
      ),
    );
  }
}
