import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';

class ProgressRing extends StatelessWidget {
  final String title;
  final String subtitle;
  final double percent;
  final Color progressColor;

  const ProgressRing({
    super.key,
    required this.title,
    required this.subtitle,
    required this.percent,
    required this.progressColor,
  });

  @override
  Widget build(BuildContext context) {
    return CircularPercentIndicator(
      radius: 60.0,
      lineWidth: 12.0,
      animation: true,
      percent: percent.clamp(0.0, 1.0),
      center: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20.0),
          ),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12.0, color: Colors.grey),
          ),
        ],
      ),
      circularStrokeCap: CircularStrokeCap.round,
      progressColor: progressColor,
      backgroundColor: Theme.of(context).colorScheme.surface,
    );
  }
}
