import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/machine_setup/model/machine_config_model.dart';
import 'package:flutter_application_1/features/machine_setup/provider/machine_setup_provider.dart';
import 'package:provider/provider.dart';

class DiagnosticsPage extends StatelessWidget {
  const DiagnosticsPage({super.key});

  String _getMachineTypeName(MachineType? type) {
    switch (type) {
      case MachineType.pos:
        return 'Machine Vente (POS)';
      case MachineType.comptabilite:
        return 'Machine Comptabilite';
      case MachineType.unique:
        return 'Machine Unique';
      default:
        return 'Non configure';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnostics'),
        centerTitle: true,
      ),
      body: Consumer<MachineSetupProvider>(
        builder: (context, provider, child) {
          final config = provider.config;

          if (config == null) {
            return const Center(
              child: Text('Aucune configuration trouvee'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _DiagnosticCard(
                title: 'Type de Machine',
                value: _getMachineTypeName(config.machineType),
                icon: Icons.computer,
                color: Colors.blue,
              ),
              const SizedBox(height: 16),
              _DiagnosticCard(
                title: 'ID Machine',
                value: config.machineId,
                icon: Icons.fingerprint,
                color: Colors.purple,
              ),
              const SizedBox(height: 16),
              _DiagnosticCard(
                title: 'Boutique',
                value: config.shopName,
                subtitle: '${config.shopAddress}\n${config.shopPhone}',
                icon: Icons.store,
                color: Colors.green,
              ),
              const SizedBox(height: 16),
              _DiagnosticCard(
                title: 'Supabase',
                value: config.isConnectedToSupabase ? 'Connecte' : 'Non connecte',
                subtitle: config.supabaseUrl ?? 'Non configure',
                icon: Icons.cloud,
                color: config.isConnectedToSupabase ? Colors.green : Colors.orange,
              ),
              const SizedBox(height: 16),
              _DiagnosticCard(
                title: 'Imprimante',
                value: config.printerEnabled ? 'Activee' : 'Desactivee',
                subtitle: config.printerName ?? 'Non configuree',
                icon: Icons.print,
                color: config.printerEnabled ? Colors.green : Colors.grey,
              ),
              const SizedBox(height: 32),
              const Text(
                'Permissions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _PermissionTile(
                label: 'Vente',
                enabled: config.canSell,
              ),
              _PermissionTile(
                label: 'Gestion du Stock',
                enabled: config.canManageStock,
              ),
              _PermissionTile(
                label: 'Gestion de la Caisse',
                enabled: config.canManageCash,
              ),
              _PermissionTile(
                label: 'Rapports',
                enabled: config.canAccessReports,
              ),
              _PermissionTile(
                label: 'Parametres',
                enabled: config.canAccessSettings,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Reinitialiser'),
                      content: const Text(
                        'Êtes-vous sûr de vouloir reinitialiser la configuration ? '
                        'Toutes les donnees seront supprimees.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Annuler'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          child: const Text('Reinitialiser'),
                        ),
                      ],
                    ),
                  );

                  if (confirmed == true) {
                    await provider.resetConfig();
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  }
                },
                icon: const Icon(Icons.restore),
                label: const Text('Reinitialiser la Configuration'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DiagnosticCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;

  const _DiagnosticCard({
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(value),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ],
        ),
        isThreeLine: subtitle != null,
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  final String label;
  final bool enabled;

  const _PermissionTile({
    required this.label,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        enabled ? Icons.check_circle : Icons.cancel,
        color: enabled ? Colors.green : Colors.red,
      ),
      title: Text(label),
      trailing: Text(
        enabled ? 'Active' : 'Desactive',
        style: TextStyle(
          color: enabled ? Colors.green : Colors.red,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
