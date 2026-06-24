import 'package:isar/isar.dart';

part 'cash_register_history_model.g.dart';

@collection
class CashRegisterHistoryModel {
  Id id = Isar.autoIncrement;

  late DateTime date;
  late double openingBalance;
  late double closingBalance;
  late double totalSales;
  late double totalExpenses;
  late double totalOrangeMoney;
  late double totalPayments;
  late double difference;

  late DateTime openTime;
  DateTime? closeTime;

  String? notes;

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'date': date.toIso8601String(),
        'openingBalance': openingBalance,
        'closingBalance': closingBalance,
        'totalSales': totalSales,
        'totalExpenses': totalExpenses,
        'totalOrangeMoney': totalOrangeMoney,
        'totalPayments': totalPayments,
        'difference': difference,
        'openTime': openTime.toIso8601String(),
        'closeTime': closeTime?.toIso8601String(),
        'notes': notes,
      };

  static CashRegisterHistoryModel fromJson(Map<String, dynamic> json) {
    return CashRegisterHistoryModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..date = DateTime.parse(json['date'])
      ..openingBalance = (json['openingBalance'] as double).toDouble()
      ..closingBalance = (json['closingBalance'] as double).toDouble()
      ..totalSales = (json['totalSales'] as double).toDouble()
      ..totalExpenses = (json['totalExpenses'] as double).toDouble()
      ..totalOrangeMoney = (json['totalOrangeMoney'] as double).toDouble()
      ..totalPayments = (json['totalPayments'] as double).toDouble()
      ..difference = (json['difference'] as double).toDouble()
      ..openTime = json['openTime'] != null ? DateTime.parse(json['openTime']) : DateTime.now()
      ..closeTime = json['closeTime'] != null ? DateTime.parse(json['closeTime']) : DateTime.now()
      ..notes = json['notes'];
  }
}
