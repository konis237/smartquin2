import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

class ClientDebtService {
  final Isar _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ═══════════════════════════════════════════════════════════════════
  // CREATE
  // ═══════════════════════════════════════════════════════════════════

  Future<int> createDebt(ClientDebtModel debt) async {
    // 1️⃣ Transaction : on recupere l'ID genere
    final debtId = await _isar.writeTxn(() async {
      return await _isar.clientDebtModels.put(debt);
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.ClientDebtModel,
        action: SyncAction.insert,
        recordId: debtId,
        data: debt,
      );
    });

    return debtId;
  }

  // ═══════════════════════════════════════════════════════════════════
  // READ
  // ═══════════════════════════════════════════════════════════════════

  Future<List<ClientDebtModel>> getAllDebts() async {
    return await _isar.clientDebtModels.where().findAll();
  }

  Future<ClientDebtModel?> getDebt(int id) async {
    return await _isar.clientDebtModels.get(id);
  }

  Future<List<ClientDebtModel>> getDebtsByClient(int clientId) async {
    return await _isar.clientDebtModels
        .filter()
        .clientIdEqualTo(clientId)
        .sortByCreatedAtDesc()
        .findAll();
  }

  Future<List<ClientDebtModel>> getActiveDebts() async {
    return await _isar.clientDebtModels
        .filter()
        .statusEqualTo(DebtStatus.active)
        .or()
        .statusEqualTo(DebtStatus.partial)
        .findAll();
  }

  Future<List<ClientDebtModel>> getOverdueDebts() async {
    final now = DateTime.now();
    return await _isar.clientDebtModels
        .filter()
        .dueDateLessThan(now)
        .and()
        .not()
        .statusEqualTo(DebtStatus.settled)
        .findAll();
  }

  Future<ClientDebtModel?> getDebtBySource(DebtSource source, int sourceId) async {
    return await _isar.clientDebtModels
        .filter()
        .sourceEqualTo(source)
        .and()
        .sourceIdEqualTo(sourceId)
        .findFirst();
  }

  // ═══════════════════════════════════════════════════════════════════
  // UPDATE
  // ═══════════════════════════════════════════════════════════════════

  Future<void> updateDebt(ClientDebtModel debt) async {
    // 1️⃣ Transaction : mise à jour simple
    await _isar.writeTxn(() async {
      await _isar.clientDebtModels.put(debt);
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.ClientDebtModel,
        action: SyncAction.update,
        recordId: debt.id,
        data: debt,
      );
    });
  }

  /// ⚠️ Appelee depuis l'interieur d'une transaction existante (pas de writeTxn ici).
  /// Le logChange() est donc appele directement apres le put(),
  /// mais ATTENTION : l'appelant doit s'assurer que sa propre transaction
  /// est fermee avant que logChange() ne s'execute.
  /// → Utiliser Future.delayed(Duration.zero) côte appelant si necessaire.
  Future<void> updateDebtAfterPayment(int debtId, double paymentAmount) async {
    // ⚠️ Pas de writeTxn ici — transaction dejà ouverte par l'appelant
    final debt = await _isar.clientDebtModels.get(debtId);
    if (debt == null) return;

    debt.paidAmount += paymentAmount;
    debt.remainingAmount = debt.totalAmount - debt.paidAmount;

    if (debt.remainingAmount <= 0) {
      debt.status = DebtStatus.settled;
      debt.settledAt = DateTime.now();
    } else if (debt.paidAmount > 0) {
      debt.status = DebtStatus.partial;
    }

    await _isar.clientDebtModels.put(debt);

    // 2️⃣ Logger APReS le put() — la transaction parente se chargera
    // de clore proprement avant que ce Future ne s'execute
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.ClientDebtModel,
        action: SyncAction.update,
        recordId: debtId,
        data: debt,
      );
    });

    debugPrint('Debt updated after payment');
  }

  Future<void> markDebtAsSettled(int debtId) async {
    // 1️⃣ Transaction : recuperation + modification + sauvegarde
    // On retourne l'objet modifie pour pouvoir le logger apres
    final ClientDebtModel? settledDebt = await _isar.writeTxn(() async {
      final debt = await _isar.clientDebtModels.get(debtId);
      if (debt == null) return null;

      debt.status = DebtStatus.settled;
      debt.settledAt = DateTime.now();
      debt.remainingAmount = 0;
      debt.paidAmount = debt.totalAmount;

      await _isar.clientDebtModels.put(debt);

      // On retourne l'objet pour le logger apres
      return debt;
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    if (settledDebt != null) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.ClientDebtModel,
          action: SyncAction.update,
          recordId: debtId,
          data: settledDebt,
        );
      });
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // STATISTICS
  // ═══════════════════════════════════════════════════════════════════

  Future<double> getTotalDebtByClient(int clientId) async {
    final debts = await getDebtsByClient(clientId);
    return debts
        .where((d) => d.status != DebtStatus.settled)
        .fold<double>(0, (sum, debt) => sum + debt.remainingAmount);
  }

  Future<double> getTotalActiveDebts() async {
    final debts = await getActiveDebts();
    return debts.fold<double>(0, (sum, debt) => sum + debt.remainingAmount);
  }

  Future<int> getActiveDebtsCount() async {
    return await _isar.clientDebtModels
        .filter()
        .statusEqualTo(DebtStatus.active)
        .or()
        .statusEqualTo(DebtStatus.partial)
        .count();
  }
}
