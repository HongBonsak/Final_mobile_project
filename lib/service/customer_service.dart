import '../model/customer.dart';
import '../model/helpers.dart';

class CustomerService {
  final List<Customer> _customers = [];

  List<Customer> get all => List.unmodifiable(_customers);

  /// Adds a customer. Same phone number twice is not allowed.
  Customer add({required String name, required String phone}) {
    final customer = Customer(nextId('C', _customers.map((c) => c.id)), name, phone);
    _checkPhoneIsFree(customer.phone, except: null);
    _customers.add(customer);
    return customer;
  }

  /// Edits a customer. Rules are the same as when adding. Nothing changes if
  /// one value is not valid. Rentals stay linked to this customer.
  void update(Customer customer, {String? name, String? phone}) {
    if (phone != null) {
      _checkPhoneIsFree(Customer.normalizePhone(phone), except: customer);
    }
    customer.update(name: name, phone: phone);
  }

  /// Search by name or phone (not case sensitive). Empty text returns everyone.
  List<Customer> search(String query) {
    final text = query.trim().toLowerCase().replaceAll(' ', '');
    if (text.isEmpty) return all;
    return _customers
        .where((c) =>
            c.name.toLowerCase().replaceAll(' ', '').contains(text) ||
            c.phone.contains(text))
        .toList();
  }

  /// Replaces all customers (used when saved data is loaded).
  void replaceAll(List<Customer> customers) {
    _customers
      ..clear()
      ..addAll(customers);
  }

  void _checkPhoneIsFree(String phone, {required Customer? except}) {
    if (_customers.any((c) => c.phone == phone && !identical(c, except))) {
      throw ArgumentError('Phone number already exists');
    }
  }
}
