import 'package:flutter/material.dart';
import '../app_services.dart';
import '../main.dart';
import '../navigation.dart';
import 'common.dart';

// Customers tab: list of all customers.
class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final AppServices services = AppServices.instance;

  // Popup form to add a new customer.
  void _showAddCustomerDialog() {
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
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                // Save only if name and phone are filled.
                if (nameController.text.trim().isNotEmpty &&
                    phoneController.text.trim().isNotEmpty) {
                  setState(() {
                    services.customers.add(
                      name: nameController.text,
                      phone: phoneController.text,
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

  // Build the customer list.
  @override
  Widget build(BuildContext context) {
    final customers = services.customers.all;

    return Scaffold(
      appBar: AppBar(title: const Text('Customers')),
      body: customers.isEmpty
          ? const Center(child: Text('No customers'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: customers.length,
              itemBuilder: (context, index) {
                final customer = customers[index];
                return Card(
                  color: AppColors.surface,
                  child: ListTile(
                    leading: const Icon(Icons.person, color: AppColors.primary),
                    title: Text(
                      customer.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(customer.phone),
                  ),
                );
              },
            ),
      floatingActionButton: AddFab(onPressed: _showAddCustomerDialog),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 2,
        onTabSelected: (index) => goToTab(context, index),
      ),
    );
  }
}
