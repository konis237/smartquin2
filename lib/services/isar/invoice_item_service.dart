import 'package:flutter_application_1/common/models/invoice_item_model.dart';
import 'package:flutter_application_1/common/models/invoice_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

import 'isar_service.dart';

class InvoiceItemService {
  final _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ==========================================
  // ADD ITEM
  // ==========================================

  Future<int> addItem(InvoiceItemModel item) async {
    // 1️⃣ Capturer l'ID retourne pendant la transaction
    int itemId = 0;

    await _isar.writeTxn(() async {
      itemId = await _isar.invoiceItemModels.put(item);
      // ⚠️ Pas de logChange() ici — transaction toujours active
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.InvoiceItemModel,
        action: SyncAction.insert,
        recordId: itemId,
        data: item,
      );
    });

    return itemId;
  }

  // ==========================================
  // GET ITEMS OF INVOICE
  // ==========================================

  Future<List<InvoiceItemModel>> getItems(int invoiceId) async {
    return await _isar.invoiceItemModels.filter().invoiceIdEqualTo(invoiceId).findAll();
  }

  // ==========================================
  // 📊 ANALYSES PRODUITS
  // ==========================================

  /// Produit le plus vendu par quantite pour une periode donnee
  Future<Map<String, dynamic>?> getMostSoldProductByQuantity({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final invoices = await _isar.invoiceModels
        .filter()
        .createdAtBetween(startDate, endDate)
        .and()
        .isCancelledEqualTo(false)
        .findAll();

    if (invoices.isEmpty) return null;

    final invoiceIds = invoices.map((inv) => inv.id).toList();
    final items = await _isar.invoiceItemModels
        .filter()
        .anyOf(invoiceIds, (q, id) => q.invoiceIdEqualTo(id))
        .findAll();

    if (items.isEmpty) return null;

    final productStats = _buildProductStats(items);

    return productStats.values
        .reduce((a, b) => (a['totalQuantity'] as double) > (b['totalQuantity'] as double) ? a : b);
  }

  /// Produit ayant genere le plus de revenus pour une periode donnee
  Future<Map<String, dynamic>?> getMostProfitableProduct({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final invoices = await _isar.invoiceModels
        .filter()
        .createdAtBetween(startDate, endDate)
        .and()
        .isCancelledEqualTo(false)
        .findAll();

    if (invoices.isEmpty) return null;

    final invoiceIds = invoices.map((inv) => inv.id).toList();
    final items = await _isar.invoiceItemModels
        .filter()
        .anyOf(invoiceIds, (q, id) => q.invoiceIdEqualTo(id))
        .findAll();

    if (items.isEmpty) return null;

    final productStats = _buildProductStats(items);

    return productStats.values
        .reduce((a, b) => (a['totalRevenue'] as double) > (b['totalRevenue'] as double) ? a : b);
  }

  /// Top N produits les plus vendus par quantite
  Future<List<Map<String, dynamic>>> getTopSellingProducts({
    required DateTime startDate,
    required DateTime endDate,
    int limit = 10,
  }) async {
    final items = await _getItemsForPeriod(startDate, endDate);
    if (items.isEmpty) return [];

    final productStats = _buildProductStats(items);
    return (productStats.values.toList()
          ..sort((a, b) => (b['totalQuantity'] as double).compareTo(a['totalQuantity'] as double)))
        .take(limit)
        .toList();
  }

  /// Top N produits les plus rentables
  Future<List<Map<String, dynamic>>> getTopProfitableProducts({
    required DateTime startDate,
    required DateTime endDate,
    int limit = 10,
  }) async {
    final items = await _getItemsForPeriod(startDate, endDate);
    if (items.isEmpty) return [];

    final productStats = _buildProductStats(items);
    return (productStats.values.toList()
          ..sort((a, b) => (b['totalRevenue'] as double).compareTo(a['totalRevenue'] as double)))
        .take(limit)
        .toList();
  }

  // ==========================================
  // HELPERS PRIVeS
  // ==========================================

  /// Recupere tous les items des factures non annulees sur une periode
  Future<List<InvoiceItemModel>> _getItemsForPeriod(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final invoices = await _isar.invoiceModels
        .filter()
        .createdAtBetween(startDate, endDate)
        .and()
        .isCancelledEqualTo(false)
        .findAll();

    if (invoices.isEmpty) return [];

    final invoiceIds = invoices.map((inv) => inv.id).toList();
    return await _isar.invoiceItemModels
        .filter()
        .anyOf(invoiceIds, (q, id) => q.invoiceIdEqualTo(id))
        .findAll();
  }

  /// Construit une map de statistiques agregees par produit
  Map<int, Map<String, dynamic>> _buildProductStats(
    List<InvoiceItemModel> items,
  ) {
    final Map<int, Map<String, dynamic>> productStats = {};

    for (var item in items) {
      productStats.putIfAbsent(
          item.productId,
          () => {
                'productId': item.productId,
                'productName': item.productName,
                'reference': item.reference,
                'totalQuantity': 0.0,
                'totalRevenue': 0.0,
                'salesCount': 0,
              });

      productStats[item.productId]!['totalQuantity'] += item.quantity;
      productStats[item.productId]!['totalRevenue'] += item.total;
      productStats[item.productId]!['salesCount'] += 1;
    }

    return productStats;
  }
}
