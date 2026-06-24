import 'package:flutter_application_1/common/models/inventory_model.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

import 'isar_service.dart';

class InventoryService {
  final Isar _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ==========================================
  // 1. CReER UN NOUVEL INVENTAIRE
  // ==========================================

  Future<InventoryModel> createInventory({
    required String responsable,
    required List<ProductModel> products,
  }) async {
    final now = DateTime.now();
    final count = await _isar.inventoryModels.count();
    final reference = 'INV-${now.year}-${(count + 1).toString().padLeft(2, '0')}';

    final items = products.map((product) {
      return InventoryItem()
        ..productId = product.id
        ..productName = product.name
        ..productPrice = product.price
        ..systemStock = product.stock
        ..realStock = -1;
    }).toList();

    final inventory = InventoryModel()
      ..reference = reference
      ..date = now
      ..responsable = responsable
      ..status = InventoryStatus.inProgress
      ..totalCount = products.length
      ..scannedCount = 0
      ..totalVariance = 0
      ..items = items
      ..createdAt = now
      ..updatedAt = now;

    // 1️⃣ ecriture dans la transaction — pas de logChange() ici
    await _isar.writeTxn(() async {
      await _isar.inventoryModels.put(inventory);
      // ⚠️ Pas de logChange() ici — transaction toujours active
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.InventoryModel,
        action: SyncAction.insert,
        recordId: inventory.id,
        data: inventory,
      );
    });

    return inventory;
  }

  // ==========================================
  // 2. ReCUPeRER TOUS LES INVENTAIRES
  // ==========================================

  Future<List<InventoryModel>> getAllInventories() async {
    return await _isar.inventoryModels.where().sortByDateDesc().findAll();
  }

  // ==========================================
  // 3. ReCUPeRER UN INVENTAIRE PAR ID
  // ==========================================

  Future<InventoryModel?> getInventoryById(int id) async {
    return await _isar.inventoryModels.get(id);
  }

  // ==========================================
  // 4. METTRE À JOUR UN ITEM D'INVENTAIRE
  // ==========================================

  Future<void> updateInventoryItem({
    required int inventoryId,
    required int productId,
    required double realStock,
  }) async {
    final inventory = await getInventoryById(inventoryId);
    if (inventory == null) throw Exception('Inventaire non trouve');

    final itemIndex = inventory.items.indexWhere(
      (item) => item.productId == productId,
    );
    if (itemIndex == -1) throw Exception('Produit non trouve dans cet inventaire');

    inventory.items[itemIndex].realStock = realStock;
    _recalculateInventoryStats(inventory);

    // 1️⃣ ecriture dans la transaction
    await _isar.writeTxn(() async {
      await _isar.inventoryModels.put(inventory);
      // ⚠️ Pas de logChange() ici — transaction toujours active
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.InventoryModel,
        action: SyncAction.update,
        recordId: inventoryId,
        data: inventory,
      );
    });
  }

  // ==========================================
  // 5. VALIDER UN INVENTAIRE
  // ==========================================

  Future<void> validateInventory({
    required int inventoryId,
    bool applyAdjustments = false,
  }) async {
    final inventory = await getInventoryById(inventoryId);
    if (inventory == null) throw Exception('Inventaire non trouve');

    if (inventory.status != InventoryStatus.inProgress) {
      throw Exception('Seuls les inventaires en cours peuvent être valides');
    }

    final unscannedItems = inventory.items.where((item) => item.realStock < 0);
    if (unscannedItems.isNotEmpty) {
      throw Exception('${unscannedItems.length} produit(s) n\'ont pas ete comptes');
    }

    // _applyStockAdjustments a sa propre transaction + son propre log
    if (applyAdjustments) {
      await _applyStockAdjustments(inventory);
    }

    inventory.status = InventoryStatus.validated;
    inventory.updatedAt = DateTime.now();

    // 1️⃣ ecriture dans la transaction
    await _isar.writeTxn(() async {
      await _isar.inventoryModels.put(inventory);
      // ⚠️ Pas de logChange() ici — transaction toujours active
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.InventoryModel,
        action: SyncAction.update,
        recordId: inventoryId,
        data: inventory,
      );
    });
  }

  // ==========================================
  // 6. ANNULER UN INVENTAIRE
  // ==========================================

  Future<void> cancelInventory(int inventoryId) async {
    final inventory = await getInventoryById(inventoryId);
    if (inventory == null) throw Exception('Inventaire non trouve');

    if (inventory.status == InventoryStatus.validated) {
      throw Exception('Impossible d\'annuler un inventaire dejà valide');
    }

    inventory.status = InventoryStatus.cancelled;
    inventory.updatedAt = DateTime.now();

    // 1️⃣ ecriture dans la transaction
    await _isar.writeTxn(() async {
      await _isar.inventoryModels.put(inventory);
      // ⚠️ Pas de logChange() ici — transaction toujours active
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.InventoryModel,
        action: SyncAction.update,
        recordId: inventoryId,
        data: inventory,
      );
    });
  }

  // ==========================================
  // 7. SUPPRIMER UN INVENTAIRE
  // ==========================================

  Future<void> deleteInventory(int id) async {
    // 1️⃣ Capturer l'inventaire et le resultat pendant la transaction
    InventoryModel? deletedInventory;
    bool deleted = false;

    await _isar.writeTxn(() async {
      deletedInventory = await _isar.inventoryModels.get(id);
      if (deletedInventory == null) throw Exception('Inventaire non trouve');

      deleted = await _isar.inventoryModels.delete(id);
      // ⚠️ Pas de logChange() ici — transaction toujours active
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    if (deleted && deletedInventory != null) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.InventoryModel,
          action: SyncAction.delete,
          recordId: id,
          data: deletedInventory,
        );
      });
    }
  }

  // ==========================================
  // 8. ReCUPeRER LES INVENTAIRES PAR STATUT
  // ==========================================

  Future<List<InventoryModel>> getInventoriesByStatus(InventoryStatus status) async {
    return await _isar.inventoryModels.filter().statusEqualTo(status).sortByDateDesc().findAll();
  }

  // ==========================================
  // 9. ReCUPeRER LES INVENTAIRES PAR PeRIODE
  // ==========================================

  Future<List<InventoryModel>> getInventoriesByPeriod(
    DateTime startDate,
    DateTime endDate,
  ) async {
    return await _isar.inventoryModels
        .filter()
        .dateBetween(startDate, endDate)
        .sortByDateDesc()
        .findAll();
  }

  // ==========================================
  // 10. OBTENIR LE DERNIER INVENTAIRE
  // ==========================================

  Future<InventoryModel?> getLastInventory() async {
    final inventories = await _isar.inventoryModels.where().sortByDateDesc().limit(1).findAll();
    return inventories.isEmpty ? null : inventories.first;
  }

  // ==========================================
  // 11. CALCULER LA FIABILITe DU STOCK
  // ==========================================

  Future<double> calculateStockReliability({int lastInventoriesCount = 3}) async {
    final validatedInventories = await getInventoriesByStatus(InventoryStatus.validated);
    if (validatedInventories.isEmpty) return 100.0;

    final inventoriesToAnalyze = validatedInventories.take(lastInventoriesCount).toList();

    double totalVariancePercent = 0;
    int totalItems = 0;

    for (var inventory in inventoriesToAnalyze) {
      for (var item in inventory.items) {
        if (item.systemStock > 0 && item.difference != 0) {
          final variancePercent = (item.difference.abs() / item.systemStock) * 100;
          totalVariancePercent += variancePercent;
          totalItems++;
        }
      }
    }

    if (totalItems == 0) return 100.0;
    final avgVariance = totalVariancePercent / totalItems;
    return (100 - avgVariance).clamp(0, 100);
  }

  // ==========================================
  // 12. OBTENIR LES PRODUITS AVEC eCARTS
  // ==========================================

  Future<List<InventoryItem>> getItemsWithDifference(int inventoryId) async {
    final inventory = await getInventoryById(inventoryId);
    if (inventory == null) return [];
    return inventory.items.where((item) => item.difference != 0).toList();
  }

  // ==========================================
  // MeTHODES PRIVeES (HELPERS)
  // ==========================================

  void _recalculateInventoryStats(InventoryModel inventory) {
    inventory.scannedCount = inventory.items.where((item) => item.realStock >= 0).length;

    double totalVariance = 0;
    for (var item in inventory.items) {
      if (item.realStock >= 0) {
        totalVariance += item.difference * item.productPrice;
      }
    }
    inventory.totalVariance = totalVariance;
    inventory.updatedAt = DateTime.now();
  }

  /// Applique les ajustements de stock produit apres validation d'inventaire.
  /// Chaque produit modifie est logge individuellement apres la transaction.
  Future<void> _applyStockAdjustments(InventoryModel inventory) async {
    // 1️⃣ Capturer les produits modifies pendant la transaction
    final List<ProductModel> updatedProducts = [];

    await _isar.writeTxn(() async {
      for (var item in inventory.items) {
        if (item.difference != 0) {
          final product = await _isar.productModels.get(item.productId);
          if (product != null) {
            product.stock = item.realStock;
            product.updatedAt = DateTime.now();
            await _isar.productModels.put(product);
            updatedProducts.add(product);
            // ⚠️ Pas de logChange() ici — transaction toujours active
          }
        }
      }
    });

    // 2️⃣ Logger chaque produit APReS la fermeture de la transaction
    for (final product in updatedProducts) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.ProductModel,
          action: SyncAction.update,
          recordId: product.id,
          data: product,
        );
      });
    }
  }
}
