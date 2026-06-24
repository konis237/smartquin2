import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/expense_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

class ExpenseService {
  final Isar _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ==========================================
  // 1. AJOUTER UNE DePENSE
  // ==========================================

  Future<int> addExpense(ExpenseModel expense) async {
    // 1️⃣ Capturer l'ID retourne pendant la transaction
    int expenseId = 0;

    await _isar.writeTxn(() async {
      expenseId = await _isar.expenseModels.put(expense);
      // ⚠️ Pas de logChange() ici — transaction toujours active
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.ExpenseModel,
        action: SyncAction.insert,
        recordId: expenseId,
        data: expense,
      );
    });

    return expenseId;
  }

  // ==========================================
  // 2. OBTENIR TOUTES LES DePENSES
  // ==========================================

  Future<List<ExpenseModel>> getAllExpenses() async {
    final List<ExpenseModel> err = await _isar.expenseModels.where().sortByDateDesc().findAll();
    for (var errr in err) {
      debugPrint(errr.amount.toString());
    }
    return await _isar.expenseModels.where().sortByDateDesc().findAll();
  }

  // ==========================================
  // 3. OBTENIR UNE DePENSE PAR ID
  // ==========================================

  Future<ExpenseModel?> getExpenseById(int id) async {
    return await _isar.expenseModels.get(id);
  }

  // ==========================================
  // 4. OBTENIR LES DePENSES D'UN JOUR
  // ==========================================

  Future<List<ExpenseModel>> getExpensesForDay(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    return await _isar.expenseModels
        .filter()
        .dateBetween(startOfDay, endOfDay)
        .sortByDateDesc()
        .findAll();
  }

  // ==========================================
  // 5. OBTENIR LES DePENSES D'UNE PeRIODE
  // ==========================================

  Future<List<ExpenseModel>> getExpensesForPeriod(
    DateTime startDate,
    DateTime endDate,
  ) async {
    return await _isar.expenseModels
        .filter()
        .dateBetween(startDate, endDate)
        .sortByDateDesc()
        .findAll();
  }

  // ==========================================
  // 6. OBTENIR LE TOTAL DES DePENSES D'UN JOUR
  // ==========================================

  Future<double> getTotalExpenses(DateTime date) async {
    final expenses = await getExpensesForDay(date);
    return expenses.fold<double>(0, (sum, expense) => sum + expense.amount);
  }

  // ==========================================
  // 7. OBTENIR LE TOTAL PAR CATeGORIE
  // ==========================================

  Future<Map<String, double>> getTotalByCategory(DateTime date) async {
    final expenses = await getExpensesForDay(date);
    final Map<String, double> categoryTotals = {};

    for (var expense in expenses) {
      categoryTotals[expense.category] = (categoryTotals[expense.category] ?? 0) + expense.amount;
    }

    return categoryTotals;
  }

  // ==========================================
  // 8. OBTENIR LES DePENSES PAR CATeGORIE
  // ==========================================

  Future<List<ExpenseModel>> getExpensesByCategory(String category) async {
    return await _isar.expenseModels.filter().categoryEqualTo(category).sortByDateDesc().findAll();
  }

  // ==========================================
  // 9. METTRE À JOUR UNE DePENSE
  // ==========================================

  Future<int> updateExpense(ExpenseModel expense) async {
    // 1️⃣ Capturer l'ID retourne pendant la transaction
    int expenseId = 0;

    await _isar.writeTxn(() async {
      expenseId = await _isar.expenseModels.put(expense);
      // ⚠️ Pas de logChange() ici — transaction toujours active
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.ExpenseModel,
        action: SyncAction.update,
        recordId: expenseId,
        data: expense,
      );
    });

    return expenseId;
  }

  // ==========================================
  // 10. SUPPRIMER UNE DePENSE
  // ==========================================

  Future<bool> deleteExpense(int id) async {
    // 1️⃣ Capturer la depense et le resultat pendant la transaction
    ExpenseModel? deletedExpense;
    bool deleted = false;

    await _isar.writeTxn(() async {
      deletedExpense = await _isar.expenseModels.get(id);
      if (deletedExpense == null) return;

      deleted = await _isar.expenseModels.delete(id);
      // ⚠️ Pas de logChange() ici — transaction toujours active
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    if (deleted && deletedExpense != null) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.ExpenseModel,
          action: SyncAction.delete,
          recordId: id,
          data: deletedExpense,
        );
      });
    }

    return deleted;
  }

  // ==========================================
  // 11. OBTENIR LE TOTAL DU MOIS
  // ==========================================

  Future<double> getTotalForMonth(DateTime date) async {
    final startOfMonth = DateTime(date.year, date.month, 1);
    final endOfMonth = DateTime(date.year, date.month + 1, 0, 23, 59, 59);

    final expenses = await getExpensesForPeriod(startOfMonth, endOfMonth);
    return expenses.fold<double>(0, (sum, expense) => sum + expense.amount);
  }

  // ==========================================
  // 12. OBTENIR LES STATISTIQUES D'UNE PeRIODE
  // ==========================================

  Future<Map<String, dynamic>> getStats(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final expenses = await getExpensesForPeriod(startDate, endDate);

    if (expenses.isEmpty) {
      return {
        'total': 0.0,
        'count': 0,
        'average': 0.0,
        'max': 0.0,
        'min': 0.0,
      };
    }

    final total = expenses.fold<double>(0, (sum, e) => sum + e.amount);
    final amounts = expenses.map((e) => e.amount).toList();

    return {
      'total': total,
      'count': expenses.length,
      'average': total / expenses.length,
      'max': amounts.reduce((a, b) => a > b ? a : b),
      'min': amounts.reduce((a, b) => a < b ? a : b),
    };
  }
}
