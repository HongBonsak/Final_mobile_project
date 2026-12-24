import 'package:flutter/material.dart';
import '../app_services.dart';
import '../main.dart';
import '../navigation.dart';
import 'common.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  // Connect to shared app data.
  final AppServices services = AppServices.instance;

  // Opens popup to add a new customer.
  void showAddCustomerDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Customer'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone'),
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
                // Only save if both Name and Phone are not empty.
                if (nameController.text.trim().isNotEmpty &&
                    phoneController.text.trim().isNotEmpty) {
                  setState(() {
                    services.customers.add(nameController.text, phoneController.text);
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
    final customers = services.customers.customers;

    return Scaffold(
      appBar: AppBar(title: const Text('Customers')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (customers.isEmpty) const Text('No customers'),

          // Show one card for each customer.
          for (final customer in customers)
            Card(
              color: AppColors.surface,
              child: ListTile(
                title: Text(
                  customer.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(customer.phone),
              ),
            ),
        ],
      ),
      // Yellow circle "+" button.
      floatingActionButton: AddFab(onPressed: showAddCustomerDialog),
      // Bottom tab bar (tab 2 = Customers).
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 2,
        onTabSelected: (index) {
          goToTab(context, index);
        },
      ),
    );
  }
}
