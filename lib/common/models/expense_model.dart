import 'package:isar/isar.dart';

part 'expense_model.g.dart';

@collection
class ExpenseModel {
  Id id = Isar.autoIncrement;

  late String label;
  late double amount;
  late String category;
  DateTime date = DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'label': label,
        'amount': amount,
        'category': category,
        'date': date.toIso8601String(),
      };

  static ExpenseModel fromJson(Map<String, dynamic> json) {
    return ExpenseModel()
      ..id = json['id'] != null ? (json['id'] as num).toInt() : Isar.autoIncrement
      ..label = json['label'] as String? ?? ''
      ..amount = (json['amount'] as num?)?.toDouble() ?? 0.0
      ..category = json['category'] as String? ?? ''
      ..date = _parseDate(json['date']);
  }

  /// Parse sécurisée d'une date : accepte String ISO8601 ou null
  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is String && value.isNotEmpty) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }
}
