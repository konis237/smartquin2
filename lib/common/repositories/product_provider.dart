import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/isar/product_service.dart';

import '../models/product_model.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _service = ProductService();

  List<ProductModel> _products = [];
  bool _isLoading = false;
  String? _error;
  List<ProductModel> _filteredProducts = [];

  // Nouveau Getter pour l'affichage
  List<ProductModel> get displayProducts =>
      _filteredProducts.isEmpty && _error == null ? _products : _filteredProducts;

  // Getters
  List<ProductModel> get products => _products;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void filterProducts(String query) {
    if (query.isEmpty) {
      _filteredProducts = [];
    } else {
      _filteredProducts =
          _products.where((p) => p.name.toLowerCase().contains(query.toLowerCase())).toList();
    }
    notifyListeners();
  }

  /// CHARGER TOUS LES PRODUITS
  Future<void> loadProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _service.getAllProducts();

      _filteredProducts = [];
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// TRIER LES PRODUITS
  void sortProducts(String sortType) {
    switch (sortType) {
      case 'name_asc':
        _products.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'name_desc':
        _products.sort((a, b) => b.name.compareTo(a.name));
        break;
      case 'price_asc':
        _products.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        _products.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'stock_asc':
        _products.sort((a, b) => a.stock.compareTo(b.stock));
        break;
      case 'stock_desc':
        _products.sort((a, b) => b.stock.compareTo(a.stock));
        break;
    }
    notifyListeners();
  }

  /// AJOUTER UN PRODUIT
  Future<void> addProduct(ProductModel product) async {
    try {
      await _service.createProduct(product);
      await loadProducts(); // Recharger la liste
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// METTRE À JOUR UN PRODUIT
  Future<void> updateProduct(ProductModel product) async {
    try {
      await _service.updateProduct(product);
      await loadProducts();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// SUPPRIMER UN PRODUIT
  Future<void> deleteProduct(int id) async {
    try {
      await _service.deleteProduct(id);
      await loadProducts();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// RECHERCHER DES PRODUITS
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      return await _service.searchProducts(query);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// AJUSTER LE STOCK
  Future<void> adjustStock(int productId, double quantity) async {
    try {
      await _service.adjustStock(productId, quantity);
      await loadProducts();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// OBTENIR UN PRODUIT PAR ID
  Future<ProductModel?> getProductById(int id) async {
    try {
      return await _service.getProductById(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// EXPORT
  Future<String?> exportData() async {
    _isLoading = true;
    notifyListeners();
    try {
      final path = await _service.exportProductsToJson();
      _isLoading = false;
      notifyListeners();
      return path;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// IMPORT
  Future<bool> importData(String path) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _service.importProductsFromJson(path);
      await loadProducts(); // Recharger la liste apres import
      _isLoading = false;
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
