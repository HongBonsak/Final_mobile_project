// A bike is either available or rented.
enum MotorbikeStatus { available, rented }

// A motorbike that can be rented.
class Motorbike {
  final String id;
  final String plateNumber;
  final double dailyPrice;
  MotorbikeStatus status;

  Motorbike({
    required this.id,
    required this.plateNumber,
    required this.dailyPrice,
    this.status = MotorbikeStatus.available,
  });

  // True when the bike can be rented.
  bool get isAvailable {
    return status == MotorbikeStatus.available;
  }
}
