import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/models/supplier_debt_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart'; // ✅ NOUVEAU
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart'; // ✅ NOUVEAU
import 'package:isar/isar.dart';

class SupplierDebtService {
  final Isar _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService(); // ✅ NOUVEAU

  // ═══════════════════════════════════════════════════════════════════
  // CREATE
  // ═══════════════════════════════════════════════════════════════════

  Future<int> createDebt(SupplierDebtModel debt) async {
    int debtId = 0;
    SupplierDebtModel savedDebt = debt;

    // Transaction d'ecriture uniquement
    await _isar.writeTxn(() async {
      debtId = await _isar.supplierDebtModels.put(debt);
      savedDebt = debt; // Capture de l'objet
    });

    // Logging en dehors de la transaction (methode la plus fiable)
    await Future.delayed(Duration.zero);
    await _syncTracking
        .logChange(
          table: SyncTable.SupplierDebtModel,
          action: SyncAction.insert,
          recordId: debtId,
          data: savedDebt,
        )
        .catchError((e) => debugPrint('❌ Erreur log createDebt: $e'));

    return debtId;
  }

  // ═══════════════════════════════════════════════════════════════════
  // READ
  // ═══════════════════════════════════════════════════════════════════

  Future<List<SupplierDebtModel>> getAllDebts() async {
    return await _isar.supplierDebtModels.where().findAll();
  }

  Future<SupplierDebtModel?> getDebt(int id) async {
    return await _isar.supplierDebtModels.get(id);
  }

  Future<List<SupplierDebtModel>> getDebtsBySupplier(int supplierId) async {
    return await _isar.supplierDebtModels
        .filter()
        .supplierIdEqualTo(supplierId)
        .sortByCreatedAtDesc()
        .findAll();
  }

  Future<List<SupplierDebtModel>> getActiveDebts() async {
    return await _isar.supplierDebtModels
        .filter()
        .statusEqualTo(DebtStatus.active)
        .or()
        .statusEqualTo(DebtStatus.partial)
        .findAll();
  }

  Future<List<SupplierDebtModel>> getOverdueDebts() async {
    final now = DateTime.now();
    return await _isar.supplierDebtModels
        .filter()
        .dueDateLessThan(now)
        .and()
        .not()
        .statusEqualTo(DebtStatus.settled)
        .findAll();
  }

  Future<SupplierDebtModel?> getDebtBySource(String sourceType, int sourceId) async {
    return await _isar.supplierDebtModels
        .filter()
        .sourceTypeEqualTo(sourceType)
        .and()
        .sourceIdEqualTo(sourceId)
        .findFirst();
  }

  // ═══════════════════════════════════════════════════════════════════
  // UPDATE
  // ═══════════════════════════════════════════════════════════════════

  Future<void> updateDebt(SupplierDebtModel debt) async {
    await _isar.writeTxn(() async {
      await _isar.supplierDebtModels.put(debt);
    });

    // Logging apres fermeture de la transaction
    await Future.delayed(Duration.zero);
    await _syncTracking
        .logChange(
          table: SyncTable.SupplierDebtModel,
          action: SyncAction.update,
          recordId: debt.id,
          data: debt,
        )
        .catchError((e) => debugPrint('❌ Erreur log updateDebt: $e'));
  }

  Future<void> updateDebtAfterPayment(int debtId, double paymentAmount) async {
    SupplierDebtModel? updatedDebt;

    await _isar.writeTxn(() async {
      final debt = await _isar.supplierDebtModels.get(debtId);
      if (debt == null) return;

      debt.paidAmount += paymentAmount;
      debt.remainingAmount = debt.totalAmount - debt.paidAmount;

      if (debt.remainingAmount <= 0) {
        debt.status = DebtStatus.settled;
        debt.settledAt = DateTime.now();
      } else if (debt.paidAmount > 0) {
        debt.status = DebtStatus.partial;
      }

      await _isar.supplierDebtModels.put(debt);
      updatedDebt = debt; // Capture pour le log
    });

    // Logging en dehors de la transaction
    if (updatedDebt != null) {
      await Future.delayed(Duration.zero);
      await _syncTracking
          .logChange(
            table: SyncTable.SupplierDebtModel,
            action: SyncAction.update,
            recordId: debtId,
            data: updatedDebt!,
          )
          .catchError((e) => debugPrint('❌ Erreur log updateDebtAfterPayment: $e'));
    }
  }
  // ═══════════════════════════════════════════════════════════════════
  // STATISTICS
  // ═══════════════════════════════════════════════════════════════════

  Future<double> getTotalDebtBySupplier(int supplierId) async {
    final debts = await getDebtsBySupplier(supplierId);
    return debts
        .where((d) => d.status != DebtStatus.settled)
        .fold<double>(0, (sum, debt) => sum + debt.remainingAmount);
  }

  Future<double> getTotalActiveDebts() async {
    final debts = await getActiveDebts();
    return debts.fold<double>(0, (sum, debt) => sum + debt.remainingAmount);
  }

  Future<int> getActiveDebtsCount() async {
    return await _isar.supplierDebtModels
        .filter()
        .statusEqualTo(DebtStatus.active)
        .or()
        .statusEqualTo(DebtStatus.partial)
        .count();
  }

  Future<double> getTotalOverdueDebts() async {
    final debts = await getOverdueDebts();
    return debts.fold<double>(0, (sum, debt) => sum + debt.remainingAmount);
  }
}
