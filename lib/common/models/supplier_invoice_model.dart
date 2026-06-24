import 'package:flutter_application_1/common/models/supplier_order_model.dart';
import 'package:isar/isar.dart';

part 'supplier_invoice_model.g.dart';

@collection
class SupplierInvoiceModel {
  Id id = Isar.autoIncrement;

  // Reference
  @Index()
  late String invoiceNumber; // Numero facture fournisseur

  // Fournisseur
  @Index()
  late int supplierId;
  late String supplierName;

  // Lie à une commande client ?
  int? linkedOrderId;

  // Montants
  late double total;
  late double paidAmount;
  late double remainingAmount;

  // Statut
  @Enumerated(EnumType.name)
  @Index()
  late PaymentStatus status;

  // Dates
  DateTime? dueDate;

  @Index()
  late DateTime invoiceDate;

  // Notes
  String? notes;

  SupplierInvoiceModel();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'invoiceNumber': invoiceNumber,
        'supplierId': supplierId,
        'supplierName': supplierName,
        'linkedOrderId': linkedOrderId,
        'total': total,
        'paidAmount': paidAmount,
        'remainingAmount': remainingAmount,
        'status': status.name,
        'dueDate': dueDate?.toIso8601String(),
        'invoiceDate': invoiceDate.toIso8601String(),
        'notes': notes,
      };

  static SupplierInvoiceModel fromJson(Map<String, dynamic> json) {
    return SupplierInvoiceModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..invoiceNumber = json['invoiceNumber']
      ..supplierId = json['supplierId']
      ..supplierName = json['supplierName']
      ..linkedOrderId = json['linkedOrderId']
      ..total = (json['total'] as num).toDouble()
      ..paidAmount = (json['paidAmount'] as num).toDouble()
      ..remainingAmount = (json['remainingAmount'] as num).toDouble()
      ..status = PaymentStatus.values.firstWhere((e) => e.name == json['status'])
      ..dueDate = json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null
      ..invoiceDate = DateTime.parse(json['invoiceDate'])
      ..notes = json['notes'];
  }
}
