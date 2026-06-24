import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/supplier_debt_model.dart';
import 'package:flutter_application_1/common/models/supplier_invoice_model.dart';
import 'package:flutter_application_1/common/models/supplier_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_model.dart';
import 'package:flutter_application_1/common/models/supplier_payment_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

class SupplierService {
  final Isar _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ═══════════════════════════════════════════════════════════════════
  // CREATE
  // ═══════════════════════════════════════════════════════════════════

  Future<int> createSupplier(SupplierModel supplier) async {
    int supplierId = 0;

    await _isar.writeTxn(() async {
      supplierId = await _isar.supplierModels.put(supplier);
    });

    // Logging en dehors de la transaction
    await Future.delayed(Duration.zero);
    await _syncTracking
        .logChange(
          table: SyncTable.SupplierModel,
          action: SyncAction.insert,
          recordId: supplierId,
          data: supplier,
        )
        .catchError((e) => debugPrint('❌ Erreur log createSupplier: $e'));

    return supplierId;
  }

  // ═══════════════════════════════════════════════════════════════════
  // UPDATE
  // ═══════════════════════════════════════════════════════════════════

  Future<void> updateSupplier(SupplierModel supplier) async {
    await _isar.writeTxn(() async {
      await _isar.supplierModels.put(supplier);
    });

    await Future.delayed(Duration.zero);
    await _syncTracking
        .logChange(
          table: SyncTable.SupplierModel,
          action: SyncAction.update,
          recordId: supplier.id,
          data: supplier,
        )
        .catchError((e) => debugPrint('❌ Erreur log updateSupplier: $e'));
  }

  Future<void> updateSupplierFinances(
    int supplierId,
    double totalPurchases,
    double totalDebtAmount,
    double totalPaidByUs,
  ) async {
    SupplierModel? updatedSupplier;

    await _isar.writeTxn(() async {
      final supplier = await _isar.supplierModels.get(supplierId);
      if (supplier == null) return;

      supplier.totalPurchases = totalPurchases;
      supplier.totalDebt = totalDebtAmount;
      supplier.totalPaid = totalPaidByUs;

      await _isar.supplierModels.put(supplier);
      updatedSupplier = supplier;
    });

    if (updatedSupplier != null) {
      await Future.delayed(Duration.zero);
      await _syncTracking
          .logChange(
            table: SyncTable.SupplierModel,
            action: SyncAction.update,
            recordId: supplierId,
            data: updatedSupplier!,
          )
          .catchError((e) => debugPrint('❌ Erreur log updateSupplierFinances: $e'));
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // SOFT DELETE / ACTIVATION
  // ═══════════════════════════════════════════════════════════════════

  Future<void> deactivateSupplier(int id) async {
    SupplierModel? updatedSupplier;

    await _isar.writeTxn(() async {
      final supplier = await _isar.supplierModels.get(id);
      if (supplier == null) return;

      supplier.isActive = false;
      await _isar.supplierModels.put(supplier);
      updatedSupplier = supplier;
    });

    if (updatedSupplier != null) {
      await Future.delayed(Duration.zero);
      await _syncTracking
          .logChange(
            table: SyncTable.SupplierModel,
            action: SyncAction.update,
            recordId: id,
            data: updatedSupplier!,
          )
          .catchError((e) => debugPrint('❌ Erreur log deactivateSupplier: $e'));
    }
  }

  Future<void> activateSupplier(int id) async {
    SupplierModel? updatedSupplier;

    await _isar.writeTxn(() async {
      final supplier = await _isar.supplierModels.get(id);
      if (supplier == null) return;

      supplier.isActive = true;
      await _isar.supplierModels.put(supplier);
      updatedSupplier = supplier;
    });

    if (updatedSupplier != null) {
      await Future.delayed(Duration.zero);
      await _syncTracking
          .logChange(
            table: SyncTable.SupplierModel,
            action: SyncAction.update,
            recordId: id,
            data: updatedSupplier!,
          )
          .catchError((e) => debugPrint('❌ Erreur log activateSupplier: $e'));
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // HARD DELETE (COMPLEXE)
  // ═══════════════════════════════════════════════════════════════════

  Future<void> deleteSupplier(int id) async {
    debugPrint('🗑️ [SupplierService] Debut suppression fournisseur ID: $id');

    // Variables pour capturer les donnees necessaires au logging
    SupplierModel? supplierToLog;
    final List<SupplierDebtModel> debtsToLog = [];
    final List<SupplierPaymentModel> paymentsToLog = [];

    await _isar.writeTxn(() async {
      // 1. Recuperer le fournisseur
      final supplier = await _isar.supplierModels.get(id);
      if (supplier == null) {
        debugPrint('⚠️ [SupplierService] Fournisseur $id non trouve');
        throw Exception('Fournisseur non trouve');
      }

      supplierToLog = supplier;

      // Verification dette restante
      final detteRestante = supplier.totalDebt - supplier.totalPaid;
      if (detteRestante > 0) {
        debugPrint('❌ [SupplierService] Fournisseur a une dette de $detteRestante');
        throw Exception('Impossible de supprimer un fournisseur avec des dettes');
      }

      // 2. Supprimer dettes
      final debts = await _isar.supplierDebtModels.filter().supplierIdEqualTo(id).findAll();

      for (var debt in debts) {
        await _isar.supplierDebtModels.delete(debt.id);
        debtsToLog.add(debt);
      }

      // 3. Supprimer factures (pas de log demande pour factures)
      final invoices = await _isar.supplierInvoiceModels.filter().supplierIdEqualTo(id).findAll();

      for (var invoice in invoices) {
        await _isar.supplierInvoiceModels.delete(invoice.id);
      }

      // 4. Supprimer paiements
      final payments = await _isar.supplierPaymentModels.filter().supplierIdEqualTo(id).findAll();

      for (var payment in payments) {
        await _isar.supplierPaymentModels.delete(payment.id);
        paymentsToLog.add(payment);
      }

      // 5. Verifier commandes liees
      final orders = await _isar.supplierOrderModels.filter().supplierIdEqualTo(id).findAll();

      if (orders.isNotEmpty) {
        debugPrint('⚠️ [SupplierService] ${orders.length} commande(s) liee(s)');
        throw Exception(
            'Impossible de supprimer: ${orders.length} commande(s) liee(s). Supprimez d\'abord les commandes.');
      }

      // 6. Supprimer le fournisseur
      await _isar.supplierModels.delete(id);
    });

    // ====================== LOGGING EN DEHORS DE LA TRANSACTION ======================
    await Future.delayed(Duration.zero);

    // Log suppression du fournisseur
    if (supplierToLog != null) {
      await _syncTracking
          .logChange(
            table: SyncTable.SupplierModel,
            action: SyncAction.delete,
            recordId: id,
            data: supplierToLog!,
          )
          .catchError((e) => debugPrint('❌ Erreur log deleteSupplier: $e'));
    }

    // Log suppression des dettes
    for (var debt in debtsToLog) {
      await _syncTracking
          .logChange(
            table: SyncTable.SupplierDebtModel,
            action: SyncAction.delete,
            recordId: debt.id,
            data: debt,
          )
          .catchError((e) => debugPrint('❌ Erreur log delete debt: $e'));
    }

    // Log suppression des paiements
    for (var payment in paymentsToLog) {
      await _syncTracking
          .logChange(
            table: SyncTable.SupplierPaymentModel,
            action: SyncAction.delete,
            recordId: payment.id,
            data: payment,
          )
          .catchError((e) => debugPrint('❌ Erreur log delete payment: $e'));
    }

    debugPrint('✅ [SupplierService] Fournisseur supprime avec succes');
  }

  // ═══════════════════════════════════════════════════════════════════
  // READ
  // ═══════════════════════════════════════════════════════════════════

  Future<List<SupplierModel>> getAllSuppliers() async {
    return await _isar.supplierModels.where().findAll();
  }

  Future<SupplierModel?> getSupplier(int id) async {
    return await _isar.supplierModels.get(id);
  }

  Future<List<SupplierModel>> getActiveSuppliers() async {
    return await _isar.supplierModels.filter().isActiveEqualTo(true).findAll();
  }

  Future<List<SupplierModel>> searchSuppliers(String query) async {
    final lowerQuery = query.toLowerCase();
    return await _isar.supplierModels
        .filter()
        .nameContains(lowerQuery, caseSensitive: false)
        .or()
        .phoneContains(lowerQuery)
        .findAll();
  }

  Future<List<SupplierModel>> getSuppliersByType(SupplierType type) async {
    return await _isar.supplierModels.filter().typeEqualTo(type).findAll();
  }

  Future<List<SupplierModel>> getSuppliersWithDebt() async {
    return await _isar.supplierModels.filter().totalDebtGreaterThan(0).findAll();
  }

  // ═══════════════════════════════════════════════════════════════════
  // STATISTICS
  // ═══════════════════════════════════════════════════════════════════

  Future<double> getTotalDebtAllSuppliers() async {
    final suppliers = await getAllSuppliers();
    return suppliers.fold<double>(0, (sum, s) => sum + s.totalDebt);
  }

  Future<int> getSuppliersWithDebtCount() async {
    return await _isar.supplierModels.filter().totalDebtGreaterThan(0).count();
  }

  Future<int> getTotalSuppliersCount() async {
    return await _isar.supplierModels.count();
  }
}
