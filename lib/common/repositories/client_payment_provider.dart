import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_payment_model.dart';
import 'package:flutter_application_1/services/isar/client_payment_service.dart';

class ClientPaymentProvider extends ChangeNotifier {
  final ClientPaymentService _paymentService = ClientPaymentService();

  // STATE
  List<ClientPaymentModel> _payments = [];
  bool _isLoading = false;
  String? _error;
  // ✅ AJOUT: Stream pour notifier les changements
  final _paymentRecordedController = StreamController<bool>.broadcast();
  Stream<bool> get onPaymentRecorded => _paymentRecordedController.stream;

  // GETTERS
  List<ClientPaymentModel> get payments => _payments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ✅ Notifier explicitement
  void notifyPaymentRecorded() {
    _paymentRecordedController.add(true);
    notifyListeners();
  }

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

  Future<void> loadClientPayments(int clientId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _payments = await _paymentService.getPaymentsByClient(clientId);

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

  // RECORD PAYMENT (avec mise à jour dettes + client)
  Future<bool> recordPayment(ClientPaymentModel payment) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();
      await _paymentService.recordPayment(payment);

      // Recharger les paiements
      await loadClientPayments(payment.clientId);

      _isLoading = false;
      // ✅ Notifier apres succes
      notifyPaymentRecorded();
      notifyListeners();

      return true;
    } catch (e) {
      debugPrint(e.toString());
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
