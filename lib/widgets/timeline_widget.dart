import 'package:flutter/material.dart';

class TimelineWidget extends StatelessWidget {
  final List<String> steps;
  final int currentIndex;

  const TimelineWidget({
    super.key,
    required this.steps,
    this.currentIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(steps.length, (index) {
          final step = steps[index];
          final isActive = index <= currentIndex;
          return Padding(
            padding: EdgeInsets.only(right: index < steps.length - 1 ? 14 : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surfaceVariant,
                    border: Border.all(color: isActive ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outline),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isActive ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 88,
                  child: Text(
                    step,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isActive ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
