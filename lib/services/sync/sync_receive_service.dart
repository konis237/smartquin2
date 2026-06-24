import 'dart:convert';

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
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/common/models/transaction.dart';
import 'package:flutter_application_1/common/models/transport_model.dart';
import 'package:flutter_application_1/common/models/user_model.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/features/machine_setup/model/machine_config_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:isar/isar.dart';

// ═══════════════════════════════════════════════════════════════════
// ReSULTAT D'APPLICATION D'UN CHANGEMENT
// ═══════════════════════════════════════════════════════════════════

enum ApplyResult { applied, skipped, error }

// ═══════════════════════════════════════════════════════════════════
// HELPER : LOGS CONSOLE FORMATeS
// ═══════════════════════════════════════════════════════════════════

void _logRecv(String msg) => debugPrint('📥 [RECV] $msg');
void _logOk(String msg) => debugPrint('✅ [RECV] $msg');
void _logWarn(String msg) => debugPrint('⚠️  [RECV] $msg');
void _logErr(String msg) => debugPrint('❌ [RECV] $msg');
void _logInfo(String msg) => debugPrint('ℹ️  [RECV] $msg');

// ═══════════════════════════════════════════════════════════════════
// SERVICE
// ═══════════════════════════════════════════════════════════════════

class SyncReceiveService {
  final Isar _isar = IsarService.instance;

  // ───────────────────────────────────────────────────────────────
  // ReCEPTION ET APPLICATION DES MODIFICATIONS (sync_changes)
  // ───────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> receiveAndApplyChanges(String message) async {
    try {
      final payload = jsonDecode(message) as Map<String, dynamic>;

      if (payload['type'] != 'sync_changes') {
        return {'success': false, 'message': 'Type invalide'};
      }

      final deviceId = payload['device_id'] as String;
      final totalChanges = payload['total_changes'] as int;
      final changes = payload['changes'] as List;

      _logRecv('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      _logRecv('sync_changes reçu de device=$deviceId');
      _logRecv('Total modifications : $totalChanges');
      _logRecv('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      // Grouper les changements par table pour le resume
      final byTable = <String, int>{};
      for (final c in changes) {
        final table = (c as Map<String, dynamic>)['table'] as String? ?? 'Inconnu';
        byTable[table] = (byTable[table] ?? 0) + 1;
      }

      debugPrint('');
      debugPrint('  Resume par table :');
      for (final e in byTable.entries) {
        debugPrint('    • ${e.key.padRight(35)} ${e.value} enregistrement(s)');
      }
      debugPrint('');

      int applied = 0;
      int errors = 0;

      for (final change in changes) {
        final result = await _applyChange(change as Map<String, dynamic>);
        switch (result) {
          case ApplyResult.applied:
            applied++;
            break;
          case ApplyResult.error:
            errors++;
            break;
          default:
            break;
        }
      }

      _logOk('sync_changes termine : $applied appliquees, $errors erreurs');
      debugPrint('');

      return {'success': true, 'applied': applied, 'errors': errors};
    } catch (e) {
      _logErr('receiveAndApplyChanges: $e');
      return {'success': false, 'message': 'Erreur: $e'};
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

  Future<void> applySingleRecord(
    String tableName,
    Map<String, dynamic> data,
  ) async {
    final cleanData = StringSanitizer.sanitizeMap(data);
    final id = cleanData['id'] as int? ?? 0;

    final table = SyncTable.values.firstWhere(
      (t) => t.name == tableName,
      orElse: () => throw Exception('Table inconnue: $tableName'),
    );

    await _applyByTable(table, SyncAction.insert, id, cleanData);
  }
  // ───────────────────────────────────────────────────────────────
  // APPLICATION D'UNE MODIFICATION
  // ───────────────────────────────────────────────────────────────

  Future<ApplyResult> _applyChange(Map<String, dynamic> change) async {
    final tableName = change['table'] as String? ?? 'Inconnue';
    final recordId = change['recordId'] as int? ?? 0;

    try {
      final actionName = change['action'] as String;
      final jsonData = change['jsonData'] as String;

      final table = SyncTable.values.firstWhere(
        (t) => t.name == tableName,
        orElse: () => throw Exception('Table inconnue: $tableName'),
      );
      final action = SyncAction.values.firstWhere(
        (a) => a.name == actionName,
        orElse: () => throw Exception('Action inconnue: $actionName'),
      );

      final data = jsonDecode(jsonData) as Map<String, dynamic>;
      debugPrint('  ⚙️  $tableName | ID=$recordId | action=$actionName');

      await _applyByTable(table, action, recordId, data);
      return ApplyResult.applied;
    } catch (e, st) {
      debugPrint('  ──────────────────────────────────────────────');
      _logErr('Application echouee → $tableName ID=$recordId');
      debugPrint('  Erreur : $e');
      debugPrint('  Stack  : $st');
      debugPrint('  ──────────────────────────────────────────────');
      return ApplyResult.error;
    }
  }

  // ───────────────────────────────────────────────────────────────
  // ReCEPTION DES ENREGISTREMENTS MANQUANTS (missing_records)
  // ───────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> receiveMissingRecords(String message) async {
    try {
      final payload = jsonDecode(message) as Map<String, dynamic>;

      if (payload['type'] != 'missing_records') {
        _logWarn('Type de message incorrect: ${payload['type']}');
        return {'success': false, 'message': 'Type invalide'};
      }

      final tableName = payload['table'] as String;
      final records = payload['records'] as List;

      _logRecv('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      _logRecv('missing_records reçu : table=$tableName count=${records.length}');

      if (records.isEmpty) {
        _logWarn('Aucun enregistrement dans le payload (le distant n\'a rien à envoyer)');
        return {'success': true, 'inserted': 0};
      }

      // Affichage detaille des enregistrements reçus
      _logRecv('Detail des ${records.length} enregistrements reçus :');
      for (int i = 0; i < records.length; i++) {
        final data = records[i] as Map<String, dynamic>;
        final id = data['id'] ?? data['isarId'] ?? '?';
        final preview = _buildPreview(tableName, data);
        debugPrint('  [$i] ID=$id $preview');
      }
      debugPrint('  ─────────────────────────────────────────────────');

      final table = SyncTable.values.firstWhere(
        (t) => t.name == tableName,
        orElse: () => throw Exception('Table inconnue: $tableName'),
      );

      int inserted = 0;
      int errors = 0;

      for (final recordData in records) {
        final data = recordData as Map<String, dynamic>;
        final recordId = data['id'] as int? ?? 0;

        try {
          await _applyByTable(table, SyncAction.insert, recordId, data);
          inserted++;
          debugPrint('  ✅ $tableName ID=$recordId → insere/mis à jour');
        } catch (e, st) {
          errors++;
          _logErr('Insertion $tableName ID=$recordId echouee');
          debugPrint('  Erreur  : $e');
          debugPrint('  Stack   : $st');
          debugPrint('  Donnees : $data');
        }
      }

      _logOk('$tableName : $inserted inseres, $errors erreurs');
      debugPrint('');

      return {'success': true, 'inserted': inserted, 'errors': errors};
    } catch (e, st) {
      _logErr('receiveMissingRecords: $e');
      debugPrint('Stack: $st');
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // ───────────────────────────────────────────────────────────────
  // HELPER : aperçu lisible d'un enregistrement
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
        final preview = data.entries
            .where((e) => e.value != null && e.key != 'id')
            .take(2)
            .map((e) => '${e.key}=${e.value}')
            .join(' ');
        return preview.isEmpty ? '(pas de preview)' : preview;
    }
  }

  // ───────────────────────────────────────────────────────────────
  // REPLAY LOCAL DES LOGS
  // ───────────────────────────────────────────────────────────────

  Future<Map<String, int>> replayLocalLogs() async {
    int appliedCount = 0;
    int errorCount = 0;

    try {
      final localLogs = await _isar.syncLogModels.where().sortByTimestamp().findAll();

      _logInfo('Replay local : ${localLogs.length} logs à reexecuter');

      for (var log in localLogs) {
        final changeMap = {
          'table': log.table.name,
          'action': log.action.name,
          'recordId': log.recordId,
          'jsonData': log.jsonData,
        };
        final result = await _applyChange(changeMap);
        if (result == ApplyResult.applied)
          appliedCount++;
        else
          errorCount++;
      }

      _logOk('Replay termine : $appliedCount appliques, $errorCount erreurs');
    } catch (e) {
      _logErr('replayLocalLogs: $e');
    }

    return {'applied': appliedCount, 'errors': errorCount};
  }

  // ═══════════════════════════════════════════════════════════════
  // ROUTAGE PAR TABLE
  // ═══════════════════════════════════════════════════════════════

  Future<void> _applyByTable(
    SyncTable table,
    SyncAction action,
    int recordId,
    Map<String, dynamic> data,
  ) async {
    await _isar.writeTxn(() async {
      switch (table) {
        case SyncTable.TransactionModel:
          await _applyTransaction(action, recordId, data);
          break;
        case SyncTable.CashRegisterHistoryModel: // ← CORRIGe
          action == SyncAction.delete
              ? await _isar.cashRegisterHistoryModels.delete(recordId)
              : await _isar.cashRegisterHistoryModels.put(CashRegisterHistoryModel.fromJson(data));
          break;
        case SyncTable.CommandeModel:
          await _applyCommande(action, recordId, data);
          break;
        case SyncTable.ClientModel:
          await _applyClientModel(action, recordId, data);
          break;
        case SyncTable.SupplierModel:
          await _applySupplier(action, recordId, data);
          break;
        case SyncTable.ProductModel:
          await _applyProduct(action, recordId, data);
          break;
        case SyncTable.InvoiceModel:
          await _applyInvoice(action, recordId, data);
          break;
        case SyncTable.InvoiceItemModel:
          await _applyInvoiceItem(action, recordId, data);
          break;
        case SyncTable.StockMovementModel:
          await _applyStockMovement(action, recordId, data);
          break;
        case SyncTable.ExpenseModel:
          await _applyExpense(action, recordId, data);
          break;
        case SyncTable.CashRegisterModel:
          await _applyCashRegister(action, recordId, data);
          break;
        case SyncTable.MachineConfigModel:
          await _applyMachineConfig(action, recordId, data);
          break;
        case SyncTable.InventoryModel:
          await _applyInventory(action, recordId, data);
          break;
        case SyncTable.PartnerCreditSaleItemModel:
          await _applyPartnerCreditSaleItem(action, recordId, data);
          break;
        case SyncTable.PartnerCreditSaleModel:
          await _applyPartnerCreditSale(action, recordId, data);
          break;
        case SyncTable.PartnerAccountMovementModel:
          await _applyPartnerAccountMovement(action, recordId, data);
          break;
        case SyncTable.PartnerPaymentModel:
          await _applyPartnerPayment(action, recordId, data);
          break;
        case SyncTable.PartnerModel:
          await _applyPartner(action, recordId, data);
          break;
        case SyncTable.OrderItemModel:
          await _applyOrderItem(action, recordId, data);
          break;
        case SyncTable.ClientDebtModel:
          await _applyClientDebt(action, recordId, data);
          break;
        case SyncTable.ClientPaymentModel:
          await _applyClientPayment(action, recordId, data);
          break;
        case SyncTable.SupplierDebtModel:
          await _applySupplierDebt(action, recordId, data);
          break;
        case SyncTable.SupplierInvoiceModel:
          await _applySupplierInvoice(action, recordId, data);
          break;
        case SyncTable.SupplierOrderItemModel:
          await _applySupplierOrderItem(action, recordId, data);
          break;
        case SyncTable.SupplierOrderModel:
          await _applySupplierOrder(action, recordId, data);
          break;
        case SyncTable.SupplierPaymentModel:
          await _applySupplierPayment(action, recordId, data);
          break;
        case SyncTable.TransportModel:
          await _applyTransport(action, recordId, data);
          break;
        case SyncTable.DeliveryNoteModel:
          await _applyDeliveryNote(action, recordId, data);
          break;
        case SyncTable.CompanyModel:
          await _applyCompany(action, recordId, data);
          break;
        case SyncTable.Client:
          await _applyClient(action, recordId, data);
          break;
        case SyncTable.Fournisseur:
          await _applyFournisseur(action, recordId, data);
          break;
        case SyncTable.OrangeMoneyInvoiceModel:
          await _applyOrangeMoneyInvoiceModel(action, recordId, data);
          break;
        case SyncTable.PrintSettingsModel:
          action == SyncAction.delete
              ? await _isar.printSettingsModels.delete(recordId)
              : await _isar.printSettingsModels.put(PrintSettingsModel.fromJson(data));
          break;
        case SyncTable.ProformaModel:
          action == SyncAction.delete
              ? await _isar.proformaModels.delete(recordId)
              : await _isar.proformaModels.put(ProformaModel.fromJson(data));
          break;
        case SyncTable.ProformaItemModel:
          action == SyncAction.delete
              ? await _isar.proformaItemModels.delete(recordId)
              : await _isar.proformaItemModels.put(ProformaItemModel.fromJson(data));
          break;
        case SyncTable.ProformaSettingsModel:
          action == SyncAction.delete
              ? await _isar.proformaSettingsModels.delete(recordId)
              : await _isar.proformaSettingsModels.put(ProformaSettingsModel.fromJson(data));
          break;
        case SyncTable.UserModel:
          await _applyUser(action, recordId, data);
          break;
        case SyncTable.SyncLogModel:
          _logWarn('SyncLogModel ignore intentionnellement');
          break;
      }
    });
  }

  // ═══════════════════════════════════════════════════════════════
  // EFFACEMENT COMPLET (sauf UserModel)
  // ═══════════════════════════════════════════════════════════════

  Future<void> clearAllExceptUsers() async {
    _logWarn('Effacement complet de la base (sauf UserModel)...');
    await _isar.writeTxn(() async {
      await _isar.transactions.clear();
      await _isar.commandes.clear();
      await _isar.clientModels.clear();
      await _isar.supplierModels.clear();
      await _isar.productModels.clear();
      await _isar.invoiceModels.clear();
      await _isar.invoiceItemModels.clear();
      await _isar.stockMovementModels.clear();
      await _isar.expenseModels.clear();
      await _isar.cashRegisterModels.clear();
      await _isar.machineConfigModels.clear();
      await _isar.inventoryModels.clear();
      await _isar.partnerCreditSaleItemModels.clear();
      await _isar.partnerCreditSaleModels.clear();
      await _isar.partnerAccountMovementModels.clear();
      await _isar.partnerPaymentModels.clear();
      await _isar.partnerModels.clear();
      await _isar.orderItemModels.clear();
      await _isar.clientDebtModels.clear();
      await _isar.clientPaymentModels.clear();
      await _isar.supplierDebtModels.clear();
      await _isar.supplierInvoiceModels.clear();
      await _isar.supplierOrderItemModels.clear();
      await _isar.supplierOrderModels.clear();
      await _isar.supplierPaymentModels.clear();
      await _isar.transportModels.clear();
      await _isar.deliveryNoteModels.clear();
      await _isar.companyModels.clear();
      await _isar.clients.clear();
      await _isar.fournisseurs.clear();
      await _isar.syncLogModels.clear();
    });
    _logOk('Base effacee (sauf UserModel)');
  }

  // ═══════════════════════════════════════════════════════════════
  // APPLICATION PAR MODeLE (upsert via .put())
  // ═══════════════════════════════════════════════════════════════

  Future<void> _applyOrangeMoneyInvoiceModel(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.orangeMoneyInvoiceModels.delete(id)
        : await _isar.orangeMoneyInvoiceModels.put(OrangeMoneyInvoiceModel.fromJson(d));
  }

  Future<void> _applyTransaction(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.transactions.delete(id)
        : await _isar.transactions.put(Transaction.fromJson(d));
  }

  Future<void> _applyCommande(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.commandes.delete(id)
        : await _isar.commandes.put(Commande.fromJson(d));
  }

  Future<void> _applyClientModel(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.clientModels.delete(id)
        : await _isar.clientModels.put(ClientModel.fromJson(d));
  }

  Future<void> _applySupplier(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.supplierModels.delete(id)
        : await _isar.supplierModels.put(SupplierModel.fromJson(d));
  }

  Future<void> _applyProduct(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.productModels.delete(id)
        : await _isar.productModels.put(ProductModel.fromJson(d));
  }

  Future<void> _applyInvoice(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.invoiceModels.delete(id)
        : await _isar.invoiceModels.put(InvoiceModel.fromJson(d));
  }

  Future<void> _applyInvoiceItem(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.invoiceItemModels.delete(id)
        : await _isar.invoiceItemModels.put(InvoiceItemModel.fromJson(d));
  }

  Future<void> _applyStockMovement(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete && d['productId'] == null
        ? await _isar.stockMovementModels.delete(id)
        : await _isar.stockMovementModels.put(StockMovementModel.fromJson(d));
  }

  Future<void> _applyExpense(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.expenseModels.delete(id)
        : await _isar.expenseModels.put(ExpenseModel.fromJson(d));
  }

  Future<void> _applyCashRegister(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.cashRegisterModels.delete(id)
        : await _isar.cashRegisterModels.put(CashRegisterModel.fromJson(d));
  }

  Future<void> _applyMachineConfig(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.machineConfigModels.delete(id)
        : await _isar.machineConfigModels.put(MachineConfigModel.fromJson(d));
  }

  Future<void> _applyInventory(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.inventoryModels.delete(id)
        : await _isar.inventoryModels.put(InventoryModel.fromJson(d));
  }

  Future<void> _applyPartnerCreditSaleItem(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.partnerCreditSaleItemModels.delete(id)
        : await _isar.partnerCreditSaleItemModels.put(PartnerCreditSaleItemModel.fromJson(d));
  }

  Future<void> _applyPartnerCreditSale(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.partnerCreditSaleModels.delete(id)
        : await _isar.partnerCreditSaleModels.put(PartnerCreditSaleModel.fromJson(d));
  }

  Future<void> _applyPartnerAccountMovement(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.partnerAccountMovementModels.delete(id)
        : await _isar.partnerAccountMovementModels.put(PartnerAccountMovementModel.fromJson(d));
  }

  Future<void> _applyPartnerPayment(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.partnerPaymentModels.delete(id)
        : await _isar.partnerPaymentModels.put(PartnerPaymentModel.fromJson(d));
  }

  Future<void> _applyPartner(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.partnerModels.delete(id)
        : await _isar.partnerModels.put(PartnerModel.fromJson(d));
  }

  Future<void> _applyOrderItem(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.orderItemModels.delete(id)
        : await _isar.orderItemModels.put(OrderItemModel.fromJson(d));
  }

  Future<void> _applyClientDebt(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.clientDebtModels.delete(id)
        : await _isar.clientDebtModels.put(ClientDebtModel.fromJson(d));
  }

  Future<void> _applyClientPayment(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.clientPaymentModels.delete(id)
        : await _isar.clientPaymentModels.put(ClientPaymentModel.fromJson(d));
  }

  Future<void> _applySupplierDebt(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.supplierDebtModels.delete(id)
        : await _isar.supplierDebtModels.put(SupplierDebtModel.fromJson(d));
  }

  Future<void> _applySupplierInvoice(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.supplierInvoiceModels.delete(id)
        : await _isar.supplierInvoiceModels.put(SupplierInvoiceModel.fromJson(d));
  }

  Future<void> _applySupplierOrderItem(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.supplierOrderItemModels.delete(id)
        : await _isar.supplierOrderItemModels.put(SupplierOrderItemModel.fromJson(d));
  }

  Future<void> _applySupplierOrder(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.supplierOrderModels.delete(id)
        : await _isar.supplierOrderModels.put(SupplierOrderModel.fromJson(d));
  }

  Future<void> _applySupplierPayment(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.supplierPaymentModels.delete(id)
        : await _isar.supplierPaymentModels.put(SupplierPaymentModel.fromJson(d));
  }

  Future<void> _applyTransport(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.transportModels.delete(id)
        : await _isar.transportModels.put(TransportModel.fromJson(d));
  }

  Future<void> _applyUser(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.userModels.delete(id)
        : await _isar.userModels.put(UserModel.fromJson(d));
  }

  Future<void> _applyDeliveryNote(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.deliveryNoteModels.delete(id)
        : await _isar.deliveryNoteModels.put(DeliveryNoteModel.fromJson(d));
  }

  Future<void> _applyCompany(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.companyModels.delete(id)
        : await _isar.companyModels.put(CompanyModel.fromJson(d));
  }

  Future<void> _applyClient(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.clients.delete(id)
        : await _isar.clients.put(Client.fromJson(d));
  }

  Future<void> _applyFournisseur(SyncAction a, int id, Map<String, dynamic> d) async {
    a == SyncAction.delete
        ? await _isar.fournisseurs.delete(id)
        : await _isar.fournisseurs.put(Fournisseur.fromJson(d));
  }
}
