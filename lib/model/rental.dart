import 'customer.dart';
import 'motorbike.dart';

enum RentalStatus { active, returned }

class Rental {
  final String id;
  final Customer customer;
  final Motorbike motorbike;
  final DateTime startDate;
  final DateTime endDate;
  RentalStatus status;
  bool isPaid;

  Rental({
    required this.id,
    required this.customer,
    required this.motorbike,
    required this.startDate,
    required this.endDate,
    this.status = RentalStatus.active,
    this.isPaid = false,
  });

  bool get isActive {
    return status == RentalStatus.active;
  }

  bool get isReturned {
    return status == RentalStatus.returned;
  }

  // Count how many days the customer rents the bike (minimum 1 day).
  int get rentalDays {
    int days = endDate.difference(startDate).inDays;
    if (days < 1) {
      return 1;
    }
    return days;
  }

  // Total fee = days x daily price.
  double get totalFee {
    return rentalDays * motorbike.dailyPrice;
  }
}
