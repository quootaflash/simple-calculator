/// Formatter angka untuk hasil kalkulasi.
///
/// Prinsip:
/// - Hilangkan artefak floating-point (`0.1 + 0.2` → `0.3`, bukan `0.30000000000000004`).
/// - Tampilkan ribuan separator untuk keterbacaan.
/// - Gunakan scientific notation untuk angka ekstrem (>= 1e15 atau < 1e-6).
class NumberFormatter {
  NumberFormatter._();

  /// Format `double` menjadi string untuk display.
  static String format(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';

    // Bulatkan ke 10 desimal → hilangkan noise float.
    final rounded = double.parse(value.toStringAsFixed(10));

    if (rounded == 0) return '0';

    // Angka ekstrem → scientific notation.
    if (rounded.abs() >= 1e15 || rounded.abs() < 1e-6) {
      var s = rounded.toStringAsExponential(6);
      s = s.replaceAllMapped(RegExp(r'0+e'), (_) => 'e');
      s = s.replaceAllMapped(RegExp(r'\.e'), (_) => 'e');
      return s;
    }

    // Bilangan bulat → tanpa ".0"
    if (rounded == rounded.truncateToDouble()) {
      return rounded.toInt().toString();
    }

    // Desimal → buang trailing zero.
    var s = rounded.toString();
    if (s.contains('.')) {
      s = s.replaceAll(RegExp(r'0+$'), '');
      if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    }
    return s;
  }

  /// Tambahkan ribuan separator ke string angka.
  /// Contoh: `"1234567.89"` → `"1,234,567.89"`.
  static String withThousands(String numStr) {
    if (numStr.isEmpty) return numStr;
    if (numStr.contains('e') || numStr.contains('E')) return numStr;

    var sign = '';
    if (numStr.startsWith('-')) {
      sign = '-';
      numStr = numStr.substring(1);
    }

    final dotIdx = numStr.indexOf('.');
    var integerPart = dotIdx >= 0 ? numStr.substring(0, dotIdx) : numStr;
    final decimalPart = dotIdx >= 0 ? numStr.substring(dotIdx) : '';

    if (integerPart.isEmpty) integerPart = '0';

    final buffer = StringBuffer();
    final len = integerPart.length;
    for (var i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) buffer.write(',');
      buffer.write(integerPart[i]);
    }

    return '$sign$buffer$decimalPart';
  }
}
