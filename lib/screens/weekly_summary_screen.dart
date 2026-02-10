import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';

class WeeklySummaryScreen extends StatelessWidget {
  const WeeklySummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Summary')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // =========================
            // WEEK RANGE
            // =========================
            Text(
              '${DateFormat('dd MMM').format(provider.weekStart)}'
              ' - '
              '${DateFormat('dd MMM yyyy').format(provider.weekEnd)}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            // =========================
            // SUMMARY CARD
            // =========================
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: provider.isWeeklyProfit
                      ? [Colors.green.shade400, Colors.green.shade700]
                      : [Colors.red.shade400, Colors.red.shade700],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row('Income', provider.weeklyIncome),
                  _row('Expense', provider.weeklyExpenseTotal),

                  const SizedBox(height: 12),

                  Text(
                    provider.isWeeklyProfit
                        ? 'Savings: ₹ ${provider.weeklyBalance.toStringAsFixed(0)}'
                        : 'Loss: ₹ ${provider.weeklyBalance.abs().toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // =========================
            // STATS
            // =========================
            Card(
              child: ListTile(
                leading: const Icon(Icons.work),
                title: const Text('Working Days'),
                trailing: Text(provider.weeklyWorkingDays.length.toString()),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.money_off),
                title: const Text('Absent Days'),
                trailing: Text(
                  (7 - provider.weeklyWorkingDays.length).toString(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(
            '₹ ${value.toStringAsFixed(0)}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
