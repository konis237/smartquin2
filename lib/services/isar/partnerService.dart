import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

class PartnerService {
  final Isar _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ---------------------------------------------------------
  // MeTHODE UTILITAIRE POUR LE LOGGING SeCURISe
  // ---------------------------------------------------------
  void _safeLog({
    required SyncTable table,
    required SyncAction action,
    required int recordId,
    dynamic data,
  }) {
    // Delai zero pour sortir de la pile d'execution de la transaction Isar
    Future.delayed(Duration.zero, () async {
      try {
        await _syncTracking.logChange(
          table: table,
          action: action,
          recordId: recordId,
          data: data,
        );
      } catch (e) {
        debugPrint("Erreur de log sync: $e");
      }
    });
  }

  // ---------------------------------------------------------
  // eCRITURE (AVEC TRACKING)
  // ---------------------------------------------------------

  /// CReER UN PARTENAIRE
  Future<PartnerModel> createPartner(PartnerModel partner) async {
    int? savedId;

    await _isar.writeTxn(() async {
      savedId = await _isar.partnerModels.put(partner);
    });

    if (savedId != null) {
      _safeLog(
        table: SyncTable.PartnerModel,
        action: SyncAction.insert,
        recordId: savedId!,
        data: partner,
      );
    }
    return partner;
  }

  /// METTRE À JOUR UN PARTENAIRE
  Future<void> updatePartner(PartnerModel partner) async {
    int? savedId;

    await _isar.writeTxn(() async {
      savedId = await _isar.partnerModels.put(partner);
    });

    if (savedId != null) {
      _safeLog(
        table: SyncTable.PartnerModel,
        action: SyncAction.update,
        recordId: savedId!,
        data: partner,
      );
    }
  }

  /// METTRE À JOUR LE SOLDE D'UN PARTENAIRE
  Future<void> updatePartnerBalance(int partnerId, double amount) async {
    PartnerModel? partnerToLog;

    await _isar.writeTxn(() async {
      final partner = await _isar.partnerModels.get(partnerId);
      if (partner != null) {
        partner.solde += amount;
        await _isar.partnerModels.put(partner);
        partnerToLog = partner; // Capture de l'etat final
      }
    });

    if (partnerToLog != null) {
      _safeLog(
        table: SyncTable.PartnerModel,
        action: SyncAction.update,
        recordId: partnerId,
        data: partnerToLog,
      );
    }
  }

  /// SUPPRIMER UN PARTENAIRE
  Future<bool> deletePartner(int id) async {
    bool success = false;

    await _isar.writeTxn(() async {
      success = await _isar.partnerModels.delete(id);
    });

    if (success) {
      // Pour une suppression, data est null car l'objet n'existe plus en base
      _safeLog(
        table: SyncTable.PartnerModel,
        action: SyncAction.delete,
        recordId: id,
        data: null,
      );
    }
    return success;
  }

  // ---------------------------------------------------------
  // LECTURE & STATISTIQUES (SANS TRACKING)
  // ---------------------------------------------------------

  Future<PartnerModel?> getPartnerById(int id) async {
    return await _isar.partnerModels.get(id);
  }

  Future<List<PartnerModel>> getAllPartners() async {
    return await _isar.partnerModels.where().sortByDateCreationDesc().findAll();
  }

  Future<List<PartnerModel>> getActivePartners() async {
    return await _isar.partnerModels
        .filter()
        .statusEqualTo(PartnerStatus.actif)
        .sortByNomDesc()
        .findAll();
  }

  Future<List<PartnerModel>> getDebtorPartners() async {
    return await _isar.partnerModels.filter().soldeGreaterThan(0).sortBySoldeDesc().findAll();
  }

  Future<List<PartnerModel>> searchPartner(String query) async {
    return await _isar.partnerModels
        .filter()
        .nomContains(query, caseSensitive: false)
        .or()
        .telephoneContains(query)
        .findAll();
  }

  Future<double> getTotalDebt() async {
    final partners = await getAllPartners();
    return partners.fold<double>(
        0.0, (double sum, partner) => sum + (partner.solde > 0 ? partner.solde : 0));
  }

  Future<Map<String, dynamic>> getPartnerStats(int partnerId) async {
    final creditSales =
        await _isar.partnerCreditSaleModels.filter().partnerIdEqualTo(partnerId).findAll();

    final payments =
        await _isar.partnerPaymentModels.filter().partnerIdEqualTo(partnerId).findAll();

    final totalAchats = creditSales.fold(0.0, (sum, sale) => sum + sale.montantTotal);
    final totalVersements = payments.fold(0.0, (sum, payment) => sum + payment.montant);
    final unpaidSales = creditSales.where((s) => s.status != SaleStatus.soldee).length;

    return {
      'totalAchats': totalAchats,
      'totalVersements': totalVersements,
      'nombreAchats': creditSales.length,
      'nombreVersements': payments.length,
      'facturesImpayees': unpaidSales,
    };
  }
}
