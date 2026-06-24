import 'package:flutter/material.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:provider/provider.dart';

class SyncIndicatorWidget extends StatelessWidget {
  const SyncIndicatorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NetworkService>(
      builder: (context, networkService, child) {
        final pendingCount = networkService.pendingChangesCount;
        final isSyncing = networkService.isSyncing;
        final isConnected = networkService.isConnected;

        if (pendingCount == 0 && !isSyncing) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSyncing
                ? Colors.blue.shade100
                : isConnected
                    ? Colors.orange.shade100
                    : Colors.red.shade100,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSyncing
                  ? Colors.blue
                  : isConnected
                      ? Colors.orange
                      : Colors.red,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSyncing)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(
                  isConnected ? Icons.sync : Icons.sync_problem,
                  size: 16,
                  color: isConnected ? Colors.orange : Colors.red,
                ),
              const SizedBox(width: 6),
              Text(
                isSyncing
                    ? 'Synchronisation...'
                    : '$pendingCount ${pendingCount > 1 ? 'modifications' : 'modification'}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSyncing
                      ? Colors.blue.shade700
                      : isConnected
                          ? Colors.orange.shade700
                          : Colors.red.shade700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
