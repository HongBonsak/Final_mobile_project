import '../model/motorbike.dart';

class MotorbikeService {
  final List<Motorbike> _motorbikes = [];

  List<Motorbike> get all => List.unmodifiable(_motorbikes);

  List<Motorbike> get available =>
      _motorbikes.where((b) => b.isAvailable).toList();

  List<Motorbike> get rented =>
      _motorbikes.where((b) => !b.isAvailable).toList();

  Motorbike add({required String plateNumber, required double dailyPrice}) {
    final cleanPlate = plateNumber.trim().toUpperCase();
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
