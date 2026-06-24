import 'package:flutter_application_1/common/models/privilege_model.dart';
import 'package:flutter_application_1/common/models/user_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:isar/isar.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Service Isar pour les privileges utilisateur
// ─────────────────────────────────────────────────────────────────────────────

class PrivilegeService {
  PrivilegeService._();
  static final instance = PrivilegeService._();

  Future<Isar> get _isar => IsarService.openIsar();

  // ── Lire les privileges d'un utilisateur ──────────────────────────────────

  Future<UserPrivilegeModel?> getPrivilegesForUser(int userId) async {
    final isar = await _isar;
    return isar.userPrivilegeModels.filter().userIdEqualTo(userId).findFirst();
  }

  // ── Verifier un privilege specifique ──────────────────────────────────────

  Future<bool> hasPrivilege(int userId, AppPrivilege privilege) async {
    final model = await getPrivilegesForUser(userId);
    if (model == null) return false;
    return model.hasPrivilege(privilege);
  }

  // ── Initialiser les privileges par defaut pour un utilisateur ─────────────

  Future<UserPrivilegeModel> initDefaultPrivileges({
    required UserModel user,
    required int adminId,
  }) async {
    final isar = await _isar;

    // Verifie si des privileges existent dejà
    final existing = await isar.userPrivilegeModels.filter().userIdEqualTo(user.id).findFirst();

    if (existing != null) return existing;

    final model = UserPrivilegeModel()
      ..userId = user.id
      ..userName = user.name
      ..userRole = user.role.name
      ..updatedAt = DateTime.now()
      ..updatedBy = adminId;

    model.setPrivileges(AppPrivilegeLabel.defaultsForRole(user.role.name));

    await isar.writeTxn(() async {
      await isar.userPrivilegeModels.put(model);
    });

    return model;
  }

  // ── Sauvegarder les privileges ────────────────────────────────────────────

  Future<void> savePrivileges({
    required int userId,
    required String userName,
    required String userRole,
    required List<AppPrivilege> privileges,
    required int adminId,
  }) async {
    final isar = await _isar;

    final existing = await isar.userPrivilegeModels.filter().userIdEqualTo(userId).findFirst();

    final model = existing ?? UserPrivilegeModel()
      ..userId = userId
      ..userName = userName
      ..userRole = userRole;

    model
      ..userName = userName
      ..userRole = userRole
      ..updatedAt = DateTime.now()
      ..updatedBy = adminId;

    model.setPrivileges(privileges);

    await isar.writeTxn(() async {
      await isar.userPrivilegeModels.put(model);
    });
  }

  // ── Accorder un seul privilege ────────────────────────────────────────────

  Future<void> grantPrivilege({
    required int userId,
    required AppPrivilege privilege,
    required int adminId,
  }) async {
    final isar = await _isar;
    final model = await isar.userPrivilegeModels.filter().userIdEqualTo(userId).findFirst();

    if (model == null) return;

    model.grantPrivilege(privilege);
    model.updatedAt = DateTime.now();
    model.updatedBy = adminId;

    await isar.writeTxn(() async {
      await isar.userPrivilegeModels.put(model);
    });
  }

  // ── Revoquer un seul privilege ────────────────────────────────────────────

  Future<void> revokePrivilege({
    required int userId,
    required AppPrivilege privilege,
    required int adminId,
  }) async {
    final isar = await _isar;
    final model = await isar.userPrivilegeModels.filter().userIdEqualTo(userId).findFirst();

    if (model == null) return;

    model.revokePrivilege(privilege);
    model.updatedAt = DateTime.now();
    model.updatedBy = adminId;

    await isar.writeTxn(() async {
      await isar.userPrivilegeModels.put(model);
    });
  }

  // ── Reinitialiser aux valeurs par defaut du rôle ──────────────────────────

  Future<void> resetToDefaults({
    required UserModel user,
    required int adminId,
  }) async {
    await savePrivileges(
      userId: user.id,
      userName: user.name,
      userRole: user.role.name,
      privileges: AppPrivilegeLabel.defaultsForRole(user.role.name),
      adminId: adminId,
    );
  }

  // ── Tous les privileges (pour la page admin) ──────────────────────────────

  Future<List<UserPrivilegeModel>> getAllPrivileges() async {
    final isar = await _isar;
    return isar.userPrivilegeModels.where().findAll();
  }

  // ── Supprimer les privileges d'un utilisateur ─────────────────────────────

  Future<void> deletePrivilegesForUser(int userId) async {
    final isar = await _isar;
    final model = await isar.userPrivilegeModels.filter().userIdEqualTo(userId).findFirst();
    if (model == null) return;
    await isar.writeTxn(() async {
      await isar.userPrivilegeModels.delete(model.id);
    });
  }

  // ── Stream de changements (reactivite) ───────────────────────────────────

  Stream<List<UserPrivilegeModel>> watchAllPrivileges() async* {
    final isar = await _isar;
    yield* isar.userPrivilegeModels.where().watch(fireImmediately: true);
  }

  Stream<UserPrivilegeModel?> watchUserPrivileges(int userId) async* {
    final isar = await _isar;
    yield* isar.userPrivilegeModels
        .filter()
        .userIdEqualTo(userId)
        .watch(fireImmediately: true)
        .map((list) => list.isEmpty ? null : list.first);
  }
}
