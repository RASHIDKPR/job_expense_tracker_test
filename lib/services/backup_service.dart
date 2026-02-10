import 'dart:convert';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:file_picker/file_picker.dart';

import '../models/expense_model.dart';

class BackupService {
  // =========================
  // EXPORT BACKUP → backup/
  // =========================
  static Future<File> exportBackup({
    required List<ExpenseModel> expenses,
    required double dailyIncome,
    required Set<String> absentDays,
  }) async {
    final data = {
      'dailyIncome': dailyIncome,
      'absentDays': absentDays.toList(),
      'expenses': expenses.map((e) => e.toJson()).toList(),
    };

    final status = await Permission.storage.request();
    if (!status.isGranted) {
      throw Exception('Storage permission denied');
    }

    final baseDir = Directory('/storage/emulated/0/Download/JobExpenseTracker');
    final backupDir = Directory('${baseDir.path}/backup');

    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }

    final fileName =
        'JobExpenseBackup_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.json';

    final file = File('${backupDir.path}/$fileName');
    await file.writeAsString(jsonEncode(data));

    return file;
  }

  // =========================
  // IMPORT BACKUP ← backup/
  // =========================
  static Future<Map<String, dynamic>?> importBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result == null) return null;

    final file = File(result.files.single.path!);
    final content = await file.readAsString();

    return jsonDecode(content);
  }
}
