import 'package:flutter/material.dart';
import '../logic/calculator_logic.dart';
import '../theme/app_colors.dart';
import '../widgets/calculator_button.dart';
import '../widgets/display_area.dart';

class CalculatorScreen extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;

  const CalculatorScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalculatorLogic _logic = CalculatorLogic();

  void _onKey(String label) {
    setState(() => _logic.press(label));
  }

  // Konfigurasi tombol: 5 baris x 4 kolom
  static const List<List<String>> _rows = [
    ['AC', '\u232B', '%', '\u00F7'],   // AC, ⌫, %, ÷
    ['7', '8', '9', '\u00D7'],          // ×
    ['4', '5', '6', '\u2212'],          // −
    ['1', '2', '3', '+'],
    ['\u00B1', '0', '.', '='],          // ±
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final displayBg = isDark ? AppColors.darkDisplayBg : AppColors.lightDisplayBg;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(isDark),
            Expanded(
              flex: 3,
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                decoration: BoxDecoration(
                  color: displayBg,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: DisplayArea(
                  expression: _logic.expression,
                  result: _logic.display,
                  isError: _logic.isError,
                  expressionColor: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                  resultColor: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
            ),
            Expanded(flex: 6, child: _buildKeypad(isDark)),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(bool isDark) {
    final fg = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Flexible(
            child: Text(
              'Simple Calculator',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
          IconButton(
            onPressed: widget.onToggleTheme,
            tooltip: isDark ? 'Light mode' : 'Dark mode',
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypad(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
        children: _rows.map((row) {
          return Expanded(
            child: Row(
              children: row.map((label) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: _buildButton(label, isDark),
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildButton(String label, bool isDark) {
    final numberBg = isDark ? AppColors.darkNumberBg : AppColors.lightNumberBg;
    final functionBg = isDark ? AppColors.darkFunctionBg : AppColors.lightFunctionBg;
    final operatorBg = isDark ? AppColors.darkOperatorBg : AppColors.lightOperatorBg;
    final equalBg = isDark ? AppColors.darkEqualBg : AppColors.lightEqualBg;

    final numberFg = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final functionFg = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    Color bg;
    Color fg;
    CalculatorButtonType type;

    switch (label) {
      case 'AC':
      case '\u232B':  // ⌫
      case '%':
      case '\u00B1':  // ±
        bg = functionBg;
        fg = functionFg;
        type = CalculatorButtonType.function;
        break;
      case '\u00F7':  // ÷
      case '\u00D7':  // ×
      case '\u2212':  // −
      case '+':
        bg = operatorBg;
        fg = Colors.white;
        type = CalculatorButtonType.operator;
        break;
      case '=':
        bg = equalBg;
        fg = Colors.white;
        type = CalculatorButtonType.equal;
        break;
      default:
        bg = numberBg;
        fg = numberFg;
        type = CalculatorButtonType.number;
    }

    return CalculatorButton(
      label: label,
      background: bg,
      foreground: fg,
      type: type,
      onPressed: () => _onKey(label),
    );
  }
}
