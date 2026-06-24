import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/common/models/product_model.dart';

class CartItem {
  final ProductModel product;
  double quantity;

  CartItem({required this.product, required this.quantity});

  double get total => product.price * quantity;
}

class PendingOrder {
  final int orderNumber;
  final List<CartItem> items;
  final double total;
  final DateTime createdAt;

  PendingOrder({
    required this.orderNumber,
    required this.items,
    required this.total,
    required this.createdAt,
  });
}

class PendingOrdersProvider extends ChangeNotifier {
  static final PendingOrdersProvider _instance = PendingOrdersProvider._internal();
  factory PendingOrdersProvider() => _instance;
  PendingOrdersProvider._internal();

  final List<PendingOrder> _orders = [];
  int _nextOrderNumber = 1;

  List<PendingOrder> get orders => List.unmodifiable(_orders);
  int get count => _orders.length;

  void addOrder(List<CartItem> cartItems, double total) {
    // Copie profonde des items
    final cartCopy = cartItems.map((item) {
      final productCopy = ProductModel()
        ..id = item.product.id
        ..reference = item.product.reference
        ..name = item.product.name
        ..price = item.product.price
        ..stock = item.product.stock
        ..category = item.product.category
        ..minStockLevel = item.product.minStockLevel
        ..buyingPrice = item.product.buyingPrice;

      return CartItem(product: productCopy, quantity: item.quantity);
    }).toList();

    _orders.add(PendingOrder(
      orderNumber: _nextOrderNumber++,
      items: cartCopy,
      total: total,
      createdAt: DateTime.now(),
    ));

    notifyListeners();
  }

  void removeOrder(PendingOrder order) {
    _orders.remove(order);
    notifyListeners();
  }

  void clear() {
    _orders.clear();
    notifyListeners();
  }
}
