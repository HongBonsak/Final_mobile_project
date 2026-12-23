import 'package:flutter/material.dart';
import '../app_services.dart';
import '../model/customer.dart';
import '../model/helpers.dart';
import '../model/motorbike.dart';
import 'common.dart';

class RentalFormScreen extends StatefulWidget {
  const RentalFormScreen({super.key});

  @override
  State<RentalFormScreen> createState() => _RentalFormScreenState();
}

class _RentalFormScreenState extends State<RentalFormScreen> {
  final AppServices services = AppServices.instance;
  Customer? _selectedCustomer;
  Motorbike? _selectedBike;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 1));
  String? _error;

  int get _days {
    int diff = _endDate.difference(_startDate).inDays;
    if (diff < 1) {
      return 1;
    }
    return diff;
  }

  // Opens the text-only date input popup.
  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      initialEntryMode: DatePickerEntryMode.inputOnly,
    );

    if (picked == null) {
      return;
    }

    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
    });
  }

  void _create() {
    if (_selectedCustomer == null || _selectedBike == null) {
      setState(() {
        _error = 'Select a customer and a motorbike';
      });
      return;
    }

    try {
      services.rentals.createRental(
        _selectedCustomer!,
        _selectedBike!,
        _startDate,
        _endDate,
      );
      Navigator.of(context).pop();
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final customers = services.customers.all;
    final availableBikes = services.motorbikes.available;
    double total = 0.0;
    if (_selectedBike != null) {
      total = _days * _selectedBike!.dailyPrice;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('New Rental')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<Customer>(
            value: _selectedCustomer,
            decoration: const InputDecoration(
              labelText: 'Customer',
              filled: true,
            ),
            items: customers.map((customer) {
              return DropdownMenuItem(
                value: customer,
                child: Text('${customer.name} (${customer.phone})'),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedCustomer = value;
              });
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<Motorbike>(
            value: _selectedBike,
            decoration: const InputDecoration(
              labelText: 'Motorbike',
              filled: true,
            ),
            items: availableBikes.map((bike) {
              return DropdownMenuItem(
                value: bike,
                child: Text(
                  '${bike.plateNumber} (${formatMoney(bike.dailyPrice)}/day)',
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedBike = value;
              });
            },
          ),
          const SizedBox(height: 16),
          ListTile(
            tileColor: Colors.white,
            title: const Text('Start date'),
            subtitle: Text(formatDate(_startDate)),
            trailing: const Icon(Icons.calendar_today),
            onTap: () => _pickDate(true),
          ),
          const SizedBox(height: 8),
          ListTile(
            tileColor: Colors.white,
            title: const Text('End date'),
            subtitle: Text(formatDate(_endDate)),
            trailing: const Icon(Icons.calendar_today),
            onTap: () => _pickDate(false),
          ),
          const SizedBox(height: 16),
          Text(
            'Total ($_days day(s)): ${formatMoney(total)}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ),
          const SizedBox(height: 20),
          AppButton(label: 'Create Rental', onPressed: _create),
        ],
      ),
    );
  }
}
