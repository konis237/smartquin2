import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/models/supplier_debt_model.dart';
import 'package:flutter_application_1/services/isar/supplier_debt_service.dart';

class SupplierDebtProvider extends ChangeNotifier {
  final SupplierDebtService _debtService = SupplierDebtService();

  // STATE
  List<SupplierDebtModel> _debts = [];
  List<SupplierDebtModel> _supplierDebts = [];
  bool _isLoading = false;
  String? _error;

  // GETTERS
  List<SupplierDebtModel> get debts => _debts;
  List<SupplierDebtModel> get supplierDebts => _supplierDebts;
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

  Future<void> loadSupplierDebts(int supplierId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _supplierDebts = await _debtService.getDebtsBySupplier(supplierId);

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
  Future<bool> createDebt(SupplierDebtModel debt) async {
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

  Future<bool> updateDebt(SupplierDebtModel debt) async {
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
