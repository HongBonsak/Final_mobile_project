import 'helpers.dart';
import 'motorbike.dart';

/// The fee rules of one rental (all money in cents). A rental keeps one
/// FeeQuote made on the day it was created, so changing a motorbike later
/// never changes an old rental. The New Rental screen uses it to show the
/// total fee before the rental is saved.
///
///  1. rental fee = days x daily price      (days = end date - start date,
///     and a same-day rental counts as 1 day)
///  2. discount   = 10% from 7 days, 20% from 30 days
///  3. late fee   = late days x daily price x lateFeePercent of the bike type
///  4. minimum days: 1 (big bike: 2). Maximum: 365 days
class FeeQuote {
  FeeQuote({
    required this.bikeType,
    required this.dailyPriceCents,
    required DateTime startDate,
    required DateTime endDate,
  })  : startDate = dateOnly(startDate),
        endDate = dateOnly(endDate) {
    if (dailyPriceCents <= 0) {
      throw ArgumentError('Daily price must be more than 0');
    }
    if (this.endDate.isBefore(this.startDate)) {
      throw ArgumentError('End date cannot be before start date');
    }
    if (rentalDays < bikeType.minimumDays) {
      throw ArgumentError(
        '${bikeType.label} rental must be at least ${bikeType.minimumDays} days',
      );
    }
    if (rentalDays > maxRentalDays) {
      throw ArgumentError('Rental cannot be longer than $maxRentalDays days');
    }
  }

  static const int maxRentalDays = 365;

  final MotorbikeType bikeType;
  final int dailyPriceCents;
  final DateTime startDate;
  final DateTime endDate;

  int get rentalDays {
    final days = daysBetween(startDate, endDate);
    return days < 1 ? 1 : days;
  }

  int get baseFeeCents => rentalDays * dailyPriceCents;

  int get discountPercent {
    if (rentalDays >= 30) return 20;
    if (rentalDays >= 7) return 10;
    return 0;
  }

  /// Rounded to the nearest cent (half up).
  int get discountCents => (baseFeeCents * discountPercent + 50) ~/ 100;

  /// Fee for the booked days, after the discount (without late fee).
  int get rentalFeeCents => baseFeeCents - discountCents;

  int get lateFeePerDayCents => (dailyPriceCents * bikeType.lateFeePercent + 50) ~/ 100;

  /// Days after the end date, counted until [day].
  int lateDaysUntil(DateTime day) {
    final days = daysBetween(endDate, day);
    return days > 0 ? days : 0;
  }

  int lateFeeUntil(DateTime day) => lateDaysUntil(day) * lateFeePerDayCents;
}
