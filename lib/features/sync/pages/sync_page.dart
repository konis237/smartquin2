import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/features/debug/debug_logger.dart';
import 'package:flutter_application_1/features/sync/pages/sync_list.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:flutter_application_1/services/sync/widgets/sync_indicator_widget.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SyncPage extends StatefulWidget {
  const SyncPage({super.key});

  @override
  State<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends State<SyncPage> {
  final TextEditingController _serverIpController = TextEditingController();
  bool _showIpField = false;

  @override
  void initState() {
    super.initState();
    _loadSavedIp();
  }

  Future<void> _loadSavedIp() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIp = prefs.getString('server_ip') ?? '';
    setState(() => _serverIpController.text = savedIp);
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _serverIpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NetworkService>(
      builder: (context, ns, child) {
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: const Text('Synchronisation Intelligente'),
            scrolledUnderElevation: 0,
            backgroundColor: AppColors.slate50,
            actions: [
              Padding(
                padding: EdgeInsets.only(right: 16),
                child: SyncIndicatorWidget(),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ConsolePage()),
                  );
                },
                child: Text("Ouvrir Console"),
              )
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // ── Statut principal ──────────────────────────────
              _buildStatusHeader(ns),
              const SizedBox(height: 16),

              // ── Banniere sync complete en cours ───────────────
              if (ns.isSyncing || ns.fullSyncStatus == FullSyncStatus.error)
                _buildFullSyncBanner(ns),

              if (ns.isRetrying) ...[
                const SizedBox(height: 16),
                _buildRetryIndicator(ns),
              ],

              if (ns.isServer && ns.connectedClientsCount > 0) ...[
                const SizedBox(height: 16),
                _buildConnectedClientsList(ns),
              ],

              if (!ns.isConnected && !ns.isRetrying && ns.savedRole == null) ...[
                const SizedBox(height: 24),
                Text(
                  'Choisissez le rôle de ce PC :',
                  style: ShadTheme.of(context).textTheme.large,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildModeButton(
                      title: 'SERVEUR',
                      subtitle: 'Ce PC reçoit les donnees\n${ns.localIp}',
                      icon: LucideIcons.server,
                      color: AppColors.green600,
                      isActive: ns.savedRole == 'server',
                      onPressed: () => _startServer(ns),
                    ),
                    const SizedBox(width: 16),
                    _buildModeButton(
                      title: 'CLIENT',
                      subtitle: 'Ce PC envoie les donnees',
                      icon: LucideIcons.monitor,
                      color: AppColors.primary600,
                      isActive: ns.savedRole == 'client',
                      onPressed: () => _handleClientButton(ns),
                    ),
                  ],
                ),
              ],

              if (_showIpField && ns.savedRole != 'server') ...[
                const SizedBox(height: 20),
                ShadCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ns.savedRole == 'client'
                            ? "Entrez l'IP du serveur :"
                            : "L'IP enregistree semble incorrecte.",
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      ShadInput(
                        controller: _serverIpController,
                        placeholder: const Text("Ex: 192.168.1.50"),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 10),
                      ShadButton(
                        width: double.infinity,
                        onPressed: () => _connectClient(ns),
                        child: const Text('Se connecter'),
                      ),
                    ],
                  ),
                ),
              ],

              if (ns.savedRole != null) ...[
                const SizedBox(height: 20),
                ShadButton.outline(
                  width: double.infinity,
                  onPressed: () => _changeRole(ns),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(LucideIcons.refreshCw, size: 16),
                      SizedBox(width: 8),
                      Text('Changer de rôle'),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 12),
              const Text(
                'Historique des activites',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              SizedBox(height: 400, child: SyncLogsPage()),
            ],
          ),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // BANNIeRE SYNC COMPLeTE EN COURS
  // ═══════════════════════════════════════════════════════════════

  Widget _buildFullSyncBanner(NetworkService ns) {
    final isError = ns.fullSyncStatus == FullSyncStatus.error;
    final isDone = ns.fullSyncStatus == FullSyncStatus.done;

    Color bgColor;
    Color iconColor;
    IconData icon;

    if (isError) {
      bgColor = AppColors.red100;
      iconColor = AppColors.red600;
      icon = LucideIcons.triangleAlert100;
    } else if (isDone) {
      bgColor = AppColors.green100;
      iconColor = AppColors.green600;
      icon = LucideIcons.circleCheck;
    } else {
      bgColor = const Color(0xFFEFF6FF);
      iconColor = AppColors.primary600;
      icon = LucideIcons.refreshCw;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ShadCard(
        backgroundColor: bgColor,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (!isDone && !isError)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Icon(icon, color: iconColor, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    ns.fullSyncMessage.isNotEmpty
                        ? ns.fullSyncMessage
                        : 'Synchronisation en cours...',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: iconColor,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            if (!isDone && !isError) ...[
              const SizedBox(height: 10),
              LinearProgressIndicator(
                backgroundColor: iconColor.withOpacity(0.15),
                color: iconColor,
              ),
              const SizedBox(height: 8),
              Text(
                'Veuillez patienter, ne fermez pas l\'application.',
                style: TextStyle(fontSize: 11, color: iconColor.withOpacity(0.7)),
              ),
            ],
            if (isError) ...[
              const SizedBox(height: 8),
              ShadButton(
                width: double.infinity,
                onPressed: () => ns.syncNow(),
                child: const Text('Reessayer la synchronisation'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // EN-TÊTE STATUT
  // ═══════════════════════════════════════════════════════════════

  Widget _buildStatusHeader(NetworkService ns) {
    final String statusTitle;
    final String statusSubtitle;
    final Color bgColor;
    final Color iconColor;
    final IconData statusIcon;

    if (ns.isConnected && ns.isServer) {
      statusTitle = 'Serveur actif';
      statusSubtitle = '${ns.connectedClientsCount} client(s) · ${ns.localIp}:${ns.port}';
      bgColor = AppColors.green100;
      iconColor = AppColors.green600;
      statusIcon = LucideIcons.server;
    } else if (ns.isConnected && !ns.isServer) {
      statusTitle = 'Connecte au serveur';
      statusSubtitle = 'Serveur : ${ns.connectedServerIp}:${ns.port}';
      bgColor = AppColors.green100;
      iconColor = AppColors.green600;
      statusIcon = LucideIcons.wifi;
    } else if (ns.isServer && !ns.isConnected) {
      statusTitle = 'Serveur en attente';
      statusSubtitle = 'En ecoute sur ${ns.localIp}:${ns.port} · Aucun client';
      bgColor = AppColors.orange100;
      iconColor = AppColors.orange500;
      statusIcon = LucideIcons.serverCog;
    } else if (ns.isRetrying) {
      statusTitle = 'Recherche du serveur…';
      statusSubtitle = 'Tentative → ${ns.savedServerIp}';
      bgColor = AppColors.orange100;
      iconColor = AppColors.orange500;
      statusIcon = LucideIcons.loader;
    } else {
      statusTitle = 'Non connecte';
      statusSubtitle = 'Choisissez un rôle pour demarrer';
      bgColor = AppColors.red100;
      iconColor = AppColors.red600;
      statusIcon = LucideIcons.wifiOff;
    }

    return ShadCard(
      backgroundColor: bgColor,
      child: Column(
        children: [
          ListTile(
            leading: Icon(statusIcon, color: iconColor, size: 28),
            title:
                Text(statusTitle, style: TextStyle(fontWeight: FontWeight.bold, color: iconColor)),
            subtitle: Text(statusSubtitle),
            trailing: ns.isConnected
                ? ShadButton.destructive(
                    onPressed: () => _disconnect(ns),
                    child: const Text('Deconnecter'),
                  )
                : null,
          ),

          // ── Bouton SYNCHRONISER ──────────────────────────────
          if (ns.isConnected)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: ShadButton(
                width: double.infinity,
                onPressed: ns.isSyncing ? null : () => ns.syncNow(),
                child: ns.isSyncing
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          ),
                          SizedBox(width: 8),
                          Text('Synchronisation en cours...'),
                        ],
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.refreshCw, size: 16, color: Colors.white),
                          SizedBox(width: 8),
                          Text('SYNCHRONISER'),
                        ],
                      ),
              ),
            ),

          // ── Sync reset (client uniquement) ───────────────────
          if (ns.isConnected && !ns.isServer)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: ShadButton.outline(
                width: double.infinity,
                onPressed: ns.isSyncing
                    ? null
                    : () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Sync complete depuis le serveur ?'),
                            content: const Text(
                              'Toutes vos donnees locales (sauf utilisateurs) '
                              'seront effacees et remplacees par celles du serveur.\n\n'
                              'Cette action est irreversible.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Annuler'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Confirmer', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          final res = await ns.requestFullSyncFromServer();
                          _showSnackBar(
                            res['success'] == true
                                ? 'Sync reset lancee...'
                                : res['message'] as String,
                            res['success'] == true ? Colors.blue : Colors.red,
                          );
                        }
                      },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(LucideIcons.refreshCcwDot, size: 16),
                    SizedBox(width: 8),
                    Text('Reinitialiser depuis le serveur'),
                  ],
                ),
              ),
            ),

          if (ns.lastSyncTime != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                'Derniere synchro : ${_formatTime(ns.lastSyncTime!)}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRetryIndicator(NetworkService ns) {
    return ShadCard(
      backgroundColor: AppColors.orange100,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              const Text('Connexion au serveur en cours…',
                  style: TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 8),
          const LinearProgressIndicator(),
          const SizedBox(height: 8),
          Text(
            'Cible : ${ns.savedServerIp ?? "—"}  ·  Retry toutes les 10s',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          ShadButton.outline(
            width: double.infinity,
            onPressed: () => setState(() => _showIpField = !_showIpField),
            child: Text(_showIpField ? 'Masquer IP' : "Modifier l'IP du serveur"),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectedClientsList(NetworkService ns) {
    return ShadCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.users, size: 16, color: AppColors.green600),
              const SizedBox(width: 8),
              Text('Machines connectees (${ns.connectedClientsCount})',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ...ns.connectedClientsInfo.map((client) {
            final connectedAt = DateTime.tryParse(client['connectedAt'] as String);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: AppColors.green600, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  Text(client['ip'] as String, style: const TextStyle(fontWeight: FontWeight.w500)),
                  const Spacer(),
                  if (connectedAt != null)
                    Text('Connecte à ${_formatTime(connectedAt)}',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildModeButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isActive,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isActive ? color : color.withOpacity(0.85),
            borderRadius: BorderRadius.circular(12),
            border: isActive ? Border.all(color: Colors.white, width: 2.5) : null,
            boxShadow: [
              BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 40),
              const SizedBox(height: 12),
              Text(title,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 4),
              Text(subtitle,
                  style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12),
                  textAlign: TextAlign.center),
              if (isActive) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('Rôle actuel',
                      style: TextStyle(color: Colors.white, fontSize: 11)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // ACTIONS
  // ═══════════════════════════════════════════════════════════════

  Future<void> _startServer(NetworkService ns) async {
    final res = await ns.startServer(port: 8888);
    if (res['success'] == true) {
      _showSnackBar('Serveur demarre · ${res['ip']}:${res['port']}', Colors.green);
    } else {
      _showSnackBar(res['message'] as String, Colors.red);
    }
  }

  void _handleClientButton(NetworkService ns) {
    final ip = _serverIpController.text.trim();
    if (ip.isEmpty) {
      setState(() => _showIpField = true);
    } else {
      _connectClient(ns);
    }
  }

  Future<void> _connectClient(NetworkService ns) async {
    final ip = _serverIpController.text.trim();
    if (ip.isEmpty) {
      setState(() => _showIpField = true);
      _showSnackBar("Veuillez entrer l'adresse IP du serveur", Colors.orange);
      return;
    }
    final res = await ns.connectToServer(ip);
    if (res['success'] == true) {
      setState(() => _showIpField = false);
      _showSnackBar('Connexion lancee vers $ip', Colors.green);
    } else {
      setState(() => _showIpField = true);
      _showSnackBar('echec — retry automatique lance', Colors.orange);
    }
  }

  Future<void> _disconnect(NetworkService ns) async {
    if (ns.isServer) {
      await ns.stopServer();
      _showSnackBar('Serveur arrête', Colors.orange);
    } else {
      await ns.disconnect();
      _showSnackBar('Deconnecte', Colors.orange);
    }
  }

  Future<void> _changeRole(NetworkService ns) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Changer de rôle ?'),
        content: const Text(
          'Ceci va deconnecter toutes les machines et effacer le rôle sauvegarde.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirmer', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed == true) {
      await ns.changeRole();
      setState(() => _showIpField = false);
      _showSnackBar('Rôle reinitialise', Colors.blue);
    }
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}:'
        '${dt.second.toString().padLeft(2, '0')}';
  }
}
