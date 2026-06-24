import 'package:isar/isar.dart';

part 'orange_money_sale_model.g.dart';

enum PaymentType { cash, orangeMoney, mixed }

@collection
class OrangeMoneyInvoiceModel {
  Id id = Isar.autoIncrement;

  late String invoiceNumber;
  late double totalAmount;

  // Details du paiement
  late double cashAmount;
  late double orangeMoneyAmount;

  @enumerated
  late PaymentType paymentType;

  // Reference Orange Money
  String? omReference;
  String? omPhoneNumber;

  // Client
  String clientName = 'Client Divers';

  late DateTime createdAt;
  bool isCancelled = false;

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'invoiceNumber': invoiceNumber,
        'totalAmount': totalAmount,
        'cashAmount': cashAmount,
        'orangeMoneyAmount': orangeMoneyAmount,
        'paymentType': paymentType.name,
        'omReference': omReference,
        'omPhoneNumber': omPhoneNumber,
        'clientName': clientName,
        'createdAt': createdAt.toIso8601String(),
        'isCancelled': isCancelled,
      };

  static OrangeMoneyInvoiceModel fromJson(Map<String, dynamic> json) {
    return OrangeMoneyInvoiceModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..invoiceNumber = json['invoiceNumber']
      ..totalAmount = (json['totalAmount'] as num).toDouble()
      ..cashAmount = (json['cashAmount'] as num).toDouble()
      ..orangeMoneyAmount = (json['orangeMoneyAmount'] as num).toDouble()
      ..paymentType = PaymentType.values.firstWhere((e) => e.name == json['paymentType'])
      ..omReference = json['omReference']
      ..omPhoneNumber = json['omPhoneNumber']
      ..clientName = json['clientName'] ?? 'Client Divers'
      ..createdAt = DateTime.parse(json['createdAt'])
      ..isCancelled = json['isCancelled'] ?? false;
  }
}
