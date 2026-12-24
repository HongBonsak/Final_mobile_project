import 'service/customer_service.dart';
import 'service/motorbike_service.dart';
import 'service/rental_service.dart';

// Holds one shared copy of all 3 services so every screen uses the same data.
class AppServices {
  AppServices._();
  static final AppServices instance = AppServices._();

  final CustomerService customers = CustomerService();
  final MotorbikeService motorbikes = MotorbikeService();
  final RentalService rentals = RentalService();

  // Adds sample data when the app first starts.
  void loadDemoData() {
    final sokha = customers.add('Sokha', '012345678');
    final bike1 = motorbikes.add('1A-1234', 8.0);
    motorbikes.add('2B-5678', 10.0);

    final today = DateTime.now();
    rentals.createRental(sokha, bike1, today, today.add(const Duration(days: 3)));
  }
}
