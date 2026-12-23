enum MotorbikeStatus { available, rented }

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

  bool get isAvailable {
    return status == MotorbikeStatus.available;
  }
}
