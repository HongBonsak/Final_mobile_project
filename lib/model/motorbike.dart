enum MotorbikeStatus { available, rented }

class Motorbike {
  Motorbike({
    required this.id,
    required this.plateNumber,
    required this.dailyPrice,
    this.status = MotorbikeStatus.available,
  });

  final String id;
  final String plateNumber;
  final double dailyPrice;
  MotorbikeStatus status;

  bool get isAvailable => status == MotorbikeStatus.available;
}
