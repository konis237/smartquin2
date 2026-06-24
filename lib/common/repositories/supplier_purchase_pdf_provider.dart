import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/services/isar/report_service.dart';
import 'package:flutter_application_1/services/pdf/supplier_purchase_pdf_service.dart';

class SupplierPurchasePdfProvider extends ChangeNotifier {
  final SupplierPurchasePdfService _pdfService = SupplierPurchasePdfService();

  bool _isGenerating = false;
  String? _error;
  String? _lastGeneratedPdfPath;

  bool get isGenerating => _isGenerating;
  String? get error => _error;
  String? get lastGeneratedPdfPath => _lastGeneratedPdfPath;

  /// Genere le PDF du rapport d'achats fournisseur
  Future<String?> generateSupplierPurchasePdf(
      {required SupplierPurchaseReport report,
      required String supplierName,
      required DateTime startDate,
      required DateTime endDate,
      required CompanyModel company}) async {
    try {
      _isGenerating = true;
      _error = null;
      notifyListeners();

      final pdfPath = await _pdfService.generateSupplierPurchasePdf(
          report: report,
          supplierName: supplierName,
          startDate: startDate,
          endDate: endDate,
          company: company);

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
