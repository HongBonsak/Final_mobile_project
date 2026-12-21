import '../model/helpers.dart';
import '../model/motorbike.dart';

class MotorbikeService {
  final List<Motorbike> _motorbikes = [];

  /// Adds a motorbike. The same plate number twice is not allowed.
  Motorbike add({
    required String plateNumber,
    required int dailyPriceCents,
    MotorbikeType type = MotorbikeType.scooter,
  }) {
    final bike = Motorbike(
      nextId('M', _motorbikes.map((m) => m.id)),
      plateNumber,
      dailyPriceCents,
      type: type,
    );
    _checkPlateIsFree(bike.plateNumber, except: null);
    _motorbikes.add(bike);
    return bike;
  }

  /// Edits a motorbike. Rules are the same as when adding. Nothing changes if
  /// one value is not valid. Old rentals keep their own price and type.
  void update(
    Motorbike bike, {
    String? plateNumber,
    MotorbikeType? type,
    int? dailyPriceCents,
  }) {
    if (plateNumber != null) {
      _checkPlateIsFree(Motorbike.normalizePlate(plateNumber), except: bike);
    }
    bike.update(plateNumber: plateNumber, type: type, dailyPriceCents: dailyPriceCents);
  }

  /// All motorbikes, or only the ones with [status] (the All/Available/Rented chips).
  List<Motorbike> list({MotorbikeStatus? status}) {
    if (status == null) return List.unmodifiable(_motorbikes);
    return _motorbikes.where((m) => m.status == status).toList();
  }

  int count(MotorbikeStatus status) => list(status: status).length;

  /// Replaces all motorbikes (used when saved data is loaded).
  void replaceAll(List<Motorbike> motorbikes) {
    _motorbikes
      ..clear()
      ..addAll(motorbikes);
  }

  void _checkPlateIsFree(String plate, {required Motorbike? except}) {
    if (_motorbikes.any((m) => m.plateNumber == plate && !identical(m, except))) {
      throw ArgumentError('Plate number already exists');
    }
  }
}
