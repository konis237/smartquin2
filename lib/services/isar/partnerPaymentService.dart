import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_account_movement_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/isar/partnerCreditSaleService.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

class PartnerPaymentService {
  final Isar _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ---------------------------------------------------------
  // MeTHODE UTILITAIRE POUR LE LOGGING HORS TRANSACTION
  // ---------------------------------------------------------
  void _safeLog({
    required SyncTable table,
    required SyncAction action,
    required int recordId,
    dynamic data,
  }) {
    // Utilisation de Future.delayed pour s'assurer que la transaction Isar
    // parente est totalement liberee avant d'en ouvrir une nouvelle pour le log.
    Future.delayed(Duration.zero, () async {
      try {
        await _syncTracking.logChange(
          table: table,
          action: action,
          recordId: recordId,
          data: data,
        );
      } catch (e) {
        debugPrint("Erreur SyncTracking: $e");
      }
    });
  }

  // ---------------------------------------------------------
  // GeNeRATION NUMeRO DE REÇU
  // ---------------------------------------------------------
  Future<String> generateReceiptNumber() async {
    final lastPayment = await _isar.partnerPaymentModels.where().sortByDateDesc().findFirst();

    if (lastPayment == null) {
      return 'RECU-${DateTime.now().year}-0001';
    }

    final lastNumber = int.tryParse(lastPayment.numeroRecu.split('-').last) ?? 0;
    final newNumber = (lastNumber + 1).toString().padLeft(4, '0');
    return 'RECU-${DateTime.now().year}-$newNumber';
  }

  // ---------------------------------------------------------
  // SUPPRIMER UN VERSEMENT (ANNULATION)
  // ---------------------------------------------------------
  Future<void> deletePayment(int paymentId) async {
    PartnerModel? partnerToLog;
    PartnerAccountMovementModel? movementToLog;
    int? movementId;
    PartnerPaymentModel? deletedPaymentData;
    List<PartnerCreditSaleModel> updatedSales = [];

    await _isar.writeTxn(() async {
      final payment = await _isar.partnerPaymentModels.get(paymentId);
      if (payment == null) throw Exception('Versement introuvable');
      deletedPaymentData = payment; // Capturer les donnees avant suppression

      final partner = await _isar.partnerModels.get(payment.partnerId);
      if (partner == null) throw Exception('Partenaire introuvable');

      // 1. Restaurer le solde du partenaire
      partner.solde += payment.montant;
      await _isar.partnerModels.put(partner);
      partnerToLog = partner;

      // 2. Creer un mouvement de compte pour l'annulation
      final movement = PartnerAccountMovementModel()
        ..partnerId = payment.partnerId
        ..type = MovementType.versement
        ..montant = -payment.montant
        ..soldeAvant = partner.solde - payment.montant
        ..soldeApres = partner.solde
        ..reference = 'ANNULe - ${payment.numeroRecu}'
        ..date = DateTime.now();

      movementId = await _isar.partnerAccountMovementModels.put(movement);
      movementToLog = movement;

      // 3. Supprimer le versement
      await _isar.partnerPaymentModels.delete(paymentId);

      // 4. Mettre à jour les factures (recupere les factures modifiees)
      updatedSales = await _updateSalesStatusLogic(partner.id);
    });

    // --- LOGS HORS TRANSACTION ---
    if (partnerToLog != null) {
      _safeLog(
          table: SyncTable.PartnerModel,
          action: SyncAction.update,
          recordId: partnerToLog!.id,
          data: partnerToLog);
    }
    if (movementId != null) {
      _safeLog(
          table: SyncTable.PartnerAccountMovementModel,
          action: SyncAction.insert,
          recordId: movementId!,
          data: movementToLog);
    }
    if (deletedPaymentData != null) {
      _safeLog(
          table: SyncTable.PartnerPaymentModel,
          action: SyncAction.delete,
          recordId: paymentId,
          data: deletedPaymentData);
    }
    for (var sale in updatedSales) {
      _safeLog(
          table: SyncTable.PartnerCreditSaleModel,
          action: SyncAction.update,
          recordId: sale.id,
          data: sale);
    }
  }

  // ---------------------------------------------------------
  // ENREGISTRER UN VERSEMENT (CREATE)
  // ---------------------------------------------------------
  Future<PartnerPaymentModel> createPayment({
    required int partnerId,
    required String partnerName,
    required double montant,
    required PaymentMode modePaiement,
    String? reference,
    required int userId,
    String? userName,
  }) async {
    final payment = PartnerPaymentModel();
    PartnerModel? partnerToLog;
    PartnerAccountMovementModel? movementToLog;
    int? movementId;
    int? paymentId;
    List<PartnerCreditSaleModel> updatedSales = [];
    final PartnerCreditSaleService saleService = PartnerCreditSaleService();
    final List<PartnerCreditSaleModel> sales = await saleService.getPartnerSales(partnerId);
    final PartnerPaymentService paymentService = PartnerPaymentService();
    final List<PartnerPaymentModel> payements = await paymentService.getPartnerPayments(partnerId);

    final totalAchats = sales.fold<double>(0, (s, v) => s + v.montantTotal);
    final totalVersements = payements.fold<double>(0, (s, v) => s + v.montant);
    await _isar.writeTxn(() async {
      final partner = await _isar.partnerModels.get(partnerId);
      if (partner == null) throw Exception('Partenaire introuvable');
// todo22
      final oldBalance = totalAchats - totalVersements;

      // 1. Creer le versement
      payment
        ..partnerId = partnerId
        ..partnerName = partnerName
        ..numeroRecu = await generateReceiptNumber()
        ..date = DateTime.now()
        ..montant = montant
        ..modePaiement = modePaiement
        ..reference = reference
        ..soldeAvant = oldBalance
        ..soldeApres = oldBalance - montant
        ..userId = userId
        ..userName = userName;

      paymentId = await _isar.partnerPaymentModels.put(payment);

      // 2. Mettre à jour le solde du partenaire
      partner.solde -= montant;
      await _isar.partnerModels.put(partner);
      partnerToLog = partner;

      // 3. Enregistrer le mouvement de compte
      final movement = PartnerAccountMovementModel()
        ..partnerId = partnerId
        ..type = MovementType.versement
        ..montant = montant
        ..soldeAvant = oldBalance
        ..soldeApres = partner.solde
        ..reference = payment.numeroRecu
        ..date = DateTime.now();

      movementId = await _isar.partnerAccountMovementModels.put(movement);
      movementToLog = movement;

      // 4. Mettre à jour les factures
      updatedSales = await _updateSalesStatusLogic(partnerId);
    });

    // --- LOGS HORS TRANSACTION ---
    if (paymentId != null) {
      _safeLog(
          table: SyncTable.PartnerPaymentModel,
          action: SyncAction.insert,
          recordId: paymentId!,
          data: payment);
    }
    if (partnerToLog != null) {
      _safeLog(
          table: SyncTable.PartnerModel,
          action: SyncAction.update,
          recordId: partnerToLog!.id,
          data: partnerToLog);
    }
    if (movementId != null) {
      _safeLog(
          table: SyncTable.PartnerAccountMovementModel,
          action: SyncAction.insert,
          recordId: movementId!,
          data: movementToLog);
    }
    for (var sale in updatedSales) {
      _safeLog(
          table: SyncTable.PartnerCreditSaleModel,
          action: SyncAction.update,
          recordId: sale.id,
          data: sale);
    }

    return payment;
  }

  // ---------------------------------------------------------
  // LOGIQUE DE MISE À JOUR STATUTS (INTERNE À TRANSACTION)
  // ---------------------------------------------------------
  /// Cette methode ne contient plus de logs. Elle retourne la liste des factures modifiees.
  Future<List<PartnerCreditSaleModel>> _updateSalesStatusLogic(int partnerId) async {
    final partner = await _isar.partnerModels.get(partnerId);
    if (partner == null) return [];

    final unpaidSales = await _isar.partnerCreditSaleModels
        .filter()
        .partnerIdEqualTo(partnerId)
        .and()
        .group((q) =>
            q.statusEqualTo(SaleStatus.impayee).or().statusEqualTo(SaleStatus.partiellementPayee))
        .sortByDate()
        .findAll();

    if (unpaidSales.isEmpty) return [];

    List<PartnerCreditSaleModel> modifiedSales = [];

    // Cas 1: Solde negatif ou nul
    if (partner.solde <= 0) {
      for (var sale in unpaidSales) {
        sale.status = SaleStatus.soldee;
        await _isar.partnerCreditSaleModels.put(sale);
        modifiedSales.add(sale);
      }
      return modifiedSales;
    }

    // Cas 2: Repartition FIFO
    double totalDette = unpaidSales.fold(0, (sum, s) => sum + s.montantTotal);
    double montantPayeTotal = totalDette - partner.solde;
    double montantRestantARepartir = montantPayeTotal;

    for (var sale in unpaidSales) {
      final oldStatus = sale.status;

      if (montantRestantARepartir >= sale.montantTotal) {
        sale.status = SaleStatus.soldee;
        montantRestantARepartir -= sale.montantTotal;
      } else if (montantRestantARepartir > 0) {
        sale.status = SaleStatus.partiellementPayee;
        montantRestantARepartir = 0;
      } else {
        sale.status = SaleStatus.impayee;
      }

      if (sale.status != oldStatus) {
        await _isar.partnerCreditSaleModels.put(sale);
        modifiedSales.add(sale);
      }
    }
    return modifiedSales;
  }

  // ---------------------------------------------------------
  // MeTHODES DE LECTURE (SANS TRACKING)
  // ---------------------------------------------------------
  Future<List<PartnerPaymentModel>> getPartnerPayments(int partnerId) async {
    return await _isar.partnerPaymentModels
        .filter()
        .partnerIdEqualTo(partnerId)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<PartnerPaymentModel>> getAllPayments() async {
    return await _isar.partnerPaymentModels.where().sortByDateDesc().findAll();
  }

  Future<List<PartnerPaymentModel>> getPaymentsByPeriod(DateTime start, DateTime end) async {
    return await _isar.partnerPaymentModels
        .filter()
        .dateBetween(start, end)
        .sortByDateDesc()
        .findAll();
  }

  Future<PartnerPaymentModel?> getPaymentById(int id) async {
    return await _isar.partnerPaymentModels.get(id);
  }

  Future<double> getTodayPaymentsTotal() async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final payments = await getPaymentsByPeriod(startOfDay, endOfDay);
    return payments.fold<double>(0.0, (sum, payment) => sum + payment.montant);
  }
}
