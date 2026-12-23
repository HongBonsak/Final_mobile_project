String formatDate(DateTime date) {
  return '${date.day}/${date.month}/${date.year}';
}

String formatMoney(double amount) {
  return '\$${amount.toStringAsFixed(2)}';
}
