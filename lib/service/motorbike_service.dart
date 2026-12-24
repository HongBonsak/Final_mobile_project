import '../model/motorbike.dart';

// Stores and manages motorbikes.
class MotorbikeService {
  final List<Motorbike> _motorbikes = [];

  // Read-only list of all bikes.
  List<Motorbike> get all {
    return List.unmodifiable(_motorbikes);
  }

  // Only the bikes that can be rented.
  List<Motorbike> get available {
    List<Motorbike> result = [];
    for (final bike in _motorbikes) {
      if (bike.isAvailable) {
        result.add(bike);
      }
    }
    return result;
  }

  // Only the bikes that are rented out.
  List<Motorbike> get rented {
    List<Motorbike> result = [];
    for (final bike in _motorbikes) {
      if (!bike.isAvailable) {
        result.add(bike);
      }
    }
    return result;
  }

  // Check the input, then add a new bike.
  Motorbike add({required String plateNumber, required double dailyPrice}) {
    String cleanPlate = plateNumber.trim().toUpperCase();

    if (cleanPlate.isEmpty) {
      throw ArgumentError('Plate number is required');
    }
    if (dailyPrice <= 0) {
      throw ArgumentError('Daily price must be greater than 0');
    }

    final bike = Motorbike(
      id: 'M${_motorbikes.length + 1}',
      plateNumber: cleanPlate,
      dailyPrice: dailyPrice,
    );
    _motorbikes.add(bike);
    return bike;
  }
}
