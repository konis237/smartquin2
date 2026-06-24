import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/delivery_note_model.dart';
import 'package:flutter_application_1/services/isar/delivery_note_service.dart';

class DeliveryNoteProvider extends ChangeNotifier {
  final DeliveryNoteService _deliveryNoteService = DeliveryNoteService();

  // STATE
  List<DeliveryNoteModel> _deliveryNotes = [];
  DeliveryNoteModel? _selectedDeliveryNote;
  bool _isLoading = false;
  String? _error;

  // GETTERS
  List<DeliveryNoteModel> get deliveryNotes => _deliveryNotes;
  DeliveryNoteModel? get selectedDeliveryNote => _selectedDeliveryNote;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ═══════════════════════════════════════════════════════════════════
  // LOAD
  // ═══════════════════════════════════════════════════════════════════

  Future<void> loadAllDeliveryNotes() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _deliveryNotes = await _deliveryNoteService.getAllDeliveryNotes();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDeliveryNote(int id) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _selectedDeliveryNote = await _deliveryNoteService.getDeliveryNote(id);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Charger le bon de livraison lie à une commande
  Future<DeliveryNoteModel?> loadDeliveryNoteByLinkedId(int linkedToId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final note = await _deliveryNoteService.getDeliveryNoteByLinkedId(linkedToId);

      if (note != null) {
        _selectedDeliveryNote = note;
      }

      _isLoading = false;
      notifyListeners();

      return note;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Obtenir le bon de livraison lie (sans changer le state)
  Future<DeliveryNoteModel?> getDeliveryNoteByLinkedId(int linkedToId) async {
    try {
      return await _deliveryNoteService.getDeliveryNoteByLinkedId(linkedToId);
    } catch (e) {
      debugPrint('❌ Erreur getDeliveryNoteByLinkedId: $e');
      return null;
    }
  }

  /// Verifier si une commande a un bon de livraison
  Future<bool> hasDeliveryNote(int linkedToId) async {
    try {
      return await _deliveryNoteService.hasDeliveryNote(linkedToId);
    } catch (e) {
      debugPrint('❌ Erreur hasDeliveryNote: $e');
      return false;
    }
  }

  /// Charger plusieurs bons de livraison pour une liste de commandes
  Future<Map<int, DeliveryNoteModel>> loadDeliveryNotesForOrders(List<int> orderIds) async {
    try {
      final notes = await _deliveryNoteService.getDeliveryNotesByLinkedIds(orderIds);

      // Creer un Map pour acces rapide
      final noteMap = <int, DeliveryNoteModel>{};
      for (var note in notes) {
        noteMap[note.linkedToId] = note;
      }

      return noteMap;
    } catch (e) {
      debugPrint('❌ Erreur loadDeliveryNotesForOrders: $e');
      return {};
    }
  }

  Future<void> loadDeliveryNotesByStatus(DeliveryStatus status) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _deliveryNotes = await _deliveryNoteService.getDeliveryNotesByStatus(status);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // CREATE
  // ═══════════════════════════════════════════════════════════════════

  Future<bool> createDeliveryNote(DeliveryNoteModel deliveryNote) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final noteId = await _deliveryNoteService.createDeliveryNote(deliveryNote);
      await loadDeliveryNote(noteId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // UPDATE
  // ═══════════════════════════════════════════════════════════════════

  Future<bool> updateDeliveryNote(DeliveryNoteModel deliveryNote) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _deliveryNoteService.updateDeliveryNote(deliveryNote);
      await loadAllDeliveryNotes();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> markAsDelivered(int id) async {
    try {
      await _deliveryNoteService.markAsDelivered(id);
      await loadAllDeliveryNotes();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelDelivery(int id) async {
    try {
      await _deliveryNoteService.cancelDelivery(id);
      await loadAllDeliveryNotes();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // DELETE
  // ═══════════════════════════════════════════════════════════════════

  Future<bool> deleteDeliveryNote(int id) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _deliveryNoteService.deleteDeliveryNote(id);
      await loadAllDeliveryNotes();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════════

  Future<String> generateDeliveryNumber() async {
    return await _deliveryNoteService.generateDeliveryNumber();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelection() {
    _selectedDeliveryNote = null;
    notifyListeners();
  }
}
