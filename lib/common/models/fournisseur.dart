import 'package:isar/isar.dart';

part 'fournisseur.g.dart';

@collection
class Fournisseur {
  Id id = Isar.autoIncrement;
  late String nom;
  String? telephone;
  String? adresse;
  DateTime createdAt = DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'nom': nom,
        'telephone': telephone,
        'adresse': adresse,
        'createdAt': createdAt.toIso8601String(),
      };

  static Fournisseur fromJson(Map<String, dynamic> json) {
    return Fournisseur()
      ..id = json['id'] ?? Isar.autoIncrement
      ..nom = json['nom']
      ..telephone = json['telephone']
      ..adresse = json['adresse']
      ..createdAt = DateTime.parse(json['createdAt']);
  }
}
