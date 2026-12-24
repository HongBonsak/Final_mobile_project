import '../model/customer.dart';
import '../model/motorbike.dart';
import '../model/rental.dart';

// Stores and manages all rentals.
class RentalService {
  List<Rental> rentals = [];

  // Returns only rentals that have not been returned yet.
  List<Rental> get activeRentals {
    List<Rental> result = [];
    for (final rental in rentals) {
      if (!rental.isReturned) {
        result.add(rental);
      }
    }
    return result;
  }

  // Creates a new rental and marks the bike as rented.
  void createRental(
    Customer customer,
    Motorbike bike,
    DateTime startDate,
    DateTime endDate,
  ) {
    final rental = Rental(
      id: 'R${rentals.length + 1}',
      customer: customer,
      motorbike: bike,
      startDate: startDate,
      endDate: endDate,
    );
    bike.status = MotorbikeStatus.rented;
    rentals.add(rental);
  }

  // Marks the rental as returned and sets the bike back to available.
  void returnMotorbike(Rental rental) {
    rental.isReturned = true;
    rental.motorbike.status = MotorbikeStatus.available;
  }
}
