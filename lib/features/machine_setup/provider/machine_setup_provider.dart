import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/machine_setup/model/machine_config_model.dart';

import '../services/machine_setup_service.dart';

class MachineSetupProvider extends ChangeNotifier {
  final MachineSetupService _service = MachineSetupService();

  MachineConfigModel? _config;
  bool _isLoading = false;
  String? _error;

  // Getters
  MachineConfigModel? get config => _config;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isConfigured => _config?.isConfigured ?? false;

  // Permissions
  bool get canSell => _config?.canSell ?? false;
  bool get canManageStock => _config?.canManageStock ?? false;
  bool get canManageCash => _config?.canManageCash ?? false;
  bool get canAccessReports => _config?.canAccessReports ?? false;
  bool get canAccessSettings => _config?.canAccessSettings ?? false;

  /// CHARGER LA CONFIGURATION
  Future<void> loadConfig() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _config = await _service.getMachineConfig();
      debugPrint(_config.toString());

      // Si pas de config, initialiser
      _config ??= await _service.initializeConfig();
      debugPrint(_config.toString());

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// CONFIGURER LE TYPE DE MACHINE
  Future<bool> setMachineType(MachineType type) async {
    try {
      await _service.setMachineType(type);

      await loadConfig();

      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('Error in setMachineType: $_error');
      notifyListeners();
      return false;
    }
  }

  /// CONFIGURER LES INFOS BOUTIQUE
  Future<bool> setShopInfo({
    required String name,
    required String address,
    required String phone,
  }) async {
    try {
      await _service.setShopInfo(
        name: name,
        address: address,
        phone: phone,
      );
      await loadConfig();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// CONFIGURER SUPABASE
  Future<bool> setSupabaseConfig({
    required String url,
    required String anonKey,
  }) async {
    try {
      await _service.setSupabaseConfig(
        url: url,
        anonKey: anonKey,
      );
      await loadConfig();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// CONFIGURER IMPRIMANTE
  Future<bool> setPrinterConfig({
    required String printerName,
    required bool enabled,
  }) async {
    try {
      await _service.setPrinterConfig(
        printerName: printerName,
        enabled: enabled,
      );
      await loadConfig();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// ReINITIALISER
  Future<bool> resetConfig() async {
    try {
      await _service.resetConfig();
      _config = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// VeRIFIER SI CONFIGURe
  Future<bool> checkIfConfigured() async {
    return await _service.isMachineConfigured();
  }
}
