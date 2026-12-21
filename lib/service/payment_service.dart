import '../model/helpers.dart';
import '../model/payment.dart';
import '../model/rental.dart';
import 'rental_service.dart';

class PaymentService {
  PaymentService({required this.rentals});

  final RentalService rentals;

  /// All payments of all rentals (the payments belong to their rentals).
  List<Payment> get all => [for (final r in rentals.all) ...r.payments];

  /// What the customer still has to pay today, in cents:
  /// total fee (late fee included) - all payments so far.
  int getBalance(Rental rental) => rental.balanceCents(rentals.today);

  /// Records a payment for a rental (dated today). The customer pays the FULL
  /// balance only. Rules:
  ///  - amount must be more than 0 (ArgumentError)
  ///  - amount must be exactly the balance (ArgumentError)
  ///  - rental must be active and not fully paid (StateError)
  /// Nothing changes if a rule fails.
  Payment recordPayment(
    Rental rental,
    int amountCents, {
    PaymentMethod method = PaymentMethod.cash,
  }) {
    final payment = Payment(
      nextId('P', all.map((p) => p.id)),
      amountCents,
      rentals.today,
      method: method,
    );
    rental.receivePayment(payment, rentals.today);
    return payment;
  }

  /// Pays exactly the current balance (late fee included). The Rental Detail
  /// screen shows this amount and the "Save Payment" button calls this method.
  Payment payFullBalance(
    Rental rental, {
    PaymentMethod method = PaymentMethod.cash,
  }) {
    if (rental.isReturned) throw StateError('Rental already returned');
    final balance = getBalance(rental);
    if (balance <= 0) throw StateError('Rental is already fully paid');
    return recordPayment(rental, balance, method: method);
  }

  /// Money collected on one day (for the "Collected today" card on Home).
  int collectedOn(DateTime date) {
    final day = dateOnly(date);
    return all.where((p) => p.date == day).fold(0, (sum, p) => sum + p.amountCents);
  }

  int get totalCollectedCents => all.fold(0, (sum, p) => sum + p.amountCents);
}
