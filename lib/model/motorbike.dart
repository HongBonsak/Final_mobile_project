/// Type of motorbike. The type decides two shop rules:
///  - [minimumDays]: shortest rental allowed for this type
///  - [lateFeePercent]: late fee per day, as a percent of the daily price
///    (150 means 1.5 x the daily price, 200 means 2 x)
enum MotorbikeType {
  scooter('Scooter', 1, 150),
  manual('Manual', 1, 150),
  big('Big bike', 2, 200);

  const MotorbikeType(this.label, this.minimumDays, this.lateFeePercent);

  final String label;
  final int minimumDays;
  final int lateFeePercent;
}

enum MotorbikeStatus { available, rented }

class Motorbike {
  Motorbike(
    this.id,
    String plateNumber,
    int dailyPriceCents, {
    MotorbikeType type = MotorbikeType.scooter,
  })  : _plateNumber = normalizePlate(plateNumber),
        _dailyPriceCents = _checkPrice(dailyPriceCents),
        _type = type;

  final String id;
  String _plateNumber;
  int _dailyPriceCents;
  MotorbikeType _type;
  MotorbikeStatus _status = MotorbikeStatus.available;

  String get plateNumber => _plateNumber;
  int get dailyPriceCents => _dailyPriceCents;
  MotorbikeType get type => _type;
  MotorbikeStatus get status => _status;
  bool get isAvailable => _status == MotorbikeStatus.available;
  bool get isRented => _status == MotorbikeStatus.rented;

  /// Changes the details (the owner edits a motorbike). Everything is checked
  /// first, so nothing changes if one value is not valid.
  /// Old rentals keep the price and type of the day they were created.
  void update({String? plateNumber, MotorbikeType? type, int? dailyPriceCents}) {
    final newPlate = plateNumber == null ? _plateNumber : normalizePlate(plateNumber);
    final newPrice =
        dailyPriceCents == null ? _dailyPriceCents : _checkPrice(dailyPriceCents);
    _plateNumber = newPlate;
    _dailyPriceCents = newPrice;
    _type = type ?? _type;
  }

  /// Called by RentalService when a rental is created.
  void markRented() {
    if (isRented) throw StateError('Motorbike is already rented');
    _status = MotorbikeStatus.rented;
  }

  /// Called by RentalService when the motorbike is returned.
  void markAvailable() {
    if (isAvailable) throw StateError('Motorbike is already available');
    _status = MotorbikeStatus.available;
  }

  /// " 1a-1234 " -> "1A-1234". Throws [ArgumentError] when not valid.
  static String normalizePlate(String raw) {
    final plate = raw.trim().toUpperCase();
    if (plate.isEmpty) throw ArgumentError('Plate number is required');
    if (!RegExp(r'^[A-Z0-9][A-Z0-9-]{3,11}$').hasMatch(plate)) {
      throw ArgumentError('Plate number is not valid (example: 1A-1234)');
    }
    return plate;
  }

  static int _checkPrice(int cents) {
    if (cents <= 0) throw ArgumentError('Daily price must be more than 0');
    if (cents > 100000) throw ArgumentError('Daily price is too high (maximum \$1000.00)');
    return cents;
  }
}
