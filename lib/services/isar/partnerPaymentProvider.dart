import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/services/isar/partnerPaymentService.dart';

class PartnerPaymentProvider extends ChangeNotifier {
  final PartnerPaymentService _paymentService = PartnerPaymentService();

  List<PartnerPaymentModel> _payments = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<PartnerPaymentModel> get payments => _payments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ---------------------------------------------------------
  // HELPERS PRIVeS
  // ---------------------------------------------------------

  /// Demarre une operation : active le loader et vide l'erreur precedente.
  void _beginOperation() {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
  }

  /// Termine une operation : desactive le loader et notifie l'UI.
  void _endOperation({String? error}) {
    _isLoading = false;
    _errorMessage = error;
    notifyListeners();
  }

  // ---------------------------------------------------------
  // eCRITURE
  // ---------------------------------------------------------

  /// Cree un versement et l'insere en tête de liste.
  /// Retourne le modele cree, ou null en cas d'erreur.
  Future<PartnerPaymentModel?> createPayment({
    required int partnerId,
    required String partnerName,
    required double montant,
    required PaymentMode modePaiement,
    String? reference,
    required int userId,
    String? userName,
  }) async {
    _beginOperation();

    try {
      final payment = await _paymentService.createPayment(
        partnerId: partnerId,
        partnerName: partnerName,
        montant: montant,
        modePaiement: modePaiement,
        reference: reference,
        userId: userId,
        userName: userName,
      );

      _payments.insert(0, payment);
      _endOperation();
      return payment;
    } catch (e) {
      _endOperation(error: 'Erreur lors de l\'enregistrement : $e');
      return null;
    }
  }

  /// Supprime un versement par ID.
  /// Retourne true en cas de succes, false en cas d'erreur.
  Future<bool> deletePayment(int id) async {
    _beginOperation();

    try {
      await _paymentService.deletePayment(id);
      _payments.removeWhere((p) => p.id == id);
      _endOperation();
      return true;
    } catch (e) {
      _endOperation(error: 'Erreur lors de la suppression : $e');
      return false;
    }
  }

  // ---------------------------------------------------------
  // CHARGEMENT
  // ---------------------------------------------------------

  /// Charge tous les versements d'un partenaire.
  Future<void> loadPartnerPayments(int partnerId) async {
    _beginOperation();

    try {
      _payments = await _paymentService.getPartnerPayments(partnerId);
      _endOperation();
    } catch (e) {
      _endOperation(error: 'Erreur lors du chargement : $e');
    }
  }

  /// Charge tous les versements toutes sources confondues.
  Future<void> loadAllPayments() async {
    _beginOperation();

    try {
      _payments = await _paymentService.getAllPayments();
      _endOperation();
    } catch (e) {
      _endOperation(error: 'Erreur lors du chargement : $e');
    }
  }

  /// Charge les versements sur une periode donnee.
  Future<void> loadPaymentsByPeriod(DateTime start, DateTime end) async {
    _beginOperation();

    try {
      _payments = await _paymentService.getPaymentsByPeriod(start, end);
      _endOperation();
    } catch (e) {
      _endOperation(error: 'Erreur lors du chargement : $e');
    }
  }

  // ---------------------------------------------------------
  // LECTURE PONCTUELLE (sans etat de chargement global)
  // ---------------------------------------------------------

  /// Retourne le total des versements du jour.
  /// Silencieux en cas d'erreur (retourne 0.0).
  Future<double> getTodayPaymentsTotal() async {
    try {
      return await _paymentService.getTodayPaymentsTotal();
    } catch (_) {
      return 0.0;
    }
  }

  /// Retourne un versement par son ID, ou null en cas d'erreur.
  Future<PartnerPaymentModel?> getPaymentById(int id) async {
    try {
      return await _paymentService.getPaymentById(id);
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement : $e';
      notifyListeners();
      return null;
    }
  }
}
