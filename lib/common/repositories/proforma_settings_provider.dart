// lib/common/repositories/proforma_settings_provider.dart
import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';

import '../models/proforma_settings_model.dart';

class ProformaSettingsProvider with ChangeNotifier {
  final Isar _isar;
  ProformaSettingsModel _settings = ProformaSettingsModel();

  ProformaSettingsModel get settings => _settings;

  ProformaSettingsProvider(this._isar);

  Future<void> loadSettings() async {
    final existing = await _isar.proformaSettingsModels.where().findFirst();
    if (existing != null) {
      _settings = existing;
    } else {
      // Creer les settings par defaut
      await _isar.writeTxn(() async {
        await _isar.proformaSettingsModels.put(_settings);
      });
    }
    notifyListeners();
  }

  Future<void> saveSettings(ProformaSettingsModel updated) async {
    updated.id = _settings.id; // garder le même ID
    await _isar.writeTxn(() async {
      await _isar.proformaSettingsModels.put(updated);
    });
    _settings = updated;
    notifyListeners();
  }
}
