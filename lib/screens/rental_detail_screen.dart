import 'package:flutter/material.dart';
import 'package:moto_rent/moto_rent.dart';
import '../app_services.dart';
import '../main.dart';
import 'common.dart';

class RentalDetailScreen extends StatefulWidget {
  const RentalDetailScreen({super.key, required this.rental});

  final Rental rental;

  @override
  State<RentalDetailScreen> createState() => _RentalDetailScreenState();
}

class _RentalDetailScreenState extends State<RentalDetailScreen> {
  final AppServices services = AppServices.instance;
  PaymentMethod _method = PaymentMethod.cash;
  String? _error;

  Future<void> _pay() async {
    final rental = widget.rental;
    final balance = services.payments.getBalance(rental);
    final confirmed = await showConfirmDialog(
      context,
      title: 'Save payment',
      message: 'Receive ${formatCents(balance)} from '
          '${rental.customer.name} (${_method.label})?',
      confirmLabel: 'Save payment',
    );
    if (!confirmed || !mounted) return;
    try {
      services.payments.payFullBalance(rental, method: _method);
      services.save();
      setState(() => _error = null);
      showAppSnackBar(context, 'Payment saved');
    } catch (error) {
      setState(() => _error = errorMessage(error));
    }
  }

  Future<void> _return() async {
    final rental = widget.rental;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Return motorbike',
      message: 'Mark ${rental.motorbike.plateNumber} as returned by '
          '${rental.customer.name}?',
      confirmLabel: 'Return',
    );
    if (!confirmed || !mounted) return;
    try {
      services.rentals.returnMotorbike(rental);
      services.save();
      setState(() => _error = null);
      showAppSnackBar(context, 'Motorbike returned');
    } catch (error) {
      setState(() => _error = errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final rental = widget.rental;
    final today = services.rentals.today;
    final bike = rental.motorbike;
    final balance = services.payments.getBalance(rental);

    return Scaffold(
      appBar: AppBar(title: Text('Rental ${rental.id}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WarningSection(warnings: services.rentals.warningsFor(rental)),
          RentalInfoSection(
            rental: rental,
            customerName: rental.customer.name,
            plate: bike.plateNumber,
            typeLabel: bike.type.label,
          ),
          const SizedBox(height: 12),
          PaymentSummarySection(rental: rental, today: today),
          const SizedBox(height: 12),
          PaymentHistorySection(payments: rental.payments),
          const SizedBox(height: 16),
          PaymentEntrySection(
            rental: rental,
            balanceCents: balance,
            method: _method,
            onMethodChanged: (method) {
              if (method != null) setState(() => _method = method);
            },
            onPay: _pay,
            onReturn: _return,
          ),
          ErrorMessage(message: _error),
        ],
      ),
    );
  }
}

class RentalInfoSection extends StatelessWidget {
  const RentalInfoSection({
    super.key,
    required this.rental,
    required this.customerName,
    required this.plate,
    required this.typeLabel,
  });

  final Rental rental;
  final String customerName;
  final String plate;
  final String typeLabel;

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.text)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final returned = rental.returnedDate;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              children: [
                _row('Customer', customerName, bold: true),
                _row('Motorbike', '$plate ($typeLabel)'),
                _row('Period', '${formatPeriod(rental.startDate, rental.endDate)} '
                    '(${rental.rentalDays} days)'),
                if (returned != null) _row('Returned on', formatDate(returned)),
              ],
            ),
          ),
          StatusBadge(
            label: rental.isReturned ? 'Returned' : 'Active',
            type: rental.isReturned ? BadgeType.neutral : BadgeType.info,
          ),
        ],
      ),
    );
  }
}

class PaymentSummarySection extends StatelessWidget {
  const PaymentSummarySection({super.key, required this.rental, required this.today});

  final Rental rental;
  final DateTime today;

  Widget _row(String label, String value, {bool bold = false, Color? color}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      color: color,
      fontSize: bold ? 16 : 14,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lateFee = rental.lateFeeCents(today);
    final balance = rental.balanceCents(today);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          _row('Rental fee', formatCents(rental.baseFeeCents)),
          if (rental.discountCents > 0)
            _row(
              'Discount (${rental.discountPercent}%)',
              '-${formatCents(rental.discountCents)}',
            ),
          if (lateFee > 0)
            _row('Late fee (${rental.lateDays(today)} days)', formatCents(lateFee)),
          _row('Total fee', formatCents(rental.totalFeeCents(today)), bold: true),
          _row('Paid', formatCents(rental.paidCents)),
          const Divider(color: AppColors.background),
          _row(
            'Balance',
            formatCents(balance),
            bold: true,
            color: AppColors.text,
          ),
        ],
      ),
    );
  }
}

/// The payments already received for this rental (date, method, amount).
class PaymentHistorySection extends StatelessWidget {
  const PaymentHistorySection({super.key, required this.payments});

  final List<Payment> payments;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Payments', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          if (payments.isEmpty)
            const Text('No payment yet', style: TextStyle(color: AppColors.text)),
          for (final payment in payments)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${formatDate(payment.date)} | ${payment.method.label}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  Text(
                    formatCents(payment.amountCents),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Amount to pay (always the full balance), payment method and the two buttons.
class PaymentEntrySection extends StatelessWidget {
  const PaymentEntrySection({
    super.key,
    required this.rental,
    required this.balanceCents,
    required this.method,
    required this.onMethodChanged,
    required this.onPay,
    required this.onReturn,
  });

  final Rental rental;
  final int balanceCents;
  final PaymentMethod method;
  final ValueChanged<PaymentMethod?> onMethodChanged;
  final VoidCallback onPay;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    if (rental.isReturned) {
      return const Text(
        'This rental is closed. The motorbike was returned.',
        style: TextStyle(color: AppColors.text),
      );
    }

    final canPay = balanceCents > 0;
    final canReturn = balanceCents == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InputDecorator(
          decoration: appInputDecoration(
            label: 'Payment amount (\$) - full balance only',
          ),
          child: Text(
            (balanceCents / 100).toStringAsFixed(2),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 16),
        AppDropdown<PaymentMethod>(
          label: 'Payment method',
          value: method,
          items: PaymentMethod.values,
          itemLabel: (item) => item.label,
          onChanged: onMethodChanged,
        ),
        const SizedBox(height: 16),
        AppButton(label: 'Save Payment', onPressed: canPay ? onPay : null),
        const SizedBox(height: 12),
        AppButton(
          label: 'Return Motorbike',
          isOutlined: true,
          onPressed: canReturn ? onReturn : null,
        ),
        if (!canReturn)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Pay the full balance to return the motorbike',
              style: TextStyle(fontSize: 12, color: AppColors.text),
            ),
          ),
      ],
    );
  }
}
