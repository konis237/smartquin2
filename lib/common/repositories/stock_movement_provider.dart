import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/isar/stock_movement_service.dart';

import '../models/stock_movement_model.dart';

class StockMovementProvider extends ChangeNotifier {
  final StockMovementService _service = StockMovementService();

  /// CHARGER TOUS LES PRODUITS
  Future<void> loadMouvement() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _movements = await _service.getAllMouvements();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  List<StockMovementModel> _movements = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<StockMovementModel> get movements => _movements;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// CHARGER LES MOUVEMENTS D'UN PRODUIT
  Future<void> loadMovements(int productId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _movements = await _service.getMovements(productId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// AJOUTER UN MOUVEMENT
  Future<void> addMovement(StockMovementModel movement) async {
    try {
      await _service.addMovement(movement);
      await loadMovements(movement.productId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// VIDER LA LISTE
  void clearMovements() {
    _movements = [];
    notifyListeners();
  }
}
