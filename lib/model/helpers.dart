String formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

String formatMoney(double amount) => '\$${amount.toStringAsFixed(2)}';
