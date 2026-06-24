import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_account_movement_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

class PartnerAccountService {
  final Isar _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ---------------------------------------------------------
  // MeTHODES D'eCRITURE (Avec Tracking)
  // ---------------------------------------------------------

  /// AJOUTER OU MODIFIER UN MOUVEMENT
  Future<int> saveMovement(PartnerAccountMovementModel movement) async {
    // ✅ Determiner l'action avant la transaction (avant que l'ID soit assigne)
    final isNew = movement.id == Isar.autoIncrement;

    // ✅ Transaction : uniquement l'ecriture Isar
    final id = await _isar.writeTxn(() async {
      return await _isar.partnerAccountMovementModels.put(movement);
    });

    // ✅ Logger APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.PartnerAccountMovementModel,
        action: isNew ? SyncAction.insert : SyncAction.update,
        recordId: id,
        data: movement,
      );
    });

    return id;
  }

  /// SUPPRIMER UN MOUVEMENT
  Future<bool> deleteMovement(int id) async {
    // ✅ Transaction : uniquement la suppression Isar
    final success = await _isar.writeTxn(() async {
      return await _isar.partnerAccountMovementModels.delete(id);
    });

    // ✅ Logger APReS la fermeture de la transaction, seulement si succes
    if (success) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.PartnerAccountMovementModel,
          action: SyncAction.delete,
          recordId: id,
          data: id,
        );
      });
    }

    return success;
  }

  // ---------------------------------------------------------
  // MeTHODES DE LECTURE (Inchangees)
  // ---------------------------------------------------------

  Future<List<PartnerAccountMovementModel>> getPartnerMovements(int partnerId) async {
    return await _isar.partnerAccountMovementModels
        .filter()
        .partnerIdEqualTo(partnerId)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<PartnerAccountMovementModel>> getMovementsByPeriod({
    required int partnerId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    // Recuperer les ventes credit sur la periode
    final sales = await _isar.partnerCreditSaleModels
        .filter()
        .partnerIdEqualTo(partnerId)
        .dateBetween(startDate, endDate)
        .findAll();

    // Recuperer les paiements sur la periode
    final payments = await _isar.partnerPaymentModels
        .filter()
        .partnerIdEqualTo(partnerId)
        .dateBetween(startDate, endDate)
        .findAll();

    // Recuperer tous les mouvements AVANT la periode pour calculer le solde de depart
    final previousSales = await _isar.partnerCreditSaleModels
        .filter()
        .partnerIdEqualTo(partnerId)
        .dateLessThan(startDate)
        .findAll();

    final previousPayments = await _isar.partnerPaymentModels
        .filter()
        .partnerIdEqualTo(partnerId)
        .dateLessThan(startDate)
        .findAll();

    // Calculer le solde de depart (avant la periode)
    double soldeDepart = 0;
    for (final sale in previousSales) {
      soldeDepart += sale.montantTotal; // achat credit = dette augmente
    }
    for (final payment in previousPayments) {
      soldeDepart -= payment.montant; // versement = dette diminue
    }

    // Construire une liste unifiee avec type + date + montant
    final List<_RawMovement> rawList = [
      ...sales.map((s) => _RawMovement(
            date: s.date,
            type: MovementType.achatCredit,
            montant: s.montantTotal,
            reference: s.numeroFacture,
            partnerId: s.partnerId,
          )),
      ...payments.map((p) => _RawMovement(
            date: p.date,
            type: MovementType.versement,
            montant: p.montant,
            reference: p.numeroRecu,
            partnerId: p.partnerId,
          )),
    ];

    // Trier par date croissante pour calculer les soldes dans l'ordre
    rawList.sort((a, b) => a.date.compareTo(b.date));

    // Calculer soldeAvant et soldeApres pour chaque mouvement
    double solde = soldeDepart;
    final List<PartnerAccountMovementModel> movements = rawList.map((raw) {
      final soldeAvant = solde;

      if (raw.type == MovementType.achatCredit) {
        solde += raw.montant; // dette augmente
      } else if (raw.type == MovementType.versement) {
        solde -= raw.montant; // dette diminue
      }

      return PartnerAccountMovementModel()
        ..partnerId = raw.partnerId
        ..type = raw.type
        ..montant = raw.montant
        ..soldeAvant = soldeAvant
        ..soldeApres = solde
        ..reference = raw.reference
        ..date = raw.date;
    }).toList();

    // Retourner par date decroissante pour l'affichage
    return movements.reversed.toList();
  }

  Future<Map<String, dynamic>> generateAccountStatement(
    int partnerId,
    DateTime start,
    DateTime end,
  ) async {
    final movements =
        await getMovementsByPeriod(partnerId: partnerId, startDate: start, endDate: end);

    debugPrint('mouvent ${movements.length}');
    debugPrint('----------------------------------------------------');
    final achats = movements.where((m) => m.type == MovementType.achatCredit).toList();
    final versements = movements.where((m) => m.type == MovementType.versement).toList();

    final totalAchats = achats.fold(0.0, (sum, m) => sum + m.montant);
    final totalVersements = versements.fold(0.0, (sum, m) => sum + m.montant);

    final partner = await _isar.partnerModels.get(partnerId);

    return {
      'partnerId': partnerId,
      'partnerName': partner?.nom ?? '',
      'start': start,
      'end': end,
      'movements': movements,
      'totalAchats': totalAchats,
      'totalVersements': totalVersements,
      'nombreAchats': achats.length,
      'nombreVersements': versements.length,
      'soldeActuel': totalAchats - totalVersements,
    };
  }

  Future<Map<String, dynamic>> getGlobalStats(DateTime start, DateTime end) async {
    final allMovements =
        await _isar.partnerAccountMovementModels.filter().dateBetween(start, end).findAll();

    final achats = allMovements.where((m) => m.type == MovementType.achatCredit);
    final versements = allMovements.where((m) => m.type == MovementType.versement);

    return {
      'totalAchats': achats.fold(0.0, (sum, m) => sum + m.montant),
      'totalVersements': versements.fold(0.0, (sum, m) => sum + m.montant),
      'nombreTransactions': allMovements.length,
    };
  }
}

// Classe utilitaire privee
class _RawMovement {
  final DateTime date;
  final MovementType type;
  final double montant;
  final String reference;
  final int partnerId;

  _RawMovement({
    required this.date,
    required this.type,
    required this.montant,
    required this.reference,
    required this.partnerId,
  });
}
