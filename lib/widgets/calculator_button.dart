import 'package:flutter/material.dart';

enum CalculatorButtonType { number, function, operator, equal }

/// Tombol kalkulator dengan animasi scale saat ditekan.
class CalculatorButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final CalculatorButtonType type;
  final Color background;
  final Color foreground;

  const CalculatorButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.background,
    required this.foreground,
    this.type = CalculatorButtonType.number,
  });

  @override
  State<CalculatorButton> createState() => _CalculatorButtonState();
}

class _CalculatorButtonState extends State<CalculatorButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.93).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _down(TapDownDetails _) => _controller.forward();
  void _up(TapUpDetails _) => _controller.reverse();
  void _cancel() => _controller.reverse();

  @override
  Widget build(BuildContext context) {
    final weight = widget.type == CalculatorButtonType.number
        ? FontWeight.w500
        : FontWeight.w600;

    return ScaleTransition(
      scale: _scale,
      child: Material(
        color: widget.background,
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onPressed,
          onTapDown: _down,
          onTapUp: _up,
          onTapCancel: _cancel,
          child: LayoutBuilder(
            builder: (context, c) {
              final fontSize = (c.maxHeight * 0.40).clamp(14.0, 32.0);
              return Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      widget.label,
                      style: TextStyle(
                        color: widget.foreground,
                        fontSize: fontSize,
                        fontWeight: weight,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
