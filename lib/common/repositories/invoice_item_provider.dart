import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/isar/invoice_item_service.dart';

import '../models/invoice_item_model.dart';

class InvoiceItemProvider extends ChangeNotifier {
  final InvoiceItemService _service = InvoiceItemService();

  List<InvoiceItemModel> _items = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<InvoiceItemModel> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// CHARGER LES ITEMS D'UNE FACTURE
  Future<void> loadItems(int invoiceId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await _service.getItems(invoiceId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// AJOUTER UN ITEM
  Future<void> addItem(InvoiceItemModel item) async {
    try {
      await _service.addItem(item);
      await loadItems(item.invoiceId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// CALCULER TOTAL DES ITEMS
  double calculateTotal() {
    return _items.fold<double>(0, (sum, item) => sum + item.total);
  }

  /// VIDER LA LISTE (utile apres creation facture)
  void clearItems() {
    _items = [];
    notifyListeners();
  }
}
