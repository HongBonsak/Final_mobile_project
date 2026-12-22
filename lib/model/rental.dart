import 'customer.dart';
import 'motorbike.dart';

enum RentalStatus { active, returned }

class Rental {
  Rental({
    required this.id,
    required this.customer,
    required this.motorbike,
    required this.startDate,
    required this.endDate,
    this.status = RentalStatus.active,
    this.isPaid = false,
  });

  final String id;
  final Customer customer;
  final Motorbike motorbike;
  final DateTime startDate;
  final DateTime endDate;
  RentalStatus status;
  bool isPaid;

  bool get isActive => status == RentalStatus.active;
  bool get isReturned => status == RentalStatus.returned;

  int get rentalDays {
    final days = endDate.difference(startDate).inDays;
    return days < 1 ? 1 : days;
  }

  double get totalFee => rentalDays * motorbike.dailyPrice;
}
