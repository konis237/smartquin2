import 'package:isar/isar.dart';

part 'product_model.g.dart';

@collection
class ProductModel {
  Id id = Isar.autoIncrement;

  late String? reference; // Champ desormais stocke en base de donnees
  late String name;
  late double price;
  late double buyingPrice;
  late String category;
  late double stock;
  late double minStockLevel;
  late String unitOfMeasure;

  DateTime createdAt = DateTime.now();
  DateTime updatedAt = DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'reference': reference,
        'name': name,
        'price': price,
        'buyingPrice': buyingPrice,
        'category': category,
        'stock': stock,
        'minStockLevel': minStockLevel,
        'unitOfMeasure': unitOfMeasure,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  static ProductModel fromJson(Map<String, dynamic> json) {
    return ProductModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..reference = json['reference'] ?? '' // Gere le cas où la ref n'existe pas encore
      ..name = json['name']
      ..price = (json['price'] as num).toDouble()
      ..buyingPrice = (json['buyingPrice'] as num).toDouble()
      ..category = json['category']
      ..stock = (json['stock'] as num).toDouble()
      ..minStockLevel = (json['minStockLevel'] as num).toDouble()
      ..unitOfMeasure = json['unitOfMeasure']
      ..createdAt = DateTime.parse(json['createdAt'])
      ..updatedAt = DateTime.parse(json['updatedAt']);
  }

  @override
  String toString() {
    // TODO: implement toString
    return "$id, $name,$price,$buyingPrice,$category,$stock,$minStockLevel,$unitOfMeasure";
  }
}
