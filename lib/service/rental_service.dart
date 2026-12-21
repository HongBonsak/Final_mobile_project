import '../model/customer.dart';
import '../model/fee_quote.dart';
import '../model/helpers.dart';
import '../model/motorbike.dart';
import '../model/rental.dart';
import '../model/rental_warning.dart';
import 'motorbike_service.dart';

/// Gives "now". Tests pass a fixed date, the app uses DateTime.now.
typedef Clock = DateTime Function();

/// The numbers of the Home screen.
class ShopOverview {
  const ShopOverview({
    required this.availableBikes,
    required this.rentedBikes,
    required this.activeRentals,
    required this.unpaidBalanceCents,
  });

  final int availableBikes;
  final int rentedBikes;
  final int activeRentals;
  final int unpaidBalanceCents;
}

class RentalService {
  RentalService({required this.motorbikes, Clock? clock})
      : _clock = clock ?? DateTime.now;

  final MotorbikeService motorbikes;
  final Clock _clock;

  final List<Rental> _rentals = [];

  /// Today, as a date without hours.
  DateTime get today => dateOnly(_clock());

  /// Is this motorbike free (no active rental)?
  bool isMotorbikeAvailable(Motorbike bike) => bike.isAvailable;

  /// The fee of a rental that is not created yet (New Rental screen).
  /// Throws [ArgumentError] when the dates break a rule.
  FeeQuote calculateFee(Motorbike bike, DateTime start, DateTime end) {
    return FeeQuote(
      bikeType: bike.type,
      dailyPriceCents: bike.dailyPriceCents,
      startDate: start,
      endDate: end,
    );
  }

  /// Creates a rental (uses 3 objects: customer, motorbike, rental).
  /// Nothing changes if a rule fails:
  ///  - the motorbike must be available (StateError)
  ///  - dates must follow the fee rules (ArgumentError)
  Rental createRental(
    Customer customer,
    Motorbike bike,
    DateTime start,
    DateTime end,
  ) {
    if (!isMotorbikeAvailable(bike)) {
      throw StateError('Motorbike is already rented');
    }
    final rental = Rental(nextId('R', _rentals.map((r) => r.id)), customer, bike, start, end);
    bike.markRented();
    _rentals.add(rental);
    return rental;
  }

  /// Returns the motorbike. The balance (late fee included) must be 0.
  void returnMotorbike(Rental rental) {
    rental.markReturned(today);
    rental.motorbike.markAvailable();
  }

  /// All rentals, oldest first (used to save the data).
  List<Rental> get all => List.unmodifiable(_rentals);

  /// Newest first. Use [status] for the Active / Completed tabs.
  List<Rental> rentals({RentalStatus? status}) {
    final newestFirst = _rentals.reversed;
    if (status == null) return newestFirst.toList();
    return newestFirst.where((r) => r.status == status).toList();
  }

  /// All rentals of one customer (rental history), newest first.
  List<Rental> rentalsOf(Customer customer) =>
      rentals().where((r) => identical(r.customer, customer)).toList();

  /// Total unpaid balance of all active rentals (Home screen).
  int get unpaidBalanceCents {
    var total = 0;
    for (final rental in _rentals.where((r) => r.isActive)) {
      final balance = rental.balanceCents(today);
      if (balance > 0) total += balance;
    }
    return total;
  }

  ShopOverview overview() => ShopOverview(
        availableBikes: motorbikes.count(MotorbikeStatus.available),
        rentedBikes: motorbikes.count(MotorbikeStatus.rented),
        activeRentals: _rentals.where((r) => r.isActive).length,
        unpaidBalanceCents: unpaidBalanceCents,
      );

  /// Warnings for the owner about all active rentals.
  List<RentalWarning> warnings() {
    final result = <RentalWarning>[];
    for (final rental in rentals(status: RentalStatus.active)) {
      result.addAll(warningsFor(rental));
    }
    return result;
  }

  /// Warnings for one rental (empty for a returned rental).
  List<RentalWarning> warningsFor(Rental rental) {
    if (!rental.isActive) return const [];

    final now = today;
    final balance = rental.balanceCents(now);
    final result = <RentalWarning>[];

    if (rental.isOverdue(now)) {
      final days = rental.lateDays(now);
      result.add(RentalWarning(
        rentalId: rental.id,
        type: WarningType.lateReturn,
        message: 'Rental ${rental.id} is $days day${days == 1 ? '' : 's'} late. '
            'Late fee so far: ${formatCents(rental.lateFeeCents(now))}',
      ));
      if (balance > 0) {
        result.add(RentalWarning(
          rentalId: rental.id,
          type: WarningType.latePayment,
          message: 'Rental ${rental.id} has an unpaid balance of '
              '${formatCents(balance)} after the end date',
        ));
      }
    } else if (balance > 0) {
      final daysLeft = daysBetween(now, rental.endDate);
      if (daysLeft <= 1) {
        result.add(RentalWarning(
          rentalId: rental.id,
          type: WarningType.dueSoon,
          message: 'Rental ${rental.id} ends ${daysLeft == 0 ? 'today' : 'tomorrow'} '
              'and ${formatCents(balance)} is still unpaid',
        ));
      }
    }
    return result;
  }

  /// Replaces all rentals (used when saved data is loaded) and marks the
  /// motorbikes of active rentals as rented.
  void replaceAll(List<Rental> rentals) {
    _rentals
      ..clear()
      ..addAll(rentals);
    for (final rental in rentals.where((r) => r.isActive)) {
      if (rental.motorbike.isAvailable) rental.motorbike.markRented();
    }
  }
}
