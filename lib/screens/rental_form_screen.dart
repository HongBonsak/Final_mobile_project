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

  Customer? selectedCustomer;
  Motorbike? selectedBike;
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now().add(const Duration(days: 1));
  String errorMessage = '';

  // Calculate total days (minimum 1 day).
  int getRentalDays() {
    int days = endDate.difference(startDate).inDays;
    if (days < 1) {
      return 1;
    }
    return days;
  }

  // Opens a popup where the user can type a date.
  Future<void> pickDate(bool isStartDate) async {
    DateTime currentDate;
    if (isStartDate) {
      currentDate = startDate;
    } else {
      currentDate = endDate;
    }

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      initialEntryMode: DatePickerEntryMode.inputOnly,
    );

    if (picked == null) {
      return;
    }

    setState(() {
      if (isStartDate) {
        startDate = picked;
      } else {
        endDate = picked;
      }
    });
  }

  // Save the new rental when the user taps "Create Rental".
  void createRental() {
    if (selectedCustomer == null || selectedBike == null) {
      setState(() {
        errorMessage = 'Please select a customer and a motorbike.';
      });
      return;
    }

    try {
      services.rentals.createRental(
        selectedCustomer!,
        selectedBike!,
        startDate,
        endDate,
      );
      Navigator.of(context).pop();
    } catch (error) {
      setState(() {
        errorMessage = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Customer> customers = services.customers.all;
    List<Motorbike> availableBikes = services.motorbikes.available;

    // Build customer dropdown items using a simple for loop.
    List<DropdownMenuItem<Customer>> customerItems = [];
    for (Customer customer in customers) {
      customerItems.add(
        DropdownMenuItem<Customer>(
          value: customer,
          child: Text('${customer.name} (${customer.phone})'),
        ),
      );
    }

    // Build motorbike dropdown items using a simple for loop.
    List<DropdownMenuItem<Motorbike>> bikeItems = [];
    for (Motorbike bike in availableBikes) {
      bikeItems.add(
        DropdownMenuItem<Motorbike>(
          value: bike,
          child: Text('${bike.plateNumber} (${formatMoney(bike.dailyPrice)}/day)'),
        ),
      );
    }

    // Calculate total price.
    int days = getRentalDays();
    double total = 0.0;
    if (selectedBike != null) {
      total = days * selectedBike!.dailyPrice;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('New Rental')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Customer dropdown
          DropdownButtonFormField<Customer>(
            initialValue: selectedCustomer,
            decoration: const InputDecoration(
              labelText: 'Customer',
              filled: true,
            ),
            items: customerItems,
            onChanged: (Customer? value) {
              setState(() {
                selectedCustomer = value;
              });
            },
          ),
          const SizedBox(height: 16),

          // Motorbike dropdown
          DropdownButtonFormField<Motorbike>(
            initialValue: selectedBike,
            decoration: const InputDecoration(
              labelText: 'Motorbike',
              filled: true,
            ),
            items: bikeItems,
            onChanged: (Motorbike? value) {
              setState(() {
                selectedBike = value;
              });
            },
          ),
          const SizedBox(height: 16),

          // Start date button
          ListTile(
            tileColor: Colors.white,
            title: const Text('Start date'),
            subtitle: Text(formatDate(startDate)),
            trailing: const Icon(Icons.calendar_today),
            onTap: () {
              pickDate(true);
            },
          ),
          const SizedBox(height: 8),

          // End date button
          ListTile(
            tileColor: Colors.white,
            title: const Text('End date'),
            subtitle: Text(formatDate(endDate)),
            trailing: const Icon(Icons.calendar_today),
            onTap: () {
              pickDate(false);
            },
          ),
          const SizedBox(height: 16),

          // Total price text
          Text(
            'Total ($days day(s)): ${formatMoney(total)}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          // Show error message only if there is one
          if (errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                errorMessage,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          const SizedBox(height: 20),

          // Create button
          AppButton(
            label: 'Create Rental',
            onPressed: createRental,
          ),
        ],
      ),
    );
  }
}