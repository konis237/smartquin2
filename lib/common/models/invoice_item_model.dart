import 'package:isar/isar.dart';

part 'invoice_item_model.g.dart';

@collection
class InvoiceItemModel {
  Id id = Isar.autoIncrement;

  late int invoiceId;
  late String productName;
  late String? reference;

  late int productId;
  late double quantity;
  late double price;
  late double total;
  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'invoiceId': invoiceId,
        'productName': productName,
        'productId': productId,
        'quantity': quantity,
        'price': price,
        'total': total,
        'reference': reference ?? '',
      };

  static InvoiceItemModel fromJson(Map<String, dynamic> json) {
    return InvoiceItemModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..invoiceId = json['invoiceId']
      ..productName = json['productName']
      ..reference = json['reference'] ?? ''
      ..productId = json['productId']
      ..quantity = (json['quantity'] as num).toDouble()
      ..price = (json['price'] as num).toDouble()
      ..total = (json['total'] as num).toDouble();
  }
}
