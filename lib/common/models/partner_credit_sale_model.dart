import 'package:isar/isar.dart';

part 'partner_credit_sale_model.g.dart';

@collection
class PartnerCreditSaleModel {
  Id id = Isar.autoIncrement;

  @Index()
  late int partnerId;
  late String partnerName;

  @Index()
  late String numeroFacture;

  @Index()
  late DateTime date;

  late double montantTotal;

  @Enumerated(EnumType.name)
  @Index()
  late SaleStatus status;

  late int userId;
  String? userName;

  PartnerCreditSaleModel();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'partnerId': partnerId,
        'partnerName': partnerName,
        'numeroFacture': numeroFacture,
        'date': date.toIso8601String(),
        'montantTotal': montantTotal,
        'status': status.name,
        'userId': userId,
        'userName': userName,
      };

  static PartnerCreditSaleModel fromJson(Map<String, dynamic> json) {
    return PartnerCreditSaleModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..partnerId = json['partnerId']
      ..partnerName = json['partnerName']
      ..numeroFacture = json['numeroFacture']
      ..date = DateTime.parse(json['date'])
      ..montantTotal = (json['montantTotal'] as num).toDouble()
      ..status = SaleStatus.values.firstWhere((e) => e.name == json['status'])
      ..userId = json['userId']
      ..userName = json['userName'];
  }
}

enum SaleStatus { impayee, partiellementPayee, soldee }
