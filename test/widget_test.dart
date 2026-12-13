import 'package:flutter_test/flutter_test.dart';
import 'package:simple_calculator/app.dart';
import 'package:simple_calculator/widgets/calculator_button.dart';
import 'package:simple_calculator/widgets/display_area.dart';

void main() {
  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(CalculatorButton, label));
    await tester.pump();
  }

  Finder inDisplay(String text) => find.descendant(
        of: find.byType(DisplayArea),
        matching: find.text(text),
      );

  testWidgets('render keypad & display', (tester) async {
    await tester.pumpWidget(const SimpleCalculatorApp());
    expect(find.text('AC'), findsOneWidget);
    expect(find.text('='), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('interaksi 1 + 2 = 3', (tester) async {
    await tester.pumpWidget(const SimpleCalculatorApp());
    await tap(tester, '1');
    await tap(tester, '+');
    await tap(tester, '2');
    await tap(tester, '=');
    await tester.pumpAndSettle();
    expect(inDisplay('3'), findsOneWidget);
  });

  testWidgets('pembagian nol menampilkan Error', (tester) async {
    await tester.pumpWidget(const SimpleCalculatorApp());
    await tap(tester, '5');
    await tap(tester, '÷');
    await tap(tester, '0');
    await tap(tester, '=');
    await tester.pumpAndSettle();
    expect(inDisplay('Error'), findsOneWidget);
  });

  testWidgets('AC mereset ke 0', (tester) async {
    await tester.pumpWidget(const SimpleCalculatorApp());
    await tap(tester, '5');
    await tap(tester, 'AC');
    await tester.pumpAndSettle();
    expect(inDisplay('0'), findsOneWidget);
  });
}
