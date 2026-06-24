import 'package:flutter_application_1/common/models/invoice_item_model.dart';
import 'package:flutter_application_1/common/models/invoice_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

import 'isar_service.dart';

class InvoiceService {
  final Isar _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  /// CREATE INVOICE
  Future<int> createInvoice(InvoiceModel invoice) async {
    // ✅ Executer la transaction et recuperer l'ID
    final invoiceId = await _isar.writeTxn(() async {
      return await _isar.invoiceModels.put(invoice);
    });

    // ✅ Logger APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.InvoiceModel,
        action: SyncAction.insert,
        recordId: invoiceId,
        data: invoice,
      );
    });

    return invoiceId;
  }

  Future<bool> deleteInvoice(InvoiceModel invoice) async {
    // Pas de logChange ici (suppression non trackee), on garde tel quel
    return await _isar.writeTxn(() async {
      return await _isar.invoiceModels.delete(invoice.id);
    });
  }

  Future<int> getSalesCountForDay(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));

    return await _isar.invoiceModels
        .filter()
        .createdAtBetween(start, end)
        .and()
        .isCancelledEqualTo(false)
        .count();
  }

  Future<int> getSalesPriceForDay(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));

    final invoices = await _isar.invoiceModels
        .filter()
        .createdAtBetween(start, end)
        .and()
        .isCancelledEqualTo(false)
        .findAll();

    return invoices.fold<int>(0, (sum, inv) => sum + inv.total.round());
  }

  /// GET ALL
  Future<List<InvoiceModel>> getAllInvoices() async {
    return await _isar.invoiceModels.where().findAll();
  }

  /// GET BY ID
  Future<InvoiceModel?> getInvoice(int id) async {
    return await _isar.invoiceModels.get(id);
  }

  /// CANCEL INVOICE
  Future<void> cancelInvoice(int id) async {
    // ✅ Capturer l'objet mis à jour à l'interieur de la transaction
    InvoiceModel? updatedInv;

    await _isar.writeTxn(() async {
      final inv = await _isar.invoiceModels.get(id);
      if (inv == null) return;

      inv.isCancelled = true;
      await _isar.invoiceModels.put(inv);

      // Capturer la reference pour le log (hors txn)
      updatedInv = inv;
    });

    // ✅ Logger APReS la fermeture de la transaction
    if (updatedInv != null) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.InvoiceModel,
          action: SyncAction.update,
          recordId: id,
          data: updatedInv!,
        );
      });
    }
  }

  /// GET TOTAL SALES OF A DAY
  Future<double> getTotalForDay(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final invoices = await _isar.invoiceModels
        .filter()
        .createdAtBetween(start, end)
        .and()
        .isCancelledEqualTo(false)
        .findAll();
    return invoices.fold<double>(0, (sum, inv) => sum + inv.total);
  }

  /// GET TOTAL SALES OF A MONTH
  Future<double> getTotalForMonth(DateTime date) async {
    final start = DateTime(date.year, date.month, 1);
    final end = DateTime(date.year, date.month + 1, 0, 23, 59, 59);

    final invoices = await _isar.invoiceModels
        .filter()
        .createdAtBetween(start, end)
        .and()
        .isCancelledEqualTo(false)
        .findAll();

    return invoices.fold<double>(0, (sum, inv) => sum + inv.total);
  }

  /// GET ALL INVOICES OF A MONTH
  Future<List<InvoiceModel>> getInvoicesForMonth(DateTime date) async {
    final start = DateTime(date.year, date.month, 1);
    final end = DateTime(date.year, date.month + 1, 0, 23, 59, 59);

    return await _isar.invoiceModels.filter().createdAtBetween(start, end).findAll();
  }

  /// GET TOTALS GROUPED BY MONTH
  Future<Map<String, double>> getTotalsGroupedByMonth() async {
    final invoices = await _isar.invoiceModels.filter().isCancelledEqualTo(false).findAll();

    final Map<String, double> result = {};
    for (final inv in invoices) {
      final key = '${inv.createdAt.year.toString().padLeft(4, '0')}-'
          '${inv.createdAt.month.toString().padLeft(2, '0')}';
      result[key] = (result[key] ?? 0) + inv.total;
    }

    final sortedKeys = result.keys.toList()..sort();
    return {for (final k in sortedKeys) k: result[k]!};
  }

  Future<int> getCountForDay(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));

    return await _isar.invoiceModels
        .filter()
        .createdAtBetween(start, end)
        .and()
        .isCancelledEqualTo(false)
        .count();
  }

  Future<int> getCountForMonth(DateTime date) async {
    final start = DateTime(date.year, date.month, 1);
    final end = DateTime(date.year, date.month + 1, 0, 23, 59, 59);

    return await _isar.invoiceModels
        .filter()
        .createdAtBetween(start, end)
        .and()
        .isCancelledEqualTo(false)
        .count();
  }
}

class InvoiceRepository {
  final Isar db;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  InvoiceRepository(this.db);

  /// 💾 Sauvegarde la facture et ses items
  Future<int> save(InvoiceModel invoice, List<InvoiceItemModel> items) async {
    // ✅ Structures pour capturer les donnees pendant la txn
    late int invoiceId;
    final List<({int id, InvoiceItemModel item})> savedItems = [];

    await db.writeTxn(() async {
      invoiceId = await db.invoiceModels.put(invoice);

      // Vider la liste si writeTxn est reessaye par Isar (retry safety)
      savedItems.clear();

      for (final item in items) {
        item.invoiceId = invoiceId;
        final itemId = await db.invoiceItemModels.put(item);
        // Capturer chaque item et son ID pour le log
        savedItems.add((id: itemId, item: item));
      }
    });

    // ✅ Logger la facture et tous ses items APReS la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.InvoiceModel,
        action: SyncAction.insert,
        recordId: invoiceId,
        data: invoice,
      );

      for (final entry in savedItems) {
        _syncTracking.logChange(
          table: SyncTable.InvoiceItemModel,
          action: SyncAction.insert,
          recordId: entry.id,
          data: entry.item,
        );
      }
    });

    return invoiceId;
  }

  /// 📅 Recupere les factures d'un jour precis
  Future<List<InvoiceModel>> findByDate(DateTime date) async {
    return await db.invoiceModels
        .filter()
        .createdAtBetween(
          DateTime(date.year, date.month, date.day),
          DateTime(date.year, date.month, date.day + 1),
        )
        .findAll();
  }

  /// 🔢 Genere un numero de facture unique
  Future<String> generateInvoiceNumber() async {
    final deviceId = await SyncTrackingService().getDeviceId();
    final shortDevice = deviceId.substring(deviceId.length - 4);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'INV-$shortDevice-$timestamp';
  }
}
