import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/common/models/privilege_model.dart';
import 'package:flutter_application_1/common/models/user_model.dart';
import 'package:flutter_application_1/services/isar/PrivilegeService.dart';

class PrivilegeProvider extends ChangeNotifier {
  final PrivilegeService _service = PrivilegeService.instance;

  // ── etat ──────────────────────────────────────────────────────────────────
  List<UserPrivilegeModel> _allPrivileges = [];
  List<UserPrivilegeModel> get allPrivileges => _allPrivileges;

  UserPrivilegeModel? _currentUserPrivileges;
  UserPrivilegeModel? get currentUserPrivileges => _currentUserPrivileges;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // ── Chargement ────────────────────────────────────────────────────────────

  /// Charge les privileges de l'utilisateur connecte
  Future<void> loadCurrentUserPrivileges(UserModel user) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      var model = await _service.getPrivilegesForUser(user.id);

      // Initialisation automatique si aucun privilege n'existe
      model ??= await _service.initDefaultPrivileges(
        user: user,
        adminId: user.id,
      );

      _currentUserPrivileges = model;
    } catch (e) {
      _error = e.toString();
      debugPrint('Erreur loadCurrentUserPrivileges: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Charge tous les privileges (utilise par la page admin)
  Future<void> loadAllPrivileges() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _allPrivileges = await _service.getAllPrivileges();
    } catch (e) {
      _error = e.toString();
      debugPrint('Erreur loadAllPrivileges: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Methodes de verification (les plus utilisees) ─────────────────────────

  /// Verifie si l'utilisateur **connecte** a un privilege
  bool can(AppPrivilege privilege) {
    return _currentUserPrivileges?.hasPrivilege(privilege) ?? false;
  }

  /// Verifie si un utilisateur specifique a un privilege (utilise dans le Drawer)
  bool hasPrivilege(int userId, AppPrivilege privilege) {
    // Verification rapide dans le cache
    try {
      final model = _allPrivileges.firstWhere((m) => m.userId == userId);
      return model.hasPrivilege(privilege);
    } catch (_) {
      // Si pas dans le cache, on verifie le current user
      if (_currentUserPrivileges?.userId == userId) {
        return _currentUserPrivileges!.hasPrivilege(privilege);
      }
      return false;
    }
  }

  /// Verification asynchrone (fallback)
  Future<bool> checkPrivilege(int userId, AppPrivilege privilege) async {
    try {
      return await _service.hasPrivilege(userId, privilege);
    } catch (_) {
      return false;
    }
  }

  // ── Operations Admin ──────────────────────────────────────────────────────

  Future<bool> saveUserPrivileges({
    required UserModel targetUser,
    required List<AppPrivilege> privileges,
    required int adminId,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _service.savePrivileges(
        userId: targetUser.id,
        userName: targetUser.name,
        userRole: targetUser.role.name,
        privileges: privileges,
        adminId: adminId,
      );

      // Rafraîchissement
      await loadAllPrivileges();
      if (_currentUserPrivileges?.userId == targetUser.id) {
        await loadCurrentUserPrivileges(targetUser);
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> initUserPrivileges({
    required UserModel user,
    required int adminId,
  }) async {
    try {
      await _service.initDefaultPrivileges(user: user, adminId: adminId);
      await loadAllPrivileges();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> resetToDefaults({
    required UserModel user,
    required int adminId,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _service.resetToDefaults(user: user, adminId: adminId);
      await loadAllPrivileges();

      if (_currentUserPrivileges?.userId == user.id) {
        await loadCurrentUserPrivileges(user);
      }
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  UserPrivilegeModel? getModelForUser(int userId) {
    try {
      return _allPrivileges.firstWhere((m) => m.userId == userId);
    } catch (_) {
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Rafraîchit tout (utile apres modification massive)
  Future<void> refreshAll() async {
    await loadAllPrivileges();
  }
}
