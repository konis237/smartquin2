import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class SyncStatusCard extends StatelessWidget {
  const SyncStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NetworkService>(
      builder: (context, networkService, child) {
        return Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      networkService.isConnected ? Icons.cloud_done : Icons.cloud_off,
                      color: networkService.isConnected ? Colors.green : Colors.red,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'etat de synchronisation',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            networkService.isConnected ? 'Connecte' : 'Non connecte',
                            style: TextStyle(
                              color: networkService.isConnected ? Colors.green : Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                _buildInfoRow(
                  icon: Icons.pending_actions,
                  label: 'Modifications en attente',
                  value: '${networkService.pendingChangesCount}',
                  color: networkService.pendingChangesCount > 0 ? Colors.orange : Colors.green,
                ),
                const SizedBox(height: 8),
                _buildInfoRow(
                  icon: Icons.access_time,
                  label: 'Derniere synchronisation',
                  value: networkService.lastSyncTime != null
                      ? DateFormat('dd/MM/yyyy HH:mm:ss').format(networkService.lastSyncTime!)
                      : 'Jamais',
                  color: Colors.blue,
                ),
                const SizedBox(height: 8),
                _buildInfoRow(
                  icon: Icons.computer,
                  label: 'Adresse IP locale',
                  value: networkService.localIp,
                  color: Colors.grey,
                ),
                if (networkService.isConnected) ...[
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    icon: Icons.router,
                    label: 'Port',
                    value: '${networkService.port}',
                    color: Colors.grey,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
