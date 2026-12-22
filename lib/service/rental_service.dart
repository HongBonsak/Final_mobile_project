import '../model/customer.dart';
import '../model/motorbike.dart';
import '../model/rental.dart';
import 'motorbike_service.dart';

class RentalService {
  final MotorbikeService motorbikes;
  final List<Rental> _rentals = [];

  RentalService({required this.motorbikes});

  List<Rental> get all {
    return List.unmodifiable(_rentals);
  }

  List<Rental> get activeRentals {
    List<Rental> result = [];
    for (final rental in _rentals) {
      if (rental.isActive) {
        result.add(rental);
      }
    }
    return result;
  }

  List<Rental> get completedRentals {
    List<Rental> result = [];
    for (final rental in _rentals) {
      if (rental.isReturned) {
        result.add(rental);
      }
    }
    return result;
  }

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
