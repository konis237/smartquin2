import 'package:flutter_application_1/common/models/stock_movement_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

import 'isar_service.dart';

class StockMovementService {
  final _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  /// GET ALL Mouvements
  Future<List<StockMovementModel>> getAllMouvements() async {
    return await _isar.stockMovementModels.where().findAll();
  }

  /// ADD MOVEMENT (entree ou sortie)
  Future<int> addMovement(StockMovementModel mv) async {
    int? movementId;

    // 🔒 TRANSACTION : uniquement DB
    await _isar.writeTxn(() async {
      movementId = await _isar.stockMovementModels.put(mv);
    });

    // 🚀 HORS TRANSACTION : logging securise
    if (movementId != null) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.StockMovementModel,
          action: SyncAction.insert,
          recordId: movementId!,
          data: mv,
        );
      });
    }

    return movementId!;
  }

  /// GET MOVEMENTS OF PRODUCT
  Future<List<StockMovementModel>> getMovements(int productId) async {
    return await _isar.stockMovementModels.filter().productIdEqualTo(productId).findAll();
  }
}

class StockRepository {
  final Isar db;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  StockRepository(this.db);

  /// ➕ Enregistre un mouvement de stock
  Future<int> recordMovement(StockMovementModel movement) async {
    int? movementId;

    // 🔒 TRANSACTION : uniquement DB
    await db.writeTxn(() async {
      movementId = await db.stockMovementModels.put(movement);
    });

    // 🚀 HORS TRANSACTION : logging securise
    if (movementId != null) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.StockMovementModel,
          action: SyncAction.insert,
          recordId: movementId!,
          data: movement,
        );
      });
    }

    return movementId!;
  }

  /// 📜 Historique d'un produit
  Future<List<StockMovementModel>> findStockHistory(Id productId) async {
    return await db.stockMovementModels.filter().productIdEqualTo(productId).findAll();
  }
}
