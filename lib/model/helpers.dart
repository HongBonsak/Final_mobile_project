// Turns a DateTime into simple text like "22/12/2026".
String formatDate(DateTime date) {
  return '${date.day}/${date.month}/${date.year}';
}

// Turns a number into money text like "$8.00".
String formatMoney(double amount) {
  return '\$${amount.toStringAsFixed(2)}';
}
