import 'package:flutter_application_1/common/models/client_payment_model.dart';
import 'package:isar/isar.dart';

part 'supplier_payment_model.g.dart';

@collection
class SupplierPaymentModel {
  Id id = Isar.autoIncrement;

  // Fournisseur qu'on paie
  @Index()
  late int supplierId;
  late String supplierName;

  // Dette associee
  int? debtId;

  // MONTANT PAYe
  late double amount;

  // Methode
  @Enumerated(EnumType.name)
  late PaymentMethod method;

  String? referenceNumber; // Numero cheque, virement, etc.

  // Date
  @Index()
  late DateTime paymentDate;

  // Paye par (qui dans notre entreprise)
  late String paidBy; // CLARENCE, etc.

  String? notes;

  SupplierPaymentModel();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'supplierId': supplierId,
        'supplierName': supplierName,
        'debtId': debtId,
        'amount': amount,
        'method': method.name,
        'referenceNumber': referenceNumber,
        'paymentDate': paymentDate.toIso8601String(),
        'paidBy': paidBy,
        'notes': notes,
      };

  static SupplierPaymentModel fromJson(Map<String, dynamic> json) {
    return SupplierPaymentModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..supplierId = json['supplierId']
      ..supplierName = json['supplierName']
      ..debtId = json['debtId']
      ..amount = (json['amount'] as num).toDouble()
      ..method = PaymentMethod.values.firstWhere((e) => e.name == json['method'])
      ..referenceNumber = json['referenceNumber']
      ..paymentDate = DateTime.parse(json['paymentDate'])
      ..paidBy = json['paidBy']
      ..notes = json['notes'];
  }
}

// Note: Reutilise PaymentMethod
