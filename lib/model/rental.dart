import 'customer.dart';
import 'motorbike.dart';

class Rental {
  final String id;
  final Customer customer;
  final Motorbike motorbike;
  final DateTime startDate;
  final DateTime endDate;
  bool isReturned;

  Rental({
    required this.id,
    required this.customer,
    required this.motorbike,
    required this.startDate,
    required this.endDate,
    this.isReturned = false,
  });

  // Count how many days the customer rents the bike (minimum 1 day).
  int get rentalDays {
    int days = endDate.difference(startDate).inDays;
    if (days < 1) {
      return 1;
    }
    return days;
  }

  double get totalFee {
    return rentalDays * motorbike.dailyPrice;
  }
}
