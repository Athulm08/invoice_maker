/// Converts numeric amounts to Indian Rupees wording (Crore / Lakh / Thousand / Hundred / Paise).
///
/// Example:
/// `67600.00` -> `"Sixty Seven Thousand Six Hundred Rupees Only"`
/// `1250050.75` -> `"Twelve Lakh Fifty Thousand Fifty Rupees and Seventy Five Paise Only"`
class AmountInWords {
  static const List<String> _ones = [
    '',
    'One',
    'Two',
    'Three',
    'Four',
    'Five',
    'Six',
    'Seven',
    'Eight',
    'Nine',
    'Ten',
    'Eleven',
    'Twelve',
    'Thirteen',
    'Fourteen',
    'Fifteen',
    'Sixteen',
    'Seventeen',
    'Eighteen',
    'Nineteen',
  ];

  static const List<String> _tens = [
    '',
    '',
    'Twenty',
    'Thirty',
    'Forty',
    'Fifty',
    'Sixty',
    'Seventy',
    'Eighty',
    'Ninety',
  ];

  static String convert(double amount) {
    if (amount.isNaN || amount.isInfinite) return 'Zero Rupees Only';
    final isNegative = amount < 0;
    final absAmount = amount.abs();

    final roundedPaise = (absAmount * 100).round();
    final rupees = roundedPaise ~/ 100;
    final paise = roundedPaise % 100;

    if (rupees == 0 && paise == 0) {
      return 'Zero Rupees Only';
    }

    final buffer = StringBuffer();
    if (isNegative) buffer.write('Minus ');

    if (rupees > 0) {
      buffer.write(_convertIndianInteger(rupees));
      buffer.write(rupees == 1 ? ' Rupee' : ' Rupees');
    }

    if (paise > 0) {
      if (rupees > 0) buffer.write(' and ');
      buffer.write(_convertTwoDigits(paise));
      buffer.write(paise == 1 ? ' Paisa' : ' Paise');
    }

    buffer.write(' Only');
    return buffer.toString();
  }

  static String _convertIndianInteger(int n) {
    if (n == 0) return 'Zero';

    final parts = <String>[];

    final crore = n ~/ 10000000;
    if (crore > 0) {
      parts.add('${_convertIndianInteger(crore)} Crore');
      n %= 10000000;
    }

    final lakh = n ~/ 100000;
    if (lakh > 0) {
      parts.add('${_convertTwoDigits(lakh)} Lakh');
      n %= 100000;
    }

    final thousand = n ~/ 1000;
    if (thousand > 0) {
      parts.add('${_convertTwoDigits(thousand)} Thousand');
      n %= 1000;
    }

    final hundred = n ~/ 100;
    if (hundred > 0) {
      parts.add('${_ones[hundred]} Hundred');
      n %= 100;
    }

    if (n > 0) {
      parts.add(_convertTwoDigits(n));
    }

    return parts.join(' ');
  }

  static String _convertTwoDigits(int n) {
    if (n < 20) return _ones[n];
    final ten = _tens[n ~/ 10];
    final one = _ones[n % 10];
    return one.isEmpty ? ten : '$ten $one';
  }
}
