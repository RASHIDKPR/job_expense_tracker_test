import 'dart:io';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:permission_handler/permission_handler.dart';

import '../models/expense_model.dart';

class ExportService {
  static const double dailyIncome = 550;

  // ======================================================
  // ✅ BACKWARD COMPATIBILITY (DO NOT REMOVE)
  // ======================================================
  static Future<File> exportToPdf(List<ExpenseModel> expenses) {
    return exportDailyPdf(expenses);
  }

  // ======================================================
  // DAILY PDF → Download/JobExpenseTracker/pdf/
  // ======================================================
  static Future<File> exportDailyPdf(List<ExpenseModel> expenses) async {
    return _generatePdf(
      expenses: expenses,
      folderName: 'pdf',
      title: 'Daily Expense Report',
      filePrefix: 'Daily',
    );
  }

  // ======================================================
  // MONTHLY PDF → Download/JobExpenseTracker/reports/
  // ======================================================
  static Future<File> exportMonthlyPdf({
    required List<ExpenseModel> allExpenses,
    required int month,
    required int year,
  }) async {
    final monthlyExpenses = allExpenses
        .where((e) => e.date.month == month && e.date.year == year)
        .toList();

    return _generatePdf(
      expenses: monthlyExpenses,
      folderName: 'reports',
      title: 'Monthly Expense Report',
      subtitle: DateFormat('MMMM yyyy').format(DateTime(year, month)),
      filePrefix: 'Monthly',
    );
  }

  // ======================================================
  // CORE PDF GENERATOR (SHARED)
  // ======================================================
  static Future<File> _generatePdf({
    required List<ExpenseModel> expenses,
    required String folderName,
    required String title,
    String? subtitle,
    required String filePrefix,
  }) async {
    final pdf = pw.Document();
    final font = pw.Font.helvetica();

    expenses.sort((a, b) => a.date.compareTo(b.date));

    double runningBalance = 0;
    DateTime? lastIncomeDate;
    final rows = <List<String>>[];

    for (final e in expenses) {
      double income = 0;

      if (lastIncomeDate == null || !_sameDay(lastIncomeDate!, e.date)) {
        income = dailyIncome;
        runningBalance += income;
        lastIncomeDate = e.date;
      }

      runningBalance -= e.amount;

      rows.add([
        DateFormat('dd/MM/yyyy').format(e.date),
        e.category,
        e.note.isNotEmpty ? e.note : '-', // ✅ NOTE ADDED
        '₹ ${income.toStringAsFixed(0)}',
        '₹ ${e.amount.toStringAsFixed(0)}',
        '₹ ${runningBalance.toStringAsFixed(0)}',
      ]);
    }

    final totalExpense = expenses.fold(0.0, (s, e) => s + e.amount);
    final workingDays = expenses.map((e) => _dateOnly(e.date)).toSet().length;
    final totalIncome = workingDays * dailyIncome;
    final finalBalance = totalIncome - totalExpense;

    pdf.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.all(24),
        build: (_) => [
          pw.Text(
            'Job Expense Tracker',
            style: pw.TextStyle(
              font: font,
              fontSize: 26,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Text(title, style: pw.TextStyle(font: font)),
          if (subtitle != null)
            pw.Text(
              subtitle,
              style: pw.TextStyle(font: font, color: PdfColors.grey700),
            ),

          pw.SizedBox(height: 20),

          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
            children: [
              _summary(font, 'Income', totalIncome, PdfColors.green),
              _summary(font, 'Expense', totalExpense, PdfColors.red),
              _summary(
                font,
                finalBalance >= 0 ? 'Profit' : 'Loss',
                finalBalance.abs(),
                finalBalance >= 0 ? PdfColors.green : PdfColors.red,
              ),
            ],
          ),

          pw.SizedBox(height: 24),

          pw.Table.fromTextArray(
            headers: [
              'Date',
              'Category',
              'Note', // ✅ HEADER ADDED
              'Income',
              'Expense',
              'Balance',
            ],
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            headerStyle: pw.TextStyle(
              font: font,
              fontWeight: pw.FontWeight.bold,
            ),
            cellStyle: pw.TextStyle(font: font),
            data: rows,
          ),
        ],
      ),
    );

    // ================= STORAGE =================
    final status = await Permission.storage.request();
    if (!status.isGranted) {
      throw Exception('Storage permission denied');
    }

    final baseDir = Directory('/storage/emulated/0/Download/JobExpenseTracker');
    final targetDir = Directory('${baseDir.path}/$folderName');

    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final fileName =
        '${filePrefix}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.pdf';

    final file = File('${targetDir.path}/$fileName');
    await file.writeAsBytes(await pdf.save());

    return file;
  }

  // ================= HELPERS =================
  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static pw.Column _summary(
    pw.Font font,
    String label,
    double value,
    PdfColor color,
  ) {
    return pw.Column(
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(font: font, color: PdfColors.grey700),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          '₹ ${value.toStringAsFixed(0)}',
          style: pw.TextStyle(
            font: font,
            fontWeight: pw.FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
