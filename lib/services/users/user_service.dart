import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/user_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:isar/isar.dart';

class UserService {
  final Isar _isar = IsarService.instance;

  // ═══════════════════════════════════════════════════════════════════
  // CREATE
  // ═══════════════════════════════════════════════════════════════════

  Future<int> createUser(UserModel user, String password) async {
    // Hasher le mot de passe
    user.passwordHash = _hashPassword(password);
    user.createdAt = DateTime.now();

    return await _isar.writeTxn(() async {
      return await _isar.userModels.put(user);
    });
  }

  Future<void> debugListUsers() async {
    final users = await getAllUsers();
    debugPrint('═══════════════════════════════════════');
    debugPrint('📋 LISTE DES UTILISATEURS:');
    for (var user in users) {
      debugPrint('  - ID: ${user.id}');
      debugPrint('    Nom: ${user.name}');
      debugPrint('    Rôle: ${user.role.name}');
      debugPrint('    Hash: ${user.passwordHash.substring(0, 20)}...');
      debugPrint('    Cree: ${user.createdAt}');
    }
    debugPrint('═══════════════════════════════════════');
  }
  // ═══════════════════════════════════════════════════════════════════
  // AUTHENTICATION
  // ═══════════════════════════════════════════════════════════════════

  /// Authentifier un utilisateur
  Future<UserModel?> authenticate(String name, String password) async {
    final user = await _isar.userModels.filter().nameEqualTo(name.toUpperCase()).findFirst();

    if (user == null) return null;

    // Verifier le mot de passe
    final passwordHash = _hashPassword(password.toString()).toString();
    if (user.passwordHash.toString() != passwordHash.toString()) return null;

    // Mettre à jour la derniere connexion
    await _isar.writeTxn(() async {
      user.lastLoginAt = DateTime.now();
      await _isar.userModels.put(user);
    });

    return user;
  }

  /// Verifier si un nom existe dejà
  Future<bool> nameExists(String name) async {
    final count = await _isar.userModels.filter().nameEqualTo(name.trim()).count();
    return count > 0;
  }

  // ═══════════════════════════════════════════════════════════════════
  // READ
  // ═══════════════════════════════════════════════════════════════════

  Future<List<UserModel>> getAllUsers() async {
    return await _isar.userModels.where().findAll();
  }

  Future<int> getAllCountUsers() async {
    return await _isar.userModels.where().count();
  }

  Future<UserModel?> getUser(int id) async {
    return await _isar.userModels.get(id);
  }

  Future<List<UserModel>> getUsersByRole(UserRole role) async {
    return await _isar.userModels.filter().roleEqualTo(role).findAll();
  }

  // ═══════════════════════════════════════════════════════════════════
  // UPDATE
  // ═══════════════════════════════════════════════════════════════════

  Future<void> updateUser(UserModel user) async {
    await _isar.writeTxn(() async {
      await _isar.userModels.put(user);
    });
  }

  Future<void> changePassword(int userId, String oldPassword, String newPassword) async {
    final user = await _isar.userModels.get(userId);
    if (user == null) throw Exception('Utilisateur non trouve');

    // Verifier l'ancien mot de passe
    final oldPasswordHash = _hashPassword(oldPassword);
    if (user.passwordHash != oldPasswordHash) {
      throw Exception('Ancien mot de passe incorrect');
    }

    // Mettre à jour
    await _isar.writeTxn(() async {
      user.passwordHash = _hashPassword(newPassword);
      await _isar.userModels.put(user);
    });
  }

  Future<void> resetPassword(int userId, String newPassword) async {
    final user = await _isar.userModels.get(userId);
    if (user == null) throw Exception('Utilisateur non trouve');

    await _isar.writeTxn(() async {
      user.passwordHash = _hashPassword(newPassword);
      await _isar.userModels.put(user);
    });
  }

  // ═══════════════════════════════════════════════════════════════════
  // DELETE
  // ═══════════════════════════════════════════════════════════════════

  Future<void> deleteUser(int userId) async {
    await _isar.writeTxn(() async {
      await _isar.userModels.delete(userId);
    });
  }

  // ═══════════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════════

  /// Hasher un mot de passe avec SHA-256
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Creer un utilisateur admin par defaut (premier lancement)
  Future<void> createDefaultAdmin() async {
    final count = await _isar.userModels.count();
    if (count > 0) return; // Admin existe dejà

    final admin = UserModel()
      ..name = 'ADMIN'
      ..role = UserRole.admin
      ..createdAt = DateTime.now();

    await createUser(admin, 'admin123'); // Mot de passe par defaut
  }
}
