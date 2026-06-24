import 'package:isar/isar.dart';

part 'user_model.g.dart';

@collection
class UserModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String name;

  late String passwordHash; // Mot de passe hashe

  @Enumerated(EnumType.name)
  late UserRole role;

  late DateTime createdAt;
  DateTime? lastLoginAt;

  UserModel();

  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'name': name,
        'passwordHash': passwordHash,
        'role': role.name,
        'createdAt': createdAt.toIso8601String(),
        'lastLoginAt': lastLoginAt?.toIso8601String(),
      };

  static UserModel fromJson(Map<String, dynamic> json) {
    return UserModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..name = json['name']
      ..passwordHash = json['passwordHash']
      ..role = UserRole.values.firstWhere((e) => e.name == json['role'])
      ..createdAt = DateTime.parse(json['createdAt'])
      ..lastLoginAt = json['lastLoginAt'] != null ? DateTime.parse(json['lastLoginAt']) : null;
  }
}

enum UserRole {
  admin, // Acces complet
  manager, // Gestion + rapports
  cashier, // Ventes + paiements
}
