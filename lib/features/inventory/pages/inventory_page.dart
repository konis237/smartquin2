import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/inventory_model.dart';
import 'package:flutter_application_1/common/repositories/inventory_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadInventories());
  }

  Future<void> _loadInventories() async {
    await context.read<InventoryProvider>().loadInventories();
  }

  void _showInventoryDetails(InventoryModel inventory) {
    showDialog(
      context: context,
      builder: (context) => _InventoryDetailsDialog(inventory: inventory),
    );
  }

  Future<void> _startNewInventory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Demarrer un nouvel inventaire'),
        content: const Text(
          'Voulez-vous demarrer un nouveau comptage d\'inventaire ?\n\n'
          'Tous les produits seront listes pour verification.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Demarrer'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      // Navigation vers la page de creation d'inventaire
      context.push('/inventory/new');
    }
  }

  double _calculateReliability(List<InventoryModel> inventories) {
    if (inventories.isEmpty) return 0;

    // Prendre les 3 derniers inventaires valides
    final validInventories =
        inventories.where((inv) => inv.status == InventoryStatus.validated).take(3).toList();

    if (validInventories.isEmpty) return 100;

    // Calculer la fiabilite basee sur les ecarts
    double totalVariance = 0;
    int totalItems = 0;

    for (var inventory in validInventories) {
      for (var item in inventory.items) {
        if (item.difference != 0) {
          totalVariance += (item.difference.abs() / item.systemStock) * 100;
          totalItems++;
        }
      }
    }

    if (totalItems == 0) return 100;

    final avgVariance = totalVariance / totalItems;
    return (100 - avgVariance).clamp(0, 100);
  }

  String _getStatusLabel(InventoryStatus status) {
    switch (status) {
      case InventoryStatus.validated:
        return 'Valide';
      case InventoryStatus.cancelled:
        return 'Annule';
      case InventoryStatus.inProgress:
        return 'En cours';
    }
  }

  Color _getStatusColor(InventoryStatus status) {
    switch (status) {
      case InventoryStatus.validated:
        return Colors.green;
      case InventoryStatus.cancelled:
        return Colors.grey;
      case InventoryStatus.inProgress:
        return Colors.orange;
    }
  }

  IconData _getStatusIcon(InventoryStatus status) {
    switch (status) {
      case InventoryStatus.validated:
        return Icons.check_circle;
      case InventoryStatus.cancelled:
        return Icons.cancel;
      case InventoryStatus.inProgress:
        return Icons.pending;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Inventaire'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, inventoryProvider, child) {
          if (inventoryProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (inventoryProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Erreur: ${inventoryProvider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadInventories,
                    child: const Text('Reessayer'),
                  ),
                ],
              ),
            );
          }

          final inventories = inventoryProvider.inventories;
          final reliability = _calculateReliability(inventories);
          final lastInventory = inventories.isNotEmpty ? inventories.first : null;
          final daysSinceLastInventory =
              lastInventory != null ? DateTime.now().difference(lastInventory.date).inDays : null;

          return RefreshIndicator(
            onRefresh: _loadInventories,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Carte de recommandation
                if (daysSinceLastInventory == null || daysSinceLastInventory > 28)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.info_outline,
                            color: Colors.blue.shade700,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Inventaire Recommande',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                daysSinceLastInventory == null
                                    ? 'Aucun inventaire effectue.'
                                    : 'Votre dernier inventaire complet date de plus de $daysSinceLastInventory jours.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.blue.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                if (daysSinceLastInventory == null || daysSinceLastInventory > 28)
                  const SizedBox(height: 12),

                if (daysSinceLastInventory == null || daysSinceLastInventory > 28)
                  ElevatedButton.icon(
                    onPressed: _startNewInventory,
                    icon: const Icon(Icons.add),
                    label: const Text('Demarrer inventaire'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                const SizedBox(height: 24),

                // Carte de fiabilite du stock
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Fiabilite du Stock',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                            ),
                          ),
                          Text(
                            '${reliability.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: reliability / 100,
                          minHeight: 8,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.green.shade500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Calcule sur la base des ecarts des 3 derniers inventaires.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // En-tête de l'historique
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.history, color: Colors.grey.shade700),
                        const SizedBox(width: 8),
                        const Text(
                          'Historique des inventaires',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    if (inventories.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          // Filtrer ou afficher plus
                        },
                        child: const Text('Voir tout'),
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                // Liste des inventaires
                if (inventories.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(48),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Aucun inventaire',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Demarrez votre premier inventaire',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // En-têtes
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(12),
                              topRight: Radius.circular(12),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Expanded(
                                flex: 2,
                                child: Text(
                                  'Reference',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                              const Expanded(
                                flex: 2,
                                child: Text(
                                  'Date',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                              const Expanded(
                                flex: 2,
                                child: Text(
                                  'Responsable',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                              const Expanded(
                                flex: 2,
                                child: Text(
                                  'Scannes',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                              const Expanded(
                                flex: 2,
                                child: Text(
                                  'ecart Valeur',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                              const Expanded(
                                flex: 2,
                                child: Text(
                                  'Statut',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black54,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 40),
                            ],
                          ),
                        ),

                        // Lignes d'inventaire
                        ...inventories.map((inventory) {
                          return InkWell(
                            onTap: () => _showInventoryDetails(inventory),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Reference
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      inventory.reference,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),

                                  // Date
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      DateFormat('dd/MM/yyyy').format(inventory.date),
                                    ),
                                  ),

                                  // Responsable
                                  Expanded(
                                    flex: 2,
                                    child: Text(inventory.responsable),
                                  ),

                                  // Scannes
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      '${inventory.scannedCount} / ${inventory.totalCount}',
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ),

                                  // ecart Valeur
                                  Expanded(
                                    flex: 2,
                                    child: Text(
                                      inventory.totalVariance == 0
                                          ? 'Aucun ecart'
                                          : '${inventory.totalVariance > 0 ? '+' : ''}${NumberFormat('#,###').format(inventory.totalVariance)} F',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: inventory.totalVariance == 0
                                            ? Colors.grey.shade700
                                            : inventory.totalVariance > 0
                                                ? Colors.green
                                                : Colors.red,
                                      ),
                                    ),
                                  ),

                                  // Statut
                                  Expanded(
                                    flex: 2,
                                    child: Row(
                                      children: [
                                        Icon(
                                          _getStatusIcon(inventory.status),
                                          size: 16,
                                          color: _getStatusColor(inventory.status),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          _getStatusLabel(inventory.status),
                                          style: TextStyle(
                                            color: _getStatusColor(inventory.status),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Details
                                  IconButton(
                                    icon: Icon(
                                      Icons.description_outlined,
                                      color: Colors.grey.shade600,
                                    ),
                                    onPressed: () => _showInventoryDetails(inventory),
                                    tooltip: 'Voir details',
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _startNewInventory,
        icon: const Icon(Icons.add),
        label: const Text('Nouvel Inventaire'),
        backgroundColor: Colors.blue,
      ),
    );
  }
}

// Dialog de details d'inventaire
class _InventoryDetailsDialog extends StatelessWidget {
  final InventoryModel inventory;

  const _InventoryDetailsDialog({required this.inventory});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 900, maxHeight: 700),
        child: Column(
          children: [
            // En-tête
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Details de l\'inventaire',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${inventory.reference} • ${DateFormat('dd/MM/yyyy').format(inventory.date)}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Statistiques
            Container(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Expanded(
                    child: _StatBox(
                      title: 'ARTICLES SCANNeS',
                      value: '${inventory.scannedCount} / ${inventory.totalCount}',
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _StatBox(
                      title: 'eCART GLOBAL',
                      value: inventory.totalVariance == 0
                          ? '0 F'
                          : '${inventory.totalVariance > 0 ? '+' : ''}${NumberFormat('#,###').format(inventory.totalVariance)} F',
                      color: inventory.totalVariance >= 0 ? Colors.green : Colors.red,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _StatBox(
                      title: 'RESPONSABLE',
                      value: inventory.responsable,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),

            // Titre section produits
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  const Text(
                    'Produits avec ecarts',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () {
                      // Export PDF
                    },
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Exporter Rapport'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Table des produits
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      // En-têtes
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(8),
                            topRight: Radius.circular(8),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              flex: 3,
                              child: Text(
                                'Produit',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                            const Expanded(
                              flex: 2,
                              child: Text(
                                'Stock Systeme',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                            const Expanded(
                              flex: 2,
                              child: Text(
                                'Stock Reel',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                            const Expanded(
                              flex: 1,
                              child: Text(
                                'Diff',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                            const Expanded(
                              flex: 2,
                              child: Text(
                                'Impact Financier',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Lignes de produits
                      ...inventory.items.where((item) => item.difference != 0).map((item) {
                        final financialImpact = item.difference * item.productPrice;

                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Colors.grey.shade200),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  item.productName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  '${item.systemStock}',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  '${item.realStock}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: item.difference > 0
                                        ? Colors.green.shade50
                                        : item.difference < 0
                                            ? Colors.red.shade50
                                            : Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    '${item.difference > 0 ? '+' : ''}${item.difference}',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: item.difference > 0
                                          ? Colors.green.shade700
                                          : item.difference < 0
                                              ? Colors.red.shade700
                                              : Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  financialImpact == 0
                                      ? '-'
                                      : '${financialImpact > 0 ? '+' : ''}${NumberFormat('#,###').format(financialImpact)} F',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: financialImpact > 0
                                        ? Colors.green
                                        : financialImpact < 0
                                            ? Colors.red
                                            : Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      // Export
                    },
                    icon: const Icon(Icons.download),
                    label: const Text('Exporter Rapport'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade800,
                    ),
                    child: const Text('Fermer'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _StatBox({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
