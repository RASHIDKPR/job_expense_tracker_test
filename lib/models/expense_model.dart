import 'package:uuid/uuid.dart';

class ExpenseModel {
  final String id;
  final double amount;
  final DateTime date;
  final String category;
  final String note;

  ExpenseModel({
    String? id,
    required this.amount,
    required this.date,
    required this.category,
    this.note = '',
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'date': date.toIso8601String(),
    'category': category,
    'note': note,
  };

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'],
      amount: json['amount'],
      date: DateTime.parse(json['date']),
      category: json['category'],
      note: json['note'] ?? '',
    );
  }
}
