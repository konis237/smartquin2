import 'package:isar/isar.dart';

part 'stock_movement_model.g.dart';

enum StockMovementType { entry, exit }

@collection
class StockMovementModel {
  Id id = Isar.autoIncrement;
  late int productId;

  @enumerated
  late StockMovementType type;
  late double quantity;

  late String user;
  DateTime date = DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'productId': productId,
        'type': type.name,
        'quantity': quantity,
        'user': user,
        'date': date.toIso8601String(),
      };

  static StockMovementModel fromJson(Map<String, dynamic> json) {
    return StockMovementModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..productId = json['productId']
      ..type = StockMovementType.values.firstWhere((e) => e.name == json['type'])
      ..quantity = (json['quantity'] as num).toDouble()
      ..user = json['user']
      ..date = DateTime.parse(json['date']);
  }
}
