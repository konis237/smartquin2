import 'package:isar/isar.dart';

part 'order_item_model.g.dart';

@collection
class OrderItemModel {
  Id id = Isar.autoIncrement;

  // Commande parent
  @Index()
  late int orderId;

  // Produit (de notre stock)
  @Index()
  late int productId;
  late String productName;
  late String productReference;

  // Quantites et prix
  late double quantity;
  late double unitPrice; // Prix de vente
  late double discount; // Remise sur cet item (%)
  late double total; // Total apres remise

  // Stock
  late double availableStock; // Stock dispo au moment de la commande

  // Notes
  String? notes;

  OrderItemModel();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'orderId': orderId,
        'productId': productId,
        'productName': productName,
        'productReference': productReference,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'discount': discount,
        'total': total,
        'availableStock': availableStock,
        'notes': notes,
      };

  static OrderItemModel fromJson(Map<String, dynamic> json) {
    return OrderItemModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..orderId = json['orderId']
      ..productId = json['productId']
      ..productName = json['productName']
      ..productReference = json['productReference']
      ..quantity = (json['quantity'] as num).toDouble()
      ..unitPrice = (json['unitPrice'] as num).toDouble()
      ..discount = (json['discount'] as num).toDouble()
      ..total = (json['total'] as num).toDouble()
      ..availableStock = (json['availableStock'] as num).toDouble()
      ..notes = json['notes'];
  }
}
