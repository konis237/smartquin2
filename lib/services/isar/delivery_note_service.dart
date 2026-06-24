import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/delivery_note_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

class DeliveryNoteService {
  final Isar _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ═══════════════════════════════════════════════════════════════════
  // CREATE
  // ═══════════════════════════════════════════════════════════════════

  Future<int> createDeliveryNote(DeliveryNoteModel deliveryNote) async {
    // 1️⃣ Capturer l'ID retourne pendant la transaction
    int noteId = 0;

    await _isar.writeTxn(() async {
      noteId = await _isar.deliveryNoteModels.put(deliveryNote);
      // ⚠️ Pas de logChange() ici — transaction toujours active
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.DeliveryNoteModel,
        action: SyncAction.insert,
        recordId: noteId,
        data: deliveryNote,
      );
    });

    return noteId;
  }

  // ═══════════════════════════════════════════════════════════════════
  // READ
  // ═══════════════════════════════════════════════════════════════════

  Future<List<DeliveryNoteModel>> getAllDeliveryNotes() async {
    final notes = await _isar.deliveryNoteModels.where().findAll();
    notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return notes;
  }

  Future<DeliveryNoteModel?> getDeliveryNote(int id) async {
    return await _isar.deliveryNoteModels.get(id);
  }

  Future<DeliveryNoteModel?> getDeliveryNoteByLinkedId(int linkedToId) async {
    try {
      return await _isar.deliveryNoteModels.filter().linkedToIdEqualTo(linkedToId).findFirst();
    } catch (e) {
      debugPrint('❌ Erreur getDeliveryNoteByLinkedId: $e');
      return null;
    }
  }

  Future<List<DeliveryNoteModel>> getDeliveryNotesByLinkedIds(List<int> linkedToIds) async {
    if (linkedToIds.isEmpty) return [];
    try {
      return await _isar.deliveryNoteModels
          .filter()
          .anyOf(linkedToIds, (q, linkedId) => q.linkedToIdEqualTo(linkedId))
          .findAll();
    } catch (e) {
      debugPrint('❌ Erreur getDeliveryNotesByLinkedIds: $e');
      return [];
    }
  }

  Future<bool> hasDeliveryNote(int linkedToId) async {
    try {
      final count = await _isar.deliveryNoteModels.filter().linkedToIdEqualTo(linkedToId).count();
      return count > 0;
    } catch (e) {
      debugPrint('❌ Erreur hasDeliveryNote: $e');
      return false;
    }
  }

  Future<List<DeliveryNoteModel>> getDeliveryNotesByStatus(DeliveryStatus status) async {
    return await _isar.deliveryNoteModels
        .filter()
        .statusEqualTo(status)
        .sortByCreatedAtDesc()
        .findAll();
  }

  // ═══════════════════════════════════════════════════════════════════
  // UPDATE
  // ═══════════════════════════════════════════════════════════════════

  Future<void> updateDeliveryNote(DeliveryNoteModel deliveryNote) async {
    // 1️⃣ ecriture dans la transaction
    await _isar.writeTxn(() async {
      await _isar.deliveryNoteModels.put(deliveryNote);
      // ⚠️ Pas de logChange() ici — transaction toujours active
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.DeliveryNoteModel,
        action: SyncAction.update,
        recordId: deliveryNote.id,
        data: deliveryNote,
      );
    });
  }

  Future<void> markAsDelivered(int id) async {
    // 1️⃣ Capturer la note modifiee pendant la transaction
    DeliveryNoteModel? updatedNote;

    await _isar.writeTxn(() async {
      final note = await _isar.deliveryNoteModels.get(id);
      if (note == null) return;

      note.status = DeliveryStatus.delivered;
      await _isar.deliveryNoteModels.put(note);
      updatedNote = note;
      // ⚠️ Pas de logChange() ici — transaction toujours active
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    if (updatedNote != null) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.DeliveryNoteModel,
          action: SyncAction.update,
          recordId: id,
          data: updatedNote,
        );
      });
    }
  }

  Future<void> cancelDelivery(int id) async {
    // 1️⃣ Capturer la note modifiee pendant la transaction
    DeliveryNoteModel? updatedNote;

    await _isar.writeTxn(() async {
      final note = await _isar.deliveryNoteModels.get(id);
      if (note == null) return;

      note.status = DeliveryStatus.cancelled;
      await _isar.deliveryNoteModels.put(note);
      updatedNote = note;
      // ⚠️ Pas de logChange() ici — transaction toujours active
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    if (updatedNote != null) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.DeliveryNoteModel,
          action: SyncAction.update,
          recordId: id,
          data: updatedNote,
        );
      });
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // DELETE
  // ═══════════════════════════════════════════════════════════════════

  Future<void> deleteDeliveryNote(int id) async {
    // 1️⃣ Capturer la note AVANT suppression pendant la transaction
    DeliveryNoteModel? deletedNote;

    await _isar.writeTxn(() async {
      deletedNote = await _isar.deliveryNoteModels.get(id);
      if (deletedNote == null) return;

      await _isar.deliveryNoteModels.delete(id);
      // ⚠️ Pas de logChange() ici — transaction toujours active
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    if (deletedNote != null) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.DeliveryNoteModel,
          action: SyncAction.delete,
          recordId: id,
          data: deletedNote,
        );
      });
    }
  }

  Future<void> deleteDeliveryNoteByLinkedId(int linkedToId) async {
    // 1️⃣ Capturer la note AVANT suppression pendant la transaction
    DeliveryNoteModel? deletedNote;

    await _isar.writeTxn(() async {
      final note =
          await _isar.deliveryNoteModels.filter().linkedToIdEqualTo(linkedToId).findFirst();

      if (note == null) return;

      await _isar.deliveryNoteModels.delete(note.id);
      deletedNote = note;
      // ⚠️ Pas de logChange() ici — transaction toujours active
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    if (deletedNote != null) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.DeliveryNoteModel,
          action: SyncAction.delete,
          recordId: deletedNote!.id,
          data: deletedNote,
        );
      });
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════════

  Future<String> generateDeliveryNumber() async {
    final count = await _isar.deliveryNoteModels.count();
    final year = DateTime.now().year.toString().substring(2);
    return 'BL$year-${(count + 1).toString().padLeft(4, '0')}';
  }

  // ═══════════════════════════════════════════════════════════════════
  // STATISTICS
  // ═══════════════════════════════════════════════════════════════════

  Future<int> getPendingDeliveriesCount() async {
    return await _isar.deliveryNoteModels.filter().statusEqualTo(DeliveryStatus.pending).count();
  }

  Future<int> getDeliveredCount() async {
    return await _isar.deliveryNoteModels.filter().statusEqualTo(DeliveryStatus.delivered).count();
  }
}
