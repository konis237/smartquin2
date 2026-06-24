import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/common/models/cash_register_history_model.dart';
import 'package:flutter_application_1/common/models/cash_register_model.dart';
import 'package:flutter_application_1/common/models/client.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/common/models/client_payment_model.dart';
import 'package:flutter_application_1/common/models/commande.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/common/models/delivery_note_model.dart';
import 'package:flutter_application_1/common/models/expense_model.dart';
import 'package:flutter_application_1/common/models/fournisseur.dart';
import 'package:flutter_application_1/common/models/inventory_model.dart';
import 'package:flutter_application_1/common/models/invoice_item_model.dart';
import 'package:flutter_application_1/common/models/invoice_model.dart';
import 'package:flutter_application_1/common/models/orange_money_sale_model.dart';
import 'package:flutter_application_1/common/models/order_item_model.dart';
import 'package:flutter_application_1/common/models/partner_account_movement_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_item_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/models/print_settings_model.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/common/models/proforma_item_model.dart';
import 'package:flutter_application_1/common/models/proforma_model.dart';
import 'package:flutter_application_1/common/models/proforma_settings_model.dart';
import 'package:flutter_application_1/common/models/stock_movement_model.dart';
import 'package:flutter_application_1/common/models/supplier_debt_model.dart';
import 'package:flutter_application_1/common/models/supplier_invoice_model.dart';
import 'package:flutter_application_1/common/models/supplier_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_item_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_model.dart';
import 'package:flutter_application_1/common/models/supplier_payment_model.dart';
import 'package:flutter_application_1/common/models/transaction.dart';
import 'package:flutter_application_1/common/models/transport_model.dart';
import 'package:flutter_application_1/features/machine_setup/model/machine_config_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/pdf/invoice_print_service.dart';
import 'package:flutter_application_1/services/pdf/partner_credit_sale_print_service.dart';
import 'package:flutter_application_1/services/pdf/partner_payment_print_service.dart';
import 'package:flutter_application_1/services/sync/sync_receive_service.dart';
import 'package:flutter_application_1/services/sync/sync_send_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum FullSyncStatus {
  idle,
  sendingOwnData,
  waitingForRemote,
  comparing,
  inserting,
  verifying,
  done,
  error,
}
// ═══════════════════════════════════════════════════════════════════
// CLASSE INTERNE : Represente un client connecte au serveur
// ═══════════════════════════════════════════════════════════════════

class _ClientConnection {
  final String id;
  final Socket socket;
  final String remoteIp;
  final DateTime connectedAt;
  String _buffer = '';

  _ClientConnection({
    required this.id,
    required this.socket,
    required this.remoteIp,
  }) : connectedAt = DateTime.now();

  List<String> appendAndExtract(List<int> data) {
    _buffer += String.fromCharCodes(data);
    final parts = _buffer.split('\n');
    _buffer = parts.removeLast();
    return parts.where((p) => p.trim().isNotEmpty).toList();
  }
}

// ═══════════════════════════════════════════════════════════════════
// CLeS SHARED PREFERENCES
// ═══════════════════════════════════════════════════════════════════

const String _keyRole = 'sync_role';
const String _keyServerIp = 'server_ip';
const String _keyServerPort = 'server_port';

// ═══════════════════════════════════════════════════════════════════
// NETWORK SERVICE
// ═══════════════════════════════════════════════════════════════════

class NetworkService extends ChangeNotifier {
  final SyncSendService _syncSend = SyncSendService();
  final SyncReceiveService _syncReceive = SyncReceiveService();
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ─── Serveur ───────────────────────────────────────────────────
  ServerSocket? _serverSocket;
  final List<_ClientConnection> _connectedClients = [];

  // ─── Client ────────────────────────────────────────────────────
  Socket? _clientSocket;
  String _clientBuffer = '';
  Timer? _retryTimer;
  bool _isRetrying = false;
  String _connectedServerIp = '';

  // ─── Auto-sync periodique ──────────────────────────────────────
  Timer? _autoSyncTimer;
  static const _autoSyncInterval = Duration(seconds: 30);

  // ─── Debounce ──────────────────────────────────────────────────
  Timer? _debounceTimer;
  static const _debounceDelay = Duration(milliseconds: 300);

  // ─── etat general ──────────────────────────────────────────────
  bool _isServer = false;
  bool _isConnected = false;
  String _localIp = '';
  int _port = 8888;

  // ─── Rôle persiste ─────────────────────────────────────────────
  String? _savedRole;
  String? _savedServerIp;

  // ─── Logs UI ───────────────────────────────────────────────────
  final List<String> _messages = [];

  // ─── Sync status ───────────────────────────────────────────────
  int _pendingChangesCount = 0;
  bool _isSyncing = false;
  DateTime? _lastSyncTime;

  // ─── Callback comparaison BD (PartnerSyncPage) ─────────────────
  Function(Map<String, int>)? _pendingCountsCallback;

  // ═══════════════════════════════════════════════════════════════
  // GETTERS
  // ═══════════════════════════════════════════════════════════════

  bool get isServer => _isServer;
  bool get isConnected => _isConnected;
  String get localIp => _localIp;
  String get connectedServerIp => _connectedServerIp;
  int get port => _port;
  List<String> get messages => List.unmodifiable(_messages);
  int get pendingChangesCount => _pendingChangesCount;
  bool get isSyncing => _isSyncing;
  DateTime? get lastSyncTime => _lastSyncTime;
  bool get isRetrying => _isRetrying;
  String? get savedRole => _savedRole;
  String? get savedServerIp => _savedServerIp;
  int get connectedClientsCount => _connectedClients.length;

  List<Map<String, dynamic>> get connectedClientsInfo => _connectedClients
      .map((c) => {
            'id': c.id,
            'ip': c.remoteIp,
            'connectedAt': c.connectedAt.toIso8601String(),
          })
      .toList();

  // ═══════════════════════════════════════════════════════════════
  // CONSTRUCTEUR
  // ═══════════════════════════════════════════════════════════════

  NetworkService() {
    debugPrint('🏗️ NetworkService — syncTracking: ${identityHashCode(_syncTracking)}');
    _syncTracking.onChangeCallback = () => _onLocalChangeDebouncedCallback();
    _initializeIp().then((_) => initializeFromPreferences());
    _updatePendingCount();
  }

  // ═══════════════════════════════════════════════════════════════
  // ╔═══════════════════════════════════════════════════════════╗
  // ║              _getActiveSocket                             ║
  // ║                                                           ║
  // ║  Retourne le socket actif unique selon le rôle :          ║
  // ║  • CLIENT  → _clientSocket                                ║
  // ║  • SERVEUR → socket du premier client connecte            ║
  // ║                                                           ║
  // ║  Lance une StateError si aucun socket n'est disponible.   ║
  // ║  Toujours appeler apres avoir verifie isConnected.        ║
  // ╚═══════════════════════════════════════════════════════════╝
  // ═══════════════════════════════════════════════════════════════

  Socket _getActiveSocket() {
    // ── Rôle CLIENT ─────────────────────────────────────────────
    if (!_isServer) {
      if (_clientSocket == null) {
        throw StateError(
          '_getActiveSocket : pas de connexion au serveur. '
          'Verifiez isConnected avant d\'appeler cette methode.',
        );
      }
      return _clientSocket!;
    }

    // ── Rôle SERVEUR ─────────────────────────────────────────────
    // On retourne le socket du premier client connecte.
    // Dans un contexte multi-clients, preferer _getTargetSockets()
    // pour broadcaster à tous.
    if (_connectedClients.isEmpty) {
      throw StateError(
        '_getActiveSocket : aucun client connecte au serveur. '
        'Verifiez connectedClientsCount avant d\'appeler cette methode.',
      );
    }

    return _connectedClients.first.socket;
  }

  /// Version "safe" qui renvoie null au lieu de lancer une exception.
  /// Utiliser quand l'absence de socket est un cas normal (pas une erreur).
  Socket? _tryGetActiveSocket() {
    if (!_isServer) return _clientSocket;
    return _connectedClients.isNotEmpty ? _connectedClients.first.socket : null;
  }

  // ═══════════════════════════════════════════════════════════════
  // SYNC TABLE PAR COMPARAISON (push)
  // ═══════════════════════════════════════════════════════════════
// Map des completers en attente d'ACK
  final Map<String, Completer<String>> _pendingAcks = {};

// Stats de sync en temps réel
  final Map<String, Map<String, dynamic>> _syncStats = {};

  Map<String, Map<String, dynamic>> get syncStats => Map.unmodifiable(_syncStats);

// Factory de completers pour les ACK
  Completer<String> _getOrCreateAckCompleter(String key) {
    _pendingAcks[key] = Completer<String>();
    return _pendingAcks[key]!;
  }

// Résoudre un ACK reçu
  void _resolveAck(String tableName, int id, String status) {
    final key = '${tableName}_$id';
    final completer = _pendingAcks.remove(key);
    if (completer != null && !completer.isCompleted) {
      completer.complete(status);
    }
  }

  Future<Map<String, dynamic>> syncTableByComparison(
    String tableName,
    int missingCount,
  ) async {
    if (!isConnected) {
      return {'success': false, 'message': 'Non connecte'};
    }

    try {
      final socket = _tryGetActiveSocket();
      if (socket == null) {
        return {'success': false, 'message': 'Aucun socket disponible'};
      }

      debugPrint('📤 Push $missingCount enregistrement(s) manquant(s) pour $tableName');
      await _syncSend.sendMissingRecords(socket, tableName, missingCount);

      return {
        'success': true,
        'message': '$missingCount enregistrement(s) envoye(s)',
        'count': missingCount,
      };
    } catch (e) {
      debugPrint('❌ syncTableByComparison: $e');
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // PULL — UNE TABLE
  // Envoie un message 'request_missing_records' au distant pour
  // qu'il nous renvoie les enregistrements que nous n'avons pas.
  // ═══════════════════════════════════════════════════════════════

  Future<Map<String, dynamic>> requestPullForTable(
    String tableName,
    int ourCount,
  ) async {
    if (!isConnected) {
      return {'success': false, 'message': 'Non connecte'};
    }

    try {
      final socket = _getActiveSocket();
      final payload = {
        'type': 'request_missing_records',
        'table': tableName,
        'their_count': ourCount, // on envoie notre count : le distant calculera la diff
        'timestamp': DateTime.now().toIso8601String(),
      };
      socket.write('${jsonEncode(payload)}\n');
      debugPrint('📤 [PULL] request_missing_records → $tableName (notre count=$ourCount)');
      _addMessage('⬇️ Pull demande : $tableName ($ourCount local)');
      return {'success': true, 'count': 1};
    } catch (e) {
      debugPrint('❌ requestPullForTable: $e');
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // PULL — PLUSIEURS TABLES
  // ═══════════════════════════════════════════════════════════════

  Future<void> requestPullForTables(
    List<String> tableNames,
    Map<String, int> localCounts,
  ) async {
    if (!isConnected) return;

    try {
      final socket = _getActiveSocket();
      for (final tableName in tableNames) {
        final ourCount = localCounts[tableName] ?? 0;
        final payload = {
          'type': 'request_missing_records',
          'table': tableName,
          'their_count': ourCount,
          'timestamp': DateTime.now().toIso8601String(),
        };
        socket.write('${jsonEncode(payload)}\n');
        debugPrint('📤 [PULL] request_missing_records → $tableName (notre count=$ourCount)');
      }
      _addMessage('⬇️ Pull demande pour ${tableNames.length} table(s)');
    } catch (e) {
      debugPrint('❌ requestPullForTables: $e');
      _addMessage('❌ Erreur pull: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // INITIALISATION IP
  // ═══════════════════════════════════════════════════════════════

  Future<void> _initializeIp() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLinkLocal: false,
      );
      for (var iface in interfaces) {
        for (var addr in iface.addresses) {
          if (!addr.isLoopback && addr.address.startsWith('192.168')) {
            _localIp = addr.address;
            notifyListeners();
            return;
          }
        }
      }
      for (var iface in interfaces) {
        for (var addr in iface.addresses) {
          if (!addr.isLoopback) {
            _localIp = addr.address;
            notifyListeners();
            return;
          }
        }
      }
    } catch (e) {
      debugPrint('❌ Erreur IP: $e');
      _localIp = '127.0.0.1';
    }
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════════
  // INITIALISATION DEPUIS PREFS
  // ═══════════════════════════════════════════════════════════════

  Future<void> initializeFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _savedRole = prefs.getString(_keyRole);
      _savedServerIp = prefs.getString(_keyServerIp);
      final savedPort = prefs.getInt(_keyServerPort) ?? 8888;

      debugPrint('🔧 Rôle: $_savedRole | IP: $_savedServerIp | Port: $savedPort');

      if (_savedRole == 'server') {
        _addMessage('▶️ Reprise serveur');
        await startServer(port: savedPort, silent: true);
      } else if (_savedRole == 'client' && _savedServerIp != null) {
        _addMessage('▶️ Reprise client → $_savedServerIp');
        _port = savedPort;
        _startRetryLoop();
      }

      notifyListeners();
    } catch (e) {
      debugPrint('❌ initializeFromPreferences: $e');
    }
  }

  Future<void> disconnect() async {
    _stopRetryLoop();
    _stopAutoSyncTimer();
    try {
      await _clientSocket?.close();
      _clientSocket = null;
      _isConnected = false;
      _connectedServerIp = '';
      _addMessage('🔌 Deconnecte');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ disconnect: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // SAUVEGARDE / EFFACEMENT DU RÔLE
  // ═══════════════════════════════════════════════════════════════

  Future<void> _saveRole(String role, {String? serverIp, int port = 8888}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyRole, role);
    await prefs.setInt(_keyServerPort, port);
    if (serverIp != null) await prefs.setString(_keyServerIp, serverIp);
    _savedRole = role;
    _savedServerIp = serverIp;
    debugPrint('💾 Rôle: $role | IP: $serverIp | Port: $port');
  }

  Future<void> _clearSavedRole() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyRole);
    await prefs.remove(_keyServerIp);
    _savedRole = null;
    _savedServerIp = null;
  }

  // ═══════════════════════════════════════════════════════════════
  // CHANGEMENT DE RÔLE
  // ═══════════════════════════════════════════════════════════════

  Future<void> changeRole() async {
    if (_isServer) await stopServer(clearRole: false);
    _stopRetryLoop();
    _stopAutoSyncTimer();
    await _clientSocket?.close();
    _clientSocket = null;
    await _clearSavedRole();
    _isServer = false;
    _isConnected = false;
    _connectedServerIp = '';
    _addMessage('✅ Prêt pour un nouveau rôle');
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════════
  // DeMARRAGE SERVEUR
  // ═══════════════════════════════════════════════════════════════

  Future<Map<String, dynamic>> startServer({int port = 8888, bool silent = false}) async {
    if (_isServer) {
      if (!silent) _addMessage('⚠️ Serveur dejà demarre');
      return {'success': true, 'ip': _localIp, 'port': _port};
    }

    try {
      _port = port;
      _serverSocket = await ServerSocket.bind(InternetAddress.anyIPv4, _port);
      _isServer = true;
      _isConnected = true;
      if (!silent) _addMessage('✅ Serveur demarre sur $_localIp:$_port');
      await _saveRole('server', port: port);

      _serverSocket!.listen(
        (socket) async => await _onClientConnected(socket),
        onError: (e) => _addMessage('❌ Erreur serveur: $e'),
        onDone: () => debugPrint('📴 Serveur ferme'),
      );

      notifyListeners();
      return {'success': true, 'ip': _localIp, 'port': _port};
    } catch (e) {
      _addMessage('❌ Erreur demarrage: $e');
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // ARRÊT SERVEUR
  // ═══════════════════════════════════════════════════════════════

  Future<void> stopServer({bool clearRole = true}) async {
    if (!_isServer) return;
    try {
      _stopAutoSyncTimer();
      for (final c in _connectedClients) {
        try {
          await c.socket.close();
        } catch (_) {}
      }
      _connectedClients.clear();
      await _serverSocket?.close();
      _serverSocket = null;
      _isServer = false;
      _isConnected = false;
      if (clearRole) await _clearSavedRole();
      _addMessage('✅ Serveur arrête');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ stopServer: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // CONNEXION CLIENT
  // ═══════════════════════════════════════════════════════════════

  Future<Map<String, dynamic>> connectToServer(String serverIp, {int port = 8888}) async {
    if (_isServer) return {'success': false, 'message': 'Vous êtes serveur'};
    _savedServerIp = serverIp;
    _port = port;
    try {
      await _saveRole('client', serverIp: serverIp, port: port);
      _addMessage('🔗 Connexion à $serverIp:$port...');
      _startRetryLoop();
      notifyListeners();
      return {'success': true};
    } catch (e) {
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // BOUCLE DE RETRY CLIENT
  // ═══════════════════════════════════════════════════════════════

  void _startRetryLoop() {
    if (_retryTimer != null) return;
    _isRetrying = true;
    notifyListeners();

    _retryTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      if (_clientSocket != null) {
        timer.cancel();
        _retryTimer = null;
        _isRetrying = false;
        notifyListeners();
        return;
      }

      try {
        _clientSocket = await Socket.connect(
          _savedServerIp!,
          _port,
          timeout: const Duration(seconds: 5),
        );
        _connectedServerIp = _savedServerIp!;
        _isConnected = true;
        _isRetrying = false;
        _addMessage('✅ Connecte à $_savedServerIp:$_port');
        timer.cancel();
        _retryTimer = null;

        _handleSocket(_clientSocket!, 'client', null);

        await Future.delayed(const Duration(milliseconds: 800));
        await runFullSync();

        _startAutoSyncTimer();
        notifyListeners();
      } catch (e) {
        debugPrint('⚠️ echec connexion: $e');
      }
    });
  }

  void _stopRetryLoop() {
    _retryTimer?.cancel();
    _retryTimer = null;
    _isRetrying = false;
    notifyListeners();
  }

  Future<void> runFullSyncForTables(List<String> tables, {Socket? specificSocket}) async {
    if (_isSyncing) {
      _addMessage('⚠️ Sync déjà en cours');
      return;
    }

    final targets = specificSocket != null ? [specificSocket] : _getTargetSockets();
    if (targets.isEmpty) {
      _addMessage('❌ Aucun appareil connecté');
      return;
    }

    _isSyncing = true;
    notifyListeners();

    try {
      for (final socket in targets) {
        // ── Comparer uniquement ces tables ────────────────────────
        _addMessage('🔄 Comparaison de ${tables.length} table(s)...');

        final remoteCounts = await _requestAndWaitCounts(socket);
        if (remoteCounts == null) {
          _addMessage('❌ Pas de réponse du distant');
          return;
        }

        final localCounts = await _getLocalCounts();

        for (final table in tables) {
          final our = localCounts[table] ?? 0;
          final their = remoteCounts[table] ?? 0;

          if (our == their) {
            _addMessage('✅ $table déjà synchronisée ($our enreg.)');
            continue;
          }

          if (our > their) {
            // PUSH
            final missing = our - their;
            _addMessage('📤 $table : envoi de $missing enregistrement(s)');

            try {
              final stats = await _syncSend.sendTableRecordsWithAck(
                socket,
                table,
                (key) => _getOrCreateAckCompleter(key),
              );

              _syncStats[table] = stats;
              final ok = stats['ackOk'] as int;
              final errors = stats['errors'] as int;
              _addMessage(
                '${errors == 0 ? "✅" : "⚠️"} $table : $ok/$missing ACK'
                '${errors > 0 ? " ($errors erreurs)" : ""}',
              );
            } catch (e) {
              _addMessage('❌ $table : $e');
            }
          } else {
            // PULL
            final missing = their - our;
            _addMessage('📥 $table : demande de $missing enregistrement(s)');

            socket.write('${jsonEncode({
                  'type': 'request_missing_records',
                  'table': table,
                  'their_count': our,
                  'timestamp': DateTime.now().toIso8601String(),
                })}\n');

            await Future.delayed(const Duration(milliseconds: 100));
          }

          notifyListeners();
        }
      }

      _addMessage('✅ Sync tables terminée');
    } finally {
      _isSyncing = false;
      await _updatePendingCount();
      notifyListeners();
    }
  }
  // ═══════════════════════════════════════════════════════════════
  // AUTO-SYNC PeRIODIQUE
  // ═══════════════════════════════════════════════════════════════

  void _startAutoSyncTimer() {
    _stopAutoSyncTimer();
    _autoSyncTimer = Timer.periodic(_autoSyncInterval, (_) async {
      if (!_isConnected) return;
      final pending = await _syncTracking.getPendingCount();
      if (pending > 0) {
        debugPrint('⏱️ Auto-sync: $pending changements → envoi');
        await _sendOwnPendingChanges();
      }
    });
  }

  void _stopAutoSyncTimer() {
    _autoSyncTimer?.cancel();
    _autoSyncTimer = null;
  }

  // ═══════════════════════════════════════════════════════════════
  // CLIENT CONNECTe AU SERVEUR
  // ═══════════════════════════════════════════════════════════════

  Future<void> _onClientConnected(Socket socket) async {
    final clientId = 'client_${DateTime.now().millisecondsSinceEpoch}';
    final remoteIp = socket.remoteAddress.address;
    _connectedClients.add(_ClientConnection(
      id: clientId,
      socket: socket,
      remoteIp: remoteIp,
    ));
    _addMessage('✅ Client connecté: $remoteIp (${_connectedClients.length} total)');
    _handleSocket(socket, 'server', clientId);
    _startAutoSyncTimer();
    notifyListeners();

    // Délai puis sync complète avec ce nouveau client
    await Future.delayed(const Duration(seconds: 1));
    await runFullSync(specificSocket: socket);

    // Notifier les autres clients qu'un nouveau est arrivé
    // pour qu'ils se re-synchronisent aussi
    if (_connectedClients.length > 1) {
      _addMessage('🔄 Notification aux autres clients du nouveau pair...');
      final others = _connectedClients.where((c) => c.socket != socket).toList();
      for (final other in others) {
        try {
          await Future.delayed(const Duration(milliseconds: 500));
          await runFullSync(specificSocket: other.socket);
        } catch (e) {
          debugPrint('❌ Re-sync autre client: $e');
        }
      }
    }
  }

  Future<void> _onClientDisconnected(String clientId) async {
    _connectedClients.removeWhere((c) => c.id == clientId);
    _addMessage('❌ Client deconnecte: $clientId');
    if (_connectedClients.isEmpty) _stopAutoSyncTimer();
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════════
  // SYNC BIDIRECTIONNELLE
  // ═══════════════════════════════════════════════════════════════

  // ═══════════════════════════════════════════════════════════════
  // ENVOI DE NOS CHANGEMENTS EN ATTENTE
  // ═══════════════════════════════════════════════════════════════

  Future<void> _sendOwnPendingChanges({List<Socket>? specificSockets}) async {
    if (_isSyncing) return;
    final targets = specificSockets ?? _getTargetSockets();
    if (targets.isEmpty) return;

    final pending = await _syncTracking.getPendingCount();
    if (pending == 0) return;

    _isSyncing = true;
    notifyListeners();

    try {
      for (final socket in targets) {
        await _syncSend.sendPendingChanges(socket);
      }
      _lastSyncTime = DateTime.now();
      await _updatePendingCount();
      _addMessage('✅ $pending modification(s) envoyee(s)');
    } catch (e) {
      debugPrint('❌ _sendOwnPendingChanges: $e');
      _addMessage('❌ Erreur envoi: $e');
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // GESTION DES SOCKETS
  // ═══════════════════════════════════════════════════════════════

  void _handleSocket(Socket socket, String mode, String? clientId) {
    socket.listen(
      (data) async {
        try {
          List<String> messages;
          if (mode == 'server') {
            final conn = _connectedClients.firstWhere((c) => c.id == clientId);
            messages = conn.appendAndExtract(data);
          } else {
            _clientBuffer += String.fromCharCodes(data);
            final parts = _clientBuffer.split('\n');
            _clientBuffer = parts.removeLast();
            messages = parts.where((p) => p.trim().isNotEmpty).toList();
          }
          for (final msg in messages) {
            await _handleMessage(msg, sourceSocket: socket, clientId: clientId);
          }
        } catch (e) {
          debugPrint('❌ Erreur traitement donnees: $e');
        }
      },
      onError: (e) {
        debugPrint('❌ Erreur socket: $e');
        _onSocketLost(mode, clientId);
      },
      onDone: () => _onSocketLost(mode, clientId),
    );
  }

  void _onSocketLost(String mode, String? clientId) {
    if (mode == 'server' && clientId != null) {
      _onClientDisconnected(clientId);
    } else if (mode == 'client') {
      _clientSocket = null;
      _isConnected = false;
      _stopAutoSyncTimer();
      _addMessage('❌ Deconnecte du serveur — retry...');
      notifyListeners();
      _startRetryLoop();
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // ROUTEUR DE MESSAGES
  // ═══════════════════════════════════════════════════════════════

  Future<void> _handleMessage(
    String message, {
    required Socket sourceSocket,
    String? clientId,
  }) async {
    try {
      if (message.isEmpty) return;

      final payload = jsonDecode(message) as Map<String, dynamic>;
      final type = payload['type'] as String? ?? '';

      debugPrint('📨 Message reçu type=$type');
      if (payload['type'] == 'sync_changes') {
        final batchNumber = payload['batch_number'] ?? 1;
        final batchSize = payload['batch_size'] ?? 0;
        final total = payload['total_changes'] ?? 0;

        debugPrint(
          '📥 Batch $batchNumber reçu : $batchSize/$total',
        );

        // Traiter normalement
        await _syncReceive.receiveAndApplyChanges(message);
      }

      switch (type) {
        case 'record_sync':
          await _handleRecordSync(payload, sourceSocket);
          break;

        case 'record_ack':
          final table = payload['table'] as String;
          final id = payload['id'] as int;
          final status = payload['status'] as String? ?? 'ok';
          final error = payload['error'] as String?;

          _resolveAck(table, id, status);

          if (status == 'ok') {
            debugPrint('✅ ACK $table ID=$id');
          } else {
            debugPrint('❌ ACK $table ID=$id → $status: $error');
          }
          break;
        // ── Le distant demande nos comptages ──────────────────────
        case 'table_counts_request':
          _addMessage('📥 Demande de comptages reçue');
          await _syncSend.sendTableCounts(sourceSocket);
          await _sendOwnPendingChanges(specificSockets: [sourceSocket]);
          break;

        // ── Le distant nous renvoie ses comptages ─────────────────
        case 'table_counts_response':
          await _handleTableCountsResponse(message, targetSocket: sourceSocket);
          break;

        // ── Le distant nous envoie des changements (push) ─────────
        case 'sync_changes':
          await _handleSyncChanges(
            message,
            sourceSocket: sourceSocket,
            clientId: clientId,
          );
          break;

        // ── Le distant nous envoie des enregistrements manquants ──
        // Côte RECEVEUR : on les insere localement.
        case 'missing_records':
          _addMessage('⬇️ Enregistrements manquants reçus');
          final result = await _syncReceive.receiveMissingRecords(message);
          debugPrint(
            '📥 missing_records applique : '
            '${result['inserted']} inseres, ${result['errors']} erreurs',
          );
          _addMessage(
            '✅ Pull reçu : ${result['inserted']} inseres'
            '${result['errors'] > 0 ? ", ${result['errors']} erreurs" : ""}',
          );
          notifyListeners();
          break;

        // ── Le distant nous DEMANDE de lui envoyer des enreg. ─────
        // Côte eMETTEUR : on lit nos donnees et on les pousse.
        case 'request_missing_records':
          final tableName = payload['table'] as String;
          final theirCount = payload['their_count'] as int? ?? 0;
          _addMessage('📥 Demande pull reçue : $tableName (leur count=$theirCount)');
          await _syncSend.handleRequestMissingRecords(sourceSocket, payload);
          break;

        // ── Impression ────────────────────────────────────────────
        // ── Impression ────────────────────────────────────────────
        case 'print_request':
          await _handlePrintRequest(message);
          break;

        case 'print_payement_request':
          await _handlePrintPartenairePayementRequest(message);
          break;

        case 'print_partner_request':
          await _handlePrintPartenaireRequest(message);
          break;

        // ── Sync complete (reset + rechargement) ──────────────────
        case 'full_sync_request':
          _addMessage('📥 Sync complete demandee');
          await _handleFullSyncRequest(sourceSocket);
          break;

        case 'full_sync_start':
          _addMessage('🗑️ Sync complete : effacement local...');
          await _syncReceive.clearAllExceptUsers();
          break;

        case 'full_sync_done':
          _addMessage('✅ Sync complete terminee');
          _lastSyncTime = DateTime.now();
          notifyListeners();
          break;

        default:
          debugPrint('⚠️ Type inconnu: $type');
      }
    } catch (e) {
      debugPrint('❌ _handleMessage: $e');
      _addMessage('❌ Erreur message: $e');
    }
  }

  Future<void> _handleRecordSync(
    Map<String, dynamic> payload,
    Socket sourceSocket,
  ) async {
    final tableName = payload['table'] as String;
    final record = payload['record'] as Map<String, dynamic>;
    final id = payload['id'] as int? ?? 0;

    try {
      await _syncReceive.applySingleRecord(tableName, record);

      // ACK à l'émetteur
      sourceSocket.write('${jsonEncode({
            'type': 'record_ack',
            'table': tableName,
            'id': id,
            'status': 'ok',
            'timestamp': DateTime.now().toIso8601String(),
          })}\n');

      debugPrint('📥 $tableName ID=$id → inséré, ACK envoyé');

      // ── BROADCAST AUX AUTRES CLIENTS ──────────────────────────
      // Si on est serveur, retransmettre aux autres clients connectés
      if (_isServer) {
        final otherClients = _connectedClients.where((c) => c.socket != sourceSocket).toList();

        if (otherClients.isNotEmpty) {
          final broadcastPayload = jsonEncode(payload);
          for (final client in otherClients) {
            try {
              client.socket.write('$broadcastPayload\n');
              debugPrint('📡 Broadcast $tableName ID=$id → ${client.remoteIp}');
            } catch (e) {
              debugPrint('❌ Broadcast échoué → ${client.remoteIp}: $e');
            }
          }
        }
      }
    } catch (e) {
      sourceSocket.write('${jsonEncode({
            'type': 'record_ack',
            'table': tableName,
            'id': id,
            'status': 'error',
            'error': e.toString(),
            'timestamp': DateTime.now().toIso8601String(),
          })}\n');
      debugPrint('❌ $tableName ID=$id → erreur: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // HANDLER : IMPRESSION
  // ═══════════════════════════════════════════════════════════════

  Future<void> _handlePrintRequest(String message) async {
    if (!_isServer) return;
    try {
      final payload = jsonDecode(message) as Map<String, dynamic>;
      final invoice = InvoiceModel.fromJson(payload['invoice'] as Map<String, dynamic>);
      final company = CompanyModel.fromJson(payload['company'] as Map<String, dynamic>);
      final items = (payload['items'] as List)
          .map((i) => InvoiceItemModel.fromJson(i as Map<String, dynamic>))
          .toList();
      final clientName = payload['clientName'] as String?;
      final vendorName = payload['vendorName'] as String?;
      await InvoicePrintService.saveAndOpenInvoice(
        invoice: invoice,
        company: company,
        items: items,
        clientName: clientName,
        vendorName: vendorName,
      );
      _addMessage('🖨️ Impression #${invoice.invoiceNumber}');
    } catch (e) {
      debugPrint('❌ _handlePrintRequest: $e');
    }
  }
  // ═══════════════════════════════════════════════════════════════
  // HANDLER : IMPRESSION PARTENAIRE VENTE CREDIT
  // ═══════════════════════════════════════════════════════════════

  Future<void> _handlePrintPartenaireRequest(String message) async {
    if (!_isServer) {
      debugPrint('⚠️ Je ne suis pas le serveur, je ne peux pas imprimer');
      return;
    }

    try {
      debugPrint('📥 Reception demande impression partenaire');
      final payload = jsonDecode(message) as Map<String, dynamic>;

      // Verification du type
      if (payload['type'] != 'print_partner_request') {
        debugPrint('⚠️ Type incorrect: ${payload['type']}');
        return;
      }

      debugPrint('📄 Payload reçu: ${payload.keys}');

      // Extraction avec verification
      if (!payload.containsKey('sale') ||
          !payload.containsKey('items') ||
          !payload.containsKey('partner') ||
          !payload.containsKey('company')) {
        debugPrint('❌ Champs manquants dans le payload');
        return;
      }

      final sale = PartnerCreditSaleModel.fromJson(payload['sale'] as Map<String, dynamic>);

      final items = (payload['items'] as List)
          .map((i) => PartnerCreditSaleItemModel.fromJson(i as Map<String, dynamic>))
          .toList();

      final partner = PartnerModel.fromJson(payload['partner'] as Map<String, dynamic>);

      final company = CompanyModel.fromJson(payload['company'] as Map<String, dynamic>);

      final vendorName = payload['vendorName'] as String?;

      debugPrint('✅ Donnees extraites avec succes');
      debugPrint('   - Facture: ${sale.numeroFacture}');
      debugPrint('   - Partenaire: ${partner.nom}');
      debugPrint('   - Items: ${items.length}');

      await PartnerCreditSalePrintService.saveAndOpenInvoice(
        sale: sale,
        items: items,
        partner: partner,
        company: company,
        vendorName: vendorName,
      );

      _addMessage('🖨️ Impression #${sale.numeroFacture}');
      debugPrint('✅ Impression partenaire terminee');
    } catch (e, stackTrace) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ ERREUR _handlePrintPartenaireRequest');
      debugPrint('⚠️ Erreur: $e');
      debugPrint('📚 StackTrace: $stackTrace');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      _addMessage('❌ Erreur impression partenaire: $e');
    }
  }

  Future<void> _handlePrintPartenairePayementRequest(String message) async {
    if (!_isServer) {
      debugPrint('⚠️ Je ne suis pas le serveur, je ne peux pas imprimer');
      return;
    }

    try {
      debugPrint('📥 Reception demande impression paiement');
      final payload = jsonDecode(message) as Map<String, dynamic>;

      // Verification du type
      if (payload['type'] != 'print_payement_request') {
        debugPrint('⚠️ Type incorrect: ${payload['type']}');
        return;
      }

      debugPrint('📄 Payload reçu: ${payload.keys}');

      // Extraction avec verification
      if (!payload.containsKey('payement') ||
          !payload.containsKey('partner') ||
          !payload.containsKey('company')) {
        debugPrint('❌ Champs manquants dans le payload');
        return;
      }

      final payment = PartnerPaymentModel.fromJson(payload['payement'] as Map<String, dynamic>);

      final partner = PartnerModel.fromJson(payload['partner'] as Map<String, dynamic>);

      final company = CompanyModel.fromJson(payload['company'] as Map<String, dynamic>);

      debugPrint('✅ Donnees extraites avec succes');
      debugPrint('   - Reçu: ${payment.numeroRecu}');
      debugPrint('   - Partenaire: ${partner.nom}');
      debugPrint('   - Montant: ${payment.montant}');

      await PartnerPaymentPrintService.saveAndOpenReceipt(
        payment: payment,
        partner: partner,
        company: company,
      );

      _addMessage('🖨️ Impression reçu #${payment.numeroRecu}');
      debugPrint('✅ Impression paiement terminee');
    } catch (e, stackTrace) {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('❌ ERREUR _handlePrintPartenairePayementRequest');
      debugPrint('⚠️ Erreur: $e');
      debugPrint('📚 StackTrace: $stackTrace');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      _addMessage('❌ Erreur impression paiement: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // HANDLER : SYNC CHANGES
  // ═══════════════════════════════════════════════════════════════
  Future<void> _handleSyncChanges(
    String message, {
    required Socket sourceSocket,
    String? clientId,
  }) async {
    _isSyncing = true;
    notifyListeners();

    try {
      final result = await _syncReceive.receiveAndApplyChanges(message);
      final applied = result['applied'] ?? 0;
      final skipped = result['skipped'] ?? 0;

      if (result['success'] == true) {
        _addMessage('✅ Sync: $applied appliqués, $skipped ignorés');
        _lastSyncTime = DateTime.now();

        // Broadcast aux autres clients si on est serveur
        if (_isServer && applied > 0) {
          await _broadcastToOtherClients(message, excludeSocket: sourceSocket);
        }
      } else {
        _addMessage('❌ Erreur sync: ${result['message']}');
      }
    } catch (e) {
      _addMessage('❌ Erreur sync: $e');
    } finally {
      _isSyncing = false;
      await _updatePendingCount();
      notifyListeners();
    }
  }
  // ═══════════════════════════════════════════════════════════════
  // HANDLER : TABLE COUNTS RESPONSE
  // ═══════════════════════════════════════════════════════════════

  Future<void> _handleTableCountsResponse(
    String message, {
    required Socket targetSocket,
  }) async {
    try {
      final payload = jsonDecode(message) as Map<String, dynamic>;
      final theirCounts = payload['counts'] as Map<String, dynamic>;
      final countsMap = theirCounts.map((k, v) => MapEntry(k, (v as num).toInt()));

      // Callback manuel (PartnerSyncPage)
      if (_pendingCountsCallback != null) {
        _pendingCountsCallback!(countsMap);
        _pendingCountsCallback = null;
        return;
      }

      // Compléter le completer pour runFullSync
      if (_remoteCountsCompleter != null && !_remoteCountsCompleter!.isCompleted) {
        _remoteCountsCompleter!.complete(countsMap);
        return;
      }

      // Sync automatique fallback
      await _compareAndSendMissing(targetSocket, theirCounts);
    } catch (e) {
      debugPrint('❌ _handleTableCountsResponse: $e');
      _pendingCountsCallback = null;
      if (_remoteCountsCompleter != null && !_remoteCountsCompleter!.isCompleted) {
        _remoteCountsCompleter!.completeError(e);
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // COMPARAISON ET ENVOI AUTOMATIQUE
  // ═══════════════════════════════════════════════════════════════

  Future<void> _compareAndSendMissing(
    Socket socket,
    Map<String, dynamic> theirCountsRaw,
  ) async {
    try {
      final theirCounts = theirCountsRaw.map((k, v) => MapEntry(k, (v as num).toInt()));
      final localCounts = await _getLocalCounts();

      int totalSent = 0;
      final List<String> tablesWithDiff = [];

      for (final entry in localCounts.entries) {
        final tableName = entry.key;
        final ourCount = entry.value;
        final theirCount = theirCounts[tableName] ?? 0;

        if (ourCount > theirCount) {
          final missing = ourCount - theirCount;
          debugPrint('📤 $tableName: nous=$ourCount, eux=$theirCount → $missing à envoyer');
          await _syncSend.sendMissingRecords(socket, tableName, missing);
          // Important : attendre un peu + eventuellement demander confirmation
          await Future.delayed(const Duration(milliseconds: 150));
          totalSent += missing;
          tablesWithDiff.add(tableName);
          await Future.delayed(const Duration(milliseconds: 50));
        } else if (ourCount < theirCount) {
          // Le distant a plus : lui demander de nous les envoyer
          final missingOnOurSide = theirCount - ourCount;
          debugPrint(
            '⬇️ $tableName: eux=$theirCount, nous=$ourCount '
            '→ pull $missingOnOurSide enreg.',
          );
          final pullPayload = {
            'type': 'request_missing_records',
            'table': tableName,
            'their_count': ourCount,
            'timestamp': DateTime.now().toIso8601String(),
          };
          socket.write('${jsonEncode(pullPayload)}\n');
        }
      }

      if (totalSent > 0) {
        _addMessage(
          '✅ $totalSent enreg. envoyes (${tablesWithDiff.length} table(s))',
        );
      } else {
        _addMessage('✅ Bases dejà synchronisees');
      }
    } catch (e) {
      debugPrint('❌ _compareAndSendMissing: $e');
      _addMessage('❌ Erreur comparaison: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // COMPTAGES LOCAUX
  // ═══════════════════════════════════════════════════════════════

  Future<Map<String, int>> _getLocalCounts() async {
    final isar = IsarService.instance;
    return {
      'PrintSettingsModel': await isar.printSettingsModels.count(),
      'CashRegisterHistoryModel': await isar.cashRegisterHistoryModels.count(),
      'ProformaModel': await isar.proformaModels.count(),
      'ProformaItemModel': await isar.proformaItemModels.count(),
      'ProformaSettingsModel': await isar.proformaSettingsModels.count(),
      'TransactionModel': await isar.transactions.count(),
      'OrangeMoneyInvoiceModel': await isar.orangeMoneyInvoiceModels.count(),
      'CommandeModel': await isar.commandes.count(),
      'ClientModel': await isar.clientModels.count(),
      'SupplierModel': await isar.supplierModels.count(),
      'ProductModel': await isar.productModels.count(),
      'InvoiceModel': await isar.invoiceModels.count(),
      'InvoiceItemModel': await isar.invoiceItemModels.count(),
      'StockMovementModel': await isar.stockMovementModels.count(),
      'ExpenseModel': await isar.expenseModels.count(),
      'CashRegisterModel': await isar.cashRegisterModels.count(),
      'MachineConfigModel': await isar.machineConfigModels.count(),
      'InventoryModel': await isar.inventoryModels.count(),
      'PartnerCreditSaleItemModel': await isar.partnerCreditSaleItemModels.count(),
      'PartnerCreditSaleModel': await isar.partnerCreditSaleModels.count(),
      'PartnerAccountMovementModel': await isar.partnerAccountMovementModels.count(),
      'PartnerPaymentModel': await isar.partnerPaymentModels.count(),
      'PartnerModel': await isar.partnerModels.count(),
      'OrderItemModel': await isar.orderItemModels.count(),
      'ClientDebtModel': await isar.clientDebtModels.count(),
      'ClientPaymentModel': await isar.clientPaymentModels.count(),
      'SupplierDebtModel': await isar.supplierDebtModels.count(),
      'SupplierInvoiceModel': await isar.supplierInvoiceModels.count(),
      'SupplierOrderItemModel': await isar.supplierOrderItemModels.count(),
      'SupplierOrderModel': await isar.supplierOrderModels.count(),
      'SupplierPaymentModel': await isar.supplierPaymentModels.count(),
      'TransportModel': await isar.transportModels.count(),
      'DeliveryNoteModel': await isar.deliveryNoteModels.count(),
      'CompanyModel': await isar.companyModels.count(),
      'Client': await isar.clients.count(),
      'Fournisseur': await isar.fournisseurs.count(),
    };
  }

  // ═══════════════════════════════════════════════════════════════
  // SYNC COMPLeTE DEPUIS LE SERVEUR
  // ═══════════════════════════════════════════════════════════════

  Future<Map<String, dynamic>> requestFullSyncFromServer() async {
    if (_isServer) return {'success': false, 'message': 'Vous êtes serveur'};
    if (!_isConnected || _clientSocket == null) {
      return {'success': false, 'message': 'Non connecte'};
    }
    try {
      _addMessage('🔄 Sync complete demandee...');
      final payload = {
        'type': 'full_sync_request',
        'device_id': await _syncTracking.getDeviceId(),
        'timestamp': DateTime.now().toIso8601String(),
      };
      _clientSocket!.write('${jsonEncode(payload)}\n');
      notifyListeners();
      return {'success': true};
    } catch (e) {
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  Future<void> _handleFullSyncRequest(Socket sourceSocket) async {
    if (!_isServer) return;
    _addMessage('📤 Sync complete — envoi de la BD...');

    const tables = [
      'TransactionModel',
      'CommandeModel',
      'ClientModel',
      'SupplierModel',
      'ProductModel',
      'InvoiceModel',
      'InvoiceItemModel',
      'StockMovementModel',
      'ExpenseModel',
      'CashRegisterModel',
      'MachineConfigModel',
      'InventoryModel',
      'PartnerCreditSaleItemModel',
      'PartnerCreditSaleModel',
      'PartnerAccountMovementModel',
      'PartnerPaymentModel',
      'PartnerModel',
      'OrderItemModel',
      'ClientDebtModel',
      'ClientPaymentModel',
      'SupplierDebtModel',
      'SupplierInvoiceModel',
      'SupplierOrderItemModel',
      'SupplierOrderModel',
      'SupplierPaymentModel',
      'TransportModel',
      'DeliveryNoteModel',
      'CompanyModel',
    ];

    sourceSocket.write('${jsonEncode({'type': 'full_sync_start'})}\n');
    await Future.delayed(const Duration(milliseconds: 300));

    for (final table in tables) {
      await _syncSend.sendAllRecordsForTable(sourceSocket, table);
      await Future.delayed(const Duration(milliseconds: 50));
    }

    sourceSocket.write('${jsonEncode({'type': 'full_sync_done'})}\n');
    _addMessage('✅ Sync complete envoyee');
  }

  // ═══════════════════════════════════════════════════════════════
  // SYNC MANUELLE
  // ═══════════════════════════════════════════════════════════════

  // Future<Map<String, dynamic>> syncNow() async {
  //   if (_isSyncing) return {'success': false, 'message': 'Dejà en cours'};
  //   final targets = _getTargetSockets();
  //   if (targets.isEmpty) return {'success': false, 'message': 'Non connecte'};
  //   await _performBidirectionalSync();
  //   return {'success': true};
  // }

  // ═══════════════════════════════════════════════════════════════
  // SYNC TABLES SPeCIFIQUES
  // ═══════════════════════════════════════════════════════════════

  Future<Map<String, dynamic>> syncSpecificTables(List<String> tableNames) async {
    if (_isSyncing) return {'success': false, 'message': 'Dejà en cours'};
    final targets = _getTargetSockets();
    if (targets.isEmpty) return {'success': false, 'message': 'Non connecte'};

    _isSyncing = true;
    notifyListeners();

    try {
      int totalSent = 0;
      for (final socket in targets) {
        final result = await _syncSend.sendPendingChangesForTables(socket, tableNames);
        if (result['success'] == true) {
          totalSent += (result['count'] as int? ?? 0);
        }
      }
      _lastSyncTime = DateTime.now();
      await _updatePendingCount();
      _addMessage('✅ Sync tables: $totalSent modif.');
      return {'success': true, 'count': totalSent};
    } catch (e) {
      return {'success': false, 'message': 'Erreur: $e'};
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // COMPARAISON MANUELLE (PartnerSyncPage)
  // ═══════════════════════════════════════════════════════════════

  Future<void> requestTableCountsForComparison(
    Function(Map<String, int>) onCountsReceived,
  ) async {
    _pendingCountsCallback = onCountsReceived;
    final targets = _getTargetSockets();
    if (targets.isEmpty) {
      _pendingCountsCallback = null;
      return;
    }
    for (final socket in targets) {
      try {
        final payload = {
          'type': 'table_counts_request',
          'device_id': await _syncTracking.getDeviceId(),
          'timestamp': DateTime.now().toIso8601String(),
        };
        socket.write('${jsonEncode(payload)}\n');
        _addMessage('📤 Demande de comparaison envoyee');
      } catch (e) {
        debugPrint('❌ requestTableCountsForComparison: $e');
        _pendingCountsCallback = null;
      }
    }
  }
  // ═══════════════════════════════════════════════════════════════
  // FULL SYNC ROBUSTE (à inserer)
  // ═══════════════════════════════════════════════════════════════

  FullSyncStatus _fullSyncStatus = FullSyncStatus.idle;
  String _fullSyncMessage = '';
  static const int _maxSyncRetries = 1;
  Completer<Map<String, int>>? _remoteCountsCompleter;

  FullSyncStatus get fullSyncStatus => _fullSyncStatus;
  String get fullSyncMessage => _fullSyncMessage;

  // ═══════════════════════════════════════════════════════════════
  // FULL SYNC PRINCIPAL
  // ═══════════════════════════════════════════════════════════════
  Future<void> runFullSync({Socket? specificSocket}) async {
    if (_isSyncing) {
      _addMessage('⚠️ Sync déjà en cours');
      return;
    }

    final targets = specificSocket != null ? [specificSocket] : _getTargetSockets();
    if (targets.isEmpty) {
      _addMessage('❌ Aucun appareil connecté');
      return;
    }

    _isSyncing = true;
    _syncStats.clear();
    _setStatus(FullSyncStatus.idle, '');
    notifyListeners();

    try {
      for (final socket in targets) {
        await _runSmartSyncForSocket(socket);
      }
    } finally {
      _isSyncing = false;
      _lastSyncTime = DateTime.now();
      await _updatePendingCount();
      notifyListeners();
    }
  }

  Future<void> _runSmartSyncForSocket(Socket socket) async {
    try {
      // ── ÉTAPE 1 : Comparer les comptages ──────────────────────────
      _setStatus(FullSyncStatus.comparing, '🔄 Comparaison des bases...');

      final remoteCounts = await _requestAndWaitCounts(socket);
      if (remoteCounts == null) {
        _setStatus(FullSyncStatus.error, '❌ Pas de réponse du distant');
        return;
      }

      final localCounts = await _getLocalCounts();

      // ── ÉTAPE 2 : Calculer les différences ────────────────────────
      final List<String> toPush = []; // tables où on a plus
      final List<String> toPull = []; // tables où le distant a plus
      final List<String> synced = []; // tables identiques

      for (final entry in localCounts.entries) {
        final table = entry.key;
        final our = entry.value;
        final their = remoteCounts[table] ?? 0;

        if (our > their) {
          toPush.add(table);
        } else if (our < their) {
          toPull.add(table);
        } else {
          synced.add(table);
        }
      }

      _addMessage(
        '📊 Comparaison: ${synced.length} OK, '
        '${toPush.length} à envoyer, '
        '${toPull.length} à recevoir',
      );

      if (toPush.isEmpty && toPull.isEmpty) {
        _setStatus(FullSyncStatus.done, '✅ Bases déjà synchronisées');
        return;
      }

      // ── ÉTAPE 3 : PUSH — envoyer ce qui manque au distant ─────────
      if (toPush.isNotEmpty) {
        _setStatus(FullSyncStatus.sendingOwnData, '📤 Envoi des données manquantes...');

        for (final table in toPush) {
          final our = localCounts[table] ?? 0;
          final their = remoteCounts[table] ?? 0;
          final missing = our - their;

          _addMessage('📤 $table : envoi de $missing enregistrement(s)');

          try {
            final stats = await _syncSend.sendTableRecordsWithAck(
                socket, table, (key) => _getOrCreateAckCompleter(key),
                theirCount: remoteCounts[table] ?? 0);

            _syncStats[table] = stats;
            final ok = stats['ackOk'] as int;
            final errors = stats['errors'] as int;

            _addMessage(
              '${errors == 0 ? "✅" : "⚠️"} $table : $ok/$missing ACK'
              '${errors > 0 ? " ($errors erreurs)" : ""}',
            );
          } catch (e) {
            _addMessage('❌ $table : $e');
          }

          await Future.delayed(const Duration(milliseconds: 50));
          notifyListeners();
        }
      }

      // ── ÉTAPE 4 : PULL — demander ce qui nous manque ──────────────
      if (toPull.isNotEmpty) {
        _setStatus(FullSyncStatus.waitingForRemote, '📥 Réception des données manquantes...');

        for (final table in toPull) {
          final our = localCounts[table] ?? 0;
          final their = remoteCounts[table] ?? 0;
          final missing = their - our;

          _addMessage('📥 $table : demande de $missing enregistrement(s)');

          socket.write('${jsonEncode({
                'type': 'request_missing_records',
                'table': table,
                'their_count': our,
                'timestamp': DateTime.now().toIso8601String(),
              })}\n');

          await Future.delayed(const Duration(milliseconds: 100));
        }
      }

      _setStatus(FullSyncStatus.done, '✅ Synchronisation terminée');

      final totalOk = _syncStats.values.fold<int>(0, (s, v) => s + (v['ackOk'] as int? ?? 0));
      final totalErr = _syncStats.values.fold<int>(0, (s, v) => s + (v['errors'] as int? ?? 0));
      _addMessage('📊 Résumé: $totalOk envoyés OK, $totalErr erreurs');
    } catch (e) {
      _setStatus(FullSyncStatus.error, '❌ Erreur sync: $e');
    }
  }

  Future<void> _runFullSyncForSocket(Socket socket) async {
    try {
      _setStatus(FullSyncStatus.sendingOwnData, '📤 Envoi de notre base...');
      await _sendEntireDatabase(socket);

      _setStatus(FullSyncStatus.waitingForRemote, '📥 Demande des données distantes...');
      final remoteCounts = await _requestAndWaitCounts(socket);
      if (remoteCounts == null) {
        _setStatus(FullSyncStatus.error, '❌ Pas de réponse du distant (timeout)');
        return;
      }

      final localCounts = await _getLocalCounts();
      _setStatus(FullSyncStatus.inserting, '🔄 Insertion des différences...');

      for (final entry in localCounts.entries) {
        final table = entry.key;
        final our = entry.value;
        final their = remoteCounts[table] ?? 0;

        if (our > their) {
          await _syncSend.sendMissingRecords(socket, table, our - their);
          await Future.delayed(const Duration(milliseconds: 100));
        } else if (our < their) {
          socket.write('${jsonEncode({
                'type': 'request_missing_records',
                'table': table,
                'their_count': our,
              })}\n');
          await Future.delayed(const Duration(milliseconds: 50));
        }
      }

      _setStatus(FullSyncStatus.done, '✅ Synchronisation terminée');
    } catch (e) {
      _setStatus(FullSyncStatus.error, '❌ Erreur sync : $e');
    }
  }

  Future<Map<String, int>?> _requestAndWaitCounts(Socket socket) async {
    _remoteCountsCompleter = Completer();
    try {
      socket.write('${jsonEncode({'type': 'table_counts_request'})}\n');
      return await _remoteCountsCompleter!.future.timeout(const Duration(seconds: 8));
    } on TimeoutException {
      _addMessage('⚠️ Timeout counts — distant ne répond pas');
      return null;
    } finally {
      _remoteCountsCompleter = null;
    }
  }
  // Future<void> _runFullSyncForSocket(Socket socket) async {
  //   for (int attempt = 1; attempt <= _maxSyncRetries; attempt++) {
  //     try {
  //       _setStatus(FullSyncStatus.sendingOwnData,
  //           '📤 etape 1/5 — Envoi complet de notre base... ${attempt > 1 ? "(Tentative $attempt)" : ""}');

  //       await _sendEntireDatabase(socket);

  //       _setStatus(
  //           FullSyncStatus.waitingForRemote, '📥 etape 2/5 — Demande des donnees distantes...');
  //       socket.write('${jsonEncode({'type': 'full_db_request'})}\n');

  //       await Future.delayed(const Duration(seconds: 4)); // Augmente

  //       _setStatus(FullSyncStatus.comparing, '🔄 etape 3/5 — Comparaison des tables...');
  //       final remoteCounts = await _requestAndWaitCounts(socket);
  //       if (remoteCounts == null) throw TimeoutException('Timeout remote counts');

  //       final localCounts = await _getLocalCounts();

  //       _setStatus(FullSyncStatus.inserting, '🔄 etape 4/5 — Insertion des differences...');
  //       bool hadDiff = false;

  //       for (final entry in localCounts.entries) {
  //         final table = entry.key;
  //         final our = entry.value;
  //         final their = remoteCounts[table] ?? 0;

  //         if (our > their) {
  //           await _syncSend.sendMissingRecords(socket, table, our - their);
  //           hadDiff = true;
  //           await Future.delayed(const Duration(milliseconds: 300)); // Augmente
  //         } else if (our < their) {
  //           socket.write('${jsonEncode({
  //                 'type': 'request_missing_records',
  //                 'table': table,
  //                 'their_count': our,
  //               })}\n');
  //           hadDiff = true;
  //           await Future.delayed(const Duration(milliseconds: 200));
  //         }
  //       }

  //       if (hadDiff) await Future.delayed(const Duration(seconds: 5)); // Augmente

  //       _setStatus(FullSyncStatus.verifying, '✅ etape 5/5 — Verification finale...');
  //       final finalRemote = await _requestAndWaitCounts(socket);
  //       if (finalRemote == null) throw TimeoutException('Timeout verification');

  //       final finalLocal = await _getLocalCounts();
  //       bool allSynced = finalLocal.entries.every((e) => (finalRemote[e.key] ?? 0) == e.value);

  //       if (allSynced) {
  //         _setStatus(FullSyncStatus.done, '🎉 Synchronisation complete reussie !');
  //         return;
  //       }

  //       if (attempt < _maxSyncRetries) {
  //         _addMessage('⚠️ ecarts detectes → nouvelle tentative...');
  //         await Future.delayed(const Duration(seconds: 3));
  //       } else {
  //         _setStatus(FullSyncStatus.error, '⚠️ Sync terminee avec des ecarts residuels');
  //       }
  //     } catch (e) {
  //       _setStatus(FullSyncStatus.error, '❌ Erreur FullSync : $e');
  //       if (attempt < _maxSyncRetries) {
  //         await Future.delayed(const Duration(seconds: 2));
  //       }
  //     }
  //   }
  // }

  // Future<Map<String, int>?> _requestAndWaitCounts(Socket socket) async {
  //   _remoteCountsCompleter = Completer();
  //   try {
  //     socket.write('${jsonEncode({'type': 'table_counts_request'})}\n');
  //     return await _remoteCountsCompleter!.future.timeout(const Duration(seconds: 15));
  //   } on TimeoutException {
  //     return null;
  //   } finally {
  //     _remoteCountsCompleter = null;
  //   }
  // }

  Future<void> _sendEntireDatabase(Socket socket) async {
    const tables = [
      'TransactionModel',
      'CommandeModel',
      'ClientModel',
      'SupplierModel',
      'ProductModel',
      'InvoiceModel',
      'InvoiceItemModel',
      'StockMovementModel',
      'ExpenseModel',
      'CashRegisterModel',
      'MachineConfigModel',
      'InventoryModel',
      'PartnerCreditSaleItemModel',
      'PartnerCreditSaleModel',
      'PartnerAccountMovementModel',
      'PartnerPaymentModel',
      'PartnerModel',
      'OrderItemModel',
      'ClientDebtModel',
      'ClientPaymentModel',
      'SupplierDebtModel',
      'SupplierInvoiceModel',
      'SupplierOrderItemModel',
      'SupplierOrderModel',
      'SupplierPaymentModel',
      'TransportModel',
      'DeliveryNoteModel',
      'CompanyModel',
      'Client',
      'Fournisseur',
    ];

    _addMessage('📤 Envoi complet de la base (${tables.length} tables)...');
    for (final table in tables) {
      await _syncSend.sendAllRecordsForTable(socket, table);
      await Future.delayed(const Duration(milliseconds: 25));
    }
  }

  void _setStatus(FullSyncStatus status, String message) {
    _fullSyncStatus = status;
    _fullSyncMessage = message;
    _addMessage(message);
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════════
  // MISE À JOUR DES MeTHODES EXISTANTES (à remplacer)
  // ═══════════════════════════════════════════════════════════════
  Future<Map<String, dynamic>> syncNow() async {
    if (_isSyncing) return {'success': false, 'message': 'Dejà en cours'};
    await runFullSync();
    return {'success': true, 'message': 'Sync complete lancee'};
  }

  // Dans _onClientConnected → remplacer l'appel
  // Remplace cette ligne :
  // await _performBidirectionalSync(specificSocket: socket);
  // Par :await runFullSync(specificSocket = socket);

  // Dans la connexion client reussie (_startRetryLoop) → remplacer :
  // await _performBidirectionalSync();
  // Par :
  // await runFullSync();

  // ═══════════════════════════════════════════════════════════════
  // CALLBACK LOCAL AVEC DEBOUNCE
  // ═══════════════════════════════════════════════════════════════

  void _onLocalChangeDebouncedCallback() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDelay, () async {
      await _updatePendingCount();
      if (!_isConnected || _isSyncing) return;
      await _sendOwnPendingChanges();
    });
  }

  // ═══════════════════════════════════════════════════════════════
  // BROADCAST
  // ═══════════════════════════════════════════════════════════════

  Future<void> _broadcastToOtherClients(
    String message, {
    String? excludeClientId,
    Socket? excludeSocket,
  }) async {
    for (final c in _connectedClients) {
      // Exclure soit par ID soit par socket
      if (excludeClientId != null && c.id == excludeClientId) continue;
      if (excludeSocket != null && c.socket == excludeSocket) continue;

      try {
        c.socket.write('$message\n');
        debugPrint('📡 Broadcast → ${c.remoteIp}');
      } catch (e) {
        debugPrint('❌ Broadcast ${c.id}: $e');
      }
    }
  }

  Future<void> broadcastToAllClients(String message) async {
    for (final c in _connectedClients) {
      try {
        c.socket.write('$message\n');
      } catch (e) {
        debugPrint('❌ Broadcast ${c.id}: $e');
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // ENVOI DE MESSAGE SIMPLE
  // ═══════════════════════════════════════════════════════════════

  Future<void> sendMessage(String message) async {
    final targets = _getTargetSockets();
    if (targets.isEmpty) {
      _addMessage('❌ Non connecte');
      return;
    }
    try {
      for (final s in targets) s.write('$message\n');
      _addMessage('📤 Envoye: $message');
      notifyListeners();
    } catch (e) {
      _addMessage('❌ Erreur envoi: $e');
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════

  /// Retourne tous les sockets cibles (broadcast).
  List<Socket> _getTargetSockets() {
    if (_isServer) return _connectedClients.map((c) => c.socket).toList();
    if (_clientSocket != null) return [_clientSocket!];
    return [];
  }

  Future<void> _updatePendingCount() async {
    _pendingChangesCount = await _syncTracking.getPendingCount();
    notifyListeners();
  }

  void _addMessage(String message) {
    final ts = DateTime.now().toString().substring(11, 19);
    _messages.add('[$ts] $message');
    if (_messages.length > 150) _messages.removeAt(0);
  }

  void clearMessages() {
    _messages.clear();
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════════
  // DISPOSE
  // ═══════════════════════════════════════════════════════════════

  @override
  void dispose() {
    _stopRetryLoop();
    _stopAutoSyncTimer();
    _debounceTimer?.cancel();
    for (final c in _connectedClients) c.socket.close();
    _serverSocket?.close();
    _clientSocket?.close();
    super.dispose();
  }
}
