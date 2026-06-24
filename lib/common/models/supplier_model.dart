import 'package:isar/isar.dart';

part 'supplier_model.g.dart';

@collection
class SupplierModel {
  Id id = Isar.autoIncrement;

  // Informations de base
  @Index()
  late String name; // CIMENCAM, TNT, FAPONG
  String? phone;
  String? email;
  String? address;

  // Type de fournisseur
  @Enumerated(EnumType.name)
  late SupplierType type; // materials, transport, both

  // Informations financieres
  late double totalPurchases; // Total de nos achats chez eux
  late double totalPaid; // Total paye par nous
  late double totalDebt; // Ce qu'on leur doit

  // Conditions de paiement
  String? paymentTerms; // Ex: "30 jours"

  // Statut
  @Index()
  late bool isActive;

  // Dates
  late DateTime createdAt;

  // Notes
  String? notes;

  SupplierModel();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
        'type': type.name,
        'totalPurchases': totalPurchases,
        'totalPaid': totalPaid,
        'totalDebt': totalDebt,
        'paymentTerms': paymentTerms,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
        'notes': notes,
      };

  static SupplierModel fromJson(Map<String, dynamic> json) {
    return SupplierModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..name = json['name']
      ..phone = json['phone']
      ..email = json['email']
      ..address = json['address']
      ..type = SupplierType.values.firstWhere((e) => e.name == json['type'])
      ..totalPurchases = (json['totalPurchases'] as num).toDouble()
      ..totalPaid = (json['totalPaid'] as num).toDouble()
      ..totalDebt = (json['totalDebt'] as num).toDouble()
      ..paymentTerms = json['paymentTerms']
      ..isActive = json['isActive'] ?? true
      ..createdAt = DateTime.parse(json['createdAt'])
      ..notes = json['notes'];
  }
}

enum SupplierType {
  materials, // Materiaux
  transport, // Transport
  both,
  company,
  individual, // Les deux
}
