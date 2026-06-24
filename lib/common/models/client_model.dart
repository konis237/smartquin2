import 'package:isar/isar.dart';

part 'client_model.g.dart';

@collection
class ClientModel {
  Id id = Isar.autoIncrement;

  // Informations de base
  late String name;
  String? phone;
  String? email;
  String? address;
  String? city;

  // Type de client
  @Enumerated(EnumType.name)
  late ClientType type; // particulier, entreprise

  // Informations financieres
  @Index()
  late double totalPurchases; // Total des achats historiques

  @Index()
  late double totalDebt; // Dette totale actuelle

  late double totalPaid; // Total paye

  // Limite de credit
  double? creditLimit;

  // Dates
  @Index()
  late DateTime createdAt;
  DateTime? lastPurchaseDate;

  // Notes
  String? notes;

  // Statut
  @Index()
  late bool isActive;

  ClientModel();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
        'city': city,
        'type': type.name,
        'totalPurchases': totalPurchases,
        'totalDebt': totalDebt,
        'totalPaid': totalPaid,
        'creditLimit': creditLimit,
        'createdAt': createdAt.toIso8601String(),
        'lastPurchaseDate': lastPurchaseDate?.toIso8601String(),
        'notes': notes,
        'isActive': isActive,
      };

  static ClientModel fromJson(Map<String, dynamic> json) {
    return ClientModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..name = json['name']
      ..phone = json['phone']
      ..email = json['email']
      ..address = json['address']
      ..city = json['city']
      ..type = ClientType.values.firstWhere((e) => e.name == json['type'])
      ..totalPurchases = (json['totalPurchases'] as num).toDouble()
      ..totalDebt = (json['totalDebt'] as num).toDouble()
      ..totalPaid = (json['totalPaid'] as num).toDouble()
      ..creditLimit = json['creditLimit'] != null ? (json['creditLimit'] as num).toDouble() : null
      ..createdAt = DateTime.parse(json['createdAt'])
      ..lastPurchaseDate =
          json['lastPurchaseDate'] != null ? DateTime.parse(json['lastPurchaseDate']) : null
      ..notes = json['notes']
      ..isActive = json['isActive'] ?? true;
  }
}

enum ClientType {
  particulier,
  entreprise,
}
