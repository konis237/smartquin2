import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/services/isar/client_debt_service.dart';

class ClientDebtProvider extends ChangeNotifier {
  final ClientDebtService _debtService = ClientDebtService();

  // STATE
  List<ClientDebtModel> _debts = [];
  List<ClientDebtModel> _clientDebts = [];
  bool _isLoading = false;
  String? _error;

  // GETTERS
  List<ClientDebtModel> get debts => _debts;
  List<ClientDebtModel> get clientDebts => _clientDebts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get totalActiveDebts => _debts
      .where((d) => d.status != DebtStatus.settled)
      .fold<double>(0, (sum, d) => sum + d.remainingAmount);

  int get activeDebtsCount => _debts.where((d) => d.status != DebtStatus.settled).length;

  // LOAD METHODS
  Future<void> loadAllDebts() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _debts = await _debtService.getAllDebts();
      _debts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadClientDebts(int clientId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _clientDebts = await _debtService.getDebtsByClient(clientId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadActiveDebts() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _debts = await _debtService.getActiveDebts();
      _debts.sort((a, b) => b.remainingAmount.compareTo(a.remainingAmount));

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadOverdueDebts() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _debts = await _debtService.getOverdueDebts();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // CREATE / UPDATE
  Future<bool> createDebt(ClientDebtModel debt) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _debtService.createDebt(debt);
      await loadAllDebts();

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

  Future<bool> updateDebt(ClientDebtModel debt) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _debtService.updateDebt(debt);
      await loadAllDebts();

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

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
