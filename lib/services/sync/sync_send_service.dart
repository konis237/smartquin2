import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/common/models/cash_register_history_model.dart';
import 'package:flutter_application_1/common/models/cash_register_model.dart';
import 'package:flutter_application_1/common/models/client.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/common/models/client_payment_model.dart';
import 'package:flutter_application_1/common/models/commande.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/common/models/delivery_note_model.dart';
import 'package:flutter_application_1/common/models/expense_model.dart';
import 'package:flutter_application_1/common/models/fournisseur.dart';
import 'package:flutter_application_1/common/models/inventory_model.dart';
import 'package:flutter_application_1/common/models/invoice_item_model.dart';
import 'package:flutter_application_1/common/models/invoice_model.dart';
import 'package:flutter_application_1/common/models/orange_money_sale_model.dart';
import 'package:flutter_application_1/common/models/order_item_model.dart';
import 'package:flutter_application_1/common/models/partner_account_movement_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_item_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/models/print_settings_model.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/common/models/proforma_item_model.dart';
import 'package:flutter_application_1/common/models/proforma_model.dart';
import 'package:flutter_application_1/common/models/proforma_settings_model.dart';
import 'package:flutter_application_1/common/models/stock_movement_model.dart';
import 'package:flutter_application_1/common/models/supplier_debt_model.dart';
import 'package:flutter_application_1/common/models/supplier_invoice_model.dart';
import 'package:flutter_application_1/common/models/supplier_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_item_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_model.dart';
import 'package:flutter_application_1/common/models/supplier_payment_model.dart';
import 'package:flutter_application_1/common/models/transaction.dart';
import 'package:flutter_application_1/common/models/transport_model.dart';
import 'package:flutter_application_1/features/machine_setup/model/machine_config_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

// ═══════════════════════════════════════════════════════════════════
// HELPER : LOG CONSOLE FORMATe
// ═══════════════════════════════════════════════════════════════════

void _logSend(String msg) => debugPrint('📤 [SEND] $msg');
void _logRecv(String msg) => debugPrint('📥 [RECV] $msg');
void _logInfo(String msg) => debugPrint('ℹ️  [SYNC] $msg');
void _logOk(String msg) => debugPrint('✅ [SYNC] $msg');
void _logWarn(String msg) => debugPrint('⚠️  [SYNC] $msg');
void _logErr(String msg) => debugPrint('❌ [SYNC] $msg');

void _logTable(String title, Map<String, int> counts) {
  debugPrint('');
  debugPrint('┌─────────────────────────────────────────────────────────┐');
  debugPrint('│ $title');
  debugPrint('├───────────────────────────────────────┬────────────────┤');
  for (final e in counts.entries) {
    final name = e.key.padRight(38);
    final count = e.value.toString().padLeft(13);
    debugPrint('│ $name │ $count │');
  }
  debugPrint('└───────────────────────────────────────┴────────────────┘');
  debugPrint('');
}

void _logDiffTable(
  String title,
  Map<String, int> local,
  Map<String, int> remote,
) {
  debugPrint('');
  debugPrint('┌──────────────────────────────────────────────────────────────────┐');
  debugPrint('│ $title');
  debugPrint('├──────────────────────────────────────┬────────┬────────┬─────────┤');
  debugPrint('│ Table                                │  Local │ Distant│   Diff  │');
  debugPrint('├──────────────────────────────────────┼────────┼────────┼─────────┤');

  final allKeys = {...local.keys, ...remote.keys};
  for (final key in allKeys) {
    final l = local[key] ?? 0;
    final r = remote[key] ?? 0;
    final diff = r - l;
    final name = key.padRight(37);
    final lStr = l.toString().padLeft(7);
    final rStr = r.toString().padLeft(7);
    final dStr = (diff > 0 ? '+$diff' : diff.toString()).padLeft(8);
    final status = diff == 0 ? '✓' : (diff > 0 ? '↓' : '↑');
    debugPrint('│ $name │$lStr │$rStr │$dStr $status│');
  }
  debugPrint('└──────────────────────────────────────┴────────┴────────┴─────────┘');
  debugPrint('');
}

// ═══════════════════════════════════════════════════════════════════
// SERVICE PRINCIPAL
// ═══════════════════════════════════════════════════════════════════

class SyncSendService {
  final SyncTrackingService _syncTracking = SyncTrackingService();
  final Isar _isar = IsarService.instance;

  // ───────────────────────────────────────────────────────────────
  // ENVOI DES MODIFICATIONS PENDANTES (toutes tables) - AVEC BATCHING
  // ───────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> sendPendingChanges(Socket socket) async {
    try {
      // ✅ Compter d'abord pour savoir si on a besoin de batching
      final totalPending = await _syncTracking.getPendingCount();

      if (totalPending == 0) {
        _logInfo('Aucune modification en attente');
        return {'success': true, 'message': 'Aucune modification', 'count': 0};
      }

      _logSend('Envoi de $totalPending modifications en attente');

      // ✅ BATCHING : traiter par lots de 100
      const int batchSize = 1;
      int offset = 0;
      int totalSent = 0;
      final allByTable = <String, int>{};

      while (offset < totalPending) {
        // ✅ Recuperer un batch
        final batchLogs = await _syncTracking.getPendingChangesBatch(
          limit: batchSize,
          offset: offset,
        );

        if (batchLogs.isEmpty) break;

        // Resume du batch
        final batchByTable = <String, int>{};
        for (final log in batchLogs) {
          batchByTable[log.table.name] = (batchByTable[log.table.name] ?? 0) + 1;
          allByTable[log.table.name] = (allByTable[log.table.name] ?? 0) + 1;
        }

        _logInfo('Batch ${(offset ~/ batchSize) + 1}: ${batchLogs.length} modifications');

        final deviceId = await _syncTracking.getDeviceId();

        final payload = {
          'type': 'sync_changes',
          'device_id': deviceId,
          'timestamp': DateTime.now().toIso8601String(),
          'batch_number': (offset ~/ batchSize) + 1,
          'batch_size': batchLogs.length,
          'total_changes': totalPending,
          'changes': batchLogs
              .map((log) => {
                    'id': log.id,
                    'table': log.table.name,
                    'action': log.action.name,
                    'recordId': log.recordId,
                    'jsonData': log.jsonData,
                    'timestamp': log.timestamp.toIso8601String(),
                    'deviceId': log.deviceId,
                  })
              .toList(),
        };

        // ✅ Envoyer le batch
        socket.write('${jsonEncode(payload)}\n');

        // ✅ Marquer comme envoye
        final logIds = batchLogs.map((log) => log.id).toList();
        await _syncTracking.markAsSynced(logIds, deleteAfterSync: true);

        totalSent += batchLogs.length;
        offset += batchSize;

        // ✅ Petite pause entre les batchs pour ne pas saturer le reseau
        if (offset < totalPending) {
          await Future.delayed(const Duration(milliseconds: 100));
        }
      }

      _logOk('$totalSent modifications envoyees en ${(totalSent / batchSize).ceil()} batch(s)');
      _logTable('MODIFICATIONS ENVOYeES PAR TABLE', allByTable);

      return {'success': true, 'message': 'Envoye', 'count': totalSent};
    } catch (e) {
      _logErr('sendPendingChanges: $e');
      return {'success': false, 'message': 'Erreur: $e', 'count': 0};
    }
  }

  // ───────────────────────────────────────────────────────────────
  // ENVOI DES MODIFICATIONS PENDANTES (tables specifiques)
  // ───────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> sendPendingChangesForTables(
    Socket socket,
    List<String> tableNames,
  ) async {
    try {
      final allPending = await _syncTracking.getPendingChanges();
      final pendingLogs = allPending.where((log) => tableNames.contains(log.table.name)).toList();

      if (pendingLogs.isEmpty) {
        _logInfo('Aucune modification en attente pour [${tableNames.join(', ')}]');
        return {'success': true, 'message': 'Aucune modification', 'count': 0};
      }

      final byTable = <String, int>{};
      for (final log in pendingLogs) {
        byTable[log.table.name] = (byTable[log.table.name] ?? 0) + 1;
      }

      _logSend('Envoi de ${pendingLogs.length} modifications pour tables specifiques');
      _logTable('MODIFICATIONS ENVOYeES (TABLES FILTReES)', byTable);

      final deviceId = await _syncTracking.getDeviceId();

      final payload = {
        'type': 'sync_changes',
        'device_id': deviceId,
        'timestamp': DateTime.now().toIso8601String(),
        'total_changes': pendingLogs.length,
        'changes': pendingLogs
            .map((log) => {
                  'id': log.id,
                  'table': log.table.name,
                  'action': log.action.name,
                  'recordId': log.recordId,
                  'jsonData': log.jsonData,
                  'timestamp': log.timestamp.toIso8601String(),
                  'deviceId': log.deviceId,
                })
            .toList(),
      };

      socket.write('${jsonEncode(payload)}\n');
      _logOk('${pendingLogs.length} modifications envoyees');

      final logIds = pendingLogs.map((log) => log.id).toList();
      await _syncTracking.markAsSynced(logIds, deleteAfterSync: true);

      return {'success': true, 'message': 'Envoye', 'count': pendingLogs.length};
    } catch (e) {
      _logErr('sendPendingChangesForTables: $e');
      return {'success': false, 'message': 'Erreur: $e', 'count': 0};
    }
  }

  // ───────────────────────────────────────────────────────────────
  // RePONSE AU COMPTAGE DES TABLES
  // ───────────────────────────────────────────────────────────────

  Future<void> sendTableCounts(Socket socket) async {
    try {
      final counts = await _buildTableCounts();
      _logSend('Envoi des comptages de tables (${counts.length} tables)');
      _logTable('COMPTAGES LOCAUX ENVOYeS', counts);

      final deviceId = await _syncTracking.getDeviceId();
      final payload = {
        'type': 'table_counts_response',
        'device_id': deviceId,
        'timestamp': DateTime.now().toIso8601String(),
        'counts': counts,
      };

      socket.write('${jsonEncode(payload)}\n');
      _logOk('Comptages envoyes avec succes');
    } catch (e) {
      _logErr('sendTableCounts: $e');
    }
  }

  // ───────────────────────────────────────────────────────────────
  // ReCEPTION D'UNE DEMANDE DE PULL (request_missing_records)
  // → Le distant nous demande de lui envoyer des enregistrements
  //   qu'il n'a pas encore.
  // ───────────────────────────────────────────────────────────────

  Future<void> handleRequestMissingRecords(
    Socket socket,
    Map<String, dynamic> payload,
  ) async {
    try {
      final tableName = payload['table'] as String;
      final theirCount = payload['their_count'] as int? ?? 0;
      final ourCount = await _getTableCount(tableName);

      _logRecv('Demande PULL reçue pour $tableName'
          ' (leur count=$theirCount, notre count=$ourCount)');

      if (ourCount <= theirCount) {
        _logInfo('$tableName : rien à envoyer (nous=$ourCount ≤ eux=$theirCount)');
        _sendNothingToSend(socket, tableName);
        return;
      }

      final toSend = ourCount - theirCount;
      _logSend('$tableName : envoi de $toSend enregistrement(s) manquant(s)');
      await sendMissingRecords(socket, tableName, toSend);
    } catch (e) {
      _logErr('handleRequestMissingRecords: $e');
    }
  }

  void _sendNothingToSend(Socket socket, String tableName) {
    final payload = {
      'type': 'missing_records',
      'table': tableName,
      'records': <dynamic>[],
      'timestamp': DateTime.now().toIso8601String(),
    };
    socket.write('${jsonEncode(payload)}\n');
  }

  // ───────────────────────────────────────────────────────────────
  // COMPARAISON AUTOMATIQUE + PUSH DES ENREGISTREMENTS MANQUANTS
  // ───────────────────────────────────────────────────────────────

  Future<void> sendChangesAfterComparison(
    Socket socket,
    Map<String, int> theirCounts,
  ) async {
    try {
      final ourCounts = await _buildTableCounts();
      _logInfo('Comparaison automatique declenchee');
      _logDiffTable('COMPARAISON LOCALE ↔ DISTANTE', ourCounts, theirCounts);

      int tablesPushed = 0;
      int tablesEqual = 0;
      int tablesPullNeeded = 0;

      for (final entry in theirCounts.entries) {
        final tableName = entry.key;
        final theirCount = entry.value;
        final ourCount = ourCounts[tableName] ?? 0;

        if (ourCount > theirCount) {
          final toSend = ourCount - theirCount;
          _logSend('$tableName : nous avons $toSend enregistrement(s) de plus → PUSH');
          await sendMissingRecords(socket, tableName, toSend);
          tablesPushed++;
        } else if (ourCount < theirCount) {
          final missing = theirCount - ourCount;
          _logWarn('$tableName : le distant a $missing enregistrement(s) de plus → PULL REQUEST');
          // Demander au distant de nous envoyer ce qu'il a en plus
          _requestMissingRecordsFromRemote(socket, tableName, ourCount);
          tablesPullNeeded++;
        } else {
          _logInfo('$tableName : synchronise ✓');
          tablesEqual++;
        }
      }

      debugPrint('');
      debugPrint('══════════════════════════════════════════════════');
      _logOk('Comparaison terminee :');
      _logOk('  ✅ Tables synchronisees : $tablesEqual');
      _logOk('  ↑  Tables pushees      : $tablesPushed');
      _logOk('  ↓  Tables pull needed  : $tablesPullNeeded');
      debugPrint('══════════════════════════════════════════════════');
      debugPrint('');
    } catch (e) {
      _logErr('sendChangesAfterComparison: $e');
    }
  }

  // ───────────────────────────────────────────────────────────────
  // DEMANDE DE PULL : envoie un message au distant pour qu'il
  // nous fasse parvenir les enregistrements qui nous manquent.
  // ───────────────────────────────────────────────────────────────

  void _requestMissingRecordsFromRemote(
    Socket socket,
    String tableName,
    int ourCount,
  ) {
    final payload = {
      'type': 'request_missing_records',
      'table': tableName,
      'their_count': ourCount, // on envoie notre count pour que le distant
      // sache combien il doit nous envoyer
      'timestamp': DateTime.now().toIso8601String(),
    };
    socket.write('${jsonEncode(payload)}\n');
    _logSend('Demande PULL envoyee → $tableName (notre count=$ourCount)');
  }

  // Methode publique pour declencher le pull depuis NetworkService
  Future<void> requestPullForTables(
    Socket socket,
    List<String> tableNames,
  ) async {
    _logInfo('Demande de PULL pour ${tableNames.length} table(s)');
    for (final tableName in tableNames) {
      final ourCount = await _getTableCount(tableName);
      _requestMissingRecordsFromRemote(socket, tableName, ourCount);
    }
  }

  // ───────────────────────────────────────────────────────────────
  // ENVOI DE TOUS LES ENREGISTREMENTS D'UNE TABLE
  // ───────────────────────────────────────────────────────────────

  Future<void> sendAllRecordsForTable(Socket socket, String tableName) async {
    try {
      final totalCount = await _getTableCount(tableName);
      if (totalCount == 0) {
        _logWarn('$tableName vide, rien à envoyer');
        return;
      }
      _logSend('Envoi de TOUS les $totalCount enregistrements de $tableName');
      await sendMissingRecords(socket, tableName, totalCount);
    } catch (e) {
      _logErr('sendAllRecordsForTable ($tableName): $e');
    }
  }

// Ajoute cet helper
  String _safeJsonEncode(Map<String, dynamic> payload) {
    try {
      final encoded = jsonEncode(payload);
      // Vérifier que le résultat est du UTF-8 valide
      utf8.decode(utf8.encode(encoded));
      return encoded;
    } catch (e) {
      _logErr('Encodage JSON échoué, nettoyage: $e');
      // Nettoyer récursivement toutes les strings
      final clean = _sanitizeMap(payload);
      return jsonEncode(clean);
    }
  }

  Map<String, dynamic> _sanitizeMap(Map<String, dynamic> map) {
    return map.map((k, v) {
      if (v == null) return MapEntry(k, v);
      if (v is String) return MapEntry(k, _sanitizeString(v));
      if (v is Map<String, dynamic>) return MapEntry(k, _sanitizeMap(v));
      if (v is List)
        return MapEntry(
            k,
            v.map((e) {
              if (e is String) return _sanitizeString(e);
              if (e is Map<String, dynamic>) return _sanitizeMap(e);
              return e;
            }).toList());
      return MapEntry(k, v);
    });
  }

  String _sanitizeString(String s) {
    try {
      // Tester si encodable proprement
      utf8.decode(utf8.encode(s));
      return s;
    } catch (_) {
      // Forcer en ASCII pur
      return s.runes.where((r) => r < 128).map((r) => String.fromCharCode(r)).join();
    }
  }

  Future<void> sendRecordWithAck(Socket socket, String tableName, Map<String, dynamic> record,
      {Duration timeout = const Duration(seconds: 5)}) async {
    final id = record['id'];
    final payload = {
      'type': 'record_sync',
      'table': tableName,
      'record': record,
      'id': id,
      'timestamp': DateTime.now().toIso8601String(),
    };

    socket.write('${_safeJsonEncode(payload)}\n');
    _logSend('→ $tableName ID=$id envoyé, attente ACK...');
  }

  Future<Map<String, dynamic>> sendTableRecordsWithAck(
    Socket socket,
    String tableName,
    Completer<String> Function(String tableId) ackCompleterFactory, {
    int theirCount = 0, // ← nombre d'enregistrements que le distant a déjà
  }) async {
    // Récupérer TOUS les IDs locaux
    final allIds = await _getTableIds(tableName);

    // Trier par ID croissant
    allIds.sort();

    // Le distant a déjà les theirCount premiers (par ID)
    // On envoie uniquement les manquants
    final idsToSend =
        theirCount > 0 && theirCount < allIds.length ? allIds.skip(theirCount).toList() : allIds;

    if (idsToSend.isEmpty) {
      _logInfo('$tableName : rien à envoyer (distant à jour)');
      return {
        'table': tableName,
        'total': 0,
        'sent': 0,
        'ackOk': 0,
        'errors': 0,
        'failedIds': [],
      };
    }

    int sent = 0;
    int ackOk = 0;
    int errors = 0;
    final List<int> failedIds = [];

    _logSend('━━━━ $tableName : ${idsToSend.length} enregistrement(s) à envoyer ━━━━');

    for (final id in idsToSend) {
      try {
        // Récupérer l'enregistrement par ID
        final record = await _getRecordById(tableName, id);
        if (record == null) {
          _logWarn('$tableName ID=$id introuvable, ignoré');
          continue;
        }

        final ackKey = '${tableName}_$id';
        final completer = ackCompleterFactory(ackKey);

        final payload = {
          'type': 'record_sync',
          'table': tableName,
          'record': record,
          'id': id,
          'timestamp': DateTime.now().toIso8601String(),
        };
        socket.write('${_safeJsonEncode(payload)}\n');
        sent++;

        final ack = await completer.future.timeout(
          const Duration(seconds: 5),
          onTimeout: () => 'timeout',
        );

        if (ack == 'ok') {
          ackOk++;
          _logOk('✅ $tableName ID=$id ($ackOk/${idsToSend.length})');
        } else if (ack == 'timeout') {
          errors++;
          failedIds.add(id);
          _logWarn('⏱️ $tableName ID=$id timeout');
        } else {
          errors++;
          failedIds.add(id);
          _logErr('❌ $tableName ID=$id erreur: $ack');
        }
      } catch (e) {
        errors++;
        failedIds.add(id);
        _logErr('❌ $tableName ID=$id exception: $e');
      }
    }

    _logOk('$tableName terminé: $ackOk OK, $errors erreurs sur ${idsToSend.length}');

    return {
      'table': tableName,
      'total': idsToSend.length,
      'sent': sent,
      'ackOk': ackOk,
      'errors': errors,
      'failedIds': failedIds,
    };
  }

  Future<List<int>> _getTableIds(String tableName) async {
    switch (tableName) {
      case 'PartnerModel':
        return _isar.partnerModels.where().idProperty().findAll();
      case 'PartnerCreditSaleModel':
        return _isar.partnerCreditSaleModels.where().idProperty().findAll();
      case 'PartnerCreditSaleItemModel':
        return _isar.partnerCreditSaleItemModels.where().idProperty().findAll();
      case 'PartnerPaymentModel':
        return _isar.partnerPaymentModels.where().idProperty().findAll();
      case 'PartnerAccountMovementModel':
        return _isar.partnerAccountMovementModels.where().idProperty().findAll();
      case 'ProductModel':
        return _isar.productModels.where().idProperty().findAll();
      case 'InvoiceModel':
        return _isar.invoiceModels.where().idProperty().findAll();
      case 'InvoiceItemModel':
        return _isar.invoiceItemModels.where().idProperty().findAll();
      case 'StockMovementModel':
        return _isar.stockMovementModels.where().idProperty().findAll();
      case 'ExpenseModel':
        return _isar.expenseModels.where().idProperty().findAll();
      case 'TransactionModel':
        return _isar.transactions.where().idProperty().findAll();
      case 'CommandeModel':
        return _isar.commandes.where().idProperty().findAll();
      case 'ClientModel':
        return _isar.clientModels.where().idProperty().findAll();
      case 'SupplierModel':
        return _isar.supplierModels.where().idProperty().findAll();
      case 'CashRegisterModel':
        return _isar.cashRegisterModels.where().idProperty().findAll();
      case 'CashRegisterHistoryModel':
        return _isar.cashRegisterHistoryModels.where().idProperty().findAll();
      case 'ProformaModel':
        return _isar.proformaModels.where().idProperty().findAll();
      case 'ProformaItemModel':
        return _isar.proformaItemModels.where().idProperty().findAll();
      case 'ClientDebtModel':
        return _isar.clientDebtModels.where().idProperty().findAll();
      case 'ClientPaymentModel':
        return _isar.clientPaymentModels.where().idProperty().findAll();
      case 'SupplierDebtModel':
        return _isar.supplierDebtModels.where().idProperty().findAll();
      case 'SupplierInvoiceModel':
        return _isar.supplierInvoiceModels.where().idProperty().findAll();
      case 'SupplierOrderModel':
        return _isar.supplierOrderModels.where().idProperty().findAll();
      case 'SupplierOrderItemModel':
        return _isar.supplierOrderItemModels.where().idProperty().findAll();
      case 'SupplierPaymentModel':
        return _isar.supplierPaymentModels.where().idProperty().findAll();
      case 'OrderItemModel':
        return _isar.orderItemModels.where().idProperty().findAll();
      case 'InventoryModel':
        return _isar.inventoryModels.where().idProperty().findAll();
      case 'TransportModel':
        return _isar.transportModels.where().idProperty().findAll();
      case 'DeliveryNoteModel':
        return _isar.deliveryNoteModels.where().idProperty().findAll();
      case 'MachineConfigModel':
        return _isar.machineConfigModels.where().idProperty().findAll();
      case 'OrangeMoneyInvoiceModel':
        return _isar.orangeMoneyInvoiceModels.where().idProperty().findAll();
      case 'PrintSettingsModel':
        return _isar.printSettingsModels.where().idProperty().findAll();
      case 'ProformaSettingsModel':
        return _isar.proformaSettingsModels.where().idProperty().findAll();
      case 'CompanyModel':
        return _isar.companyModels.where().idProperty().findAll();
      case 'Client':
        return _isar.clients.where().idProperty().findAll();
      case 'Fournisseur':
        return _isar.fournisseurs.where().idProperty().findAll();
      default:
        return [];
    }
  }

  Future<Map<String, dynamic>?> _getRecordById(String tableName, int id) async {
    try {
      dynamic obj;
      switch (tableName) {
        case 'PartnerModel':
          obj = await _isar.partnerModels.get(id);
          break;
        case 'PartnerCreditSaleModel':
          obj = await _isar.partnerCreditSaleModels.get(id);
          break;
        case 'PartnerCreditSaleItemModel':
          obj = await _isar.partnerCreditSaleItemModels.get(id);
          break;
        case 'PartnerPaymentModel':
          obj = await _isar.partnerPaymentModels.get(id);
          break;
        case 'PartnerAccountMovementModel':
          obj = await _isar.partnerAccountMovementModels.get(id);
          break;
        case 'ProductModel':
          obj = await _isar.productModels.get(id);
          break;
        case 'InvoiceModel':
          obj = await _isar.invoiceModels.get(id);
          break;
        case 'InvoiceItemModel':
          obj = await _isar.invoiceItemModels.get(id);
          break;
        case 'StockMovementModel':
          obj = await _isar.stockMovementModels.get(id);
          break;
        case 'ExpenseModel':
          obj = await _isar.expenseModels.get(id);
          break;
        case 'TransactionModel':
          obj = await _isar.transactions.get(id);
          break;
        case 'CommandeModel':
          obj = await _isar.commandes.get(id);
          break;
        case 'ClientModel':
          obj = await _isar.clientModels.get(id);
          break;
        case 'SupplierModel':
          obj = await _isar.supplierModels.get(id);
          break;
        case 'CashRegisterModel':
          obj = await _isar.cashRegisterModels.get(id);
          break;
        case 'CashRegisterHistoryModel':
          obj = await _isar.cashRegisterHistoryModels.get(id);
          break;
        case 'ProformaModel':
          obj = await _isar.proformaModels.get(id);
          break;
        case 'ProformaItemModel':
          obj = await _isar.proformaItemModels.get(id);
          break;
        case 'ClientDebtModel':
          obj = await _isar.clientDebtModels.get(id);
          break;
        case 'ClientPaymentModel':
          obj = await _isar.clientPaymentModels.get(id);
          break;
        case 'SupplierDebtModel':
          obj = await _isar.supplierDebtModels.get(id);
          break;
        case 'SupplierInvoiceModel':
          obj = await _isar.supplierInvoiceModels.get(id);
          break;
        case 'SupplierOrderModel':
          obj = await _isar.supplierOrderModels.get(id);
          break;
        case 'SupplierOrderItemModel':
          obj = await _isar.supplierOrderItemModels.get(id);
          break;
        case 'SupplierPaymentModel':
          obj = await _isar.supplierPaymentModels.get(id);
          break;
        case 'OrderItemModel':
          obj = await _isar.orderItemModels.get(id);
          break;
        case 'InventoryModel':
          obj = await _isar.inventoryModels.get(id);
          break;
        case 'TransportModel':
          obj = await _isar.transportModels.get(id);
          break;
        case 'DeliveryNoteModel':
          obj = await _isar.deliveryNoteModels.get(id);
          break;
        case 'MachineConfigModel':
          obj = await _isar.machineConfigModels.get(id);
          break;
        case 'OrangeMoneyInvoiceModel':
          obj = await _isar.orangeMoneyInvoiceModels.get(id);
          break;
        case 'PrintSettingsModel':
          obj = await _isar.printSettingsModels.get(id);
          break;
        case 'ProformaSettingsModel':
          obj = await _isar.proformaSettingsModels.get(id);
          break;
        case 'CompanyModel':
          obj = await _isar.companyModels.get(id);
          break;
        case 'Client':
          obj = await _isar.clients.get(id);
          break;
        case 'Fournisseur':
          obj = await _isar.fournisseurs.get(id);
          break;
        default:
          return null;
      }
      if (obj == null) return null;
      return obj.toJson() as Map<String, dynamic>;
    } catch (e) {
      _logErr('_getRecordById($tableName, $id): $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> _getAllRecordsForTable(String tableName) async {
    final items = await _getLastRecords(tableName, 99999);
    return items;
  }
  // ───────────────────────────────────────────────────────────────
  // ENVOI D'UN LOT D'ENREGISTREMENTS MANQUANTS
  // ───────────────────────────────────────────────────────────────

  Future<void> sendMissingRecords(
    Socket socket,
    String tableName,
    int limit,
  ) async {
    try {
      if (tableName == 'UserModel') {
        // Soit tu l'ignores
        _logWarn('Table $tableName : envoi ignore pour des raisons de securite');
        _sendNothingToSend(socket, tableName);
        return;
      }
      if (tableName == 'CompanyModel') {
        _logWarn('Table $tableName : envoi ignore pour des raisons de securite');
        _sendNothingToSend(socket, tableName);
        return;

        // Soit tu l'implementes
      }
      final records = await _getLastRecords(tableName, limit);

      if (records.isEmpty) {
        _logWarn('Aucun enregistrement trouve pour $tableName');
        return;
      }

      final deviceId = await _syncTracking.getDeviceId();

      // Log detaille des donnees envoyees
      _logSend('━━━━ PUSH $tableName (${records.length} enregistrements) ━━━━');
      for (int i = 0; i < records.length; i++) {
        final r = records[i];
        final id = r['id'] ?? r['isarId'] ?? '?';
        // On affiche les champs principaux (pas toute la donnee pour eviter le flood)
        final preview = _buildPreview(tableName, r);
        debugPrint('  [$i] ID=$id $preview');
      }
      debugPrint('  ─────────────────────────────────────────────────');

      final payload = {
        'type': 'missing_records',
        'device_id': deviceId,
        'timestamp': DateTime.now().toIso8601String(),
        'table': tableName,
        'records': records,
      };

      socket.write('${jsonEncode(payload)}\n');
      _logOk('$tableName : ${records.length} enregistrements envoyes');
    } catch (e) {
      _logErr('sendMissingRecords ($tableName): $e');
    }
  }

  // ───────────────────────────────────────────────────────────────
  // HELPER : aperçu lisible d'un enregistrement selon la table
  // ───────────────────────────────────────────────────────────────

  String _buildPreview(String tableName, Map<String, dynamic> data) {
    switch (tableName) {
      case 'PartnerModel':
        return 'nom=${data['nom']} tel=${data['telephone']}';
      case 'PartnerCreditSaleModel':
        return 'partnerId=${data['partnerId']} total=${data['montantTotal']}';
      case 'PartnerPaymentModel':
        return 'partnerId=${data['partnerId']} montant=${data['montant']}';
      case 'PartnerAccountMovementModel':
        return 'partnerId=${data['partnerId']} type=${data['type']}';
      case 'PartnerCreditSaleItemModel':
        return 'saleId=${data['creditSaleId']} qte=${data['quantite']}';
      case 'ProductModel':
        return 'nom=${data['nom']} prix=${data['prixVente']}';
      case 'ClientModel':
        return 'nom=${data['nom']} tel=${data['telephone']}';
      case 'InvoiceModel':
        return 'numero=${data['numero']} total=${data['montantTotal']}';
      case 'StockMovementModel':
        return 'produitId=${data['produitId']} qte=${data['quantite']}';
      case 'ExpenseModel':
        return 'libelle=${data['libelle']} montant=${data['montant']}';
      case 'TransactionModel':
        return 'type=${data['type']} montant=${data['montant']}';
      case 'CommandeModel':
        return 'numero=${data['numero']} statut=${data['statut']}';
      case 'UserModel':
        return 'nom=${data['nom']} role=${data['role']}';
      case 'CompanyModel':
        return 'nom=${data['nom']}';
      case 'SupplierModel':
        return 'nom=${data['nom']}';
      case 'DeliveryNoteModel':
        return 'numero=${data['numero']}';
      default:
        // Preview generique : on affiche les 2 premiers champs non-nuls
        final preview = data.entries
            .where((e) => e.value != null && e.key != 'id')
            .take(2)
            .map((e) => '${e.key}=${e.value}')
            .join(' ');
        return preview.isEmpty ? '(pas de preview)' : preview;
    }
  }

  Future<Map<String, int>> buildTableCountsPublic() => _buildTableCounts();
  // ═══════════════════════════════════════════════════════════════
  // HELPER : CONSTRUCTION DES COMPTAGES LOCAUX
  // ═══════════════════════════════════════════════════════════════

  Future<Map<String, int>> _buildTableCounts() async {
    return {
      'PrintSettingsModel': await _isar.printSettingsModels.count(),
      'CashRegisterHistoryModel': await _isar.cashRegisterHistoryModels.count(),
      'ProformaModel': await _isar.proformaModels.count(),
      'ProformaItemModel': await _isar.proformaItemModels.count(),
      'ProformaSettingsModel': await _isar.proformaSettingsModels.count(),
      'OrangeMoneyInvoiceModel': await _isar.orangeMoneyInvoiceModels.count(),
      'TransactionModel': await _isar.transactions.count(),
      'CommandeModel': await _isar.commandes.count(),
      'ClientModel': await _isar.clientModels.count(),
      'SupplierModel': await _isar.supplierModels.count(),
      'ProductModel': await _isar.productModels.count(),
      'InvoiceModel': await _isar.invoiceModels.count(),
      'InvoiceItemModel': await _isar.invoiceItemModels.count(),
      'StockMovementModel': await _isar.stockMovementModels.count(),
      'ExpenseModel': await _isar.expenseModels.count(),
      'CashRegisterModel': await _isar.cashRegisterModels.count(),
      'MachineConfigModel': await _isar.machineConfigModels.count(),
      'InventoryModel': await _isar.inventoryModels.count(),
      'PartnerCreditSaleItemModel': await _isar.partnerCreditSaleItemModels.count(),
      'PartnerCreditSaleModel': await _isar.partnerCreditSaleModels.count(),
      'PartnerAccountMovementModel': await _isar.partnerAccountMovementModels.count(),
      'PartnerPaymentModel': await _isar.partnerPaymentModels.count(),
      'PartnerModel': await _isar.partnerModels.count(),
      'OrderItemModel': await _isar.orderItemModels.count(),
      'ClientDebtModel': await _isar.clientDebtModels.count(),
      'ClientPaymentModel': await _isar.clientPaymentModels.count(),
      'SupplierDebtModel': await _isar.supplierDebtModels.count(),
      'SupplierInvoiceModel': await _isar.supplierInvoiceModels.count(),
      'SupplierOrderItemModel': await _isar.supplierOrderItemModels.count(),
      'SupplierOrderModel': await _isar.supplierOrderModels.count(),
      'SupplierPaymentModel': await _isar.supplierPaymentModels.count(),
      'TransportModel': await _isar.transportModels.count(),
      'DeliveryNoteModel': await _isar.deliveryNoteModels.count(),
      'CompanyModel': await _isar.companyModels.count(),
      'Client': await _isar.clients.count(),
      'Fournisseur': await _isar.fournisseurs.count(),
    };
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPER : COMPTAGE PAR TABLE
  // ═══════════════════════════════════════════════════════════════

  Future<int> _getTableCount(String tableName) async {
    switch (tableName) {
      case 'TransactionModel':
        return _isar.transactions.count();
      case 'OrangeMoneyInvoiceModel':
        return _isar.orangeMoneyInvoiceModels.count();
      case 'CommandeModel':
        return _isar.commandes.count();
      case 'ClientModel':
        return _isar.clientModels.count();
      case 'SupplierModel':
        return _isar.supplierModels.count();
      case 'ProductModel':
        return _isar.productModels.count();
      case 'InvoiceModel':
        return _isar.invoiceModels.count();
      case 'InvoiceItemModel':
        return _isar.invoiceItemModels.count();
      case 'StockMovementModel':
        return _isar.stockMovementModels.count();
      case 'ExpenseModel':
        return _isar.expenseModels.count();
      case 'CashRegisterModel':
        return _isar.cashRegisterModels.count();
      case 'MachineConfigModel':
        return _isar.machineConfigModels.count();
      case 'InventoryModel':
        return _isar.inventoryModels.count();
      case 'PartnerCreditSaleItemModel':
        return _isar.partnerCreditSaleItemModels.count();
      case 'PartnerCreditSaleModel':
        return _isar.partnerCreditSaleModels.count();
      case 'PartnerAccountMovementModel':
        return _isar.partnerAccountMovementModels.count();
      case 'PartnerPaymentModel':
        return _isar.partnerPaymentModels.count();
      case 'PartnerModel':
        return _isar.partnerModels.count();
      case 'OrderItemModel':
        return _isar.orderItemModels.count();
      case 'ClientDebtModel':
        return _isar.clientDebtModels.count();
      case 'ClientPaymentModel':
        return _isar.clientPaymentModels.count();
      case 'SupplierDebtModel':
        return _isar.supplierDebtModels.count();
      case 'SupplierInvoiceModel':
        return _isar.supplierInvoiceModels.count();
      case 'SupplierOrderItemModel':
        return _isar.supplierOrderItemModels.count();
      case 'SupplierOrderModel':
        return _isar.supplierOrderModels.count();
      case 'SupplierPaymentModel':
        return _isar.supplierPaymentModels.count();
      case 'TransportModel':
        return _isar.transportModels.count();
      case 'DeliveryNoteModel':
        return _isar.deliveryNoteModels.count();
      case 'CompanyModel':
        return _isar.companyModels.count();
      case 'Client':
        return _isar.clients.count();
      case 'Fournisseur':
        return _isar.fournisseurs.count();
      default:
        _logWarn('Table inconnue pour comptage: $tableName');
        return 0;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPER : ReCUPeRATION DES N DERNIERS ENREGISTREMENTS
  // ═══════════════════════════════════════════════════════════════

  // ═══════════════════════════════════════════════════════════════
  // HELPER : ReCUPeRATION DES N DERNIERS ENREGISTREMENTS (Version Robuste)
  // ═══════════════════════════════════════════════════════════════
  // ═══════════════════════════════════════════════════════════════
  // HELPER : ReCUPeRATION DES N DERNIERS ENREGISTREMENTS
  // ═══════════════════════════════════════════════════════════════

  // ═══════════════════════════════════════════════════════════════
  // HELPER : ReCUPeRATION DES N DERNIERS ENREGISTREMENTS
  // ═══════════════════════════════════════════════════════════════

  Future<List<Map<String, dynamic>>> _getLastRecords(
    String tableName,
    int limit,
  ) async {
    if (limit <= 0) return [];
    final int fetchLimit = (limit * 1.5).ceil().clamp(50, 100000);

    try {
      switch (tableName) {
        case 'CashRegisterHistoryModel':
          final items = await _isar.cashRegisterHistoryModels.where().limit(fetchLimit).findAll();
          return _sortAndMap(items);

        case 'PrintSettingsModel':
          final items = await _isar.printSettingsModels.where().limit(fetchLimit).findAll();
          return _sortAndMap(items);

        case 'ProformaModel':
          final items = await _isar.proformaModels.where().limit(fetchLimit).findAll();
          return _sortAndMap(items);

        case 'ProformaItemModel':
          final items = await _isar.proformaItemModels.where().limit(fetchLimit).findAll();
          return _sortAndMap(items);

        case 'ProformaSettingsModel':
          final items = await _isar.proformaSettingsModels.where().limit(fetchLimit).findAll();
          return _sortAndMap(items);
        case 'TransactionModel':
          return _sortAndMap(await _isar.transactions.where().limit(fetchLimit).findAll());
        case 'OrangeMoneyInvoiceModel':
          return _sortAndMap(
              await _isar.orangeMoneyInvoiceModels.where().limit(fetchLimit).findAll());

        case 'CommandeModel':
          return _sortAndMap(await _isar.commandes.where().limit(fetchLimit).findAll());

        case 'ClientModel':
          return _sortAndMap(await _isar.clientModels.where().limit(fetchLimit).findAll());

        case 'SupplierModel':
          return _sortAndMap(await _isar.supplierModels.where().limit(fetchLimit).findAll());

        case 'ProductModel':
          return _sortAndMap(await _isar.productModels.where().limit(fetchLimit).findAll());

        case 'InvoiceModel':
          return _sortAndMap(await _isar.invoiceModels.where().limit(fetchLimit).findAll());

        case 'InvoiceItemModel':
          return _sortAndMap(await _isar.invoiceItemModels.where().limit(fetchLimit).findAll());

        case 'StockMovementModel':
          return _sortAndMap(await _isar.stockMovementModels.where().limit(fetchLimit).findAll());

        case 'ExpenseModel':
          return _sortAndMap(await _isar.expenseModels.where().limit(fetchLimit).findAll());

        case 'CashRegisterModel':
          return _sortAndMap(await _isar.cashRegisterModels.where().limit(fetchLimit).findAll());

        case 'MachineConfigModel':
          return _sortAndMap(await _isar.machineConfigModels.where().limit(fetchLimit).findAll());

        case 'InventoryModel':
          return _sortAndMap(await _isar.inventoryModels.where().limit(fetchLimit).findAll());

        case 'PartnerCreditSaleItemModel':
          return _sortAndMap(
              await _isar.partnerCreditSaleItemModels.where().limit(fetchLimit).findAll());

        case 'PartnerCreditSaleModel':
          return _sortAndMap(
              await _isar.partnerCreditSaleModels.where().limit(fetchLimit).findAll());

        case 'PartnerAccountMovementModel':
          return _sortAndMap(
              await _isar.partnerAccountMovementModels.where().limit(fetchLimit).findAll());

        case 'PartnerPaymentModel':
          return _sortAndMap(await _isar.partnerPaymentModels.where().limit(fetchLimit).findAll());

        case 'PartnerModel':
          return _sortAndMap(await _isar.partnerModels.where().limit(fetchLimit).findAll());

        case 'OrderItemModel':
          return _sortAndMap(await _isar.orderItemModels.where().limit(fetchLimit).findAll());

        case 'ClientDebtModel':
          return _sortAndMap(await _isar.clientDebtModels.where().limit(fetchLimit).findAll());

        case 'ClientPaymentModel':
          return _sortAndMap(await _isar.clientPaymentModels.where().limit(fetchLimit).findAll());

        case 'SupplierDebtModel':
          return _sortAndMap(await _isar.supplierDebtModels.where().limit(fetchLimit).findAll());

        case 'SupplierInvoiceModel':
          return _sortAndMap(await _isar.supplierInvoiceModels.where().limit(fetchLimit).findAll());

        case 'SupplierOrderItemModel':
          return _sortAndMap(
              await _isar.supplierOrderItemModels.where().limit(fetchLimit).findAll());

        case 'SupplierOrderModel':
          return _sortAndMap(await _isar.supplierOrderModels.where().limit(fetchLimit).findAll());

        case 'SupplierPaymentModel':
          return _sortAndMap(await _isar.supplierPaymentModels.where().limit(fetchLimit).findAll());

        case 'TransportModel':
          return _sortAndMap(await _isar.transportModels.where().limit(fetchLimit).findAll());

        case 'DeliveryNoteModel':
          return _sortAndMap(await _isar.deliveryNoteModels.where().limit(fetchLimit).findAll());

        case 'CompanyModel':
          return _sortAndMap(await _isar.companyModels.where().limit(fetchLimit).findAll());

        case 'Client':
          return _sortAndMap(await _isar.clients.where().limit(fetchLimit).findAll());

        case 'Fournisseur':
          return _sortAndMap(await _isar.fournisseurs.where().limit(fetchLimit).findAll());

        default:
          _logWarn('Table inconnue pour _getLastRecords: $tableName');
          return [];
      }
    } catch (e) {
      _logErr('_getLastRecords($tableName): $e');
      return [];
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // TRI + CONVERSION TYPPeE
  // ═══════════════════════════════════════════════════════════════

  List<Map<String, dynamic>> _sortAndMap(List<dynamic> items) {
    if (items.isEmpty) return [];

    items.sort((a, b) {
      final idA = (a.id as num?) ?? (a.isarId as num?) ?? 0;
      final idB = (b.id as num?) ?? (b.isarId as num?) ?? 0;
      return idB.compareTo(idA);
    });

    return items.map((e) {
      final json = e.toJson() as Map<String, dynamic>;
      // Nettoyage des DateTime pour eviter les erreurs de serialisation
      json.removeWhere((key, value) => value is DateTime && value.year == 1970); // valeur invalide
      return json;
    }).toList();
  }
}
