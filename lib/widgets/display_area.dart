import 'package:flutter/material.dart';

/// Area tampilan: ekspresi (atas) + hasil (bawah). Anti-overflow lewat FittedBox.
class DisplayArea extends StatelessWidget {
  final String expression;
  final String result;
  final bool isError;
  final Color expressionColor;
  final Color resultColor;

  const DisplayArea({
    super.key,
    required this.expression,
    required this.result,
    required this.expressionColor,
    required this.resultColor,
    this.isError = false,
  });

  double _baseFontSize(String text) {
    if (text.length <= 8) return 64;
    if (text.length <= 11) return 54;
    if (text.length <= 14) return 44;
    if (text.length <= 18) return 36;
    return 30;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Text(
              expression.isEmpty ? ' ' : expression,
              maxLines: 1,
              style: TextStyle(
                fontSize: 22,
                color: expressionColor,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              result,
              maxLines: 1,
              style: TextStyle(
                fontSize: _baseFontSize(result),
                color: isError ? const Color(0xFFFF453A) : resultColor,
                fontWeight: FontWeight.w600,
                letterSpacing: -1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
