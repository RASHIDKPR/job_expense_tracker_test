import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/expense_model.dart';
import '../providers/expense_provider.dart';

class EditExpenseScreen extends StatefulWidget {
  final ExpenseModel expense;

  const EditExpenseScreen({super.key, required this.expense});

  @override
  State<EditExpenseScreen> createState() => _EditExpenseScreenState();
}

class _EditExpenseScreenState extends State<EditExpenseScreen> {
  late TextEditingController amountController;
  late TextEditingController noteController;

  late DateTime selectedDate;
  late String category;

  final List<String> categories = ['Food', 'Travel', 'Other'];

  @override
  void initState() {
    super.initState();

    amountController = TextEditingController(
      text: widget.expense.amount.toString(),
    );
    noteController = TextEditingController(text: widget.expense.note);

    selectedDate = widget.expense.date;
    category = widget.expense.category;
  }

  @override
  void dispose() {
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Expense')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ======================
            // AMOUNT
            // ======================
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount (₹)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // ======================
            // CATEGORY
            // ======================
            DropdownButtonFormField<String>(
              value: categories.contains(category) ? category : 'Other',
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  category = value!;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // ======================
            // NOTE / DESCRIPTION
            // ======================
            TextField(
              controller: noteController,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'Eg: Lunch, Bus ticket',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // ======================
            // DATE PICKER
            // ======================
            ListTile(
              shape: RoundedRectangleBorder(
                side: BorderSide(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(8),
              ),
              title: Text(
                'Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );

                if (picked != null) {
                  setState(() {
                    selectedDate = picked;
                  });
                }
              },
            ),

            const Spacer(),

            // ======================
            // SAVE BUTTON
            // ======================
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                child: const Text(
                  'Update Expense',
                  style: TextStyle(fontSize: 16),
                ),
                onPressed: () async {
                  final amount = double.tryParse(amountController.text);

                  if (amount == null || amount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Enter a valid amount')),
                    );
                    return;
                  }

                  await Provider.of<ExpenseProvider>(
                    context,
                    listen: false,
                  ).updateExpense(
                    widget.expense.id,
                    amount,
                    selectedDate,
                    category,
                    note: noteController.text.trim(),
                  );

                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
