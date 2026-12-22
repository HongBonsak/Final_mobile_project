import 'package:flutter/material.dart';
import '../app_services.dart';
import '../main.dart';
import '../navigation.dart';
import 'common.dart';
import 'customer_form_screen.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final AppServices services = AppServices.instance;

  Future<void> _openForm() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const CustomerFormScreen()),
    );
    setState(() {});
  }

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
      floatingActionButton: AddFab(onPressed: _openForm),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 2,
        onTabSelected: (index) => goToTab(context, index),
      ),
    );
  }
}
