import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/isar/invoice_item_service.dart';
import 'package:flutter_application_1/services/isar/invoice_service.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/isar/partnerPaymentService.dart';
import 'package:isar/isar.dart';

import '../models/invoice_model.dart';

class InvoiceProvider extends ChangeNotifier {
  final Isar _isar = IsarService.instance;

  final InvoiceService _service = InvoiceService();
  final InvoiceItemService _itemService = InvoiceItemService();
  final PartnerPaymentService _payementservice = PartnerPaymentService();
  Map<String, dynamic>? _mostSoldProductWeek;
  Map<String, dynamic>? _mostSoldProductMonth;
  Map<String, dynamic>? _mostSoldProductYear;

  Map<String, dynamic>? _mostProfitableProductWeek;
  Map<String, dynamic>? _mostProfitableProductMonth;
  Map<String, dynamic>? _mostProfitableProductYear;

  List<Map<String, dynamic>> _topSellingProducts = [];
  List<Map<String, dynamic>> _topProfitableProducts = [];

  // Getters
  Map<String, dynamic>? get mostSoldProductWeek => _mostSoldProductWeek;
  Map<String, dynamic>? get mostSoldProductMonth => _mostSoldProductMonth;
  Map<String, dynamic>? get mostSoldProductYear => _mostSoldProductYear;

  Map<String, dynamic>? get mostProfitableProductWeek => _mostProfitableProductWeek;
  Map<String, dynamic>? get mostProfitableProductMonth => _mostProfitableProductMonth;
  Map<String, dynamic>? get mostProfitableProductYear => _mostProfitableProductYear;

  List<Map<String, dynamic>> get topSellingProducts => _topSellingProducts;
  List<Map<String, dynamic>> get topProfitableProducts => _topProfitableProducts;
  // ==========================================
  // 📊 NOUVELLES MeTHODES : ANALYSES PRODUITS
  // ==========================================

  /// Charger le produit le plus vendu de la semaine
  Future<void> loadMostSoldProductWeek() async {
    try {
      final now = DateTime.now();
      final monday = now.subtract(Duration(days: now.weekday - 1));
      final startOfWeek = DateTime(monday.year, monday.month, monday.day);
      final endOfWeek = startOfWeek.add(const Duration(days: 7));

      _mostSoldProductWeek = await _itemService.getMostSoldProductByQuantity(
        startDate: startOfWeek,
        endDate: endOfWeek,
      );

      notifyListeners();
    } catch (e) {
      debugPrint('❌ Erreur loadMostSoldProductWeek: $e');
    }
  }

  /// Charger le produit le plus vendu du mois
  Future<void> loadMostSoldProductMonth() async {
    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 1);

      _mostSoldProductMonth = await _itemService.getMostSoldProductByQuantity(
        startDate: startOfMonth,
        endDate: endOfMonth,
      );

      notifyListeners();
    } catch (e) {
      debugPrint('❌ Erreur loadMostSoldProductMonth: $e');
    }
  }

  /// Charger le produit le plus vendu de l'annee
  Future<void> loadMostSoldProductYear() async {
    try {
      final now = DateTime.now();
      final startOfYear = DateTime(now.year, 1, 1);
      final endOfYear = DateTime(now.year + 1, 1, 1);

      _mostSoldProductYear = await _itemService.getMostSoldProductByQuantity(
        startDate: startOfYear,
        endDate: endOfYear,
      );

      notifyListeners();
    } catch (e) {
      debugPrint('❌ Erreur loadMostSoldProductYear: $e');
    }
  }

  /// Charger le produit le plus rentable de la semaine
  Future<void> loadMostProfitableProductWeek() async {
    try {
      final now = DateTime.now();
      final monday = now.subtract(Duration(days: now.weekday - 1));
      final startOfWeek = DateTime(monday.year, monday.month, monday.day);
      final endOfWeek = startOfWeek.add(const Duration(days: 7));

      _mostProfitableProductWeek = await _itemService.getMostProfitableProduct(
        startDate: startOfWeek,
        endDate: endOfWeek,
      );

      notifyListeners();
    } catch (e) {
      debugPrint('❌ Erreur loadMostProfitableProductWeek: $e');
    }
  }

  /// Charger le produit le plus rentable du mois
  Future<void> loadMostProfitableProductMonth() async {
    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 1);

      _mostProfitableProductMonth = await _itemService.getMostProfitableProduct(
        startDate: startOfMonth,
        endDate: endOfMonth,
      );

      notifyListeners();
    } catch (e) {
      debugPrint('❌ Erreur loadMostProfitableProductMonth: $e');
    }
  }

  /// Charger le produit le plus rentable de l'annee
  Future<void> loadMostProfitableProductYear() async {
    try {
      final now = DateTime.now();
      final startOfYear = DateTime(now.year, 1, 1);
      final endOfYear = DateTime(now.year + 1, 1, 1);

      _mostProfitableProductYear = await _itemService.getMostProfitableProduct(
        startDate: startOfYear,
        endDate: endOfYear,
      );

      notifyListeners();
    } catch (e) {
      debugPrint('❌ Erreur loadMostProfitableProductYear: $e');
    }
  }

  /// Charger le top 10 des produits les plus vendus (periode personnalisable)
  Future<void> loadTopSellingProducts({
    required DateTime startDate,
    required DateTime endDate,
    int limit = 10,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      _topSellingProducts = await _itemService.getTopSellingProducts(
        startDate: startDate,
        endDate: endDate,
        limit: limit,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Charger le top 10 des produits les plus rentables (periode personnalisable)
  Future<void> loadTopProfitableProducts({
    required DateTime startDate,
    required DateTime endDate,
    int limit = 10,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      _topProfitableProducts = await _itemService.getTopProfitableProducts(
        startDate: startDate,
        endDate: endDate,
        limit: limit,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Charger toutes les statistiques produits d'un coup
  Future<void> loadAllProductStats() async {
    await Future.wait([
      loadMostSoldProductWeek(),
      loadMostSoldProductMonth(),
      loadMostSoldProductYear(),
      loadMostProfitableProductWeek(),
      loadMostProfitableProductMonth(),
      loadMostProfitableProductYear(),
    ]);
  }

  List<InvoiceModel>? _todayInvoices;
  List<InvoiceModel>? get todayInvoices => _todayInvoices;

  Future<void> loadTodayInvoices() async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      _todayInvoices = await _isar.invoiceModels
          .filter()
          .createdAtBetween(startOfDay, endOfDay)
          .and()
          .isCancelledEqualTo(false)
          .sortByCreatedAtDesc()
          .findAll();

      notifyListeners();
    } catch (e) {
      debugPrint('❌ Erreur loadTodayInvoices: $e');
    }
  }

  List<InvoiceModel> _invoices = [];
  bool _isLoading = false;
  String? _error;
  double _totalSalesToday = 0.0;
  double _totalSalesTodayPayement = 0.0;
  double _totalSalesTodayGlobal = 0.0;
  double _totalSalesPreviousMonth = 0.0;
  Map<String, double> _totalsByMonth = {};
  Map<int, int> _salesCountByPeriod = {};
  List<int> _weeklySalesAmount = List.filled(7, 0);
  List<int> get weeklySalesAmount => _weeklySalesAmount;

  int _maxWeeklySalesAmount = 0;
  int get maxWeeklySalesAmount => _maxWeeklySalesAmount;

  // Getters
  List<InvoiceModel> get invoices => _invoices;
  bool get isLoading => _isLoading;
  String? get error => _error;
  double get totalSalesToday => _totalSalesToday;
  double get totalSalesTodayPayement => _totalSalesTodayPayement;
  double get totalSalesTodayGlobal => _totalSalesTodayGlobal;
  double get totalSalesPreviousMonth => _totalSalesPreviousMonth;
  Map<String, double> get totalsByMonth => _totalsByMonth;
  bool get isMonthTrendPositive => monthTrendPercent >= 0;
  Map<int, int> get salesCountByPeriod => _salesCountByPeriod;
  List<int> _weeklySales = List.filled(7, 0);
  List<int> get weeklySales => _weeklySales;

  int _maxWeeklySales = 0;
  int get maxWeeklySales => _maxWeeklySales;

// Variable d'etat
  double _totalSalesMonth = 0.0;

// Getter
  double get totalSalesMonth => _totalSalesMonth;

  double get monthTrendPercent {
    if (_totalSalesPreviousMonth == 0) return 0;
    return ((_totalSalesMonth - _totalSalesPreviousMonth) / _totalSalesPreviousMonth) * 100;
  }

  Future<void> loadWeeklySalesAmount() async {
    try {
      _isLoading = true;
      notifyListeners();

      final now = DateTime.now();
      final monday = now.subtract(Duration(days: now.weekday - 1));

      final List<int> result = [];

      for (int i = 0; i < 7; i++) {
        final day = monday.add(Duration(days: i));
        final total = await _service.getSalesPriceForDay(day);
        result.add(total.toInt());
      }

      _weeklySalesAmount = result;
      _maxWeeklySalesAmount = result.isEmpty ? 0 : result.reduce((a, b) => a > b ? a : b);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadWeeklySales() async {
    try {
      _isLoading = true;
      notifyListeners();

      final now = DateTime.now();
      final monday = now.subtract(Duration(days: now.weekday - 1));

      final List<int> result = [];

      for (int i = 0; i < 7; i++) {
        final day = monday.add(Duration(days: i));
        final count = await _service.getSalesCountForDay(day);
        result.add(count);
      }

      _weeklySales = result;
      _maxWeeklySales = result.isEmpty ? 0 : result.reduce((a, b) => a > b ? a : b);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteInvoice(InvoiceModel invoice) async {
    try {
      _isLoading = true;
      notifyListeners();
      final result = await _service.deleteInvoice(invoice);
      debugPrint(result.toString());
      await loadInvoices();
      await calculateTotalSalesToday();
      await calculateTotalSalesForMonth();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSalesCountForPeriod(String period) async {
    final now = DateTime.now();
    Map<int, int> data = {};

    if (period == 'Cette semaine') {
      final monday = now.subtract(Duration(days: now.weekday - 1));
      for (int i = 0; i < 7; i++) {
        final day = monday.add(Duration(days: i));
        data[i] = await _service.getCountForDay(day);
      }
    }

    if (period == 'Ce mois') {
      final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
      for (int i = 1; i <= daysInMonth; i++) {
        final day = DateTime(now.year, now.month, i);
        data[i] = await _service.getCountForDay(day);
      }
    }

    if (period == 'Cette annee') {
      for (int m = 1; m <= 12; m++) {
        final total = await _service.getCountForMonth(DateTime(now.year, m));
        data[m] = total;
      }
    }

    _salesCountByPeriod = data;
    notifyListeners();
  }

  Future<void> calculateMonthlyStats() async {
    try {
      _isLoading = true;
      notifyListeners();

      final now = DateTime.now();
      final previousMonth = DateTime(now.year, now.month - 1);

      _totalSalesMonth = await _service.getTotalForMonth(now);
      _totalSalesPreviousMonth = await _service.getTotalForMonth(previousMonth);

      _totalsByMonth = await _service.getTotalsGroupedByMonth();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Calculer le total des ventes du mois
  Future<void> calculateTotalSalesForMonth({DateTime? date}) async {
    try {
      _isLoading = true;
      notifyListeners();

      final targetDate = date ?? DateTime.now();
      _totalSalesMonth = await _service.getTotalForMonth(targetDate);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Charger les factures d'un mois specifique
  Future<void> loadInvoicesForMonth({DateTime? date}) async {
    try {
      _isLoading = true;
      notifyListeners();

      final targetDate = date ?? DateTime.now();
      _invoices = await _service.getInvoicesForMonth(targetDate);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// CHARGER TOUTES LES FACTURES
  Future<void> loadInvoices() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _invoices = await _service.getAllInvoices();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// CReER UNE FACTURE
  Future<int> createInvoice(InvoiceModel invoice) async {
    try {
      final id = await _service.createInvoice(invoice);
      await loadInvoices();
      await calculateTotalSalesToday();
      await calculateTotalSalesForMonth();

      return id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// ANNULER UNE FACTURE
  Future<void> cancelInvoice(int id) async {
    try {
      await _service.cancelInvoice(id);
      await loadInvoices();
      await calculateTotalSalesToday();
      await calculateTotalSalesForMonth();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// CALCULER TOTAL DES VENTES DU JOUR
  Future<void> calculateTotalSalesToday() async {
    try {
      _totalSalesToday = await _service.getTotalForDay(DateTime.now());
      _totalSalesTodayPayement = await _payementservice.getTodayPaymentsTotal();
      _totalSalesTodayGlobal = _totalSalesToday + _totalSalesTodayPayement;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// OBTENIR UNE FACTURE PAR ID
  Future<InvoiceModel?> getInvoiceById(int id) async {
    try {
      return await _service.getInvoice(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// OBTENIR TOTAL POUR UNE DATE SPeCIFIQUE
  Future<double> getTotalForDate(DateTime date) async {
    try {
      return await _service.getTotalForDay(date);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return 0.0;
    }
  }
}
