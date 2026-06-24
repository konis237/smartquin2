import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/supplier_order_item_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_model.dart';
import 'package:flutter_application_1/services/isar/supplier_order_service.dart';

class SupplierOrderProvider extends ChangeNotifier {
  final SupplierOrderService _orderService = SupplierOrderService();

  // STATE
  List<SupplierOrderModel> _orders = [];
  SupplierOrderModel? _selectedOrder;
  List<SupplierOrderItemModel> _orderItems = [];
  bool _isLoading = false;
  String? _error;

  // GETTERS
  List<SupplierOrderModel> get orders => _orders;
  SupplierOrderModel? get selectedOrder => _selectedOrder;
  List<SupplierOrderItemModel> get orderItems => _orderItems;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // LOAD METHODS
  Future<void> loadAllOrders() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _orders = await _orderService.getAllOrders();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      debugPrint(_error);
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadOrder(int id) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _selectedOrder = await _orderService.getOrder(id);

      if (_selectedOrder != null) {
        await loadOrderItems(id);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> linkTransport(int orderId, int transportId) async {
    try {
      await _orderService.linkTransport(orderId, transportId);

      // Recharger la commande
      await loadOrder(orderId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadOrderItems(int orderId) async {
    try {
      _orderItems = await _orderService.getOrderItems(orderId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadClientOrders(int clientId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _orders = await _orderService.getOrdersByClient(clientId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSupplierOrders(int supplierId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _orders = await _orderService.getOrdersBySupplier(supplierId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> filterByPeriod(DateTime start, DateTime end) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _orders = await _orderService.getOrdersByPeriod(start, end);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // CREATE
  Future<bool> createOrder(
    SupplierOrderModel order,
    List<SupplierOrderItemModel> items,
  ) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final orderId = await _orderService.createOrder(order, items);

      // Recharger la liste
      await loadAllOrders();

      // Charger la commande creee
      await loadOrder(orderId);

      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('erreur ; $_error');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // delete
// DELETE
  Future<bool> deleteOrder(int id, List<SupplierOrderItemModel> items) async {
    try {
      debugPrint('🗑️ [SupplierOrderProvider] Debut suppression commande $id');
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _orderService.deleteOrders(id, items);
      debugPrint('✅ [SupplierOrderProvider] Commande supprimee du service');

      // Recharger la liste des commandes
      await loadAllOrders();
      debugPrint('✅ [SupplierOrderProvider] Liste rechargee');

      // Effacer la selection si c'etait la commande selectionnee
      if (_selectedOrder?.id == id) {
        _selectedOrder = null;
        _orderItems = [];
        debugPrint('🧹 [SupplierOrderProvider] Selection effacee');
      }

      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ [SupplierOrderProvider] Erreur suppression: $_error');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // UPDATE
  Future<bool> updateOrder(SupplierOrderModel order) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _orderService.updateOrder(order);
      await loadAllOrders();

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

  Future<bool> updateOrderStatus(int orderId, OrderStatus newStatus) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await loadOrder(orderId);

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

  // Future<bool> updateClientPayment(
  //   int orderId,
  //   PaymentStatus status,
  //   double paidAmount,
  // ) async {
  //   try {
  //     _isLoading = true;
  //     _error = null;
  //     notifyListeners();

  //     await _orderService.updateClientPayment(orderId, status, paidAmount);
  //     await loadOrder(orderId);
  //     _isLoading = false;
  //     notifyListeners();
  //     return true;
  //   } catch (e) {
  //     _error = e.toString();
  //     _isLoading = false;
  //     notifyListeners();
  //     return false;
  //   }
  // }

  // Future<bool> updateSupplierPayment(
  //   int orderId,
  //   PaymentStatus status,
  //   double paidAmount,
  // ) async {
  //   try {
  //     _isLoading = true;
  //     _error = null;
  //     notifyListeners();

  //     await _orderService.updateSupplierPayment(orderId, status, paidAmount);
  //     await loadOrder(orderId);

  //     _isLoading = false;
  //     notifyListeners();

  //     return true;
  //   } catch (e) {
  //     _error = e.toString();
  //     _isLoading = false;
  //     notifyListeners();
  //     return false;
  //   }
  // }

  // HELPERS
  Future<String> generateOrderNumber() async {
    return await _orderService.generateOrderNumber();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelection() {
    _selectedOrder = null;
    _orderItems = [];
    notifyListeners();
  }
}
