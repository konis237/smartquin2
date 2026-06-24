import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/common/models/transport_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

class TransportService {
  final Isar _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ═══════════════════════════════════════════════════════════════════
  // CREATE
  // ═══════════════════════════════════════════════════════════════════

  Future<int> createTransport(TransportModel transport) async {
    int transportId = 0;

    await _isar.writeTxn(() async {
      transportId = await _isar.transportModels.put(transport);
    });

    // Logging en dehors de la transaction
    await Future.delayed(Duration.zero);
    await _syncTracking
        .logChange(
          table: SyncTable.TransportModel,
          action: SyncAction.insert,
          recordId: transportId,
          data: transport,
        )
        .catchError((e) => debugPrint('❌ Erreur log createTransport: $e'));

    return transportId;
  }

  // ═══════════════════════════════════════════════════════════════════
  // READ
  // ═══════════════════════════════════════════════════════════════════

  Future<List<TransportModel>> getAllTransports() async {
    final transports = await _isar.transportModels.where().findAll();
    transports.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return transports;
  }

  Future<TransportModel?> getTransport(int id) async {
    return await _isar.transportModels.get(id);
  }

  Future<TransportModel?> getTransportByLinkedId(int linkedToId) async {
    try {
      return await _isar.transportModels.filter().linkedToIdEqualTo(linkedToId).findFirst();
    } catch (e) {
      debugPrint('❌ Erreur getTransportByLinkedId: $e');
      return null;
    }
  }

  Future<List<TransportModel>> getTransportsByLinkedIds(List<int> linkedToIds) async {
    if (linkedToIds.isEmpty) return [];

    try {
      return await _isar.transportModels
          .filter()
          .anyOf(linkedToIds, (q, linkedId) => q.linkedToIdEqualTo(linkedId))
          .findAll();
    } catch (e) {
      debugPrint('❌ Erreur getTransportsByLinkedIds: $e');
      return [];
    }
  }

  Future<bool> hasTransport(int linkedToId) async {
    try {
      final count = await _isar.transportModels.filter().linkedToIdEqualTo(linkedToId).count();
      return count > 0;
    } catch (e) {
      debugPrint('❌ Erreur hasTransport: $e');
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // UPDATE
  // ═══════════════════════════════════════════════════════════════════

  Future<void> updateTransport(TransportModel transport) async {
    await _isar.writeTxn(() async {
      await _isar.transportModels.put(transport);
    });

    // Logging apres la transaction
    await Future.delayed(Duration.zero);
    await _syncTracking
        .logChange(
          table: SyncTable.TransportModel,
          action: SyncAction.update,
          recordId: transport.id,
          data: transport,
        )
        .catchError((e) => debugPrint('❌ Erreur log updateTransport: $e'));
  }

  // ═══════════════════════════════════════════════════════════════════
  // DELETE
  // ═══════════════════════════════════════════════════════════════════

  Future<void> deleteTransport(int id) async {
    TransportModel? transportToLog;

    await _isar.writeTxn(() async {
      final transport = await _isar.transportModels.get(id);
      if (transport == null) return;

      transportToLog = transport;
      await _isar.transportModels.delete(id);
    });

    if (transportToLog != null) {
      await Future.delayed(Duration.zero);
      await _syncTracking
          .logChange(
            table: SyncTable.TransportModel,
            action: SyncAction.delete,
            recordId: id,
            data: transportToLog!,
          )
          .catchError((e) => debugPrint('❌ Erreur log deleteTransport: $e'));
    }
  }

  /// Supprimer le transport lie à une commande
  Future<void> deleteTransportByLinkedId(int linkedToId) async {
    TransportModel? transportToLog;

    await _isar.writeTxn(() async {
      final transport =
          await _isar.transportModels.filter().linkedToIdEqualTo(linkedToId).findFirst();

      if (transport != null) {
        transportToLog = transport;
        await _isar.transportModels.delete(transport.id);
      }
    });

    if (transportToLog != null) {
      await Future.delayed(Duration.zero);
      await _syncTracking
          .logChange(
            table: SyncTable.TransportModel,
            action: SyncAction.delete,
            recordId: transportToLog!.id,
            data: transportToLog!,
          )
          .catchError((e) => debugPrint('❌ Erreur log deleteTransportByLinkedId: $e'));
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════════

  Future<String> generateTransportNumber() async {
    final count = await _isar.transportModels.count();
    final year = DateTime.now().year.toString().substring(2);
    return 'TRANS$year-${(count + 1).toString().padLeft(4, '0')}';
  }

  // ═══════════════════════════════════════════════════════════════════
  // STATISTICS
  // ═══════════════════════════════════════════════════════════════════

  Future<double> getTotalTransportCost() async {
    final transports = await getAllTransports();
    return transports.fold<double>(0, (sum, t) => sum + t.cost);
  }

  Future<double> getTransportCostByPeriod(DateTime start, DateTime end) async {
    final transports = await _isar.transportModels.filter().createdAtBetween(start, end).findAll();
    return transports.fold<double>(0, (sum, t) => sum + t.cost);
  }
}
