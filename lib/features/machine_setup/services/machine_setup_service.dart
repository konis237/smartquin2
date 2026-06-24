import 'package:flutter_application_1/features/machine_setup/model/machine_config_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:isar/isar.dart';
import 'package:uuid/uuid.dart';

class MachineSetupService {
  final Isar _isar = IsarService.instance;

  /// OBTENIR LA CONFIGURATION ACTUELLE
  Future<MachineConfigModel?> getMachineConfig() async {
    return await _isar.machineConfigModels.get(0);
  }

  /// VeRIFIER SI LA MACHINE EST CONFIGUReE
  Future<bool> isMachineConfigured() async {
    final config = await getMachineConfig();
    return config?.isConfigured ?? false;
  }

  Future<MachineConfigModel> initializeConfig() async {
    final existing = await getMachineConfig();
    if (existing != null) return existing;

    final config = MachineConfigModel()
      ..machineId = const Uuid().v4()
      ..machineType = MachineType.unique // ← Valeur par defaut
      ..isConfigured = false;

    await _isar.writeTxn(() async {
      await _isar.machineConfigModels.put(config);
    });

    return config;
  }

  /// CONFIGURER LE TYPE DE MACHINE
  Future<void> setMachineType(MachineType type) async {
    await _isar.writeTxn(() async {
      final config = await getMachineConfig() ?? MachineConfigModel();

      config.machineType = type;
      config.configuredAt = DateTime.now();
      config.isConfigured = true;

      await _isar.machineConfigModels.put(config);
    });
  }

  /// CONFIGURER LES INFOS BOUTIQUE
  Future<void> setShopInfo({
    required String name,
    required String address,
    required String phone,
  }) async {
    await _isar.writeTxn(() async {
      final config = await getMachineConfig() ?? MachineConfigModel();

      config.shopName = name;
      config.shopAddress = address;
      config.shopPhone = phone;

      await _isar.machineConfigModels.put(config);
    });
  }

  /// CONFIGURER SUPABASE
  Future<void> setSupabaseConfig({
    required String url,
    required String anonKey,
  }) async {
    await _isar.writeTxn(() async {
      final config = await getMachineConfig() ?? MachineConfigModel();

      config.supabaseUrl = url;
      config.supabaseAnonKey = anonKey;
      config.isConnectedToSupabase = true;

      await _isar.machineConfigModels.put(config);
    });
  }

  /// CONFIGURER IMPRIMANTE
  Future<void> setPrinterConfig({
    required String printerName,
    required bool enabled,
  }) async {
    await _isar.writeTxn(() async {
      final config = await getMachineConfig() ?? MachineConfigModel();

      config.printerName = printerName;
      config.printerEnabled = enabled;

      await _isar.machineConfigModels.put(config);
    });
  }

  /// METTRE À JOUR LA DERNIeRE SYNC
  Future<void> updateLastSync() async {
    await _isar.writeTxn(() async {
      final config = await getMachineConfig();
      if (config == null) return;

      config.lastSyncAt = DateTime.now();
      await _isar.machineConfigModels.put(config);
    });
  }

  /// ReINITIALISER LA CONFIG (factory reset)
  Future<void> resetConfig() async {
    await _isar.writeTxn(() async {
      await _isar.machineConfigModels.delete(0);
    });
  }
}
