import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/isar/cash_register_service.dart';
import '../models/cash_register_model.dart';

class CashRegisterProvider extends ChangeNotifier {
  final CashRegisterService _service = CashRegisterService();

  CashRegisterModel? _currentRegister;
  bool _isLoading = false;
  String? _error;

  // Getters
  CashRegisterModel? get currentRegister => _currentRegister;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isRegisterOpen => _currentRegister?.status == CashRegisterStatus.open;

  /// CHARGER LA CAISSE OUVERTE
  Future<void> loadOpenRegister() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentRegister = await _service.getOpenRegister();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// OUVRIR LA CAISSE
  Future<void> openRegister(double openingBalance) async {
    try {
      await _service.openRegister(openingBalance);
      await loadOpenRegister();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// FERMER LA CAISSE
  Future<void> closeRegister(double closingBalance) async {
    if (_currentRegister == null) {
      _error = "Aucune caisse ouverte";
      notifyListeners();
      return;
    }

    try {
      await _service.closeRegister(_currentRegister!.id, closingBalance);
      _currentRegister = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
