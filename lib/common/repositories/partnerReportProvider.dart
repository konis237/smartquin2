import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/isar/partnerAccountService.dart';

class PartnerReportProvider extends ChangeNotifier {
  final PartnerAccountService _accountService = PartnerAccountService();

  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _accountStatement;
  Map<String, dynamic>? _globalStats;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get accountStatement => _accountStatement;
  Map<String, dynamic>? get globalStats => _globalStats;

  // Generer un etat de compte
  Future<void> generateAccountStatement(
    int partnerId,
    DateTime start,
    DateTime end,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _accountStatement = await _accountService.generateAccountStatement(
        partnerId,
        start,
        end,
      );
    } catch (e) {
      _errorMessage = 'Erreur lors de la generation: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Generer les statistiques globales
  Future<void> generateGlobalStats(DateTime start, DateTime end) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _globalStats = await _accountService.getGlobalStats(start, end);
    } catch (e) {
      _errorMessage = 'Erreur lors de la generation: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Reinitialiser
  void reset() {
    _accountStatement = null;
    _globalStats = null;
    _errorMessage = null;
    notifyListeners();
  }
}
