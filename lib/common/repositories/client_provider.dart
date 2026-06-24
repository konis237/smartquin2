import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/services/isar/client_service.dart';

class ClientProvider extends ChangeNotifier {
  final ClientService _clientService = ClientService();

  // ═══════════════════════════════════════════════════════════════════
  // STATE
  // ═══════════════════════════════════════════════════════════════════

  List<ClientModel> _clients = [];
  ClientModel? _selectedClient;
  bool _isLoading = false;
  String? _error;

  // ═══════════════════════════════════════════════════════════════════
  // GETTERS
  // ═══════════════════════════════════════════════════════════════════

  List<ClientModel> get clients => _clients;
  ClientModel? get selectedClient => _selectedClient;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get totalClients => _clients.length;
  int get clientsWithDebt => _clients.where((c) => c.totalDebt > 0).length;
  double get totalDebtAllClients => _clients.fold<double>(0, (sum, c) => sum + c.totalDebt);

  // ═══════════════════════════════════════════════════════════════════
  // LOAD METHODS
  // ═══════════════════════════════════════════════════════════════════

  Future<void> loadClients() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _clients = await _clientService.getAllClients();
      debugPrint('les clients');
      debugPrint(_clients.length.toString());
      _clients.sort((a, b) => a.name.compareTo(b.name));

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadClient(int id) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _selectedClient = await _clientService.getClient(id);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteClient(int id) async {
    try {
      debugPrint('🗑️ [ClientProvider] Suppression client ID: $id');
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _clientService.deleteClient(id);
      debugPrint('✅ [ClientProvider] Client supprime du service');

      // Recharger la liste
      await loadClients();

      // Effacer la selection si c'etait le client selectionne
      if (_selectedClient?.id == id) {
        _selectedClient = null;
        debugPrint('🧹 [ClientProvider] Selection effacee');
      }

      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ [ClientProvider] Erreur suppression: $_error');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadActiveClients() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _clients = await _clientService.getActiveClients();
      _clients.sort((a, b) => a.name.compareTo(b.name));

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchClients(String query) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _clients = await _clientService.searchClients(query);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadClientsWithDebt() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _clients = await _clientService.getClientsWithDebt();
      _clients.sort((a, b) => b.totalDebt.compareTo(a.totalDebt));

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> filterByType(ClientType type) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _clients = await _clientService.getClientsByType(type);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // CREATE / UPDATE / DELETE
  // ═══════════════════════════════════════════════════════════════════

  Future<bool> createClient(ClientModel client) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _clientService.createClient(client);

      // Recharger la liste
      await loadClients();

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

  Future<bool> updateClient(ClientModel client) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _clientService.updateClient(client);

      // Recharger
      await loadClients();
      if (_selectedClient?.id == client.id) {
        _selectedClient = client;
      }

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

  Future<bool> deactivateClient(int id) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _clientService.deactivateClient(id);
      await loadClients();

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

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelection() {
    _selectedClient = null;
    notifyListeners();
  }
}
