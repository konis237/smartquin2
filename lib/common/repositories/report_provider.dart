import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/isar/report_service.dart';

class ReportProvider extends ChangeNotifier {
  final ReportService _reportService = ReportService();

  // STATE
  ClientAccountReport? _clientAccountReport;
  SupplierAccountReport? _supplierAccountReport;
  SupplierPurchaseReport? _supplierPurchaseReport;
  BalanceReport? _balanceReport;
  bool _isLoading = false;
  String? _error;

  // GETTERS
  ClientAccountReport? get clientAccountReport => _clientAccountReport;
  SupplierAccountReport? get supplierAccountReport => _supplierAccountReport;
  SupplierPurchaseReport? get supplierPurchaseReport => _supplierPurchaseReport;
  BalanceReport? get balanceReport => _balanceReport;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<String> getClientNameByOrderReference(String orderReference) async {
    try {
      String? clientName = await _reportService.getClientNameByOrderReference(orderReference);
      return clientName ?? 'refPaieDet';
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return 'Inconnus';
    }
  }

  // GENERATE REPORTS
  Future<bool> generateClientAccountReport(
    int clientId,
    DateTime start,
    DateTime end,
  ) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _clientAccountReport = await _reportService.generateClientAccountReport(
        clientId,
        start,
        end,
      );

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

  Future<bool> generateSupplierAccountReport(
    int supplierId,
    DateTime start,
    DateTime end,
  ) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _supplierAccountReport = await _reportService.generateSupplierAccountReport(
        supplierId,
        start,
        end,
      );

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

  Future<bool> generateSupplierPurchaseReport(
    DateTime start,
    DateTime end, {
    int? supplierId,
    int? clientId,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _supplierPurchaseReport = await _reportService.generateSupplierPurchaseReport(
        start,
        end,
        supplierId: supplierId,
        clientId: clientId,
      );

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

  Future<bool> generateBalanceReport() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _balanceReport = await _reportService.generateBalanceReport();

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

  Future<bool> delereReport(int id) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _balanceReport = await _reportService.deleteOrderById(id);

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

  void clearReports() {
    _clientAccountReport = null;
    _supplierAccountReport = null;
    _supplierPurchaseReport = null;
    _balanceReport = null;
    notifyListeners();
  }
}
