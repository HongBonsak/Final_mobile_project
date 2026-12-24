import '../model/customer.dart';

// Stores and manages the list of customers.
class CustomerService {
  List<Customer> customers = [];

  // Adds a new customer to the list.
  Customer add(String name, String phone) {
    final customer = Customer(
      id: 'C${customers.length + 1}',
      name: name.trim(),
      phone: phone.trim(),
    );
    customers.add(customer);
    return customer;
  }
}
