import 'package:isar/isar.dart';

part 'delivery_note_model.g.dart';

@collection
class DeliveryNoteModel {
  Id id = Isar.autoIncrement;

  // Reference
  @Index(unique: true)
  late String deliveryNumber; // BL25-0001

  // Lie à quoi ?
  @Index()
  late int linkedToId; // ID de la commande fournisseur

  // Details livraison
  late String deliveredTo; // Nom du client/destinataire

  String? deliveryAddress; // Adresse de livraison

  @Enumerated(EnumType.name)
  late DeliveryStatus status;

  // Dates
  late DateTime createdAt;

  DeliveryNoteModel();

  // --- AJOUTS POUR LA PHASE 1 (SYNCHRONISATION) ---

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'deliveryNumber': deliveryNumber,
        'linkedToId': linkedToId,
        'deliveredTo': deliveredTo,
        'deliveryAddress': deliveryAddress,
        'status': status.name, // Conversion Enum -> String
        'createdAt': createdAt.toIso8601String(),
      };

  static DeliveryNoteModel fromJson(Map<String, dynamic> json) {
    return DeliveryNoteModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..deliveryNumber = json['deliveryNumber']
      ..linkedToId = json['linkedToId']
      ..deliveredTo = json['deliveredTo']
      ..deliveryAddress = json['deliveryAddress']
      ..status = DeliveryStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => DeliveryStatus.pending,
      )
      ..createdAt = DateTime.parse(json['createdAt']);
  }
}

enum DeliveryStatus {
  pending, // En attente
  delivered, // Livre
  cancelled, // Annule
}
