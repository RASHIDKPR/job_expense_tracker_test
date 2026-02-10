import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/expense_model.dart';

class ExpensePieChart extends StatelessWidget {
  final List<ExpenseModel> expenses;

  const ExpensePieChart({super.key, required this.expenses});

  @override
  Widget build(BuildContext context) {
    final Map<String, double> data = {};

    for (var e in expenses) {
      data[e.category] = (data[e.category] ?? 0) + e.amount;
    }

    return SizedBox(
      height: 220,
      child: PieChart(
        PieChartData(
          sections: data.entries.map((e) {
            return PieChartSectionData(
              value: e.value,
              title: e.key,
              radius: 60,
            );
          }).toList(),
        ),
      ),
    );
  }
}
