import 'package:isar/isar.dart';

part 'supplier_order_model.g.dart';

@collection
class SupplierOrderModel {
  Id id = Isar.autoIncrement;
  // Reference
  @Index()
  late String orderNumber;
  // Client final (pour qui on achete)
  @Index()
  late int clientId;
  late String clientName;
  // Fournisseur (chez qui on achete)
  @Index()
  late int supplierId;
  late String supplierName;
  // MONTANTS CLIENT (ce qu'ils nous doivent)
  late double subtotalClient; // Total facture au client
  // MONTANTS FOURNISSEUR (ce qu'on leur doit)
  late double subtotalSupplier; // Total qu'on doit au fournisseur
  // Transport
  late bool hasTransport;
  int? transportId;

  // Dates
  @Index()
  late DateTime createdAt;

  late String vendorName;

  SupplierOrderModel();
  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'orderNumber': orderNumber,
        'clientId': clientId,
        'clientName': clientName,
        'supplierId': supplierId,
        'supplierName': supplierName,
        'subtotalClient': subtotalClient,
        'subtotalSupplier': subtotalSupplier,
        'hasTransport': hasTransport,
        'transportId': transportId,
        'createdAt': createdAt.toIso8601String(),
        'vendorName': vendorName,
      };

  static SupplierOrderModel fromJson(Map<String, dynamic> json) {
    return SupplierOrderModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..orderNumber = json['orderNumber']
      ..clientId = json['clientId']
      ..clientName = json['clientName']
      ..supplierId = json['supplierId']
      ..supplierName = json['supplierName']
      ..subtotalClient = (json['subtotalClient'] as num).toDouble()
      ..subtotalSupplier = (json['subtotalSupplier'] as num).toDouble()
      ..hasTransport = json['hasTransport']
      ..transportId = json['transportId']
      ..createdAt = DateTime.parse(json['createdAt'])
      ..vendorName = json['vendorName'];
  }
}

enum OrderStatus {
  draft,
  confirmed,
  preparing,
  ready,
  shipped,
  delivered,
  cancelled,
}

enum PaymentStatus {
  unpaid,
  partial,
  paid,
}
