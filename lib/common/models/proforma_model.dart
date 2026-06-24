// lib/common/models/proforma_model.dart
import 'package:isar/isar.dart';

part 'proforma_model.g.dart';

@collection
class ProformaModel {
  Id id = Isar.autoIncrement;

  late String proformaNumber;
  late String clientName;
  String? clientPhone;
  String? clientAddress;
  late double total;
  late DateTime createdAt;
  bool isConverted = false;
  bool isCancelled = false;

  // ──────────────────────────────────────────────
  ProformaModel();

  factory ProformaModel.fromJson(Map<String, dynamic> json) {
    return ProformaModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..proformaNumber = json['proformaNumber'] ?? ''
      ..clientName = json['clientName'] ?? ''
      ..clientPhone = json['clientPhone']
      ..clientAddress = json['clientAddress']
      ..total = (json['total'] ?? 0.0).toDouble()
      ..createdAt = json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now()
      ..isConverted = json['isConverted'] ?? false
      ..isCancelled = json['isCancelled'] ?? false;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'proformaNumber': proformaNumber,
        'clientName': clientName,
        'clientPhone': clientPhone,
        'clientAddress': clientAddress,
        'total': total,
        'createdAt': createdAt.toIso8601String(),
        'isConverted': isConverted,
        'isCancelled': isCancelled,
      };
}
