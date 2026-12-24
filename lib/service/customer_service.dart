import '../model/customer.dart';

// Stores and manages customers.
class CustomerService {
  final List<Customer> _customers = [];

  // Read-only list of all customers.
  List<Customer> get all {
    return List.unmodifiable(_customers);
  }

  // Check the input, then add a new customer.
  Customer add({required String name, required String phone}) {
    String cleanName = name.trim();
    String cleanPhone = phone.trim();

    if (cleanName.isEmpty || cleanPhone.isEmpty) {
      throw ArgumentError('Name and phone are required');
    }

    final customer = Customer(
      id: 'C${_customers.length + 1}',
      name: cleanName,
      phone: cleanPhone,
    );
    _customers.add(customer);
    return customer;
  }
}
