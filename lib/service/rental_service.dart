import '../model/customer.dart';
import '../model/motorbike.dart';
import '../model/rental.dart';
import 'motorbike_service.dart';

// Creates and returns rentals.
class RentalService {
  final MotorbikeService motorbikes;
  final List<Rental> _rentals = [];

  RentalService({required this.motorbikes});

  // Read-only list of all rentals.
  List<Rental> get all {
    return List.unmodifiable(_rentals);
  }

  // Rentals that are not returned yet.
  List<Rental> get activeRentals {
    List<Rental> result = [];
    for (final rental in _rentals) {
      if (!rental.isReturned) {
        result.add(rental);
      }
    }
    return result;
  }

  // Create a rental and mark the bike as rented.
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

  // Close the rental and make the bike available again.
  void returnMotorbike(Rental rental) {
    rental.isReturned = true;
    rental.motorbike.status = MotorbikeStatus.available;
  }
}
