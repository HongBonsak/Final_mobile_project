enum WarningType {
  /// Rental is active and today is after the end date.
  lateReturn,

  /// Rental is late and there is still an unpaid balance.
  latePayment,

  /// Rental ends today or tomorrow and there is still an unpaid balance.
  dueSoon,
}

/// A message for the owner about one rental (shown on Home and Rental Detail).
class RentalWarning {
  const RentalWarning({
    required this.rentalId,
    required this.type,
    required this.message,
  });

  final String rentalId;
  final WarningType type;
  final String message;
}
