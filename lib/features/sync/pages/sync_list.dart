import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:provider/provider.dart';

class SyncLogsPage extends StatelessWidget {
  const SyncLogsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final syncTracking = SyncTrackingService();

    return FutureBuilder<List<SyncLogModel>>(
      future: syncTracking.getPendingChanges(), // Recupere les logs non synchronises
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final logs = snapshot.data ?? [];
        if (logs.isEmpty) {
          return const Center(child: Text('Aucune modification en attente'));
        }
        logs.map((log) => debugPrint(log.jsonData));
        return SingleChildScrollView(
          child: Container(
            color: AppColors.slate100,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Table')),
                  DataColumn(label: Text('Action')),
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Sync?')),
                  DataColumn(label: Text('Data')),
                ],
                rows: logs
                    .map((log) => DataRow(cells: [
                          DataCell(Text(log.table.name)),
                          DataCell(Text(log.action.name,
                              style: TextStyle(
                                  color: log.action == SyncAction.insert
                                      ? Colors.green
                                      : Colors.orange))),
                          DataCell(Text(log.timestamp.toString())),
                          DataCell(Icon(log.isSynced ? Icons.check_circle : Icons.circle,
                              color: log.isSynced ? Colors.green : Colors.grey)),
                          DataCell(SizedBox(
                            width: 200,
                            child: Text(log.jsonData, overflow: TextOverflow.ellipsis),
                          )),
                        ]))
                    .toList(),
              ),
            ),
          ),
        );
      },
    );
  }
}

class SyncSendTestPage extends StatelessWidget {
  const SyncSendTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    final networkService = context.watch<NetworkService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Test d\'envoi reseau')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Indicateur de connexion
            Card(
              color: networkService.isConnected ? Colors.green.shade50 : Colors.red.shade50,
              child: ListTile(
                leading: Icon(Icons.circle,
                    color: networkService.isConnected ? Colors.green : Colors.red),
                title: Text(networkService.isConnected ? 'Connecte' : 'Deconnecte'),
                subtitle: Text('PC Distant: ${networkService.localIp}'),
              ),
            ),
            const SizedBox(height: 20),

            // Bouton d'action
            ElevatedButton.icon(
              onPressed: networkService.isConnected ? () => networkService.syncNow() : null,
              icon: const Icon(Icons.sync),
              label: const Text('FORCER LA SYNCHRONISATION MAINTENANT'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),

            // Console de logs
          ],
        ),
      ),
    );
  }
}
