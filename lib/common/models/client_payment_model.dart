import 'package:isar/isar.dart';

part 'client_payment_model.g.dart';

@collection
class ClientPaymentModel {
  Id id = Isar.autoIncrement;

  // Client
  @Index()
  late int clientId;
  late String clientName;

  // Dette associee
  int? debtId;

  // Montant
  late double amount;

  // Methode de paiement
  @Enumerated(EnumType.name)
  late PaymentMethod method;

  // Reference
  String? referenceNumber; // Numero cheque, transaction, bordereau

  // Date
  @Index()
  late DateTime paymentDate;

  // Vendeur qui a encaisse
  late String receivedBy; // CLARENCE, POKAM, etc.

  // Notes
  String? notes;

  ClientPaymentModel();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'clientId': clientId,
        'clientName': clientName,
        'debtId': debtId,
        'amount': amount,
        'method': method.name,
        'referenceNumber': referenceNumber,
        'paymentDate': paymentDate.toIso8601String(),
        'receivedBy': receivedBy,
        'notes': notes,
      };

  static ClientPaymentModel fromJson(Map<String, dynamic> json) {
    return ClientPaymentModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..clientId = json['clientId']
      ..clientName = json['clientName']
      ..debtId = json['debtId']
      ..amount = (json['amount'] as num).toDouble()
      ..method = PaymentMethod.values.firstWhere((e) => e.name == json['method'])
      ..referenceNumber = json['referenceNumber']
      ..paymentDate = DateTime.parse(json['paymentDate'])
      ..receivedBy = json['receivedBy']
      ..notes = json['notes'];
  }
}

enum PaymentMethod {
  cash, // Especes
  mobileMoney, // Mobile Money
  check, // Cheque
  bankTransfer, // Virement
  other, // Autre
}
