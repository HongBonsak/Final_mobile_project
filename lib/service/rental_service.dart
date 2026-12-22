import '../model/customer.dart';
import '../model/motorbike.dart';
import '../model/rental.dart';
import 'motorbike_service.dart';

class RentalService {
  RentalService({required this.motorbikes});

  final MotorbikeService motorbikes;
  final List<Rental> _rentals = [];

  List<Rental> get all => List.unmodifiable(_rentals);

  List<Rental> get activeRentals =>
      _rentals.where((r) => r.isActive).toList();

  List<Rental> get completedRentals =>
      _rentals.where((r) => r.isReturned).toList();

  Rental createRental(
    Customer customer,
    Motorbike bike,
    DateTime startDate,
    DateTime endDate,
  ) {
    if (!bike.isAvailable) {
      throw StateError('Motorbike is already rented');
    }
    if (endDate.isBefore(startDate)) {
      throw ArgumentError('End date cannot be before start date');
    }
    final rental = Rental(
      id: 'R${_rentals.length + 1}',
      customer: customer,
      motorbike: bike,
      startDate: startDate,
      endDate: endDate,
    );
    bike.status = MotorbikeStatus.rented;
    _rentals.add(rental);
    return rental;
  }

  void markPaid(Rental rental) {
    rental.isPaid = true;
  }

  void returnMotorbike(Rental rental) {
    if (!rental.isPaid) {
      throw StateError('Please mark as paid before returning');
    }
    rental.status = RentalStatus.returned;
    rental.motorbike.status = MotorbikeStatus.available;
  }
}
