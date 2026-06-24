import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/transport_model.dart';
import 'package:flutter_application_1/services/isar/transport_service.dart';

class TransportProvider extends ChangeNotifier {
  final TransportService _transportService = TransportService();

  // STATE
  List<TransportModel> _transports = [];
  TransportModel? _selectedTransport;
  bool _isLoading = false;
  String? _error;

  // GETTERS
  List<TransportModel> get transports => _transports;
  TransportModel? get selectedTransport => _selectedTransport;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ═══════════════════════════════════════════════════════════════════
  // LOAD
  // ═══════════════════════════════════════════════════════════════════

  Future<void> loadAllTransports() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _transports = await _transportService.getAllTransports();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadTransport(int id) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _selectedTransport = await _transportService.getTransport(id);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// ✅ Charger le transport lie à une commande
  Future<TransportModel?> loadTransportByLinkedId(int linkedToId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final transport = await _transportService.getTransportByLinkedId(linkedToId);

      if (transport != null) {
        _selectedTransport = transport;
      }

      _isLoading = false;
      notifyListeners();

      return transport;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// ✅ Obtenir le transport lie (sans changer le state)
  Future<TransportModel?> getTransportByLinkedId(int linkedToId) async {
    try {
      return await _transportService.getTransportByLinkedId(linkedToId);
    } catch (e) {
      debugPrint('❌ Erreur getTransportByLinkedId: $e');
      return null;
    }
  }

  /// ✅ Verifier si une commande a un transport
  Future<bool> hasTransport(int linkedToId) async {
    try {
      return await _transportService.hasTransport(linkedToId);
    } catch (e) {
      debugPrint('❌ Erreur hasTransport: $e');
      return false;
    }
  }

  /// ✅ Charger plusieurs transports pour une liste de commandes
  Future<Map<int, TransportModel>> loadTransportsForOrders(List<int> orderIds) async {
    try {
      final transports = await _transportService.getTransportsByLinkedIds(orderIds);

      // Creer un Map pour acces rapide
      final transportMap = <int, TransportModel>{};
      for (var transport in transports) {
        transportMap[transport.linkedToId] = transport;
      }

      return transportMap;
    } catch (e) {
      debugPrint('❌ Erreur loadTransportsForOrders: $e');
      return {};
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // CREATE
  // ═══════════════════════════════════════════════════════════════════

  Future<bool> createTransport(TransportModel transport) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final transportId = await _transportService.createTransport(transport);
      await loadTransport(transportId);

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

  Future<bool> updateTransport(TransportModel transport) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _transportService.updateTransport(transport);
      await loadAllTransports();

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
  // DELETE
  // ═══════════════════════════════════════════════════════════════════

  Future<bool> deleteTransport(int id) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _transportService.deleteTransport(id);
      await loadAllTransports();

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

  /// ✅ Supprimer le transport lie à une commande
  Future<bool> deleteTransportByLinkedId(int linkedToId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _transportService.deleteTransportByLinkedId(linkedToId);
      await loadAllTransports();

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

  Future<String> generateTransportNumber() async {
    return await _transportService.generateTransportNumber();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelection() {
    _selectedTransport = null;
    notifyListeners();
  }
}
