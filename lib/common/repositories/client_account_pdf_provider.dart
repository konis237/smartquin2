import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/pdf/client_account_pdf_service.dart';

class ClientAccountPdfProvider extends ChangeNotifier {
  final ClientAccountPdfService _pdfService = ClientAccountPdfService();

  bool _isGenerating = false;
  String? _error;
  String? _lastGeneratedPdfPath;

  // GETTERS
  bool get isGenerating => _isGenerating;
  String? get error => _error;
  String? get lastGeneratedPdfPath => _lastGeneratedPdfPath;

  /// Generer le PDF du solde client
  Future<String?> generateClientAccountPdf({
    required int clientId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      _isGenerating = true;
      _error = null;
      notifyListeners();

      final pdfPath = await _pdfService.generateClientAccountPdf(
        clientId: clientId,
        startDate: startDate,
        endDate: endDate,
      );

      _lastGeneratedPdfPath = pdfPath;
      _isGenerating = false;
      notifyListeners();

      return pdfPath;
    } catch (e) {
      _error = e.toString();
      _isGenerating = false;
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
