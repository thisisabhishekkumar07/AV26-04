import 'package:flutter/material.dart';

class AnimatedCountText extends StatelessWidget {
  final double value;
  final String suffix;
  final TextStyle? style;
  final Duration duration;

  const AnimatedCountText({
    super.key,
    required this.value,
    this.suffix = '',
    this.style,
    this.duration = const Duration(milliseconds: 700),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: value),
      duration: duration,
      builder: (context, currentValue, child) {
        final displayed = value % 1 == 0 ? currentValue.toInt().toString() : currentValue.toStringAsFixed(1);
        return Text(
          '$displayed$suffix',
          style: style ?? Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        );
      },
    );
  }
}
