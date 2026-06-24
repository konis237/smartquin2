// lib/common/repositories/proforma_provider.dart
import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';

import '../models/proforma_item_model.dart';
import '../models/proforma_model.dart';

class ProformaProvider with ChangeNotifier {
  final Isar _isar;

  List<ProformaModel> _proformas = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ProformaModel> get proformas => _proformas;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  ProformaProvider(this._isar);

  // ── Chargement ─────────────────────────────────────────────────────────────

  Future<void> loadProformas() async {
    _isLoading = true;
    notifyListeners();
    try {
      _proformas = await _isar.proformaModels
          .filter()
          .isCancelledEqualTo(false)
          .sortByCreatedAtDesc()
          .findAll();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<ProformaModel>> search(String query) async {
    if (query.isEmpty) return _proformas;
    final q = query.toLowerCase();
    return _proformas
        .where((p) =>
            p.proformaNumber.toLowerCase().contains(q) ||
            p.clientName.toLowerCase().contains(q) ||
            (p.clientPhone ?? '').contains(q))
        .toList();
  }

  // ── Numero auto ────────────────────────────────────────────────────────────

  Future<String> _generateNumber() async {
    final last = await _isar.proformaModels.where().sortByCreatedAtDesc().findFirst();

    if (last == null) return 'PRO-0001';

    final parts = last.proformaNumber.split('-');
    if (parts.length < 2) return 'PRO-0001';

    final num = int.tryParse(parts[1]) ?? 0;
    return 'PRO-${(num + 1).toString().padLeft(4, '0')}';
  }

  // ── Creation ───────────────────────────────────────────────────────────────

  Future<ProformaModel?> createProforma({
    required String clientName,
    String? clientPhone,
    String? clientAddress,
    required double total,
    required List<ProformaItemModel> items,
  }) async {
    try {
      final number = await _generateNumber();

      final proforma = ProformaModel()
        ..proformaNumber = number
        ..clientName = clientName
        ..clientPhone = clientPhone
        ..clientAddress = clientAddress
        ..total = total
        ..createdAt = DateTime.now()
        ..isConverted = false
        ..isCancelled = false;

      await _isar.writeTxn(() async {
        await _isar.proformaModels.put(proforma);

        for (var item in items) {
          item.proformaId = proforma.id;
          await _isar.proformaItemModels.put(item);
        }
      });

      await loadProformas();
      return proforma;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // ── Items ──────────────────────────────────────────────────────────────────

  Future<List<ProformaItemModel>> getItems(int proformaId) async {
    return await _isar.proformaItemModels.filter().proformaIdEqualTo(proformaId).findAll();
  }

  // ── Annulation ─────────────────────────────────────────────────────────────

  Future<void> cancelProforma(int id) async {
    await _isar.writeTxn(() async {
      final p = await _isar.proformaModels.get(id);
      if (p != null) {
        p.isCancelled = true;
        await _isar.proformaModels.put(p);
      }
    });
    await loadProformas();
  }

  // ── Marquer comme converti ─────────────────────────────────────────────────

  Future<void> markAsConverted(int id) async {
    await _isar.writeTxn(() async {
      final p = await _isar.proformaModels.get(id);
      if (p != null) {
        p.isConverted = true;
        await _isar.proformaModels.put(p);
      }
    });
    await loadProformas();
  }
}
