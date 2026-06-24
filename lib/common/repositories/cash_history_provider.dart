import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

import '../models/cash_register_history_model.dart';
import '../models/expense_model.dart';
import '../models/invoice_model.dart';
import '../models/orange_money_sale_model.dart';

class CashHistoryProvider with ChangeNotifier {
  final SyncTrackingService _syncTracking = SyncTrackingService();

  final Isar _isar;

  List<CashRegisterHistoryModel> _history = [];
  bool _isLoading = false;

  List<CashRegisterHistoryModel> get history => _history;
  bool get isLoading => _isLoading;

  CashHistoryProvider(this._isar);

  Future<void> loadHistory() async {
    _isLoading = true;
    notifyListeners();

    try {
      _history = await _isar.cashRegisterHistoryModels.where().sortByDateDesc().findAll();
    } catch (e) {
      debugPrint('❌ Erreur chargement historique: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveHistory(CashRegisterHistoryModel history) async {
    try {
      await _isar.writeTxn(() async {
        await _isar.cashRegisterHistoryModels.put(history);
      });
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.CashRegisterHistoryModel,
          action: SyncAction.insert,
          recordId: history.id,
          data: history,
        );
      });

      await loadHistory();
    } catch (e) {
      debugPrint('❌ Erreur sauvegarde historique: $e');
      rethrow;
    }
  }

  // Recuperer les details d'une journee specifique
  Future<Map<String, dynamic>> getDayDetails(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    // Factures
    final invoices = await _isar.invoiceModels
        .filter()
        .createdAtBetween(startOfDay, endOfDay)
        .isCancelledEqualTo(false)
        .findAll();

    // Depenses
    final expenses = await _isar.expenseModels.filter().dateBetween(startOfDay, endOfDay).findAll();

    // Orange Money
    final omInvoices = await _isar.orangeMoneyInvoiceModels
        .filter()
        .createdAtBetween(startOfDay, endOfDay)
        .isCancelledEqualTo(false)
        .findAll();

    // partenaires
    //// versements
    final partenaireVersements = await _isar.partnerPaymentModels
        .filter()
        .dateBetween(startOfDay, endOfDay)
        .sortByDateDesc()
        .findAll();
    //// credits
    final partenairecredit = await _isar.partnerCreditSaleModels
        .filter()
        .dateBetween(startOfDay, endOfDay)
        .sortByDateDesc()
        .findAll();

    return {
      'invoices': invoices,
      'expenses': expenses,
      'omInvoices': omInvoices,
      'versements': partenaireVersements,
      'credits': partenairecredit,
    };
  }
}
