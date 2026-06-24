import 'package:isar/isar.dart';

part 'cash_register_model.g.dart';

enum CashRegisterStatus { open, closed }

@collection
class CashRegisterModel {
  Id id = Isar.autoIncrement;
  DateTime openTime = DateTime.now();
  DateTime? closeTime;

  double openingBalance = 0;
  double closingBalance = 0;

  double totalSales = 0;

  @enumerated
  CashRegisterStatus status = CashRegisterStatus.open;

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'openTime': openTime.toIso8601String(),
        'closeTime': closeTime?.toIso8601String(),
        'openingBalance': openingBalance,
        'closingBalance': closingBalance,
        'totalSales': totalSales,
        'status': status.name,
      };

  static CashRegisterModel fromJson(Map<String, dynamic> json) {
    return CashRegisterModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..openTime = DateTime.parse(json['openTime'])
      ..closeTime = json['closeTime'] != null ? DateTime.parse(json['closeTime']) : null
      ..openingBalance = (json['openingBalance'] as num).toDouble()
      ..closingBalance = (json['closingBalance'] as num).toDouble()
      ..totalSales = (json['totalSales'] as num).toDouble()
      ..status = CashRegisterStatus.values.firstWhere((e) => e.name == json['status']);
  }
}
