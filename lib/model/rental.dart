import 'customer.dart';
import 'fee_quote.dart';
import 'helpers.dart';
import 'motorbike.dart';
import 'payment.dart';

enum RentalStatus { active, returned }

/// One rental of one motorbike by one customer.
///
/// Relations: a rental knows its [customer] and its [motorbike] (aggregation:
/// they exist without the rental) and owns its [payments] (composition).
///
/// Money: total fee = rental fee - discount + late fee, balance = total - paid.
/// The customer always pays the full balance in one payment (no partial payment).
class Rental {
  Rental(
    this.id,
    this.customer,
    this.motorbike,
    DateTime startDate,
    DateTime endDate,
  ) : quote = FeeQuote(
          bikeType: motorbike.type,
          dailyPriceCents: motorbike.dailyPriceCents,
          startDate: startDate,
          endDate: endDate,
        );

  /// Used only to load saved data (the rental already has a history).
  Rental.restore({
    required this.id,
    required this.customer,
    required this.motorbike,
    required this.quote,
    required RentalStatus status,
    DateTime? returnedDate,
    List<Payment> payments = const [],
  })  : _status = status,
        _returnedDate = returnedDate == null ? null : dateOnly(returnedDate) {
    _payments.addAll(payments);
  }

  final String id;
  final Customer customer;
  final Motorbike motorbike;

  /// The fee rules, made on the day of the rental.
  final FeeQuote quote;

  RentalStatus _status = RentalStatus.active;
  DateTime? _returnedDate;
  final List<Payment> _payments = [];

  DateTime get startDate => quote.startDate;
  DateTime get endDate => quote.endDate;
  MotorbikeType get bikeType => quote.bikeType;
  int get dailyPriceCents => quote.dailyPriceCents;

  RentalStatus get status => _status;
  bool get isActive => _status == RentalStatus.active;
  bool get isReturned => _status == RentalStatus.returned;
  DateTime? get returnedDate => _returnedDate;
  List<Payment> get payments => List.unmodifiable(_payments);

  // ---- fees -------------------------------------------------------------

  int get rentalDays => quote.rentalDays;
  int get baseFeeCents => quote.baseFeeCents;
  int get discountPercent => quote.discountPercent;
  int get discountCents => quote.discountCents;
  int get rentalFeeCents => quote.rentalFeeCents;
  int get lateFeePerDayCents => quote.lateFeePerDayCents;

  /// Days after the end date. While active it counts until [today];
  /// after the return it is frozen at the return date.
  int lateDays(DateTime today) => quote.lateDaysUntil(_returnedDate ?? dateOnly(today));

  int lateFeeCents(DateTime today) => lateDays(today) * quote.lateFeePerDayCents;

  int totalFeeCents(DateTime today) => rentalFeeCents + lateFeeCents(today);

  int get paidCents => _payments.fold(0, (sum, p) => sum + p.amountCents);

  int balanceCents(DateTime today) => totalFeeCents(today) - paidCents;

  bool isOverdue(DateTime today) => isActive && dateOnly(today).isAfter(endDate);

  // ---- actions ----------------------------------------------------------

  /// Adds a payment. The customer pays the FULL balance only. Rules:
  ///  - a returned rental cannot receive payments (StateError)
  ///  - a fully paid rental cannot receive payments (StateError)
  ///  - the amount must be exactly the balance, not less, not more (ArgumentError)
  /// A rental can still get a second payment: if the customer keeps the bike
  /// after paying, the new late days make a new balance, paid in full again.
  void receivePayment(Payment payment, DateTime today) {
    if (isReturned) throw StateError('Rental already returned');
    final balance = balanceCents(today);
    if (balance <= 0) throw StateError('Rental is already fully paid');
    if (payment.amountCents != balance) {
      throw ArgumentError(
        'The customer must pay the full balance (${formatCents(balance)})',
      );
    }
    _payments.add(payment);
  }

  /// Returns the motorbike. Rules:
  ///  - only an active rental can be returned (StateError)
  ///  - the balance must be 0, late fee included (StateError)
  /// Returning early gives no refund.
  void markReturned(DateTime today) {
    if (isReturned) throw StateError('Rental already returned');
    final day = dateOnly(today);
    if (day.isBefore(startDate)) {
      throw StateError('Cannot return a motorbike before the rental starts');
    }
    final balance = balanceCents(day);
    if (balance > 0) {
      throw StateError(
        'Pay the balance (${formatCents(balance)}) before returning the motorbike',
      );
    }
    _status = RentalStatus.returned;
    _returnedDate = day;
  }
}
