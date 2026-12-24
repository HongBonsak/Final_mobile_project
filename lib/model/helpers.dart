// Show a date as day/month/year.
String formatDate(DateTime date) {
  return '${date.day}/${date.month}/${date.year}';
}

// Show money with $ and 2 decimals.
String formatMoney(double amount) {
  return '\$${amount.toStringAsFixed(2)}';
}
