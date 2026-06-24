import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/common/models/client_payment_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

class ClientService {
  final Isar _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ═══════════════════════════════════════════════════════════════════
  // CREATE
  // ═══════════════════════════════════════════════════════════════════

  Future<int> createClient(ClientModel client) async {
    // 1️⃣ Transaction : on recupere l'ID genere
    final clientId = await _isar.writeTxn(() async {
      return await _isar.clientModels.put(client);
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.ClientModel,
        action: SyncAction.insert,
        recordId: clientId,
        data: client,
      );
    });

    return clientId;
  }

  // ═══════════════════════════════════════════════════════════════════
  // READ
  // ═══════════════════════════════════════════════════════════════════

  Future<List<ClientModel>> getAllClients() async {
    return await _isar.clientModels.where().findAll();
  }

  Future<ClientModel?> getClient(int id) async {
    return await _isar.clientModels.get(id);
  }

  Future<List<ClientModel>> getActiveClients() async {
    return await _isar.clientModels.filter().isActiveEqualTo(true).findAll();
  }

  Future<List<ClientModel>> searchClients(String query) async {
    final lowerQuery = query.toLowerCase();
    return await _isar.clientModels
        .filter()
        .nameContains(lowerQuery, caseSensitive: false)
        .or()
        .phoneContains(lowerQuery)
        .findAll();
  }

  Future<List<ClientModel>> getClientsWithDebt() async {
    return await _isar.clientModels.filter().totalDebtGreaterThan(0).findAll();
  }

  Future<List<ClientModel>> getClientsByType(ClientType type) async {
    return await _isar.clientModels.filter().typeEqualTo(type).findAll();
  }

  // ═══════════════════════════════════════════════════════════════════
  // UPDATE
  // ═══════════════════════════════════════════════════════════════════

  Future<void> updateClient(ClientModel client) async {
    // 1️⃣ Transaction : mise à jour simple
    await _isar.writeTxn(() async {
      await _isar.clientModels.put(client);
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.ClientModel,
        action: SyncAction.update,
        recordId: client.id,
        data: client,
      );
    });
  }

  Future<void> updateClientFinances(
    int clientId,
    double totalPurchases,
    double totalDebtAmount,
    double totalPaidToUs,
  ) async {
    // 1️⃣ Transaction : on retourne l'objet modifie pour logger apres
    final ClientModel? updatedClient = await _isar.writeTxn(() async {
      final client = await _isar.clientModels.get(clientId);
      if (client == null) return null;

      client.totalPurchases = totalPurchases;
      client.totalDebt = totalDebtAmount;
      client.totalPaid = totalPaidToUs;

      await _isar.clientModels.put(client);
      return client;
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    if (updatedClient != null) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.ClientModel,
          action: SyncAction.update,
          recordId: updatedClient.id,
          data: updatedClient,
        );
      });
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // DELETE (Soft delete)
  // ═══════════════════════════════════════════════════════════════════

  Future<void> deactivateClient(int id) async {
    // 1️⃣ Transaction : on retourne l'objet modifie pour logger apres
    final ClientModel? updatedClient = await _isar.writeTxn(() async {
      final client = await _isar.clientModels.get(id);
      if (client == null) return null;

      client.isActive = false;
      await _isar.clientModels.put(client);
      return client;
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    if (updatedClient != null) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.ClientModel,
          action: SyncAction.update,
          recordId: id,
          data: updatedClient,
        );
      });
    }
  }

  Future<void> activateClient(int id) async {
    // 1️⃣ Transaction : on retourne l'objet modifie pour logger apres
    final ClientModel? updatedClient = await _isar.writeTxn(() async {
      final client = await _isar.clientModels.get(id);
      if (client == null) return null;

      client.isActive = true;
      await _isar.clientModels.put(client);
      return client;
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    if (updatedClient != null) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.ClientModel,
          action: SyncAction.update,
          recordId: id,
          data: updatedClient,
        );
      });
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // DELETE (Hard delete)
  // ═══════════════════════════════════════════════════════════════════

  Future<void> deleteClient(int id) async {
    debugPrint('🗑️ [ClientService] Debut suppression client ID: $id');

    // ─────────────────────────────────────────────────────────────────
    // On collecte pendant la transaction toutes les donnees necessaires
    // au logging : IDs des dettes, IDs des paiements, et l'ID client.
    // ─────────────────────────────────────────────────────────────────
    ({List<int> debtIds, List<int> paymentIds}) deleted;

    deleted = await _isar.writeTxn(() async {
      // 1. Recuperer le client avant suppression
      final client = await _isar.clientModels.get(id);
      if (client == null) {
        debugPrint('⚠️ [ClientService] Client $id non trouve');
        throw Exception('Client non trouve');
      }

      // 2. Verifier qu'il n'a pas de dettes actives
      if (client.totalDebt > 0) {
        debugPrint('❌ [ClientService] Client a une dette de ${client.totalDebt}');
        throw Exception('Impossible de supprimer un client avec des dettes');
      }

      debugPrint('📋 [ClientService] Client trouve: ${client.name}');

      // 3. Supprimer toutes les dettes liees (même soldees)
      debugPrint('💰 [ClientService] Suppression des dettes du client...');
      final debts = await _isar.clientDebtModels.filter().clientIdEqualTo(id).findAll();

      final deletedDebtIds = <int>[];
      for (final debt in debts) {
        await _isar.clientDebtModels.delete(debt.id);
        deletedDebtIds.add(debt.id);
        debugPrint('  ✅ Dette supprimee: ${debt.id}');
      }
      debugPrint('💰 [ClientService] ${debts.length} dette(s) supprimee(s)');

      // 4. Supprimer tous les paiements lies
      debugPrint('💳 [ClientService] Suppression des paiements du client...');
      final payments = await _isar.clientPaymentModels.filter().clientIdEqualTo(id).findAll();

      final deletedPaymentIds = <int>[];
      for (final payment in payments) {
        await _isar.clientPaymentModels.delete(payment.id);
        deletedPaymentIds.add(payment.id);
        debugPrint('  ✅ Paiement supprime: ${payment.id}');
      }
      debugPrint('💳 [ClientService] ${payments.length} paiement(s) supprime(s)');

      // 5. Supprimer le client
      debugPrint('🗑️ [ClientService] Suppression du client...');
      await _isar.clientModels.delete(id);
      debugPrint('✅ [ClientService] Client supprime avec succes');

      // On retourne les IDs collectes pour le logging post-transaction
      return (debtIds: deletedDebtIds, paymentIds: deletedPaymentIds);
    });

    // 2️⃣ Logger TOUT apres la fermeture complete de la transaction
    Future.delayed(Duration.zero, () {
      // Logger la suppression de chaque dette
      for (final debtId in deleted.debtIds) {
        _syncTracking.logChange(
          table: SyncTable.ClientDebtModel,
          action: SyncAction.delete,
          recordId: debtId,
          data: debtId,
        );
      }

      // Logger la suppression de chaque paiement
      for (final paymentId in deleted.paymentIds) {
        _syncTracking.logChange(
          table: SyncTable.ClientPaymentModel,
          action: SyncAction.delete,
          recordId: paymentId,
          data: paymentId,
        );
      }

      // Logger la suppression du client
      _syncTracking.logChange(
        table: SyncTable.ClientModel,
        action: SyncAction.delete,
        recordId: id,
        data: id,
      );
    });
  }

  // ═══════════════════════════════════════════════════════════════════
  // STATISTICS
  // ═══════════════════════════════════════════════════════════════════

  Future<double> getTotalDebtAllClients() async {
    final clients = await getAllClients();
    return clients.fold<double>(0, (sum, c) => sum + c.totalDebt);
  }

  Future<int> getClientsWithDebtCount() async {
    return await _isar.clientModels.filter().totalDebtGreaterThan(0).count();
  }

  Future<int> getTotalClientsCount() async {
    return await _isar.clientModels.count();
  }

  Future<int> getActiveClientsCount() async {
    return await _isar.clientModels.filter().isActiveEqualTo(true).count();
  }
}
