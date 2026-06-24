import 'package:isar/isar.dart';

part 'commande.g.dart';

enum StatutCommande { nonPaye, partielPaye, paye }

@collection
class Commande {
  Id id = Isar.autoIncrement;
  late String reference;
  late DateTime date;
  late String designation;
  late double quantite;
  late double prixFournisseur;
  late double prixClient;
  late double transport;
  String? bonLivraison;
  String? vendeur;

  @Enumerated(EnumType.name)
  late StatutCommande statut;

  late int clientId;
  late int fournisseurId;

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'reference': reference,
        'date': date.toIso8601String(),
        'designation': designation,
        'quantite': quantite,
        'prixFournisseur': prixFournisseur,
        'prixClient': prixClient,
        'transport': transport,
        'bonLivraison': bonLivraison,
        'vendeur': vendeur,
        'statut': statut.name,
        'clientId': clientId,
        'fournisseurId': fournisseurId,
      };

  static Commande fromJson(Map<String, dynamic> json) {
    return Commande()
      ..id = json['id'] ?? Isar.autoIncrement
      ..reference = json['reference']
      ..date = DateTime.parse(json['date'])
      ..designation = json['designation']
      ..quantite = (json['quantite'] as num).toDouble()
      ..prixFournisseur = (json['prixFournisseur'] as num).toDouble()
      ..prixClient = (json['prixClient'] as num).toDouble()
      ..transport = (json['transport'] as num).toDouble()
      ..bonLivraison = json['bonLivraison']
      ..vendeur = json['vendeur']
      ..statut = StatutCommande.values.firstWhere((e) => e.name == json['statut'])
      ..clientId = json['clientId']
      ..fournisseurId = json['fournisseurId'];
  }
}
