import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_item_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/services/isar/partnerCreditSaleService.dart';

class PartnerCreditSaleProvider extends ChangeNotifier {
  final PartnerCreditSaleService _saleService = PartnerCreditSaleService();

  List<PartnerCreditSaleModel> _sales = [];
  List<PartnerCreditSaleItemModel> _cartItems = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<PartnerCreditSaleModel> get sales => _sales;
  List<PartnerCreditSaleItemModel> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  // ── Dans PartnerCreditSaleProvider ──────────────────────────────────────────

// Map des paniers en attente : partnerId → liste des items
  final Map<String, List<PartnerCreditSaleItemModel>> _heldCarts = {};

  /// Retourne true si un panier en attente existe pour ce partenaire
  bool hasHeldCart(String partnerId) => _heldCarts.containsKey(partnerId);

  /// Nombre total de ventes en attente (tous partenaires)
  int get heldCartsCount => _heldCarts.length;

  /// Suspend le panier actuel et l'associe au partenaire donné
  void holdCart(String partnerId) {
    if (_cartItems.isEmpty) return;
    _heldCarts[partnerId] = List.from(_cartItems);
    clearCart();
    notifyListeners();
  }

  /// Reprend un panier en attente pour le partenaire donné
  void resumeCart(String partnerId) {
    final held = _heldCarts.remove(partnerId);
    if (held != null) {
      _cartItems = List.from(held);
      notifyListeners();
    }
  }

  /// Supprime un panier en attente sans le reprendre
  void discardHeldCart(String partnerId) {
    _heldCarts.remove(partnerId);
    notifyListeners();
  }

  /// Tous les paniers en attente (pour un éventuel écran de liste)
  Map<String, List<PartnerCreditSaleItemModel>> get heldCarts => Map.unmodifiable(_heldCarts);

  // Calculer le total du panier
  double get cartTotal => _cartItems.fold(0.0, (sum, item) => sum + item.total);

  // Ajouter un article au panier
  void addToCart(ProductModel product, double quantity, double price) {
    final existingIndex = _cartItems.indexWhere((item) => item.productId == product.id);

    if (existingIndex != -1) {
      // Mettre à jour la quantite
      _cartItems[existingIndex].quantite += quantity;
      _cartItems[existingIndex].total =
          _cartItems[existingIndex].quantite * _cartItems[existingIndex].prixUnitaire;
    } else {
      // Ajouter un nouvel article
      final item = PartnerCreditSaleItemModel()
        ..productId = product.id
        ..productName = product.name
        ..productReference = product.reference
        ..quantite = quantity
        ..prixUnitaire = price
        ..total = quantity * price;

      _cartItems.add(item);
    }
    notifyListeners();
  }

  // Retirer un article du panier
  void removeFromCart(int productId) {
    _cartItems.removeWhere((item) => item.productId == productId);
    notifyListeners();
  }

  // Mettre à jour la quantite d'un article
  void updateCartItemQuantity(int productId, double newQuantity) {
    final index = _cartItems.indexWhere((item) => item.productId == productId);
    if (index != -1) {
      _cartItems[index].quantite = newQuantity;
      _cartItems[index].total = newQuantity * _cartItems[index].prixUnitaire;
      notifyListeners();
    }
  }

  // Vider le panier
  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  // Creer une vente à credit
  Future<PartnerCreditSaleModel?> createCreditSale({
    required int partnerId,
    required String partnerName,
    required int userId,
    String? userName,
  }) async {
    if (_cartItems.isEmpty) {
      _errorMessage = 'Le panier est vide';
      notifyListeners();
      return null;
    }

    // ⭐ Snapshot immédiat + libération du panier actif AVANT le moindre await
    final itemsSnapshot = List<PartnerCreditSaleItemModel>.from(_cartItems);
    _cartItems = [];
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final sale = await _saleService.createCreditSale(
        partnerId: partnerId,
        partnerName: partnerName,
        items: itemsSnapshot, // figé, plus jamais touché après ce point
        userId: userId,
        userName: userName,
      );

      _sales.insert(0, sale);
      _isLoading = false;
      notifyListeners();
      return sale;
    } catch (e) {
      // on restitue le panier pour ne pas faire perdre la saisie à l'utilisateur
      _cartItems = itemsSnapshot;
      _errorMessage = 'Erreur lors de la creation: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Charger les ventes d'un partenaire
  Future<void> loadPartnerSales(int partnerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _sales = await _saleService.getPartnerSales(partnerId);
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // supprimer les ventes d'un partenaire
  Future<void> deletePartnerSales(int partnerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _saleService.deleteCreditSale(partnerId);
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger les ventes non soldees
  Future<void> loadUnpaidSales(int partnerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _sales = await _saleService.getUnpaidSales(partnerId);
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger toutes les ventes
  Future<void> loadAllSales() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _sales = await _saleService.getAllSales();
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger les ventes par periode
  Future<void> loadSalesByPeriod(DateTime start, DateTime end) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _sales = await _saleService.getSalesByPeriod(start, end);
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Recuperer les lignes d'une vente
  Future<List<PartnerCreditSaleItemModel>> getSaleItems(int saleId) async {
    try {
      return await _saleService.getSaleItems(saleId);
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement des articles: $e';
      notifyListeners();
      return [];
    }
  }
}
