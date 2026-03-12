import 'package:flutter/material.dart';
import 'package:clay_containers/clay_containers.dart';
import 'package:eztrak_training_platform/theme/color.dart';

class ClayButton extends StatefulWidget {
  final String text;
  final double width;
  final double height;
  final VoidCallback onTap;

  const ClayButton({
    super.key,
    required this.text,
    required this.onTap,
    this.width = 140,
    this.height = 60,
  });

  @override
  State<ClayButton> createState() => _ClayButtonState();
}

class _ClayButtonState extends State<ClayButton> {
  bool isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => isPressed = true),
      onTapUp: (_) async {
        setState(() => isPressed = false);
        await Future.delayed(const Duration(microseconds: 500));
        widget.onTap();
      },
      onTapCancel: () => setState(() => isPressed = false),
      child: ClayContainer(
        color: Colors.white,
        parentColor: Colors.white,
        width: widget.width,
        height: widget.height,
        borderRadius: 12,
        emboss: isPressed,
        curveType: !isPressed ? CurveType.concave : CurveType.none,
        child: Center(
          child: ClayText(
            widget.text,
            emboss: isPressed,
              textColor: primary,
            style: const TextStyle(
              fontSize: 18,
              color: primary
            ),
          ),
        ),
      ),
    );
  }
}
