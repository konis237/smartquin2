import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/isar/inventory_service.dart';
import 'package:flutter_application_1/services/isar/product_service.dart';

import '../models/inventory_model.dart';

/// Provider pour la gestion des inventaires
/// Gere l'etat et les operations liees aux inventaires
class InventoryProvider extends ChangeNotifier {
  final InventoryService _inventoryService;
  final ProductService _productService;

  // etat
  List<InventoryModel> _inventories = [];
  InventoryModel? _currentInventory;
  bool _isLoading = false;
  String? _error;

  InventoryProvider(this._inventoryService, this._productService);

  // Getters
  List<InventoryModel> get inventories => _inventories;
  InventoryModel? get currentInventory => _currentInventory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ==========================================
  // 1. CHARGER TOUS LES INVENTAIRES
  // ==========================================

  /// Charge tous les inventaires depuis la base de donnees
  ///
  /// Utilisation dans initState:
  /// ```dart
  /// @override
  /// void initState() {
  ///   super.initState();
  ///   Future.microtask(() {
  ///     context.read<InventoryProvider>().loadInventories();
  ///   });
  /// }
  /// ```
  Future<void> loadInventories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _inventories = await _inventoryService.getAllInventories();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint('Erreur loadInventories: $e');
    }
  }

  // ==========================================
  // 2. CReER UN NOUVEL INVENTAIRE
  // ==========================================

  Future<bool> createInventory({required String responsable}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Recuperer tous les produits
      final products = await _productService.getAllProducts();

      if (products.isEmpty) {
        _error = 'Aucun produit à inventorier';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Creer l'inventaire
      _currentInventory = await _inventoryService.createInventory(
        responsable: responsable,
        products: products,
      );

      // Recharger la liste
      await loadInventories();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint('Erreur createInventory: $e');
      return false;
    }
  }

  // ==========================================
  // 3. CHARGER UN INVENTAIRE SPeCIFIQUE
  // ==========================================

  /// Charge un inventaire specifique par son ID
  ///
  /// Exemple:
  /// ```dart
  /// await context.read<InventoryProvider>().loadInventory(1);
  /// ```
  Future<void> loadInventory(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentInventory = await _inventoryService.getInventoryById(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint('Erreur loadInventory: $e');
    }
  }

  // ==========================================
  // 4. METTRE À JOUR UN ITEM D'INVENTAIRE
  // ==========================================

  /// Met à jour le stock reel d'un produit dans l'inventaire en cours
  ///
  /// Exemple:
  /// ```dart
  /// await context.read<InventoryProvider>().updateInventoryItem(
  ///   productId: 5,
  ///   realStock: 95,
  /// );
  /// ```
  Future<void> updateInventoryItem({
    required int productId,
    required double realStock,
  }) async {
    if (_currentInventory == null) {
      _error = 'Aucun inventaire en cours';
      notifyListeners();
      return;
    }

    try {
      await _inventoryService.updateInventoryItem(
        inventoryId: _currentInventory!.id,
        productId: productId,
        realStock: realStock,
      );

      // Recharger l'inventaire courant
      await loadInventory(_currentInventory!.id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      debugPrint('Erreur updateInventoryItem: $e');
    }
  }

  // ==========================================
  // 5. VALIDER L'INVENTAIRE
  // ==========================================

  /// Valide l'inventaire en cours et applique les ajustements si demande
  ///
  /// Exemple:
  /// ```dart
  /// await context.read<InventoryProvider>().validateInventory(
  ///   applyAdjustments: true,
  /// );
  /// ```
  Future<bool> validateInventory({bool applyAdjustments = false}) async {
    if (_currentInventory == null) {
      _error = 'Aucun inventaire en cours';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _inventoryService.validateInventory(
        inventoryId: _currentInventory!.id,
        applyAdjustments: applyAdjustments,
      );

      // Recharger les inventaires
      await loadInventories();

      _currentInventory = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint('Erreur validateInventory: $e');
      return false;
    }
  }

  // ==========================================
  // 6. ANNULER L'INVENTAIRE
  // ==========================================

  /// Annule l'inventaire en cours
  ///
  /// Exemple:
  /// ```dart
  /// await context.read<InventoryProvider>().cancelInventory();
  /// ```
  Future<bool> cancelInventory() async {
    if (_currentInventory == null) {
      _error = 'Aucun inventaire en cours';
      notifyListeners();
      return false;
    }

    try {
      await _inventoryService.cancelInventory(_currentInventory!.id);

      // Recharger les inventaires
      await loadInventories();

      _currentInventory = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      debugPrint('Erreur cancelInventory: $e');
      return false;
    }
  }

  // ==========================================
  // 7. SUPPRIMER UN INVENTAIRE
  // ==========================================

  /// Supprime definitivement un inventaire
  ///
  /// Exemple:
  /// ```dart
  /// await context.read<InventoryProvider>().deleteInventory(1);
  /// ```
  Future<bool> deleteInventory(int id) async {
    try {
      await _inventoryService.deleteInventory(id);

      // Recharger les inventaires
      await loadInventories();

      if (_currentInventory?.id == id) {
        _currentInventory = null;
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      debugPrint('Erreur deleteInventory: $e');
      return false;
    }
  }

  // ==========================================
  // 8. FILTRER PAR STATUT
  // ==========================================

  /// Filtre les inventaires par statut
  ///
  /// Exemple:
  /// ```dart
  /// await context.read<InventoryProvider>().filterByStatus(
  ///   InventoryStatus.validated,
  /// );
  /// ```
  Future<void> filterByStatus(InventoryStatus status) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _inventories = await _inventoryService.getInventoriesByStatus(status);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint('Erreur filterByStatus: $e');
    }
  }

  // ==========================================
  // 9. FILTRER PAR PeRIODE
  // ==========================================

  /// Filtre les inventaires par periode
  ///
  /// Exemple:
  /// ```dart
  /// final start = DateTime(2025, 1, 1);
  /// final end = DateTime(2025, 12, 31);
  /// await context.read<InventoryProvider>().filterByPeriod(start, end);
  /// ```
  Future<void> filterByPeriod(DateTime startDate, DateTime endDate) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _inventories = await _inventoryService.getInventoriesByPeriod(
        startDate,
        endDate,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint('Erreur filterByPeriod: $e');
    }
  }

  // ==========================================
  // 10. OBTENIR LA FIABILITe DU STOCK
  // ==========================================

  /// Calcule la fiabilite du stock basee sur les derniers inventaires
  ///
  /// Exemple:
  /// ```dart
  /// final reliability = await context.read<InventoryProvider>()
  ///     .getStockReliability();
  /// debugPrint('Fiabilite: ${reliability.toStringAsFixed(1)}%');
  /// ```
  Future<double> getStockReliability({int lastInventoriesCount = 3}) async {
    try {
      return await _inventoryService.calculateStockReliability(
        lastInventoriesCount: lastInventoriesCount,
      );
    } catch (e) {
      debugPrint('Erreur getStockReliability: $e');
      return 0.0;
    }
  }

  // ==========================================
  // 11. OBTENIR LE DERNIER INVENTAIRE
  // ==========================================

  /// Retourne le dernier inventaire effectue
  ///
  /// Exemple:
  /// ```dart
  /// final last = await context.read<InventoryProvider>().getLastInventory();
  /// ```
  Future<InventoryModel?> getLastInventory() async {
    try {
      return await _inventoryService.getLastInventory();
    } catch (e) {
      debugPrint('Erreur getLastInventory: $e');
      return null;
    }
  }

  // ==========================================
  // 12. OBTENIR LES ITEMS AVEC eCARTS
  // ==========================================

  /// Retourne uniquement les produits avec des ecarts pour un inventaire
  ///
  /// Exemple:
  /// ```dart
  /// final items = await context.read<InventoryProvider>()
  ///     .getItemsWithDifference(1);
  /// ```
  Future<List<InventoryItem>> getItemsWithDifference(int inventoryId) async {
    try {
      return await _inventoryService.getItemsWithDifference(inventoryId);
    } catch (e) {
      debugPrint('Erreur getItemsWithDifference: $e');
      return [];
    }
  }

  // ==========================================
  // 13. ReINITIALISER L'INVENTAIRE COURANT
  // ==========================================

  /// Reinitialise l'inventaire courant
  ///
  /// Exemple:
  /// ```dart
  /// context.read<InventoryProvider>().clearCurrentInventory();
  /// ```
  void clearCurrentInventory() {
    _currentInventory = null;
    notifyListeners();
  }

  // ==========================================
  // 14. OBTENIR LE NOMBRE D'INVENTAIRES
  // ==========================================

  /// Retourne le nombre total d'inventaires
  ///
  /// Exemple:
  /// ```dart
  /// final count = context.watch<InventoryProvider>().inventoryCount;
  /// ```
  int get inventoryCount => _inventories.length;

  // ==========================================
  // 15. OBTENIR LES INVENTAIRES EN COURS
  // ==========================================

  /// Retourne les inventaires en cours (non valides)
  ///
  /// Exemple:
  /// ```dart
  /// final inProgress = context.watch<InventoryProvider>()
  ///     .inventoriesInProgress;
  /// ```
  List<InventoryModel> get inventoriesInProgress {
    return _inventories.where((inv) => inv.status == InventoryStatus.inProgress).toList();
  }

  // ==========================================
  // 16. OBTENIR LES INVENTAIRES VALIDeS
  // ==========================================

  /// Retourne les inventaires valides
  ///
  /// Exemple:
  /// ```dart
  /// final validated = context.watch<InventoryProvider>()
  ///     .validatedInventories;
  /// ```
  List<InventoryModel> get validatedInventories {
    return _inventories.where((inv) => inv.status == InventoryStatus.validated).toList();
  }

  // ==========================================
  // 17. VeRIFIER SI UN INVENTAIRE EST COMPLET
  // ==========================================

  /// Verifie si tous les produits ont ete comptes
  ///
  /// Exemple:
  /// ```dart
  /// final isComplete = context.watch<InventoryProvider>()
  ///     .isInventoryComplete;
  /// ```
  bool get isInventoryComplete {
    if (_currentInventory == null) return false;
    return _currentInventory!.scannedCount == _currentInventory!.totalCount;
  }

  // ==========================================
  // 18. OBTENIR LE POURCENTAGE DE COMPLeTION
  // ==========================================

  /// Calcule le pourcentage de completion de l'inventaire courant
  ///
  /// Exemple:
  /// ```dart
  /// final progress = context.watch<InventoryProvider>()
  ///     .inventoryProgress;
  /// debugPrint('Progression: ${progress.toStringAsFixed(0)}%');
  /// ```
  double get inventoryProgress {
    if (_currentInventory == null || _currentInventory!.totalCount == 0) {
      return 0.0;
    }
    return (_currentInventory!.scannedCount / _currentInventory!.totalCount) * 100;
  }

  // ==========================================
  // 19. EFFACER L'ERREUR
  // ==========================================

  /// Efface le message d'erreur
  ///
  /// Exemple:
  /// ```dart
  /// context.read<InventoryProvider>().clearError();
  /// ```
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
