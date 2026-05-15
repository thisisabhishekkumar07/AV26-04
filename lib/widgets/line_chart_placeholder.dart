import 'package:flutter/material.dart';

class LineChartPlaceholder extends StatelessWidget {
  final List<double> values;
  final Color lineColor;
  final String label;

  const LineChartPlaceholder({
    super.key,
    required this.values,
    this.lineColor = const Color(0xFF1B5E20),
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 180,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [lineColor.withAlpha((0.08 * 255).round()), lineColor.withAlpha((0.02 * 255).round())],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: CustomPaint(
            painter: _LineChartPainter(values: values, lineColor: lineColor),
          ),
        ),
      ],
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;

  _LineChartPainter({required this.values, required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final path = Path();
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final range = (maxValue - minValue).clamp(1.0, double.infinity);
    for (var i = 0; i < values.length; i++) {
      final x = (size.width - 24) * i / (values.length - 1) + 12;
      final y = size.height - 16 - ((values[i] - minValue) / range) * (size.height - 32);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);

    final dotPaint = Paint()..color = lineColor;
    for (var i = 0; i < values.length; i++) {
      final x = (size.width - 24) * i / (values.length - 1) + 12;
      final y = size.height - 16 - ((values[i] - minValue) / range) * (size.height - 32);
      canvas.drawCircle(Offset(x, y), 4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
