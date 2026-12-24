// A bike can only be available or rented.
enum MotorbikeStatus { available, rented }

// Shape of one motorbike.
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

  // Quick check: true if the bike is ready to rent.
  bool get isAvailable {
    return status == MotorbikeStatus.available;
  }
}
