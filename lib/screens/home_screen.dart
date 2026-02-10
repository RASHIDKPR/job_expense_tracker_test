import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:job_expense_tracker_test/screens/change_pin_screen.dart';
import 'package:job_expense_tracker_test/screens/edit_expense_screen.dart';
import 'package:job_expense_tracker_test/screens/monthly_charts_screen.dart';
import 'package:job_expense_tracker_test/screens/set_pin_screen.dart';
import 'package:job_expense_tracker_test/screens/weekly_summary_screen.dart';
import 'package:job_expense_tracker_test/services/app_lock_service.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../providers/expense_provider.dart';
import '../providers/theme_provider.dart';
import '../services/export_service.dart';
import '../services/backup_service.dart';
import 'add_expense_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _initialPage = 10000;
  bool _overspendAlertShown = false;
  bool _noExpenseAlertShown = false;
  void _checkSmartAlerts(BuildContext context, ExpenseProvider provider) {
    if (DateUtils.isSameDay(provider.selectedDate, DateTime.now())) {
      // Overspending alert
      if (provider.isOverspentToday && !_overspendAlertShown) {
        _overspendAlertShown = true;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              '⚠️ You spent more than your daily income today',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }

      // No expense reminder
      if (provider.hasNoExpenseToday && !_noExpenseAlertShown) {
        _noExpenseAlertShown = true;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('🔔 No expense recorded today'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _initialPage);
  }

  DateTime _dateFromPage(int page) {
    return DateTime.now().add(Duration(days: page - _initialPage));
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context);
    final isProfit = provider.cumulativeBalance >= 0;

    // 🔔 CALL SMART ALERTS SAFELY HERE
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkSmartAlerts(context, provider);
    });

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Job Expense Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () async {
              final file = await ExportService.exportToPdf(
                provider.selectedDayExpenses,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'PDF saved to Download/JobExpenseTracker',
                  ),
                  behavior: SnackBarBehavior.floating,
                  action: SnackBarAction(label: 'OK', onPressed: () {}),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.dark_mode),
            onPressed: () {
              Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
          );
        },
      ),

      body: Column(
        children: [
          // =========================
          // DAY SWIPE (PREMIUM HEADER)
          // =========================
          SizedBox(
            height: 90,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (page) {
                provider.changeSelectedDate(_dateFromPage(page));
              },
              itemBuilder: (_, index) {
                final date = _dateFromPage(index);
                final selected = DateUtils.isSameDay(
                  date,
                  provider.selectedDate,
                );

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: selected
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Colors.transparent,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('EEEE').format(date),
                          style: TextStyle(
                            fontSize: 14,
                            color: selected
                                ? Theme.of(
                                    context,
                                  ).colorScheme.onPrimaryContainer
                                : Colors.grey,
                          ),
                        ),
                        Text(
                          DateFormat('dd MMM yyyy').format(date),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: selected
                                ? Theme.of(
                                    context,
                                  ).colorScheme.onPrimaryContainer
                                : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // =========================
          // BALANCE HERO CARD
          // =========================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  colors: isProfit
                      ? [Colors.green.shade400, Colors.green.shade700]
                      : [Colors.red.shade400, Colors.red.shade700],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Savings',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '₹ ${provider.cumulativeBalance.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isProfit ? 'You are saving well 💰' : 'Overspending ⚠️',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),
          // =========================
          // DAILY PROFIT / LOSS CARD
          // =========================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: provider.isSelectedDayProfit
                      ? [Colors.green.shade400, Colors.green.shade700]
                      : [Colors.red.shade400, Colors.red.shade700],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Today Summary',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 6),

                  // Income
                  Text(
                    'Income: ₹ ${provider.selectedDayIncome.toStringAsFixed(0)}',
                    style: const TextStyle(color: Colors.white),
                  ),

                  // Expense
                  Text(
                    'Expense: ₹ ${provider.selectedDayExpenseTotal.toStringAsFixed(0)}',
                    style: const TextStyle(color: Colors.white),
                  ),

                  const SizedBox(height: 8),

                  // Balance
                  Text(
                    provider.isSelectedDayProfit
                        ? 'Profit: ₹ ${provider.selectedDayBalance.toStringAsFixed(0)}'
                        : 'Loss: ₹ ${provider.selectedDayBalance.abs().toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.calendar_view_week),
              label: const Text('Weekly Summary'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WeeklySummaryScreen(),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.pie_chart),
              label: const Text('Monthly Charts'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MonthlyChartsScreen(),
                  ),
                );
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.lock),
            onPressed: () async {
              final enabled = await AppLockService.isLockEnabled();
              final hasPin = await AppLockService.hasPin();

              if (!enabled || !hasPin) {
                final result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => const SetPinScreen()),
                );

                if (result == true) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('App lock enabled')),
                  );
                }
              } else {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Disable App Lock'),
                    content: const Text('Do you want to disable app lock?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          await AppLockService.disableLock();
                          if (!context.mounted) return;
                          Navigator.pop(context);
                        },
                        child: const Text('Disable'),
                      ),
                    ],
                  ),
                );
              }
            },
          ),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.lock_reset),
              label: const Text('Change PIN'),
              onPressed: () async {
                final result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => const ChangePinScreen()),
                );

                if (result == true) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN updated successfully')),
                  );
                }
              },
            ),
          ),

          // =========================
          // WORK / ABSENT CARD
          // =========================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                title: Text(
                  provider.isSelectedDayAbsent ? 'Absent Day' : 'Working Day',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: provider.isSelectedDayAbsent
                        ? Colors.red
                        : Colors.green,
                  ),
                ),
                subtitle: Text(
                  provider.isSelectedDayAbsent
                      ? 'No income today'
                      : 'Income ₹ ${provider.dailyIncome.toStringAsFixed(0)}',
                ),
                trailing: Switch(
                  value: provider.isSelectedDayAbsent,
                  onChanged: (_) {
                    provider.toggleAbsentForSelectedDay();
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // =========================
          // TRANSACTIONS
          // =========================
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Transactions',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),

          const SizedBox(height: 6),
          Expanded(
            child: provider.selectedDayExpenses.isEmpty
                ? const Center(child: Text('No transactions for this day'))
                : ListView.builder(
                    itemCount: provider.selectedDayExpenses.length,
                    itemBuilder: (_, i) {
                      final e = provider.selectedDayExpenses[i];

                      return Dismissible(
                        key: ValueKey(e.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          padding: const EdgeInsets.only(right: 20),
                          alignment: Alignment.centerRight,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        confirmDismiss: (_) async {
                          return await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Delete Expense?'),
                              content: const Text(
                                'This expense will be permanently deleted.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );
                        },
                        onDismissed: (_) {
                          provider.deleteExpense(e.id);
                        },
                        child: Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.primaryContainer,
                              child: const Icon(Icons.receipt_long),
                            ),
                            title: Text(
                              '₹ ${e.amount.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              e.note.isNotEmpty ? e.note : e.category,
                            ),

                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditExpenseScreen(expense: e),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // =========================
          // BOTTOM ACTIONS
          // =========================
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.upload),
                        label: const Text('Export'),
                        onPressed: () async {
                          final file = await BackupService.exportBackup(
                            expenses: provider.expenses,
                            dailyIncome: provider.dailyIncome,
                            absentDays: provider.absentDays,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Backup saved:\n${file.path}'),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.download),
                        label: const Text('Import'),
                        onPressed: () async {
                          final data = await BackupService.importBackup();
                          if (data != null) {
                            await provider.restoreFromBackup(data);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TextButton.icon(
                  icon: const Icon(Icons.delete_forever, color: Colors.red),
                  label: const Text(
                    'Clear All Data',
                    style: TextStyle(color: Colors.red),
                  ),
                  onPressed: () {
                    provider.clearAll();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
