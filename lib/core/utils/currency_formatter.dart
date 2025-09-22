class CurrencyFormatter {
  /// Format amount to KES currency
  static String formatKES(double amount) {
    return 'KES ${amount.toStringAsFixed(2)}';
  }

  /// Format amount to KES currency with thousands separator
  static String formatKESWithSeparator(double amount) {
    final parts = amount.toStringAsFixed(2).split('.');
    final wholePart = parts[0];
    final decimalPart = parts[1];
    
    // Add thousands separator
    final formattedWhole = _addThousandsSeparator(wholePart);
    
    return 'KES $formattedWhole.$decimalPart';
  }

  /// Add thousands separator to a number string
  static String _addThousandsSeparator(String number) {
    final buffer = StringBuffer();
    for (int i = 0; i < number.length; i++) {
      if (i > 0 && (number.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(number[i]);
    }
    return buffer.toString();
  }
}
