import '../model/motorbike.dart';

// Stores and manages the list of motorbikes.
class MotorbikeService {
  List<Motorbike> motorbikes = [];

  // Returns only bikes that are ready to rent.
  List<Motorbike> get available {
    List<Motorbike> result = [];
    for (final bike in motorbikes) {
      if (bike.isAvailable) {
        result.add(bike);
      }
    }
    return result;
  }

  // Returns only bikes that are currently rented.
  List<Motorbike> get rented {
    List<Motorbike> result = [];
    for (final bike in motorbikes) {
      if (!bike.isAvailable) {
        result.add(bike);
      }
    }
    return result;
  }

  // Adds a new motorbike to the list.
  Motorbike add(String plateNumber, double dailyPrice) {
    final bike = Motorbike(
      id: 'M${motorbikes.length + 1}',
      plateNumber: plateNumber.trim().toUpperCase(),
      dailyPrice: dailyPrice,
    );
    motorbikes.add(bike);
    return bike;
  }
}
