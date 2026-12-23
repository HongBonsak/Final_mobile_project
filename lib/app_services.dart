import 'service/customer_service.dart';
import 'service/motorbike_service.dart';
import 'service/rental_service.dart';

// Holds all 3 services in one place so every screen shares the same data.
class AppServices {
  AppServices._();
  static final AppServices instance = AppServices._();

  final CustomerService customers = CustomerService();
  final MotorbikeService motorbikes = MotorbikeService();
  late final RentalService rentals = RentalService(motorbikes: motorbikes);

  // Sample data: 1 available bike, 1 rented bike.
  void loadDemoData() {
    if (customers.all.isNotEmpty || motorbikes.all.isNotEmpty) {
      return;
    }

    final sokha = customers.add(name: 'Sokha', phone: '012345678');

    final bike1 = motorbikes.add(plateNumber: '1A-1234', dailyPrice: 8.0);
    motorbikes.add(plateNumber: '2B-5678', dailyPrice: 10.0);

    final today = DateTime.now();
    rentals.createRental(sokha, bike1, today, today.add(const Duration(days: 3)));
  }
}
