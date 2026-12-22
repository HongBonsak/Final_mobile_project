import 'package:moto_rent/moto_rent.dart';

// This class holds our 3 services in one place.
// Every screen uses AppServices.instance to share the same data.
class AppServices {
  AppServices._();
  static final AppServices instance = AppServices._();

  final CustomerService customers = CustomerService();
  final MotorbikeService motorbikes = MotorbikeService();
  late final RentalService rentals = RentalService(motorbikes: motorbikes);

  // Add sample data when the app first opens.
  void loadDemoData() {
    if (customers.all.isNotEmpty || motorbikes.all.isNotEmpty) {
      return;
    }

    final dara = customers.add(name: 'Dara', phone: '098765432');
    final sokha = customers.add(name: 'Sokha', phone: '012345678');

    final bike1 = motorbikes.add(plateNumber: '1A-1234', dailyPrice: 8.0);
    motorbikes.add(plateNumber: '2B-5678', dailyPrice: 10.0);
    motorbikes.add(plateNumber: '3C-9012', dailyPrice: 7.0);
    final bike4 = motorbikes.add(plateNumber: '4D-3456', dailyPrice: 12.0);

    final today = DateTime.now();
    rentals.createRental(sokha, bike1, today, today.add(const Duration(days: 3)));
    rentals.createRental(dara, bike4, today, today.add(const Duration(days: 2)));
  }
}
