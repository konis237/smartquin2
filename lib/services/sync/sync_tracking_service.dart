import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:isar/isar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SyncTrackingService {
  // ✅ Singleton STRICT
  static final SyncTrackingService _instance = SyncTrackingService._internal();
  factory SyncTrackingService() => _instance;

  SyncTrackingService._internal() {
    debugPrint('🏗️ SyncTrackingService instance creee: ${identityHashCode(this)}');
  }

  final Isar _isar = IsarService.instance;
  static const String _keyDeviceId = 'device_id';

  // ✅ Callback avec debug
  Function()? _onChangeCallback;

  set onChangeCallback(Function()? callback) {
    debugPrint(
        '📌 Setting callback: ${callback != null ? "SET" : "NULL"} | instance: ${identityHashCode(this)}');
    _onChangeCallback = callback;
  }

  Function()? get onChangeCallback => _onChangeCallback;

  // ═══════════════════════════════════════════════════════════════════
  // DEVICE ID
  // ═══════════════════════════════════════════════════════════════════

  Future<String> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    var deviceId = prefs.getString(_keyDeviceId);

    if (deviceId == null) {
      deviceId = await _generateDeviceId();
      await prefs.setString(_keyDeviceId, deviceId);
      debugPrint('🆔 Device ID genere: $deviceId');
    }

    return deviceId;
  }

  Future<String> _generateDeviceId() async {
    try {
      final deviceInfo = DeviceInfoPlugin();

      if (Platform.isWindows) {
        final info = await deviceInfo.windowsInfo;
        return 'WIN-${info.computerName}';
      } else if (Platform.isAndroid) {
        final info = await deviceInfo.androidInfo;
        return 'AND-${info.id}';
      } else if (Platform.isLinux) {
        final info = await deviceInfo.linuxInfo;
        return 'LNX-${info.machineId}';
      } else {
        return 'DEV-${DateTime.now().millisecondsSinceEpoch}';
      }
    } catch (e) {
      debugPrint('⚠️ Erreur generation Device ID: $e');
      return 'DEV-${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // LOG CHANGE
  // ═══════════════════════════════════════════════════════════════════
  // ✅ logChange CORRIGe
  Future<void> logChange({
    required SyncTable table,
    required SyncAction action,
    required int recordId,
    required dynamic data,
  }) async {
    try {
      final jsonData = jsonEncode(data.toJson());
      final deviceId = await getDeviceId();

      await _isar.writeTxn(() async {
        final existingLog = await _isar.syncLogModels
            .filter()
            .tableEqualTo(table)
            .recordIdEqualTo(recordId)
            .actionEqualTo(action)
            .isSyncedEqualTo(false)
            .findFirst();

        if (existingLog != null) {
          existingLog.jsonData = jsonData;
          existingLog.timestamp = DateTime.now();
          existingLog.deviceId = deviceId;
          await _isar.syncLogModels.put(existingLog);
        } else {
          final log = SyncLogModel()
            ..table = table
            ..action = action
            ..recordId = recordId
            ..jsonData = jsonData
            ..timestamp = DateTime.now()
            ..isSynced = false
            ..deviceId = deviceId;
          await _isar.syncLogModels.put(log);
        }
      });

      // ✅ Declencher callback APReS transaction
      debugPrint(
          '🔔 Triggering callback | callback is ${_onChangeCallback == null ? "NULL" : "SET"}');
      _onChangeCallback?.call();
    } catch (e, stack) {
      debugPrint('❌ Erreur logChange: $e\n$stack');
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // GET PENDING CHANGES
  // ═══════════════════════════════════════════════════════════════════

  Future<List<SyncLogModel>> getPendingChanges() async {
    try {
      final logs =
          await _isar.syncLogModels.filter().isSyncedEqualTo(false).sortByTimestamp().findAll();

      debugPrint('📋 Modifications en attente: ${logs.length}');

      return logs;
    } catch (e) {
      debugPrint('❌ Erreur getPendingChanges: $e');
      return [];
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // MARK AS SYNCED
  // ═══════════════════════════════════════════════════════════════════

  Future<void> markAsSynced(List<int> logIds, {bool deleteAfterSync = false}) async {
    try {
      await _isar.writeTxn(() async {
        for (var id in logIds) {
          final log = await _isar.syncLogModels.get(id);
          if (log != null) {
            if (deleteAfterSync) {
              await _isar.syncLogModels.delete(id);
            } else {
              log.isSynced = true;
              await _isar.syncLogModels.put(log);
            }
          }
        }
      });

      if (deleteAfterSync) {
        debugPrint('🗑️ ${logIds.length} logs supprimes apres synchro');
      } else {
        debugPrint('✅ ${logIds.length} logs marques comme synchronises');
      }
    } catch (e) {
      debugPrint('❌ Erreur markAsSynced: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // GET PENDING COUNT
  // ═══════════════════════════════════════════════════════════════════

  Future<int> getPendingCount() async {
    try {
      final count = await _isar.syncLogModels.filter().isSyncedEqualTo(false).count();

      return count;
    } catch (e) {
      debugPrint('❌ Erreur getPendingCount: $e');
      return 0;
    }
  }

  Future<List<SyncLogModel>> getAllLog() async {
    try {
      final logs = await _isar.syncLogModels.where().sortByTimestampDesc().findAll();

      return logs;
    } catch (e) {
      debugPrint('❌ Erreur getPendingCount: $e');
      return [];
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // CLEANUP OLD LOGS
  // ═══════════════════════════════════════════════════════════════════

  /// Recupere les modifications pendantes par batch
  Future<List<SyncLogModel>> getPendingChangesBatch({
    int limit = 100,
    int offset = 0,
  }) async {
    return await _isar.syncLogModels
        .filter()
        .isSyncedEqualTo(false)
        .sortByTimestamp()
        .offset(offset)
        .limit(limit)
        .findAll();
  }
}
