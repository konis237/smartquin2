import 'package:isar/isar.dart';

part 'transaction.g.dart';

enum TypeTransaction { commande, paiement, transport }

@collection
class Transaction {
  Id id = Isar.autoIncrement;
  late String reference;
  late DateTime date;
  late String libelle;
  late double montant;
  late bool isDebit;

  @Enumerated(EnumType.name)
  late TypeTransaction type;
  bool? istransport; // pour differencier les transports des autres transactions

  int? commandeId; // rempli si type == commande
  int? clientId;
  int? fournisseurId;

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'reference': reference,
        'date': date.toIso8601String(),
        'libelle': libelle,
        'montant': montant,
        'isDebit': isDebit,
        'type': type.name,
        'commandeId': commandeId,
        'clientId': clientId,
        'fournisseurId': fournisseurId,
      };

  static Transaction fromJson(Map<String, dynamic> json) {
    return Transaction()
      ..id = json['id'] ?? Isar.autoIncrement
      ..reference = json['reference']
      ..date = DateTime.parse(json['date'])
      ..libelle = json['libelle']
      ..montant = (json['montant'] as num).toDouble()
      ..isDebit = json['isDebit']
      ..type = TypeTransaction.values.firstWhere((e) => e.name == json['type'])
      ..commandeId = json['commandeId']
      ..clientId = json['clientId']
      ..fournisseurId = json['fournisseurId'];
  }
}
