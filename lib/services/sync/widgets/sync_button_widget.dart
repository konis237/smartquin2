import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:provider/provider.dart';

class SyncButtonWidget extends StatelessWidget {
  const SyncButtonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NetworkService>(
      builder: (context, networkService, child) {
        final pendingCount = networkService.pendingChangesCount;
        final isSyncing = networkService.isSyncing;
        final isConnected = networkService.isConnected;

        return Tooltip(
          message:
              isConnected ? 'Synchroniser maintenant' : 'Non connecte - Impossible de synchroniser',
          child: ElevatedButton.icon(
            onPressed: isConnected && !isSyncing && pendingCount > 0
                ? () => _syncNow(context, networkService)
                : null,
            icon: isSyncing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(
                    isConnected ? Icons.sync : Icons.sync_disabled,
                    size: 20,
                  ),
            label: Text(
              isSyncing
                  ? 'Synchronisation...'
                  : pendingCount > 0
                      ? 'Synchroniser ($pendingCount)'
                      : 'Synchronise',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isConnected && pendingCount > 0 ? Colors.blue : Colors.grey,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        );
      },
    );
  }

  Future<void> _syncNow(BuildContext context, NetworkService networkService) async {
    final result = await networkService.syncNow();

    if (!context.mounted) return;

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ ${result['count']} modifications synchronisees'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ ${result['message']}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}
