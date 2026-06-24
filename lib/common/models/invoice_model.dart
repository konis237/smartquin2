import 'package:isar/isar.dart';

part 'invoice_model.g.dart';

@collection
class InvoiceModel {
  Id id = Isar.autoIncrement;

  late String invoiceNumber;
  late double total;
  bool isCancelled = false;
  DateTime createdAt = DateTime.now();

  String? vendeur;
  String? client;

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'invoiceNumber': invoiceNumber,
        'total': total,
        'isCancelled': isCancelled,
        'createdAt': createdAt.toIso8601String(),
        'vendeur': vendeur ?? '',
        'client': client ?? '',
      };

  static InvoiceModel fromJson(Map<String, dynamic> json) {
    return InvoiceModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..invoiceNumber = json['invoiceNumber']
      ..total = (json['total'] as num).toDouble()
      ..isCancelled = json['isCancelled'] ?? false
      ..createdAt = DateTime.parse(json['createdAt'])
      ..vendeur = (json['vendeur'] as String?)?.isEmpty == true ? null : json['vendeur'] as String?
      ..client = (json['client'] as String?)?.isEmpty == true ? null : json['client'] as String?;
  }
}
