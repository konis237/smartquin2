import 'package:isar/isar.dart';

part 'partner_credit_sale_item_model.g.dart';

@collection
class PartnerCreditSaleItemModel {
  Id id = Isar.autoIncrement;

  @Index()
  late int creditSaleId;

  late int productId;
  late String productName;
  late String? productReference;

  late double quantite;
  late double prixUnitaire;
  late double total;

  PartnerCreditSaleItemModel();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'creditSaleId': creditSaleId,
        'productId': productId,
        'productName': productName,
        'productReference': productReference,
        'quantite': quantite,
        'prixUnitaire': prixUnitaire,
        'total': total,
      };

  static PartnerCreditSaleItemModel fromJson(Map<String, dynamic> json) {
    return PartnerCreditSaleItemModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..creditSaleId = json['creditSaleId']
      ..productId = json['productId']
      ..productName = json['productName']
      ..productReference = json['productReference']
      ..quantite = (json['quantite'] as num).toDouble()
      ..prixUnitaire = (json['prixUnitaire'] as num).toDouble()
      ..total = (json['total'] as num).toDouble();
  }
}
