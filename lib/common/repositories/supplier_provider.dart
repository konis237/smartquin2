import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/supplier_model.dart';
import 'package:flutter_application_1/services/isar/supplier_service.dart';

class SupplierProvider extends ChangeNotifier {
  final SupplierService _supplierService = SupplierService();

  // STATE
  List<SupplierModel> _suppliers = [];
  SupplierModel? _selectedSupplier;
  bool _isLoading = false;
  String? _error;

  // GETTERS
  List<SupplierModel> get suppliers => _suppliers;
  SupplierModel? get selectedSupplier => _selectedSupplier;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get totalSuppliers => _suppliers.length;
  int get suppliersWithDebt => _suppliers.where((s) => s.totalDebt > 0).length;
  double get totalDebtAllSuppliers => _suppliers.fold<double>(0, (sum, s) => sum + s.totalDebt);

  // LOAD METHODS
  Future<void> loadSuppliers() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _suppliers = await _supplierService.getAllSuppliers();
      _suppliers.sort((a, b) => a.name.compareTo(b.name));

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSupplier(int id) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _selectedSupplier = await _supplierService.getSupplier(id);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadActiveSuppliers() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _suppliers = await _supplierService.getActiveSuppliers();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSuppliersWithDebt() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _suppliers = await _supplierService.getSuppliersWithDebt();
      _suppliers.sort((a, b) => b.totalDebt.compareTo(a.totalDebt));

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchSuppliers(String query) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _suppliers = await _supplierService.searchSuppliers(query);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // CREATE / UPDATE / DELETE
  Future<bool> createSupplier(SupplierModel supplier) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _supplierService.createSupplier(supplier);
      await loadSuppliers();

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

  Future<bool> updateSupplier(SupplierModel supplier) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _supplierService.updateSupplier(supplier);
      await loadSuppliers();

      if (_selectedSupplier?.id == supplier.id) {
        _selectedSupplier = supplier;
      }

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

  Future<bool> deactivateSupplier(int id) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _supplierService.deactivateSupplier(id);
      await loadSuppliers();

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

  Future<bool> deleteSupplier(int id) async {
    try {
      debugPrint('🗑️ [SupplierProvider] Suppression fournisseur ID: $id');
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _supplierService.deleteSupplier(id);
      debugPrint('✅ [SupplierProvider] Fournisseur supprime du service');

      // Recharger la liste
      await loadSuppliers();

      // Effacer la selection si c'etait le fournisseur selectionne
      if (_selectedSupplier?.id == id) {
        _selectedSupplier = null;
        debugPrint('🧹 [SupplierProvider] Selection effacee');
      }

      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ [SupplierProvider] Erreur suppression: $_error');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelection() {
    _selectedSupplier = null;
    notifyListeners();
  }
}
