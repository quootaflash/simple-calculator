import 'package:flutter_test/flutter_test.dart';
import 'package:simple_calculator/logic/calculator_logic.dart';
import 'package:simple_calculator/logic/number_formatter.dart';

void main() {
  late CalculatorLogic calc;

  setUp(() {
    calc = CalculatorLogic();
  });

  void seq(String s) {
    for (final ch in s.split('')) {
      calc.press(ch);
    }
  }

  group('Input dasar', () {
    test('digit tunggal', () {
      calc.press('7');
      expect(calc.display, '7');
    });

    test('banyak digit dengan ribuan separator', () {
      seq('1234');
      expect(calc.display, '1,234');
    });

    test('desimal', () {
      seq('3.14');
      expect(calc.display, '3.14');
    });

    test('hanya satu titik desimal', () {
      seq('1..5');
      expect(calc.display, '1.5');
    });

    test('AC reset', () {
      seq('123');
      calc.press('AC');
      expect(calc.display, '0');
      expect(calc.expression, '');
    });
  });

  group('Backspace', () {
    test('hapus satu digit', () {
      seq('123');
      calc.press('⌫');
      expect(calc.display, '12');
    });

    test('backspace sampai kosong', () {
      calc.press('5');
      calc.press('⌫');
      expect(calc.display, '0');
    });

    test('backspace pada angka negatif', () {
      seq('12');
      calc.press('±');
      expect(calc.display, '-12');
      calc.press('⌫');
      expect(calc.display, '-1');
    });
  });

  group('Operasi dasar', () {
    test('2 + 3 = 5', () {
      seq('2+3=');
      expect(calc.display, '5');
    });

    test('10 − 4 = 6', () {
      seq('10−4=');
      expect(calc.display, '6');
    });

    test('6 × 7 = 42', () {
      seq('6×7=');
      expect(calc.display, '42');
    });

    test('20 ÷ 4 = 5', () {
      seq('20÷4=');
      expect(calc.display, '5');
    });

    test('1 ÷ 4 = 0.25', () {
      seq('1÷4=');
      expect(calc.display, '0.25');
    });

    test('ribuan separator di hasil', () {
      seq('999+1=');
      expect(calc.display, '1,000');
    });
  });

  group('Presisi floating-point', () {
    test('0.1 + 0.2 = 0.3 (bukan 0.30000000000000004)', () {
      calc.press('0');
      calc.press('.');
      calc.press('1');
      calc.press('+');
      calc.press('0');
      calc.press('.');
      calc.press('2');
      calc.press('=');
      expect(calc.display, '0.3');
    });

    test('0.1 × 3 = 0.3', () {
      calc.press('0');
      calc.press('.');
      calc.press('1');
      calc.press('×');
      calc.press('3');
      calc.press('=');
      expect(calc.display, '0.3');
    });
  });

  group('Bilangan negatif', () {
    test('(−5) + 3 = −2', () {
      calc.press('5');
      calc.press('±');
      calc.press('+');
      calc.press('3');
      calc.press('=');
      expect(calc.display, '-2');
    });

    test('(−2) × (−3) = 6', () {
      calc.press('2');
      calc.press('±');
      calc.press('×');
      calc.press('3');
      calc.press('±');
      calc.press('=');
      expect(calc.display, '6');
    });
  });

  group('Persentase', () {
    test('50% = 0.5', () {
      seq('50%');
      expect(calc.display, '0.5');
    });

    test('200 + 10% = 220', () {
      seq('200+10%=');
      expect(calc.display, '220');
    });

    test('200 × 10% = 20', () {
      seq('200×10%=');
      expect(calc.display, '20');
    });

    test('200 − 25% = 150', () {
      seq('200−25%=');
      expect(calc.display, '150');
    });
  });

  group('Chain (instant calculation)', () {
    test('2 + 3 × 4 = 20', () {
      seq('2+3×4=');
      expect(calc.display, '20');
    });

    test('10 + 5 − 3 = 12', () {
      seq('10+5−3=');
      expect(calc.display, '12');
    });
  });

  group('Error handling', () {
    test('5 ÷ 0 = Error', () {
      seq('5÷0=');
      expect(calc.display, 'Error');
      expect(calc.isError, true);
    });

    test('AC setelah error reset', () {
      seq('5÷0=');
      calc.press('AC');
      expect(calc.display, '0');
      expect(calc.isError, false);
    });

    test('setelah error, tombol lain diabaikan', () {
      seq('5÷0=');
      calc.press('7');
      expect(calc.display, 'Error');
    });
  });

  group('Setelah evaluasi (=)', () {
    test('digit baru mereset kalkulasi', () {
      seq('2+3=');
      expect(calc.display, '5');
      calc.press('7');
      expect(calc.display, '7');
      expect(calc.expression, '');
    });

    test('operator baru melanjutkan dari hasil', () {
      seq('2+3=');
      calc.press('×');
      calc.press('2');
      calc.press('=');
      expect(calc.display, '10');
    });

    test('= ganda tidak mengubah hasil', () {
      seq('2+3=');
      expect(calc.display, '5');
      calc.press('=');
      expect(calc.display, '5');
    });
  });

  group('NumberFormatter', () {
    test('format integer', () {
      expect(NumberFormatter.format(42.0), '42');
    });

    test('format desimal', () {
      expect(NumberFormatter.format(0.25), '0.25');
    });

    test('format floating artifact', () {
      expect(NumberFormatter.format(0.1 + 0.2), '0.3');
    });

    test('format bilangan sangat besar → scientific', () {
      final s = NumberFormatter.format(1e20);
      expect(s.contains('e'), true);
    });

    test('withThousands ribuan', () {
      expect(NumberFormatter.withThousands('1234567'), '1,234,567');
    });

    test('withThousands desimal', () {
      expect(NumberFormatter.withThousands('1234.56'), '1,234.56');
    });

    test('withThousands negatif', () {
      expect(NumberFormatter.withThousands('-1234'), '-1,234');
    });
  });
}
