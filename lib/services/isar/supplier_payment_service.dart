import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/models/supplier_debt_model.dart';
import 'package:flutter_application_1/common/models/supplier_model.dart';
import 'package:flutter_application_1/common/models/supplier_payment_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/isar/supplier_debt_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

class SupplierPaymentService {
  final Isar _isar = IsarService.instance;
  final SupplierDebtService _debtService = SupplierDebtService();
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ═══════════════════════════════════════════════════════════════════
  // CREATE PAYMENT
  // ═══════════════════════════════════════════════════════════════════

  Future<int> recordPayment(SupplierPaymentModel payment) async {
    int paymentId = 0;
    SupplierModel? updatedSupplier;

    await _isar.writeTxn(() async {
      // 1. Enregistrer le paiement
      paymentId = await _isar.supplierPaymentModels.put(payment);

      // 2. Appliquer le paiement aux dettes (FIFO)
      await _applyPaymentFIFO(payment.supplierId, payment.amount);

      // 3. Mettre à jour les totaux du fournisseur
      final supplier = await _isar.supplierModels.get(payment.supplierId);
      if (supplier != null) {
        supplier.totalPaid += payment.amount;

        // Recalculer la dette restante
        final totalDebt = await _debtService.getTotalDebtBySupplier(payment.supplierId);
        supplier.totalDebt = totalDebt;

        await _isar.supplierModels.put(supplier);
        updatedSupplier = supplier;
      }
    });

    // ====================== LOGGING EN DEHORS DE LA TRANSACTION ======================
    await Future.delayed(Duration.zero);

    // Log du paiement
    await _syncTracking
        .logChange(
          table: SyncTable.SupplierPaymentModel,
          action: SyncAction.insert,
          recordId: paymentId,
          data: payment,
        )
        .catchError((e) => debugPrint('❌ Erreur log payment: $e'));

    // Log de la mise à jour du fournisseur
    if (updatedSupplier != null) {
      await _syncTracking
          .logChange(
            table: SyncTable.SupplierModel,
            action: SyncAction.update,
            recordId: updatedSupplier!.id,
            data: updatedSupplier!,
          )
          .catchError((e) => debugPrint('❌ Erreur log supplier update: $e'));
    }

    return paymentId;
  }

  // ═══════════════════════════════════════════════════════════════════
  // APPLY PAYMENT FIFO (interne)
  // ═══════════════════════════════════════════════════════════════════

  Future<void> _applyPaymentFIFO(int supplierId, double amount) async {
    final debts = await _isar.supplierDebtModels
        .filter()
        .supplierIdEqualTo(supplierId)
        .and()
        .not()
        .statusEqualTo(DebtStatus.settled)
        .sortByCreatedAt()
        .findAll();

    double remainingAmount = amount;

    for (final debt in debts) {
      if (remainingAmount <= 0) break;

      final amountToApply =
          remainingAmount > debt.remainingAmount ? debt.remainingAmount : remainingAmount;

      // Mise à jour de la dette (le logging est dejà gere à l'exterieur dans updateDebtAfterPayment)
      await _debtService.updateDebtAfterPayment(debt.id, amountToApply);

      remainingAmount -= amountToApply;
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // READ
  // ═══════════════════════════════════════════════════════════════════

  Future<List<SupplierPaymentModel>> getAllPayments() async {
    return await _isar.supplierPaymentModels.where().sortByPaymentDateDesc().findAll();
  }

  Future<SupplierPaymentModel?> getPayment(int id) async {
    return await _isar.supplierPaymentModels.get(id);
  }

  Future<List<SupplierPaymentModel>> getPaymentsBySupplier(int supplierId) async {
    return await _isar.supplierPaymentModels
        .filter()
        .supplierIdEqualTo(supplierId)
        .sortByPaymentDateDesc()
        .findAll();
  }

  Future<List<SupplierPaymentModel>> getPaymentsByPeriod(
    DateTime start,
    DateTime end,
  ) async {
    return await _isar.supplierPaymentModels
        .filter()
        .paymentDateBetween(start, end)
        .sortByPaymentDateDesc()
        .findAll();
  }

  // ═══════════════════════════════════════════════════════════════════
  // STATISTICS
  // ═══════════════════════════════════════════════════════════════════

  Future<double> getTotalPaymentsBySupplier(int supplierId) async {
    final payments = await getPaymentsBySupplier(supplierId);
    return payments.fold<double>(0, (sum, p) => sum + p.amount);
  }

  Future<double> getTotalPaymentsForPeriod(DateTime start, DateTime end) async {
    final payments = await getPaymentsByPeriod(start, end);
    return payments.fold<double>(0, (sum, p) => sum + p.amount);
  }
}
