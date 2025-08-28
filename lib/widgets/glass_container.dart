import 'dart:ui';
import 'package:flutter/material.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double blur;
  final Color? color;
  final EdgeInsets padding;
  final BorderRadius borderRadius;
  final BoxConstraints? constraints;

  const GlassContainer({
    Key? key,
    required this.child,
    this.blur = 10,
    this.color,
    this.padding = const EdgeInsets.all(12),
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.constraints,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bg = color ?? Colors.white.withOpacity(0.12);
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          constraints: constraints,
          padding: padding,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: borderRadius,
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: child,
        ),
      ),
    );
  }
}
