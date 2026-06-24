import 'dart:convert';
import 'dart:io';

import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/common/models/client_payment_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'client_debt_service.dart';

class ClientPaymentService {
  final Isar _isar = IsarService.instance;
  final ClientDebtService _debtService = ClientDebtService();
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ═══════════════════════════════════════════════════════════════════
  // CREATE (avec mise à jour automatique des dettes et client)
  // ═══════════════════════════════════════════════════════════════════

  Future<int> recordPayment(ClientPaymentModel payment) async {
    // ─────────────────────────────────────────────────────────────────
    // On declare les variables à collecter pendant la transaction
    // pour pouvoir logger APReS sa fermeture
    // ─────────────────────────────────────────────────────────────────
    int paymentId;
    ClientModel? updatedClient;

    // 1️⃣ TRANSACTION : uniquement les operations d'ecriture Isar
    // Aucun logChange() à l'interieur — on collecte les donnees necessaires
    ({int paymentId, ClientModel? updatedClient}) txResult = await _isar.writeTxn(() async {
      // 1a. Enregistrer le paiement
      final id = await _isar.clientPaymentModels.put(payment);

      // 1b. Appliquer FIFO sur les dettes (sans logChange à l'interieur)
      await _applyPaymentFIFO(payment.clientId, payment.amount);

      // 1c. Mettre à jour les totaux du client
      final client = await _isar.clientModels.get(payment.clientId);
      ClientModel? savedClient;

      if (client != null) {
        client.totalPaid += payment.amount;

        // ⚠️ getTotalDebtByClient() fait des reads — compatible dans writeTxn
        final totalDebt = await _debtService.getTotalDebtByClient(payment.clientId);
        client.totalDebt = totalDebt;

        await _isar.clientModels.put(client);
        savedClient = client; // on garde la reference pour logger apres
      }

      // On retourne toutes les donnees necessaires au logging
      return (paymentId: id, updatedClient: savedClient);
    });

    paymentId = txResult.paymentId;
    updatedClient = txResult.updatedClient;

    // 2️⃣ LOGGING : APReS la fermeture complete de la transaction
    // Future.delayed(Duration.zero) garantit que writeTxn est entierement termine
    Future.delayed(Duration.zero, () {
      // Logger la creation du paiement
      _syncTracking.logChange(
        table: SyncTable.ClientPaymentModel,
        action: SyncAction.insert,
        recordId: paymentId,
        data: payment,
      );

      // Logger la modification du client (si trouve)
      if (updatedClient != null) {
        _syncTracking.logChange(
          table: SyncTable.ClientModel,
          action: SyncAction.update,
          recordId: updatedClient.id,
          data: updatedClient,
        );
      }
    });

    return paymentId;
  }

  // ─────────────────────────────────────────────────────────────────────
  // Appliquer le paiement aux dettes les plus anciennes d'abord (FIFO)
  //
  // ⚠️ Cette methode est appelee DEPUIS un writeTxn() actif.
  //    → Pas de nouvelle transaction ici.
  //    → Pas de logChange() ici non plus : updateDebtAfterPayment()
  //      utilise dejà Future.delayed(Duration.zero) pour logger
  //      apres la fermeture de la transaction parente.
  // ─────────────────────────────────────────────────────────────────────
  Future<void> _applyPaymentFIFO(int clientId, double amount) async {
    final debts = await _isar.clientDebtModels
        .filter()
        .clientIdEqualTo(clientId)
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

      // updateDebtAfterPayment() s'execute dans la transaction parente
      // et logge via Future.delayed(Duration.zero) — donc pas de conflit
      await _debtService.updateDebtAfterPayment(debt.id, amountToApply);
      remainingAmount -= amountToApply;
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // READ
  // ═══════════════════════════════════════════════════════════════════

  Future<List<ClientPaymentModel>> getAllPayments() async {
    return await _isar.clientPaymentModels.where().sortByPaymentDateDesc().findAll();
  }

  Future<ClientPaymentModel?> getPayment(int id) async {
    return await _isar.clientPaymentModels.get(id);
  }

  Future<List<ClientPaymentModel>> getPaymentsByClient(int clientId) async {
    return await _isar.clientPaymentModels
        .filter()
        .clientIdEqualTo(clientId)
        .sortByPaymentDateDesc()
        .findAll();
  }

  Future<List<ClientPaymentModel>> getPaymentsByDebt(int debtId) async {
    return await _isar.clientPaymentModels
        .filter()
        .debtIdEqualTo(debtId)
        .sortByPaymentDateDesc()
        .findAll();
  }

  Future<List<ClientPaymentModel>> getPaymentsByPeriod(
    DateTime start,
    DateTime end,
  ) async {
    return await _isar.clientPaymentModels
        .filter()
        .paymentDateBetween(start, end)
        .sortByPaymentDateDesc()
        .findAll();
  }

  Future<List<ClientPaymentModel>> getPaymentsByMethod(PaymentMethod method) async {
    return await _isar.clientPaymentModels.filter().methodEqualTo(method).findAll();
  }

  Future<String> exportClientPaymentToJson() async {
    try {
      final payements = await getAllPayments();
      final List<Map<String, dynamic>> jsonData = payements.map((p) => p.toJson()).toList();
      final String jsonString = jsonEncode(jsonData);

      final directory = await getApplicationDocumentsDirectory();
      final file =
          File('${directory.path}/export_payements_${DateTime.now().millisecondsSinceEpoch}.json');

      await file.writeAsString(jsonString);
      return file.path;
    } catch (e) {
      throw Exception("Erreur lors de l'export: $e");
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // STATISTICS
  // ═══════════════════════════════════════════════════════════════════

  Future<double> getTotalPaymentsByClient(int clientId) async {
    final payments = await getPaymentsByClient(clientId);
    return payments.fold<double>(0, (sum, p) => sum + p.amount);
  }

  Future<double> getTotalPaymentsForPeriod(DateTime start, DateTime end) async {
    final payments = await getPaymentsByPeriod(start, end);
    return payments.fold<double>(0, (sum, p) => sum + p.amount);
  }

  Future<double> getTotalPaymentsByMethod(PaymentMethod method) async {
    final payments = await getPaymentsByMethod(method);
    return payments.fold<double>(0, (sum, p) => sum + p.amount);
  }

  Future<Map<PaymentMethod, double>> getPaymentsByMethodBreakdown() async {
    final Map<PaymentMethod, double> breakdown = {};
    for (final method in PaymentMethod.values) {
      breakdown[method] = await getTotalPaymentsByMethod(method);
    }
    return breakdown;
  }
}
