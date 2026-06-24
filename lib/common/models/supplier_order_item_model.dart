import 'package:isar/isar.dart';

part 'supplier_order_item_model.g.dart';

@collection
class SupplierOrderItemModel {
  Id id = Isar.autoIncrement;

  // Commande parent
  @Index()
  late int orderId;

  // Produit
  int? productId; // Reference au catalogue (optionnel)
  late String productName;

  // Quantites et prix
  late double quantity;
  late double total;

  // Notes
  String? notes;

  SupplierOrderItemModel();
  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'orderId': orderId,
        'productId': productId,
        'productName': productName,
        'quantity': quantity,
        'total': total,
        'notes': notes,
      };

  static SupplierOrderItemModel fromJson(Map<String, dynamic> json) {
    return SupplierOrderItemModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..orderId = json['orderId']
      ..productId = json['productId']
      ..productName = json['productName']
      ..quantity = (json['quantity'] as num).toDouble()
      ..total = (json['total'] as num).toDouble()
      ..notes = json['notes'];
  }
}
