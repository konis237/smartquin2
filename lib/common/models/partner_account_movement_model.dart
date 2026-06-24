import 'package:isar/isar.dart';

part 'partner_account_movement_model.g.dart';

@collection
class PartnerAccountMovementModel {
  Id id = Isar.autoIncrement;

  @Index()
  late int partnerId;

  @Enumerated(EnumType.name)
  @Index()
  late MovementType type;

  late double montant;
  late double soldeAvant;
  late double soldeApres;

  late String reference;

  @Index()
  late DateTime date;

  PartnerAccountMovementModel();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'partnerId': partnerId,
        'type': type.name,
        'montant': montant,
        'soldeAvant': soldeAvant,
        'soldeApres': soldeApres,
        'reference': reference,
        'date': date.toIso8601String(),
      };

  static PartnerAccountMovementModel fromJson(Map<String, dynamic> json) {
    return PartnerAccountMovementModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..partnerId = json['partnerId']
      ..type = MovementType.values.firstWhere((e) => e.name == json['type'])
      ..montant = (json['montant'] as num).toDouble()
      ..soldeAvant = (json['soldeAvant'] as num).toDouble()
      ..soldeApres = (json['soldeApres'] as num).toDouble()
      ..reference = json['reference']
      ..date = DateTime.parse(json['date']);
  }
}

enum MovementType { achatCredit, versement, annulationVersement }
