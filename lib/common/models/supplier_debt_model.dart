import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:isar/isar.dart';

part 'supplier_debt_model.g.dart';

@collection
class SupplierDebtModel {
  Id id = Isar.autoIncrement;

  @Index()
  late int supplierId;
  late String supplierName;

  late double totalAmount;
  late double paidAmount;
  late double remainingAmount;

  late String sourceType;
  int? sourceId;
  String? sourceReference;

  @Enumerated(EnumType.name)
  @Index()
  late DebtStatus status;

  @Index()
  late DateTime createdAt;
  DateTime? dueDate;
  DateTime? settledAt;

  String? notes;

  SupplierDebtModel();

  // --- AJOUTS POUR LA PHASE 1 ---

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'supplierId': supplierId,
        'supplierName': supplierName,
        'totalAmount': totalAmount,
        'paidAmount': paidAmount,
        'remainingAmount': remainingAmount,
        'sourceType': sourceType,
        'sourceId': sourceId,
        'sourceReference': sourceReference,
        'status': status.name, // Conversion Enum -> String
        'createdAt': createdAt.toIso8601String(),
        'dueDate': dueDate?.toIso8601String(),
        'settledAt': settledAt?.toIso8601String(),
        'notes': notes,
      };

  static SupplierDebtModel fromJson(Map<String, dynamic> json) {
    return SupplierDebtModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..supplierId = json['supplierId']
      ..supplierName = json['supplierName']
      ..totalAmount = (json['totalAmount'] as num).toDouble()
      ..paidAmount = (json['paidAmount'] as num).toDouble()
      ..remainingAmount = (json['remainingAmount'] as num).toDouble()
      ..sourceType = json['sourceType']
      ..sourceId = json['sourceId']
      ..sourceReference = json['sourceReference']
      ..status = DebtStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => DebtStatus.active,
      )
      ..createdAt = DateTime.parse(json['createdAt'])
      ..dueDate = json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null
      ..settledAt = json['settledAt'] != null ? DateTime.parse(json['settledAt']) : null
      ..notes = json['notes'];
  }
}
