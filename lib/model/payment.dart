import 'helpers.dart';

enum PaymentMethod {
  cash('Cash'),
  bankTransfer('Bank transfer');

  const PaymentMethod(this.label);
  final String label;
}

/// One payment of a rental. It belongs to the rental (composition): a rental
/// has one payment, or two if the customer pays late fees later.
class Payment {
  Payment(
    this.id,
    int amountCents,
    DateTime date, {
    this.method = PaymentMethod.cash,
  })  : amountCents = _checkAmount(amountCents),
        date = dateOnly(date);

  final String id;
  final int amountCents;
  final DateTime date;
  final PaymentMethod method;

  static int _checkAmount(int cents) {
    if (cents <= 0) throw ArgumentError('Payment amount must be more than 0');
    return cents;
  }
}
