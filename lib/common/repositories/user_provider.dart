import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/user_model.dart';
import 'package:flutter_application_1/services/users/user_service.dart';

class UserProvider extends ChangeNotifier {
  final UserService _userService = UserService();

  List<UserModel> _users = [];

  bool _isLoading = false;
  String? _error;

  // GETTERS
  List<UserModel> get users => _users;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // LOAD
  Future<void> loadUsers() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _users = await _userService.getAllUsers();
      _users.sort((a, b) => a.name.compareTo(b.name));

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // CREATE
  Future<bool> createUser(UserModel user, String password) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Verifier si le nom existe
      final exists = await _userService.nameExists(user.name);
      if (exists) {
        _error = 'Ce nom d\'utilisateur est dejà utilise';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      await _userService.createUser(user, password);
      await loadUsers();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // UPDATE
  Future<bool> updateUser(UserModel user) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _userService.updateUser(user);
      await loadUsers();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // DELETE
  Future<bool> deleteUser(int userId) async {
    try {
      await _userService.deleteUser(userId);
      await loadUsers();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> resetPassword(int userId, String newPassword) async {
    await _userService.resetPassword(userId, newPassword);
  }
}
