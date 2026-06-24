import 'package:isar/isar.dart';

part 'partner_payment_model.g.dart';

@collection
class PartnerPaymentModel {
  Id id = Isar.autoIncrement;

  @Index()
  late int partnerId;
  late String partnerName;

  @Index()
  late String numeroRecu;

  @Index()
  late DateTime date;

  late double montant;

  @Enumerated(EnumType.name)
  late PaymentMode modePaiement;

  String? reference;

  late double soldeAvant;
  late double soldeApres;

  late int userId;
  String? userName;

  PartnerPaymentModel();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'partnerId': partnerId,
        'partnerName': partnerName,
        'numeroRecu': numeroRecu,
        'date': date.toIso8601String(),
        'montant': montant,
        'modePaiement': modePaiement.name,
        'reference': reference,
        'soldeAvant': soldeAvant,
        'soldeApres': soldeApres,
        'userId': userId,
        'userName': userName,
      };

  static PartnerPaymentModel fromJson(Map<String, dynamic> json) {
    return PartnerPaymentModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..partnerId = json['partnerId']
      ..partnerName = json['partnerName']
      ..numeroRecu = json['numeroRecu']
      ..date = DateTime.parse(json['date'])
      ..montant = (json['montant'] as num).toDouble()
      ..modePaiement = PaymentMode.values.firstWhere((e) => e.name == json['modePaiement'])
      ..reference = json['reference']
      ..soldeAvant = (json['soldeAvant'] as num).toDouble()
      ..soldeApres = (json['soldeApres'] as num).toDouble()
      ..userId = json['userId']
      ..userName = json['userName'];
  }
}

enum PaymentMode { especes, cheque, virement, mobileMoney }
