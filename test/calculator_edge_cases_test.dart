import 'package:flutter_test/flutter_test.dart';
import 'package:simple_calculator/logic/calculator_logic.dart';

void main() {
  late CalculatorLogic calc;

  setUp(() => calc = CalculatorLogic());

  void seq(String s) {
    for (final ch in s.split('')) {
      calc.press(ch);
    }
  }

  group('Input berulang & ganda', () {
    test('operator ganda menggantikan operator sebelumnya', () {
      seq('5+×3=');
      expect(calc.display, '15');
    });

    test('operator di awal diabaikan', () {
      seq('+5');
      expect(calc.display, '5');
    });

    test('tekan = tanpa operand tidak berubah', () {
      calc.press('=');
      expect(calc.display, '0');
    });

    test('tekan = setelah operator tunggal tidak error', () {
      seq('5+=');
      expect(calc.display, '5');
    });

    test('tekan . di awal jadi 0.', () {
      seq('.5');
      expect(calc.display, '0.5');
    });

    test('tekan . berkali-kali hanya dihitung sekali', () {
      seq('1...5');
      expect(calc.display, '1.5');
    });

    test('AC di tengah input', () {
      seq('123+456');
      calc.press('AC');
      expect(calc.display, '0');
      expect(calc.expression, '');
    });

    test('backspace setelah operator membatalkan operator', () {
      seq('5+');
      calc.press('⌫');
      expect(calc.display, '5');
      expect(calc.expression, '');
    });
  });

  group('Batas panjang input', () {
    test('maksimal 15 digit', () {
      seq('12345678901234567890');
      // Harusnya dibatasi 15 digit
      final digits = calc.display.replaceAll(',', '');
      expect(digits.length <= 15, true);
    });
  });

  group('Bilangan negatif lanjutan', () {
    test('negatif dibagi positif', () {
      seq('9±÷3=');
      expect(calc.display, '-3');
    });

    test('negatif dikali nol', () {
      seq('5±×0=');
      expect(calc.display, '0');
    });

    test('toggle sign di 0 tidak berpengaruh', () {
      calc.press('0');
      calc.press('±');
      expect(calc.display, '0');
    });

    test('toggle sign bolak-balik', () {
      seq('7');
      calc.press('±');
      calc.press('±');
      expect(calc.display, '7');
    });
  });

  group('Persentase lanjutan', () {
    test('100% = 1', () {
      seq('100%');
      expect(calc.display, '1');
    });

    test('0% = 0', () {
      seq('0%');
      expect(calc.display, '0');
    });

    test('50% + 50% = 0.75', () {
      // 50% = 0.5; 0.5 + (0.5 × 0.5) = 0.5 + 0.25 = 0.75
      seq('50%+50%=');
      expect(calc.display, '0.75');
    });

    test('setelah hasil, % dari hasil', () {
      seq('2+3=');
      calc.press('%');
      expect(calc.display, '0.05');
    });
  });

  group('Pembagian nol & error lanjutan', () {
    test('0 ÷ 0 = Error', () {
      seq('0÷0=');
      expect(calc.isError, true);
      expect(calc.display, 'Error');
    });

    test('error kemudian AC kemudian hitung normal', () {
      seq('5÷0=');
      calc.press('AC');
      seq('2+2=');
      expect(calc.display, '4');
      expect(calc.isError, false);
    });

    test('pembagian desimal kecil tidak error', () {
      seq('1÷0.5=');
      expect(calc.display, '2');
    });
  });

  group('Chain reaction multi-langkah', () {
    test('1+2+3+4+5=15', () {
      seq('1+2+3+4+5=');
      expect(calc.display, '15');
    });

    test('10÷2×5=25', () {
      seq('10÷2×5=');
      expect(calc.display, '25');
    });

    test('mulai dari hasil, hitung lagi', () {
      seq('5+5=');        // 10
      seq('×2=');         // 20
      seq('−5=');         // 15
      expect(calc.display, '15');
    });
  });

  group('Format & presisi', () {
    test('1÷3 = 0.3333333333 (10 desimal)', () {
      seq('1÷3=');
      // Tidak boleh infinite 0.3333333...
      expect(calc.display, '0.3333333333');
    });

    test('2÷3 hasil dibulatkan, tidak overflow digit', () {
      seq('2÷3=');
      final digits = calc.display.replaceAll(',', '').replaceAll('.', '');
      expect(digits.length <= 15, true);
    });

    test('angka besar dengan separator', () {
      seq('9999999');
      expect(calc.display, '9,999,999');
    });

    test('angka desimal dengan separator', () {
      seq('1234.56');
      expect(calc.display, '1,234.56');
    });
  });
}
