import 'number_formatter.dart';

/// State + logika kalkulator (instant calculation, kiri-ke-kanan).
class CalculatorLogic {
  String _currentInput = '0';
  String _expression = '';
  double? _firstOperand;
  String? _operator;
  bool _justEvaluated = false;
  bool _isError = false;
  bool _waitingForOperand = false;

  String get display {
    if (_isError) return 'Error';
    if (_waitingForOperand && _firstOperand != null) {
      return NumberFormatter.withThousands(NumberFormatter.format(_firstOperand!));
    }
    if (_currentInput.isEmpty) return '0';
    return NumberFormatter.withThousands(_currentInput);
  }

  String get expression => _expression;
  bool get isError => _isError;

  void press(String label) {
    if (_isError && label != 'AC') return;

    switch (label) {
      case 'AC':
        clear();
        break;
      case '⌫':
        _backspace();
        break;
      case '±':
        _toggleSign();
        break;
      case '%':
        _percent();
        break;
      case '+':
      case '−':
      case '×':
      case '÷':
        _setOperator(label);
        break;
      case '=':
        _evaluate();
        break;
      case '.':
        _inputDot();
        break;
      default:
        if (_isSingleDigit(label)) _inputDigit(label);
    }
  }

  void clear() {
    _currentInput = '0';
    _expression = '';
    _firstOperand = null;
    _operator = null;
    _justEvaluated = false;
    _isError = false;
    _waitingForOperand = false;
  }

  bool _isSingleDigit(String s) {
    if (s.length != 1) return false;
    final c = s.codeUnitAt(0);
    return c >= 0x30 && c <= 0x39;
  }

  void _inputDigit(String digit) {
    if (_justEvaluated) {
      _currentInput = digit;
      _expression = '';
      _firstOperand = null;
      _operator = null;
      _justEvaluated = false;
      _waitingForOperand = false;
      return;
    }
    if (_waitingForOperand) {
      _currentInput = digit;
      _waitingForOperand = false;
      return;
    }
    if (_currentInput == '0') {
      _currentInput = digit;
    } else if (_currentInput == '-0') {
      _currentInput = '-$digit';
    } else {
      final digits = _currentInput.replaceAll('-', '').replaceAll('.', '');
      if (digits.length >= 15) return;
      _currentInput = '$_currentInput$digit';
    }
  }

  void _inputDot() {
    if (_justEvaluated) {
      _currentInput = '0.';
      _expression = '';
      _firstOperand = null;
      _operator = null;
      _justEvaluated = false;
      _waitingForOperand = false;
      return;
    }
    if (_waitingForOperand) {
      _currentInput = '0.';
      _waitingForOperand = false;
      return;
    }
    if (_currentInput.contains('.')) return;
    if (_currentInput.isEmpty) {
      _currentInput = '0.';
    } else {
      _currentInput = '$_currentInput.';
    }
  }

  void _backspace() {
    if (_isError) return;

    if (_justEvaluated) {
      clear();
      return;
    }

    // FIX: saat menunggu operand kedua, batalkan operator
    // dan kembalikan operand pertama ke input.
    if (_waitingForOperand) {
      if (_firstOperand != null) {
        _currentInput = NumberFormatter.format(_firstOperand!);
      }
      _operator = null;
      _firstOperand = null;
      _expression = '';
      _waitingForOperand = false;
      return;
    }

    if (_currentInput.isEmpty || _currentInput == '0' || _currentInput == '-0') {
      _currentInput = '0';
      return;
    }

    _currentInput = _currentInput.substring(0, _currentInput.length - 1);
    if (_currentInput.isEmpty || _currentInput == '-') {
      _currentInput = '0';
    }
  }

  void _toggleSign() {
    if (_waitingForOperand) {
      if (_firstOperand != null) _firstOperand = -_firstOperand!;
      return;
    }
    if (_currentInput.isEmpty || _currentInput == '0') return;
    if (_currentInput.startsWith('-')) {
      _currentInput = _currentInput.substring(1);
    } else {
      _currentInput = '-$_currentInput';
    }
  }

  void _percent() {
    final val = _parseCurrentInput();
    if (val == null) return;

    double result;
    if (_firstOperand != null &&
        (_operator == '+' || _operator == '−')) {
      // Konteks: `200 + 10%` → `200 + 20`
      result = _firstOperand! * val / 100;
    } else {
      // Konteks: `10%` → `0.1`, `200 × 10%` → `200 × 0.1`
      result = val / 100;
    }

    _currentInput = NumberFormatter.format(result);
    _waitingForOperand = false;
    _justEvaluated = false;
  }

  void _setOperator(String op) {
    final currentVal = _parseCurrentInput();
    if (currentVal == null) return;

    if (_justEvaluated) {
      _firstOperand = currentVal;
      _justEvaluated = false;
    } else if (_waitingForOperand && _firstOperand != null) {
      _operator = op;
      _expression =
          '${NumberFormatter.withThousands(NumberFormatter.format(_firstOperand!))} $op';
      return;
    } else if (_firstOperand != null && _operator != null) {
      final result = _compute(_firstOperand!, _operator!, currentVal);
      if (result == null) {
        _setError();
        return;
      }
      _firstOperand = result;
      _currentInput = NumberFormatter.format(result);
    } else {
      _firstOperand = currentVal;
    }

    _operator = op;
    _expression =
        '${NumberFormatter.withThousands(NumberFormatter.format(_firstOperand!))} $op';
    _waitingForOperand = true;
    _currentInput = '';
  }

  void _evaluate() {
    if (_firstOperand == null || _operator == null) return;

    // FIX: jika tidak ada operand kedua yang diinput, batalkan operator
    // dan tampilkan operand pertama (tidak mengulang operand).
    if (_waitingForOperand) {
      _currentInput = NumberFormatter.format(_firstOperand!);
      _expression = '';
      _firstOperand = null;
      _operator = null;
      _waitingForOperand = false;
      _justEvaluated = true;
      return;
    }

    final secondVal = _parseCurrentInput();
    if (secondVal == null) return;

    final result = _compute(_firstOperand!, _operator!, secondVal);
    if (result == null) {
      _setError();
      return;
    }

    _expression =
        '${NumberFormatter.withThousands(NumberFormatter.format(_firstOperand!))} '
        '$_operator '
        '${NumberFormatter.withThousands(NumberFormatter.format(secondVal))} =';
    _currentInput = NumberFormatter.format(result);
    _firstOperand = null;
    _operator = null;
    _justEvaluated = true;
    _waitingForOperand = false;
  }

  double? _parseCurrentInput() {
    if (_currentInput.isEmpty) {
      if (_waitingForOperand && _firstOperand != null) return _firstOperand;
      return null;
    }
    return double.tryParse(_currentInput);
  }

  double? _compute(double a, String op, double b) {
    switch (op) {
      case '+':
        return a + b;
      case '−':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        if (b == 0) return null;
        return a / b;
      default:
        return null;
    }
  }

  void _setError() {
    _isError = true;
    _expression = '';
    _currentInput = '';
    _firstOperand = null;
    _operator = null;
    _waitingForOperand = false;
    _justEvaluated = false;
  }
}
