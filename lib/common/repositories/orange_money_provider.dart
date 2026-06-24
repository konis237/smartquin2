import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

import '../models/orange_money_sale_model.dart';

class OrangeMoneyProvider with ChangeNotifier {
  final Isar _isar;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  List<OrangeMoneyInvoiceModel> _todayInvoices = [];
  bool _isLoading = false;
  double _totalOmToday = 0;

  List<OrangeMoneyInvoiceModel> get todayInvoices => _todayInvoices;
  bool get isLoading => _isLoading;
  double get totalOmToday => _totalOmToday;

  OrangeMoneyProvider(this._isar);

  Future<void> loadTodayInvoices() async {
    _isLoading = true;
    notifyListeners();

    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

      _todayInvoices = await _isar.orangeMoneyInvoiceModels
          .filter()
          .createdAtBetween(startOfDay, endOfDay)
          .isCancelledEqualTo(false)
          .findAll();

      _calculateTotalOmToday();
    } catch (e) {
      debugPrint('❌ Erreur chargement factures OM: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _calculateTotalOmToday() {
    _totalOmToday = _todayInvoices.fold(
      0.0,
      (sum, invoice) => sum + invoice.orangeMoneyAmount,
    );
  }

  Future<int> createInvoice(OrangeMoneyInvoiceModel invoice) async {
    try {
      await _isar.writeTxn(() async {
        await _isar.orangeMoneyInvoiceModels.put(invoice);
      });
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.OrangeMoneyInvoiceModel,
          action: SyncAction.insert,
          recordId: invoice.id,
          data: invoice,
        );
      });

      await loadTodayInvoices();
      return invoice.id;
    } catch (e) {
      debugPrint('❌ Erreur creation facture OM: $e');
      rethrow;
    }
  }

  Future<void> cancelInvoice(int id) async {
    try {
      await _isar.writeTxn(() async {
        final invoice = await _isar.orangeMoneyInvoiceModels.get(id);
        if (invoice != null) {
          invoice.isCancelled = true;
          await _isar.orangeMoneyInvoiceModels.put(invoice);
        }
      });

      await loadTodayInvoices();
    } catch (e) {
      debugPrint('❌ Erreur annulation facture OM: $e');
      rethrow;
    }
  }
}
