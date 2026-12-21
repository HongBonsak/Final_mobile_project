import 'package:flutter/material.dart';
import 'package:moto_rent/moto_rent.dart';
import '../app_services.dart';
import 'common.dart';

/// Add a customer, or edit one when [customer] is given (tap a customer in the list).
class CustomerFormScreen extends StatefulWidget {
  const CustomerFormScreen({super.key, this.customer});

  final Customer? customer;

  @override
  State<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends State<CustomerFormScreen> {
  final AppServices services = AppServices.instance;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    final customer = widget.customer;
    if (customer != null) {
      _nameController.text = customer.name;
      _phoneController.text = customer.phone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _save() {
    final customer = widget.customer;
    try {
      String message;
      if (customer == null) {
        final created = services.customers.add(
          name: _nameController.text,
          phone: _phoneController.text,
        );
        message = 'Customer ${created.name} added';
      } else {
        services.customers.update(
          customer,
          name: _nameController.text,
          phone: _phoneController.text,
        );
        message = 'Customer ${customer.name} updated';
      }
      services.save();
      Navigator.of(context).pop(message);
    } catch (error) {
      setState(() => _error = errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.customer != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Customer' : 'Add Customer')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CustomerForm(
            nameController: _nameController,
            phoneController: _phoneController,
          ),
          ErrorMessage(message: _error),
          const SizedBox(height: 8),
          AppButton(label: 'Save', onPressed: _save),
        ],
      ),
    );
  }
}

class CustomerForm extends StatelessWidget {
  const CustomerForm({
    super.key,
    required this.nameController,
    required this.phoneController,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppTextField(
          label: 'Name',
          hintText: 'Full name',
          controller: nameController,
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Phone number',
          hintText: 'e.g. 012345678',
          controller: phoneController,
          keyboardType: TextInputType.phone,
        ),
      ],
    );
  }
}
