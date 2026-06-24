import 'package:isar/isar.dart';

part 'machine_config_model.g.dart';

enum MachineType {
  pos, // Machine Vente uniquement
  comptabilite, // Machine Comptabilite uniquement
  unique // Machine tout-en-un
}

@collection
class MachineConfigModel {
  Id id = 0; // Toujours 0 car une seule config par machine

  @enumerated
  late MachineType machineType;

  String machineId = ''; // ID unique de cette machine
  String shopName = '';
  String shopAddress = '';
  String shopPhone = '';

  bool isConfigured = false;
  bool isConnectedToSupabase = false;

  String? supabaseUrl;
  String? supabaseAnonKey;

  // Config imprimante
  String? printerName;
  bool printerEnabled = false;

  DateTime? configuredAt;
  DateTime? lastSyncAt;

  // Permissions basees sur le type de machine
  bool get canSell => machineType == MachineType.pos || machineType == MachineType.unique;
  bool get canManageStock =>
      machineType == MachineType.comptabilite || machineType == MachineType.unique;
  bool get canManageCash =>
      machineType == MachineType.comptabilite || machineType == MachineType.unique;
  bool get canAccessReports =>
      machineType == MachineType.comptabilite || machineType == MachineType.unique;
  bool get canAccessSettings =>
      machineType == MachineType.comptabilite || machineType == MachineType.unique;

  Map<String, dynamic> toJson() => {
        'id': id,
        'machineType': machineType.name,
        'machineId': machineId,
        'shopName': shopName,
        'shopAddress': shopAddress,
        'shopPhone': shopPhone,
        'isConfigured': isConfigured,
        'isConnectedToSupabase': isConnectedToSupabase,
        'supabaseUrl': supabaseUrl,
        'supabaseAnonKey': supabaseAnonKey,
        'printerName': printerName,
        'printerEnabled': printerEnabled,
        'configuredAt': configuredAt?.toIso8601String(),
        'lastSyncAt': lastSyncAt?.toIso8601String(),
      };

  static MachineConfigModel fromJson(Map<String, dynamic> json) {
    return MachineConfigModel()
      ..id = json['id'] ?? 0
      ..machineType = MachineType.values.firstWhere((e) => e.name == json['machineType'])
      ..machineId = json['machineId'] ?? ''
      ..shopName = json['shopName'] ?? ''
      ..shopAddress = json['shopAddress'] ?? ''
      ..shopPhone = json['shopPhone'] ?? ''
      ..isConfigured = json['isConfigured'] ?? false
      ..isConnectedToSupabase = json['isConnectedToSupabase'] ?? false
      ..supabaseUrl = json['supabaseUrl']
      ..supabaseAnonKey = json['supabaseAnonKey']
      ..printerName = json['printerName']
      ..printerEnabled = json['printerEnabled'] ?? false
      ..configuredAt = json['configuredAt'] != null ? DateTime.parse(json['configuredAt']) : null
      ..lastSyncAt = json['lastSyncAt'] != null ? DateTime.parse(json['lastSyncAt']) : null;
  }
}
