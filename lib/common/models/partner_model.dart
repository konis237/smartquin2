import 'package:isar/isar.dart';

part 'partner_model.g.dart';

@collection
class PartnerModel {
  Id id = Isar.autoIncrement;
  late String nom;

  @Index()
  late String telephone;
  late String adresse;
  String? email;

  late double solde; // Positif = dette du partenaire

  @Enumerated(EnumType.name)
  @Index()
  late PartnerStatus status;

  @Index()
  late DateTime dateCreation;

  PartnerModel();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'telephone': telephone,
        'adresse': adresse,
        'email': email,
        'nom': nom,
        'solde': solde,
        'status': status.name,
        'dateCreation': dateCreation.toIso8601String(),
      };

  static PartnerModel fromJson(Map<String, dynamic> json) {
    return PartnerModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..telephone = json['telephone']
      ..nom = json['nom']
      ..adresse = json['adresse']
      ..email = json['email']
      ..solde = (json['solde'] as num).toDouble()
      ..status = PartnerStatus.values.firstWhere((e) => e.name == json['status'])
      ..dateCreation = DateTime.parse(json['dateCreation']);
  }
}

enum PartnerStatus { actif, inactif, suspendu }
