import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/user_model.dart';
import 'package:flutter_application_1/services/users/user_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  final UserService _userService = UserService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  // GETTERS
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  // Verifications de rôles
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  bool get isManager => _currentUser?.role == UserRole.manager || isAdmin;
  bool get canEdit => _currentUser?.role == UserRole.cashier || isManager;

  // ═══════════════════════════════════════════════════════════════════
  // AUTHENTICATION
  // ═══════════════════════════════════════════════════════════════════
  // get all users

  Future<int> getAllCountUsers() async {
    return await _userService.getAllCountUsers();
  }

  /// Se connecter
  Future<bool> login(String name, String password) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final user = await _userService.authenticate(name, password);

      if (user == null) {
        _error = 'Nom d\'utilisateur ou mot de passe incorrect';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _currentUser = user;

      // Sauvegarder la session
      // await _saveSession(user.id);

      _isLoading = false;
      notifyListeners();
      return true;
    } on FormatException catch (_, e) {
      _error = e.toString();

      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Se deconnecter
  Future<void> logout() async {
    _currentUser = null;
    await _clearSession();
    notifyListeners();
  }

  /// Recharger l'utilisateur courant
  Future<void> reloadCurrentUser() async {
    if (_currentUser == null) return;

    final user = await _userService.getUser(_currentUser!.id);
    if (user != null) {
      _currentUser = user;
      notifyListeners();
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // SESSION MANAGEMENT
  // ═══════════════════════════════════════════════════════════════════

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
  }

  // ═══════════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════════

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
