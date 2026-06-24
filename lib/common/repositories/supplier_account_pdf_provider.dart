import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/services/pdf/supplier_account_pdf_service.dart';

class SupplierAccountPdfProvider extends ChangeNotifier {
  final SupplierAccountPdfService _pdfService = SupplierAccountPdfService();

  bool _isGenerating = false;
  String? _error;
  String? _lastGeneratedPdfPath;

  // GETTERS
  bool get isGenerating => _isGenerating;
  String? get error => _error;
  String? get lastGeneratedPdfPath => _lastGeneratedPdfPath;

  /// Generer le PDF du solde fournisseur
  Future<String?> generateSupplierAccountPdf({
    required int supplierId,
    required DateTime startDate,
    required DateTime endDate,
    required CompanyModel company,
  }) async {
    try {
      _isGenerating = true;
      _error = null;
      notifyListeners();

      final pdfPath = await _pdfService.generateSupplierAccountPdf(
        supplierId: supplierId,
        startDate: startDate,
        company: company,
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
