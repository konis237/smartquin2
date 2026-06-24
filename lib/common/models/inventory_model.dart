import 'package:isar/isar.dart';

part 'inventory_model.g.dart';

enum InventoryStatus {
  inProgress, // En cours
  validated, // Valide
  cancelled, // Annule
}

@collection
class InventoryModel {
  Id id = Isar.autoIncrement;

  late String reference; // Ex: INV-2023-10
  late DateTime date;
  late String responsable; // Nom de l'utilisateur

  @Enumerated(EnumType.name)
  late InventoryStatus status;

  late int totalCount; // Nombre total de produits
  late int scannedCount; // Nombre de produits scannes
  late double totalVariance; // ecart financier total en F CFA

  // Liste des items de l'inventaire (embarque)
  late List<InventoryItem> items;

  DateTime? createdAt;
  DateTime? updatedAt;

  InventoryModel();
  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'reference': reference,
        'date': date.toIso8601String(),
        'responsable': responsable,
        'status': status.name,
        'totalCount': totalCount,
        'scannedCount': scannedCount,
        'totalVariance': totalVariance,
        'items': items.map((i) => i.toJson()).toList(), // Serialisation de la liste embedded
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  static InventoryModel fromJson(Map<String, dynamic> json) {
    return InventoryModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..reference = json['reference']
      ..date = DateTime.parse(json['date'])
      ..responsable = json['responsable']
      ..status = InventoryStatus.values.firstWhere((e) => e.name == json['status'])
      ..totalCount = json['totalCount']
      ..scannedCount = json['scannedCount']
      ..totalVariance = (json['totalVariance'] as num).toDouble()
      ..items = (json['items'] as List).map((i) => InventoryItem.fromJson(i)).toList()
      ..createdAt = json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null
      ..updatedAt = json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null;
  }
}

// Classe embarquee pour les items d'inventaire
@embedded
class InventoryItem {
  late int productId;
  late String productName;
  late double productPrice;

  late double systemStock; // Stock dans le systeme
  late double realStock; // Stock compte physiquement

  // Calcule automatiquement
  double get difference => realStock - systemStock;

  InventoryItem();
  Map<String, dynamic> toJson() => {
        'productId': productId,
        'productName': productName,
        'productPrice': productPrice,
        'systemStock': systemStock,
        'realStock': realStock,
      };

  static InventoryItem fromJson(Map<String, dynamic> json) {
    return InventoryItem()
      ..productId = json['productId']
      ..productName = json['productName']
      ..productPrice = (json['productPrice'] as num).toDouble()
      ..systemStock = (json['systemStock'] as num).toDouble()
      ..realStock = (json['realStock'] as num).toDouble();
  }
}
