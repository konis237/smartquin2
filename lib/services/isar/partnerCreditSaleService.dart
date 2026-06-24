import 'package:flutter_application_1/common/models/partner_account_movement_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_item_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

class PartnerCreditSaleService {
  final Isar _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ---------------------------------------------------------
  // GeNeRATION NUMeRO FACTURE
  // ---------------------------------------------------------
  Future<String> generateInvoiceNumber() async {
    final lastSale = await _isar.partnerCreditSaleModels.where().sortByDateDesc().findFirst();
    final deviceId = await SyncTrackingService().getDeviceId();
    final shortDevice = deviceId.substring(deviceId.length - 4);

    if (lastSale == null) {
      return 'PCRED-${DateTime.now().year}-0001';
    }

    final lastNumber = int.tryParse(lastSale.numeroFacture.split('-').last) ?? 0;
    final newNumber = (lastNumber + 1).toString().padLeft(4, '0');
    return 'PCRED-${DateTime.now().year}-$newNumber$shortDevice';
  }

  // ---------------------------------------------------------
  // CReATION (INSERT)
  // ---------------------------------------------------------
  Future<PartnerCreditSaleModel> createCreditSale({
    required int partnerId,
    required String partnerName,
    required List<PartnerCreditSaleItemModel> items,
    required int userId,
    String? userName,
  }) async {
    final montantTotal = items.fold(0.0, (sum, item) => sum + item.total);

    final sale = PartnerCreditSaleModel()
      ..partnerId = partnerId
      ..partnerName = partnerName
      ..numeroFacture = await generateInvoiceNumber()
      ..date = DateTime.now()
      ..montantTotal = montantTotal
      ..status = SaleStatus.impayee
      ..userId = userId
      ..userName = userName;

    // ✅ Structures pour capturer toutes les donnees à logger hors transaction
    late int saleId;
    final List<({int id, PartnerCreditSaleItemModel item})> savedItems = [];
    PartnerModel? updatedPartner;
    PartnerAccountMovementModel? savedMovement;
    int? savedMovementId;

    await _isar.writeTxn(() async {
      // Reset en cas de retry interne Isar
      savedItems.clear();
      updatedPartner = null;
      savedMovement = null;
      savedMovementId = null;

      // 1. Sauvegarder la vente
      saleId = await _isar.partnerCreditSaleModels.put(sale);

      // 2. Sauvegarder les lignes
      for (var item in items) {
        item.creditSaleId = saleId;
        final itemId = await _isar.partnerCreditSaleItemModels.put(item);
        savedItems.add((id: itemId, item: item));
      }

      // 3. Mettre à jour le solde du partenaire
      final partner = await _isar.partnerModels.get(partnerId);
      if (partner != null) {
        final oldBalance = partner.solde;
        partner.solde += montantTotal;
        await _isar.partnerModels.put(partner);
        updatedPartner = partner;

        // 4. Enregistrer le mouvement de compte
        final movement = PartnerAccountMovementModel()
          ..partnerId = partnerId
          ..type = MovementType.achatCredit
          ..montant = montantTotal
          ..soldeAvant = oldBalance
          ..soldeApres = partner.solde
          ..reference = sale.numeroFacture
          ..date = DateTime.now();

        savedMovementId = await _isar.partnerAccountMovementModels.put(movement);
        savedMovement = movement;
      }
    });

    // ✅ Logger toutes les entites APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      // Log de la vente
      _syncTracking.logChange(
        table: SyncTable.PartnerCreditSaleModel,
        action: SyncAction.insert,
        recordId: saleId,
        data: sale,
      );

      // Log de chaque ligne
      for (final entry in savedItems) {
        _syncTracking.logChange(
          table: SyncTable.PartnerCreditSaleItemModel,
          action: SyncAction.insert,
          recordId: entry.id,
          data: entry.item,
        );
      }

      // Log du partenaire mis à jour
      if (updatedPartner != null) {
        _syncTracking.logChange(
          table: SyncTable.PartnerModel,
          action: SyncAction.update,
          recordId: partnerId,
          data: updatedPartner!,
        );
      }

      // Log du mouvement de compte
      if (savedMovement != null && savedMovementId != null) {
        _syncTracking.logChange(
          table: SyncTable.PartnerAccountMovementModel,
          action: SyncAction.insert,
          recordId: savedMovementId!,
          data: savedMovement!,
        );
      }
    });

    return sale;
  }

  // ---------------------------------------------------------
  // MISE À JOUR (UPDATE)
  // ---------------------------------------------------------
  Future<void> updateSaleStatus(int saleId, SaleStatus newStatus) async {
    // ✅ Capturer la vente mise à jour pendant la transaction
    PartnerCreditSaleModel? updatedSale;

    await _isar.writeTxn(() async {
      final sale = await _isar.partnerCreditSaleModels.get(saleId);
      if (sale != null) {
        sale.status = newStatus;
        await _isar.partnerCreditSaleModels.put(sale);
        updatedSale = sale;
      }
    });

    // ✅ Logger APReS la fermeture de la transaction
    if (updatedSale != null) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.PartnerCreditSaleModel,
          action: SyncAction.update,
          recordId: saleId,
          data: updatedSale!,
        );
      });
    }
  }

  // ---------------------------------------------------------
  // SUPPRESSION (DELETE)
  // ---------------------------------------------------------
  Future<void> deleteCreditSale(int saleId) async {
    // ✅ Capturer les items AVANT suppression pour pouvoir les logger apres
    PartnerCreditSaleModel? deletedSale;
    final List<PartnerCreditSaleItemModel> deletedItems = [];

    await _isar.writeTxn(() async {
      // Reset en cas de retry interne Isar
      deletedItems.clear();
      deletedSale = null;

      final sale = await _isar.partnerCreditSaleModels.get(saleId);
      if (sale == null) return;

      // Capturer avant suppression
      deletedSale = sale;

      // Supprimer la vente
      await _isar.partnerCreditSaleModels.delete(saleId);

      // Recuperer et supprimer les items lies
      final items =
          await _isar.partnerCreditSaleItemModels.filter().creditSaleIdEqualTo(saleId).findAll();

      for (final item in items) {
        deletedItems.add(item); // Capturer avant suppression
        await _isar.partnerCreditSaleItemModels.delete(item.id);
      }
    });

    // ✅ Logger toutes les suppressions APReS la fermeture de la transaction
    if (deletedSale != null) {
      Future.delayed(Duration.zero, () {
        // Log suppression de la vente
        _syncTracking.logChange(
          table: SyncTable.PartnerCreditSaleModel,
          action: SyncAction.delete,
          recordId: saleId,
          data: deletedSale!,
        );

        // Log suppression de chaque item
        for (final item in deletedItems) {
          _syncTracking.logChange(
            table: SyncTable.PartnerCreditSaleItemModel,
            action: SyncAction.delete,
            recordId: item.id,
            data: item,
          );
        }
      });
    }
  }

  // ---------------------------------------------------------
  // LECTURE (SANS TRACKING — inchange)
  // ---------------------------------------------------------
  Future<List<PartnerCreditSaleModel>> getPartnerSales(int partnerId) async {
    return await _isar.partnerCreditSaleModels
        .filter()
        .partnerIdEqualTo(partnerId)
        .sortByDateDesc()
        .findAll();
  }

  Future<List<PartnerCreditSaleModel>> getUnpaidSales(int partnerId) async {
    return await _isar.partnerCreditSaleModels
        .filter()
        .partnerIdEqualTo(partnerId)
        .and()
        .group((q) =>
            q.statusEqualTo(SaleStatus.impayee).or().statusEqualTo(SaleStatus.partiellementPayee))
        .sortByDateDesc()
        .findAll();
  }

  Future<List<PartnerCreditSaleItemModel>> getSaleItems(int saleId) async {
    return await _isar.partnerCreditSaleItemModels.filter().creditSaleIdEqualTo(saleId).findAll();
  }

  Future<List<PartnerCreditSaleModel>> getAllSales() async {
    return await _isar.partnerCreditSaleModels.where().sortByDateDesc().findAll();
  }

  Future<List<PartnerCreditSaleModel>> getSalesByPeriod(
    DateTime start,
    DateTime end,
  ) async {
    return await _isar.partnerCreditSaleModels
        .filter()
        .dateBetween(start, end)
        .sortByDateDesc()
        .findAll();
  }
}
