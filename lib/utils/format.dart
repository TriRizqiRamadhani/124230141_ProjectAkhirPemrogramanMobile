String _monthShort(int m) {
  const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  return months[(m-1).clamp(0,11)];
}

String formatDateShort(DateTime dt, {bool withComma = false}) {
  final d = dt;
  final day = d.day.toString().padLeft(2, '0');
  final mon = _monthShort(d.month);
  final year = d.year;
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  final comma = withComma ? ', ' : ' ';
  return '$day $mon $year$comma$hh:$mm';
}

/// Format a numeric amount into a simple currency string for a few common
/// currency codes used in the app.
/// Simple currency formatter (fallback, avoids external intl dependency).
String formatCurrency(double amount, String currency) {
  switch (currency) {
    case 'IDR':
      // No decimals for IDR
      return 'Rp ${amount.round().toString()}';
    case 'USD':
      return '\$${amount.toStringAsFixed(2)}';
    case 'JPY':
      return '¥${amount.round().toString()}';
    case 'INR':
      return '₹${amount.toStringAsFixed(2)}';
    default:
      return amount.toStringAsFixed(2);
  }
}
