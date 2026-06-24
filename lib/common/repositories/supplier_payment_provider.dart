import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/supplier_payment_model.dart';
import 'package:flutter_application_1/services/isar/supplier_payment_service.dart';

class SupplierPaymentProvider extends ChangeNotifier {
  final SupplierPaymentService _paymentService = SupplierPaymentService();

  // STATE
  List<SupplierPaymentModel> _payments = [];
  bool _isLoading = false;
  String? _error;

  // GETTERS
  List<SupplierPaymentModel> get payments => _payments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // LOAD METHODS
  Future<void> loadAllPayments() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _payments = await _paymentService.getAllPayments();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSupplierPayments(int supplierId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _payments = await _paymentService.getPaymentsBySupplier(supplierId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPaymentsByPeriod(DateTime start, DateTime end) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _payments = await _paymentService.getPaymentsByPeriod(start, end);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // RECORD PAYMENT (avec mise à jour dettes + fournisseur)
  Future<bool> recordPayment(SupplierPaymentModel payment) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _paymentService.recordPayment(payment);

      // Recharger les paiements
      await loadSupplierPayments(payment.supplierId);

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
