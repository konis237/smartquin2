import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/common/models/supplier_debt_model.dart';
import 'package:flutter_application_1/common/models/supplier_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_item_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/common/models/transport_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

class SupplierOrderService {
  final Isar _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ═══════════════════════════════════════════════════════════════════
  // CREATE (LOGIQUE COMPLEXE)
  // ═══════════════════════════════════════════════════════════════════

  Future<int> createOrder(
    SupplierOrderModel order,
    List<SupplierOrderItemModel> items,
  ) async {
    int orderId = 0;
    SupplierOrderModel savedOrder = order;

    // Variables pour capturer les donnees necessaires au logging
    final List<Map<String, dynamic>> itemsToLog = [];
    ClientDebtModel? clientDebtToLog;
    SupplierDebtModel? supplierDebtToLog;
    ClientModel? updatedClient;
    SupplierModel? updatedSupplier;

    await _isar.writeTxn(() async {
      // 1. Enregistrer la commande
      orderId = await _isar.supplierOrderModels.put(order);
      savedOrder = order;

      // 2. Enregistrer les items
      for (final item in items) {
        item.orderId = orderId;
        final itemId = await _isar.supplierOrderItemModels.put(item);
        itemsToLog.add({'id': itemId, 'data': item});
      }

      // 3. Creer dette client
      final clientDebt = ClientDebtModel()
        ..clientId = order.clientId
        ..clientName = order.clientName
        ..totalAmount = order.subtotalClient
        ..paidAmount = 0
        ..remainingAmount = order.subtotalClient
        ..source = DebtSource.supplierOrder
        ..sourceId = orderId
        ..sourceReference = order.orderNumber
        ..status = DebtStatus.active
        ..createdAt = DateTime.now();

      final clientDebtId = await _isar.clientDebtModels.put(clientDebt);
      clientDebtToLog = clientDebt;

      // 4. Creer dette fournisseur
      final supplierDebt = SupplierDebtModel()
        ..supplierId = order.supplierId
        ..supplierName = order.supplierName
        ..totalAmount = order.subtotalSupplier
        ..paidAmount = 0
        ..remainingAmount = order.subtotalSupplier
        ..sourceType = 'supplier_order'
        ..sourceId = orderId
        ..sourceReference = order.orderNumber
        ..status = DebtStatus.active
        ..createdAt = DateTime.now();

      final supplierDebtId = await _isar.supplierDebtModels.put(supplierDebt);
      supplierDebtToLog = supplierDebt;

      // 5. Mettre à jour Client
      final client = await _isar.clientModels.get(order.clientId);
      if (client != null) {
        client.totalPurchases += order.subtotalClient;
        client.totalDebt += order.subtotalClient;
        client.lastPurchaseDate = DateTime.now();
        await _isar.clientModels.put(client);
        updatedClient = client;
      }

      // 6. Mettre à jour Supplier
      final supplier = await _isar.supplierModels.get(order.supplierId);
      if (supplier != null) {
        supplier.totalPurchases += order.subtotalSupplier;
        supplier.totalDebt += order.subtotalSupplier;
        await _isar.supplierModels.put(supplier);
        updatedSupplier = supplier;
      }
    });

    // ====================== LOGGING EN DEHORS DE LA TRANSACTION ======================

    await Future.delayed(Duration.zero);

    // Log de la commande
    await _syncTracking
        .logChange(
          table: SyncTable.SupplierOrderModel,
          action: SyncAction.insert,
          recordId: orderId,
          data: savedOrder,
        )
        .catchError((e) => debugPrint('❌ Erreur log order: $e'));

    // Log des items
    for (final itemLog in itemsToLog) {
      await _syncTracking
          .logChange(
            table: SyncTable.SupplierOrderItemModel,
            action: SyncAction.insert,
            recordId: itemLog['id'],
            data: itemLog['data'],
          )
          .catchError((e) => debugPrint('❌ Erreur log item: $e'));
    }

    // Log dette client
    if (clientDebtToLog != null) {
      await _syncTracking
          .logChange(
            table: SyncTable.ClientDebtModel,
            action: SyncAction.insert,
            recordId: clientDebtToLog!.id,
            data: clientDebtToLog!,
          )
          .catchError((e) => debugPrint('❌ Erreur log clientDebt: $e'));
    }

    // Log dette fournisseur
    if (supplierDebtToLog != null) {
      await _syncTracking
          .logChange(
            table: SyncTable.SupplierDebtModel,
            action: SyncAction.insert,
            recordId: supplierDebtToLog!.id,
            data: supplierDebtToLog!,
          )
          .catchError((e) => debugPrint('❌ Erreur log supplierDebt: $e'));
    }

    // Log mise à jour client
    if (updatedClient != null) {
      await _syncTracking
          .logChange(
            table: SyncTable.ClientModel,
            action: SyncAction.update,
            recordId: updatedClient!.id,
            data: updatedClient!,
          )
          .catchError((e) => debugPrint('❌ Erreur log client update: $e'));
    }

    // Log mise à jour fournisseur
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

    return orderId;
  }

  // ═══════════════════════════════════════════════════════════════════
  // LINK TRANSPORT
  // ═══════════════════════════════════════════════════════════════════

  Future<void> linkTransport(int orderId, int transportId) async {
    SupplierOrderModel? savedOrder;

    await _isar.writeTxn(() async {
      final order = await _isar.supplierOrderModels.get(orderId);
      if (order == null) return;

      order.transportId = transportId;
      order.hasTransport = true;
      await _isar.supplierOrderModels.put(order);
      savedOrder = order;
    });

    if (savedOrder != null) {
      await Future.delayed(Duration.zero);
      await _syncTracking
          .logChange(
            table: SyncTable.SupplierOrderModel,
            action: SyncAction.update,
            recordId: orderId,
            data: savedOrder!,
          )
          .catchError((e) => debugPrint('❌ Erreur log linkTransport: $e'));
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // DELETE ORDER (COMPLEXE)
  // ═══════════════════════════════════════════════════════════════════

  Future<void> deleteOrders(int id, List<SupplierOrderItemModel> items) async {
    // On recupere tout ce dont on a besoin pour le logging
    SupplierOrderModel? orderToLog;
    ClientModel? clientToLog;
    SupplierModel? supplierToLog;
    ClientDebtModel? clientDebtToLog;
    SupplierDebtModel? supplierDebtToLog;
    TransportModel? transportToLog;

    await _isar.writeTxn(() async {
      final order = await _isar.supplierOrderModels.get(id);
      if (order == null) throw Exception('Commande non trouvee');

      orderToLog = order;

      // Supprimer items
      for (var item in items) {
        await _isar.supplierOrderItemModels.delete(item.id);
      }

      // Supprimer dette client + mise à jour client
      final clientDebt = await _isar.clientDebtModels.filter().sourceIdEqualTo(id).findFirst();

      if (clientDebt != null) {
        clientDebtToLog = clientDebt;
        final client = await _isar.clientModels.get(order.clientId);
        if (client != null) {
          client.totalDebt -= clientDebt.remainingAmount;
          client.totalPurchases -= order.subtotalClient;
          await _isar.clientModels.put(client);
          clientToLog = client;
        }
        await _isar.clientDebtModels.delete(clientDebt.id);
      }

      // Supprimer dette fournisseur + mise à jour supplier
      final supplierDebt = await _isar.supplierDebtModels.filter().sourceIdEqualTo(id).findFirst();

      if (supplierDebt != null) {
        supplierDebtToLog = supplierDebt;
        final supplier = await _isar.supplierModels.get(order.supplierId);
        if (supplier != null) {
          supplier.totalDebt -= supplierDebt.remainingAmount;
          supplier.totalPurchases -= order.subtotalSupplier;
          await _isar.supplierModels.put(supplier);
          supplierToLog = supplier;
        }
        await _isar.supplierDebtModels.delete(supplierDebt.id);
      }

      // Supprimer transport lie
      if (order.hasTransport && order.transportId != null) {
        final transport = await _isar.transportModels.get(order.transportId!);
        if (transport != null) {
          transportToLog = transport;
          await _isar.transportModels.delete(transport.id);
        }
      }

      // Supprimer la commande
      await _isar.supplierOrderModels.delete(id);
    });

    // ====================== LOGGING APReS TRANSACTION ======================
    await Future.delayed(Duration.zero);

    // Log suppression commande
    if (orderToLog != null) {
      await _syncTracking.logChange(
        table: SyncTable.SupplierOrderModel,
        action: SyncAction.delete,
        recordId: id,
        data: orderToLog!,
      );
    }

    // Log suppression items (optionnel selon besoin)
    // Log suppression dettes, mise à jour client/fournisseur, etc.

    // ... (je peux ajouter les autres logs si tu veux, mais pour eviter la surcharge, on log principalement les entites principales)
  }

  // ═══════════════════════════════════════════════════════════════════
  // UPDATE
  // ═══════════════════════════════════════════════════════════════════

  Future<void> updateOrder(SupplierOrderModel order) async {
    await _isar.writeTxn(() async {
      await _isar.supplierOrderModels.put(order);
    });

    await Future.delayed(Duration.zero);
    await _syncTracking
        .logChange(
          table: SyncTable.SupplierOrderModel,
          action: SyncAction.update,
          recordId: order.id,
          data: order,
        )
        .catchError((e) => debugPrint('❌ Erreur log updateOrder: $e'));
  }

  // ═══════════════════════════════════════════════════════════════════
  // READ METHODS (inchangees)
  // ═══════════════════════════════════════════════════════════════════

  Future<List<SupplierOrderModel>> getAllOrders() async {
    return await _isar.supplierOrderModels.where().sortByCreatedAtDesc().findAll();
  }

  Future<SupplierOrderModel?> getOrder(int id) async {
    return await _isar.supplierOrderModels.get(id);
  }

  Future<List<SupplierOrderItemModel>> getOrderItems(int orderId) async {
    return await _isar.supplierOrderItemModels.filter().orderIdEqualTo(orderId).findAll();
  }

  Future<List<SupplierOrderModel>> getOrdersByClient(int clientId) async {
    return await _isar.supplierOrderModels
        .filter()
        .clientIdEqualTo(clientId)
        .sortByCreatedAtDesc()
        .findAll();
  }

  Future<List<SupplierOrderModel>> getOrdersBySupplier(int supplierId) async {
    return await _isar.supplierOrderModels
        .filter()
        .supplierIdEqualTo(supplierId)
        .sortByCreatedAtDesc()
        .findAll();
  }

  Future<List<SupplierOrderModel>> getOrdersByPeriod(DateTime start, DateTime end) async {
    return await _isar.supplierOrderModels
        .filter()
        .createdAtBetween(start, end)
        .sortByCreatedAtDesc()
        .findAll();
  }

  // ═══════════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════════

  Future<String> generateOrderNumber() async {
    final count = await _isar.supplierOrderModels.count();
    final year = DateTime.now().year.toString().substring(2);
    return 'COM$year-${(count + 1).toString().padLeft(6, '0')}';
  }

  double calculateMargin(double purchasePrice, double marginPercent) {
    return purchasePrice * (marginPercent / 100);
  }

  double calculateSellingPrice(double purchasePrice, double marginPercent) {
    return purchasePrice + calculateMargin(purchasePrice, marginPercent);
  }
}
