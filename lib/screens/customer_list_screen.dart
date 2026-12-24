import 'package:flutter/material.dart';
import '../main.dart';
import 'home_screen.dart';
import 'motorbike_list_screen.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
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
                    customerService.add(nameController.text, phoneController.text);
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

  // Switches between the 3 bottom tabs: 0 = Home, 1 = Bikes, 2 = Customers.
  void goToTab(int index) {
    if (index == 0) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else if (index == 1) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const MotorbikeListScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final customers = customerService.customers;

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
      floatingActionButton: FloatingActionButton(
        onPressed: showAddCustomerDialog,
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.text,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
      // Bottom tab bar (tab 2 = Customers).
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.primary,
        currentIndex: 2,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.surface,
        onTap: goToTab,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.two_wheeler), label: 'Bikes'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Customers'),
        ],
      ),
    );
  }
}
