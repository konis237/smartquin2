// lib/common/models/proforma_item_model.dart
import 'package:isar/isar.dart';

part 'proforma_item_model.g.dart';

@collection
class ProformaItemModel {
  Id id = Isar.autoIncrement;

  late int proformaId;
  late String productName;
  String? reference;
  late double quantity;
  late double unitPrice;
  late double total;

  // ──────────────────────────────────────────────
  ProformaItemModel();

  factory ProformaItemModel.fromJson(Map<String, dynamic> json) {
    return ProformaItemModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..proformaId = json['proformaId'] ?? 0
      ..productName = json['productName'] ?? ''
      ..reference = json['reference']
      ..quantity = (json['quantity'] ?? 0.0).toDouble()
      ..unitPrice = (json['unitPrice'] ?? 0.0).toDouble()
      ..total = (json['total'] ?? 0.0).toDouble();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'proformaId': proformaId,
        'productName': productName,
        'reference': reference,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'total': total,
      };
}
