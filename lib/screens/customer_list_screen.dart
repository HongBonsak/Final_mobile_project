import 'package:flutter/material.dart';
import 'package:moto_rent/moto_rent.dart';
import '../app_services.dart';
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
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Add a customer, or edit [customer] when it is given.
  Future<void> _openForm({Customer? customer}) async {
    final message = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (context) => CustomerFormScreen(customer: customer)),
    );
    if (!mounted) return;
    setState(() {});
    if (message != null) showAppSnackBar(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final customers = services.customers.search(_searchController.text);
    return Scaffold(
      appBar: AppBar(title: const Text('Customers')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: AppTextField(
              hintText: 'Search name or phone',
              prefixIcon: Icons.search,
              controller: _searchController,
              onChanged: (text) => setState(() {}),
            ),
          ),
          Expanded(
            child: customers.isEmpty
                ? const EmptyState(icon: Icons.people_outline, message: 'No customers')
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      for (final customer in customers)
                        CustomerTile(
                          customer: customer,
                          onTap: () => _openForm(customer: customer),
                        ),
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: AddFab(onPressed: () => _openForm()),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 2,
        onTabSelected: (index) => goToTab(context, index),
      ),
    );
  }
}

class CustomerTile extends StatelessWidget {
  const CustomerTile({super.key, required this.customer, this.onTap});

  final Customer customer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppTile(
      title: customer.name,
      subtitle: customer.phone,
      icon: Icons.person,
      onTap: onTap,
    );
  }
}
