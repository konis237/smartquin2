import 'package:isar/isar.dart';

part 'client_debt_model.g.dart';

@collection
class ClientDebtModel {
  Id id = Isar.autoIncrement;

  // Client
  @Index()
  late int clientId;
  late String clientName; // Denormalise pour rapidite

  // Montants
  late double totalAmount; // Montant total de la dette
  late double paidAmount; // Montant paye
  late double remainingAmount; // Reste à payer

  // Origine de la dette
  @Enumerated(EnumType.name)
  late DebtSource source; // invoice, supplier_order

  int? sourceId; // ID de la facture/commande
  String? sourceReference; // Numero de reference (8336818, etc.)

  // Statut
  @Enumerated(EnumType.name)
  @Index()
  late DebtStatus status = DebtStatus.active; // active, partial, settled, overdue

  // Dates
  @Index()
  late DateTime createdAt;
  DateTime? dueDate; // Date d'echeance
  DateTime? settledAt; // Date de reglement complet

  // Notes
  String? notes;

  ClientDebtModel();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'clientId': clientId,
        'clientName': clientName,
        'totalAmount': totalAmount,
        'paidAmount': paidAmount,
        'remainingAmount': remainingAmount,
        'source': source.name,
        'sourceId': sourceId,
        'sourceReference': sourceReference,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'dueDate': dueDate?.toIso8601String(),
        'settledAt': settledAt?.toIso8601String(),
        'notes': notes,
      };

  static ClientDebtModel fromJson(Map<String, dynamic> json) {
    return ClientDebtModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..clientId = json['clientId']
      ..clientName = json['clientName']
      ..totalAmount = (json['totalAmount'] as num).toDouble()
      ..paidAmount = (json['paidAmount'] as num).toDouble()
      ..remainingAmount = (json['remainingAmount'] as num).toDouble()
      ..source = DebtSource.values.firstWhere((e) => e.name == json['source'])
      ..sourceId = json['sourceId']
      ..sourceReference = json['sourceReference']
      ..status = DebtStatus.values.firstWhere((e) => e.name == json['status'])
      ..createdAt = DateTime.parse(json['createdAt'])
      ..dueDate = json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null
      ..settledAt = json['settledAt'] != null ? DateTime.parse(json['settledAt']) : null
      ..notes = json['notes'];
  }
}

enum DebtSource { invoice, supplierOrder, order }

enum DebtStatus {
  active, // Active
  partial, // Partiellement payee
  settled, // Reglee
  overdue, // En retard
}
