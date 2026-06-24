import 'package:isar/isar.dart';

part 'client.g.dart';

@collection
class Client {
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

  static Client fromJson(Map<String, dynamic> json) {
    return Client()
      ..id = json['id'] ?? Isar.autoIncrement
      ..nom = json['nom']
      ..telephone = json['telephone']
      ..adresse = json['adresse']
      ..createdAt = DateTime.parse(json['createdAt']);
  }
}
