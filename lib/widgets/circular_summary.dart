import 'package:flutter/material.dart';

class CircularSummary extends StatelessWidget {
  final double percent;
  final Color color;
  final String label;
  final String amountText;

  const CircularSummary({
    super.key,
    required this.percent,
    required this.color,
    required this.label,
    required this.amountText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 120,
          width: 120,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: percent,
                strokeWidth: 10,
                color: color,
                backgroundColor: Colors.grey.shade300,
              ),
              Text(
                '${(percent * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(label),
        Text(amountText, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
