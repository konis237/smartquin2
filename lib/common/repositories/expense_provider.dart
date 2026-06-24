import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/isar/expense_service.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:isar/isar.dart';

import '../models/expense_model.dart';

/// Provider pour la gestion des depenses
/// Gere l'etat et les operations liees aux depenses avec support de toutes les periodes
class ExpenseProvider extends ChangeNotifier {
  final Isar _isar = IsarService.instance;

  final ExpenseService _service;
  List<ExpenseModel>? _todayExpenses;
  List<ExpenseModel>? get todayExpenses => _todayExpenses;

  Future<void> loadTodayExpenses() async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      _todayExpenses = await _isar.expenseModels
          .filter()
          .dateBetween(startOfDay, endOfDay)
          .sortByDateDesc()
          .findAll();

      notifyListeners();
    } catch (e) {
      // ignore: avoid_print
      debugPrint('❌ Erreur loadTodayExpenses: $e');
    }
  }

  // etat
  List<ExpenseModel> _expenses = [];
  bool _isLoading = false;
  String? _error;

  // Totaux par periode
  // ignore: unused_field
  double _totalExpenses = 0.0;
  double _totalExpensesToday = 0.0;
  double _totalExpensesWeek = 0.0;
  double _totalExpensesMonth = 0.0;
  double _totalExpensesYear = 0.0;

  ExpenseProvider(this._service);

  // ==========================================
  // GETTERS
  // ==========================================

  List<ExpenseModel> get expenses => _expenses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Totaux
  double get totalExpensesToday => _totalExpensesToday;
  double get totalExpensesWeek => _totalExpensesWeek;
  double get totalExpensesMonth => _totalExpensesMonth;
  double get totalExpensesYear => _totalExpensesYear;

  /// Nombre total de depenses
  int get expenseCount => _expenses.length;

  /// Moyenne des depenses
  double get averageExpense {
    if (_expenses.isEmpty) return 0;
    final total = _expenses.fold<double>(0, (sum, e) => sum + e.amount);
    return total / _expenses.length;
  }

  /// Depense maximale
  double get maxExpense {
    if (_expenses.isEmpty) return 0;
    return _expenses.map((e) => e.amount).reduce((a, b) => a > b ? a : b);
  }

  /// Depense minimale
  double get minExpense {
    if (_expenses.isEmpty) return 0;
    return _expenses.map((e) => e.amount).reduce((a, b) => a < b ? a : b);
  }

  /// Categorie principale (celle avec le montant le plus eleve)
  String? get mainCategory {
    if (_expenses.isEmpty) return null;

    final categoryTotals = getTotalByCategory();
    if (categoryTotals.isEmpty) return null;

    String? mainCat;
    double maxAmount = 0;

    categoryTotals.forEach((category, amount) {
      if (amount > maxAmount) {
        maxAmount = amount;
        mainCat = category;
      }
    });

    return mainCat;
  }

  // ==========================================
  // FONCTIONS DE CHARGEMENT EXISTANTES (conservees)
  // ==========================================

  /// Charge toutes les depenses d'un mois complet
  Future<void> loadExpensesForMonth(DateTime date) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final startOfMonth = DateTime(date.year, date.month, 1);
      final endOfMonth = DateTime(date.year, date.month + 1, 0, 23, 59, 59);

      _expenses = await _service.getExpensesForPeriod(startOfMonth, endOfMonth);
      _totalExpensesToday = _expenses.fold(0, (sum, e) => sum + e.amount);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint('Erreur loadExpensesForMonth: $e');
    }
  }

  Future<void> loadExpensesForWeek({DateTime? date}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final now = date ?? DateTime.now();
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final startDate = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
      final endDate = startDate.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

      _expenses = await _service.getExpensesForPeriod(startDate, endDate);
      _totalExpensesWeek = _expenses.fold(0, (sum, e) => sum + e.amount);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint('Erreur loadExpensesForWeek: $e');
    }
  }

  Future<void> loadExpensesForYear({DateTime? date}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final now = date ?? DateTime.now();
      final startOfYear = DateTime(now.year, 1, 1);
      final endOfYear = DateTime(now.year, 12, 31, 23, 59, 59);

      _expenses = await _service.getExpensesForPeriod(startOfYear, endOfYear);
      _totalExpensesYear = _expenses.fold(0, (sum, e) => sum + e.amount);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint('Erreur loadExpensesForYear: $e');
    }
  }

  Future<void> loadExpensesForPeriod(DateTime startDate, DateTime endDate) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _expenses = await _service.getExpensesForPeriod(startDate, endDate);
      final total = _expenses.fold<double>(0, (sum, e) => sum + e.amount);

      // Mettre à jour le total approprie selon la periode
      _totalExpensesToday = total;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint('Erreur loadExpensesForPeriod: $e');
    }
  }

  Future<void> loadAllExpenses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _expenses = await _service.getAllExpenses();
      final total = _expenses.fold<double>(0, (sum, e) => sum + e.amount);
      _totalExpenses = total;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint('Erreur loadAllExpenses: $e');
    }
  }

  Future<void> loadAllTotals() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final now = DateTime.now();

      // Aujourd'hui
      _totalExpensesToday = await _service.getTotalExpenses(now);

      // Cette semaine
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final startWeek = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
      final endWeek = startWeek.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
      final weekExpenses = await _service.getExpensesForPeriod(startWeek, endWeek);
      _totalExpensesWeek = weekExpenses.fold(0, (sum, e) => sum + e.amount);

      // Ce mois
      _totalExpensesMonth = await _service.getTotalForMonth(now);

      // Cette annee
      final startOfYear = DateTime(now.year, 1, 1);
      final endOfYear = DateTime(now.year, 12, 31, 23, 59, 59);
      final yearExpenses = await _service.getExpensesForPeriod(startOfYear, endOfYear);
      _totalExpensesYear = yearExpenses.fold(0, (sum, e) => sum + e.amount);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint('Erreur loadAllTotals: $e');
    }
  }

  // ==========================================
  // FONCTIONS CRUD (conservees)
  // ==========================================

  /// Ajoute une nouvelle depense
  Future<void> addExpense(ExpenseModel expense) async {
    try {
      await _service.addExpense(expense);

      loadAllExpenses();
      loadAllTotals();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Met à jour une depense existante
  Future<void> updateExpense(ExpenseModel expense) async {
    try {
      await _service.updateExpense(expense);
      loadAllExpenses();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Supprime une depense
  Future<void> deleteExpense(int id) async {
    try {
      await _service.deleteExpense(id);
      loadAllExpenses();
      loadAllTotals();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // ==========================================
  // FONCTIONS DE CALCUL ET STATISTIQUES
  // ==========================================

  /// Calcule le total des depenses pour une date
  Future<double> getTotalForDate(DateTime date) async {
    try {
      return await _service.getTotalExpenses(date);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      debugPrint('Erreur getTotalForDate: $e');
      return 0.0;
    }
  }

  /// Calcule le total par categorie pour les depenses actuellement chargees
  Map<String, double> getTotalByCategory() {
    final Map<String, double> categoryTotals = {};

    for (var expense in _expenses) {
      categoryTotals[expense.category] = (categoryTotals[expense.category] ?? 0) + expense.amount;
    }

    return categoryTotals;
  }

  /// Filtre les depenses par categorie
  List<ExpenseModel> getExpensesByCategory(String category) {
    return _expenses.where((e) => e.category == category).toList();
  }

  Map<String, dynamic> getStats() {
    if (_expenses.isEmpty) {
      return {
        'total': 0.0,
        'count': 0,
        'average': 0.0,
        'max': 0.0,
        'min': 0.0,
        'categories': 0,
      };
    }

    final total = _expenses.fold<double>(0, (sum, e) => sum + e.amount);
    final amounts = _expenses.map((e) => e.amount).toList();
    final categories = getTotalByCategory();

    return {
      'total': total,
      'count': _expenses.length,
      'average': total / _expenses.length,
      'max': amounts.reduce((a, b) => a > b ? a : b),
      'min': amounts.reduce((a, b) => a < b ? a : b),
      'categories': categories.length,
      'categoryBreakdown': categories,
    };
  }

  List<ExpenseModel> getTopExpenses(int count) {
    final sorted = List<ExpenseModel>.from(_expenses)..sort((a, b) => b.amount.compareTo(a.amount));
    return sorted.take(count).toList();
  }

  /// Obtient les depenses recentes (N dernieres)
  ///
  /// Exemple:
  /// ```dart
  /// final recent = context.watch<ExpenseProvider>().getRecentExpenses(10);
  /// ```
  List<ExpenseModel> getRecentExpenses(int count) {
    final sorted = List<ExpenseModel>.from(_expenses)..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(count).toList();
  }

  /// Compare les depenses de deux periodes
  ///
  /// Exemple:
  /// ```dart
  /// final comparison = await context.read<ExpenseProvider>()
  ///     .comparePeriodsAsync(
  ///       DateTime(2025, 1, 1), DateTime(2025, 1, 31),
  ///       DateTime(2024, 12, 1), DateTime(2024, 12, 31),
  ///     );
  /// debugPrint('evolution: ${comparison['percentChange']}%');
  /// ```
  Future<Map<String, dynamic>> comparePeriodsAsync(
    DateTime start1,
    DateTime end1,
    DateTime start2,
    DateTime end2,
  ) async {
    try {
      final period1 = await _service.getExpensesForPeriod(start1, end1);
      final period2 = await _service.getExpensesForPeriod(start2, end2);

      final total1 = period1.fold<double>(0, (sum, e) => sum + e.amount);
      final total2 = period2.fold<double>(0, (sum, e) => sum + e.amount);

      final difference = total1 - total2;
      final percentChange = total2 > 0 ? (difference / total2) * 100 : 0.0;

      return {
        'period1Total': total1,
        'period2Total': total2,
        'difference': difference,
        'percentChange': percentChange,
        'isIncrease': difference > 0,
      };
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      debugPrint('Erreur comparePeriodsAsync: $e');
      return {};
    }
  }

  /// Obtient la repartition en pourcentage par categorie
  ///
  /// Exemple:
  /// ```dart
  /// final breakdown = context.watch<ExpenseProvider>()
  ///     .getCategoryPercentages();
  /// // Retourne: {'Loyer': 60.5, 'Salaire': 30.2, 'Divers': 9.3}
  /// ```
  Map<String, double> getCategoryPercentages() {
    if (_expenses.isEmpty) return {};

    final categoryTotals = getTotalByCategory();
    final total = _expenses.fold<double>(0, (sum, e) => sum + e.amount);

    final Map<String, double> percentages = {};
    categoryTotals.forEach((category, amount) {
      percentages[category] = (amount / total) * 100;
    });

    return percentages;
  }

  /// Obtient les depenses groupees par jour
  /// Utile pour afficher un graphique jour par jour
  ///
  /// Exemple:
  /// ```dart
  /// final daily = context.watch<ExpenseProvider>().getExpensesByDay();
  /// // Retourne: {'2025-01-15': 50000, '2025-01-16': 75000, ...}
  /// ```
  Map<String, double> getExpensesByDay() {
    final Map<String, double> dailyTotals = {};

    for (var expense in _expenses) {
      final dateKey =
          '${expense.date.year}-${expense.date.month.toString().padLeft(2, '0')}-${expense.date.day.toString().padLeft(2, '0')}';
      dailyTotals[dateKey] = (dailyTotals[dateKey] ?? 0) + expense.amount;
    }

    return dailyTotals;
  }

  /// Obtient les depenses groupees par mois
  /// Utile pour afficher un graphique mois par mois
  ///
  /// Exemple:
  /// ```dart
  /// final monthly = context.watch<ExpenseProvider>().getExpensesByMonth();
  /// // Retourne: {'2025-01': 500000, '2025-02': 450000, ...}
  /// ```
  Map<String, double> getExpensesByMonth() {
    final Map<String, double> monthlyTotals = {};

    for (var expense in _expenses) {
      final monthKey = '${expense.date.year}-${expense.date.month.toString().padLeft(2, '0')}';
      monthlyTotals[monthKey] = (monthlyTotals[monthKey] ?? 0) + expense.amount;
    }

    return monthlyTotals;
  }

  // ==========================================
  // UTILITAIRES
  // ==========================================

  /// Efface le message d'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Reinitialise le provider
  void reset() {
    _expenses = [];
    _isLoading = false;
    _error = null;
    _totalExpensesToday = 0.0;
    _totalExpensesWeek = 0.0;
    _totalExpensesMonth = 0.0;
    _totalExpensesYear = 0.0;
    notifyListeners();
  }
}
