import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/common/models/stock_movement_model.dart';
import 'package:flutter_application_1/common/repositories/product_provider.dart';
import 'package:flutter_application_1/common/repositories/stock_movement_provider.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

// Imports des providers et models
// import 'package:your_app/providers/product_provider.dart';
// import 'package:your_app/providers/stock_movement_provider.dart';
// import 'package:your_app/models/product_model.dart';
// import 'package:your_app/models/stock_movement_model.dart';

class StockHistoryPage extends StatefulWidget {
  final int productId;

  const StockHistoryPage({super.key, required this.productId});

  @override
  State<StockHistoryPage> createState() => _StockHistoryPageState();
}

class _StockHistoryPageState extends State<StockHistoryPage> {
  ProductModel? _product;
  bool _isLoadingProduct = true;
  String _filterType = 'all'; // all, entry, exit

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadData());
  }

  Future<void> _loadData() async {
    setState(() => _isLoadingProduct = true);

    // Charger le produit
    final product = await context.read<ProductProvider>().getProductById(widget.productId);

    // Charger les mouvements
    await context.read<StockMovementProvider>().loadMovements(widget.productId);

    setState(() {
      _product = product;
      _isLoadingProduct = false;
    });
  }

  List<StockMovementModel> _getFilteredMovements(List<StockMovementModel> movements) {
    if (_filterType == 'all') return movements;

    return movements.where((m) {
      if (_filterType == 'entry') return m.type == StockMovementType.entry;
      if (_filterType == 'exit') return m.type == StockMovementType.exit;
      return true;
    }).toList();
  }

  int _getEntryCount(List<StockMovementModel> movements) {
    return movements.where((m) => m.type == StockMovementType.entry).length;
  }

  int _getExitCount(List<StockMovementModel> movements) {
    return movements.where((m) => m.type == StockMovementType.exit).length;
  }

  double _getTotalEntry(List<StockMovementModel> movements) {
    return movements
        .where((m) => m.type == StockMovementType.entry)
        .fold(0.0, (sum, m) => sum + m.quantity);
  }

  double _getTotalExit(List<StockMovementModel> movements) {
    return movements
        .where((m) => m.type == StockMovementType.exit)
        .fold(0.0, (sum, m) => sum + m.quantity);
  }

  IconData _getMovementIcon(StockMovementType type) {
    switch (type) {
      case StockMovementType.entry:
        return Icons.add_box;
      case StockMovementType.exit:
        return Icons.remove_circle;
      default:
        return Icons.swap_horiz;
    }
  }

  Color _getMovementColor(StockMovementType type) {
    switch (type) {
      case StockMovementType.entry:
        return Colors.green;
      case StockMovementType.exit:
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String _getMovementLabel(StockMovementType type) {
    switch (type) {
      case StockMovementType.entry:
        return 'Entree';
      case StockMovementType.exit:
        return 'Sortie';
      default:
        return 'Ajustement';
    }
  }

  Future<void> _showFilterDialog() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtrer par type'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Tous les mouvements'),
              value: 'all',
              groupValue: _filterType,
              onChanged: (value) {
                setState(() => _filterType = value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Entrees uniquement'),
              value: 'entry',
              groupValue: _filterType,
              onChanged: (value) {
                setState(() => _filterType = value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Sorties uniquement'),
              value: 'exit',
              groupValue: _filterType,
              onChanged: (value) {
                setState(() => _filterType = value!);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingProduct) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Historique')),
        body: const Center(
          child: Text('Produit non trouve'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des Mouvements'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: Consumer<StockMovementProvider>(
        builder: (context, movementProvider, child) {
          if (movementProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (movementProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Erreur: ${movementProvider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadData,
                    child: const Text('Reessayer'),
                  ),
                ],
              ),
            );
          }

          final allMovements = movementProvider.movements;
          final filteredMovements = _getFilteredMovements(allMovements);

          return Column(
            children: [
              // Informations produit
              Card(
                margin: const EdgeInsets.all(16),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            radius: 30,
                            child: const Icon(
                              Icons.inventory_2,
                              size: 32,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _product!.name,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_product!.price} FCFA',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  'Stock',
                                  style: TextStyle(fontSize: 12),
                                ),
                                Text(
                                  '${_product!.stock}',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Statistiques des mouvements
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'Entrees',
                        value: '${_getEntryCount(allMovements)}',
                        subtitle: '+${_getTotalEntry(allMovements)}',
                        color: Colors.green,
                        icon: Icons.add_box,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatCard(
                        title: 'Sorties',
                        value: '${_getExitCount(allMovements)}',
                        subtitle: '-${_getTotalExit(allMovements)}',
                        color: Colors.red,
                        icon: Icons.remove_circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _StatCard(
                        title: 'Total',
                        value: '${allMovements.length}',
                        subtitle: 'mouvements',
                        color: Colors.blue,
                        icon: Icons.timeline,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Filtre actif
              if (_filterType != 'all')
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Chip(
                    label: Text(
                      _filterType == 'entry' ? 'Entrees uniquement' : 'Sorties uniquement',
                    ),
                    deleteIcon: const Icon(Icons.close),
                    onDeleted: () {
                      setState(() => _filterType = 'all');
                    },
                  ),
                ),

              const SizedBox(height: 8),

              // Liste des mouvements
              Expanded(
                child: filteredMovements.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.history,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Aucun mouvement',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: filteredMovements.length,
                          itemBuilder: (context, index) {
                            final movement = filteredMovements[index];
                            final color = _getMovementColor(movement.type);

                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: color.withOpacity(0.2),
                                  child: Icon(
                                    _getMovementIcon(movement.type),
                                    color: color,
                                  ),
                                ),
                                title: Row(
                                  children: [
                                    Text(
                                      _getMovementLabel(movement.type),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: color,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: color,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '${movement.type == StockMovementType.entry ? '+' : '-'}${movement.quantity}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      DateFormat('dd/MM/yyyy à HH:mm').format(movement.date),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    Text(
                                      'Par: ${movement.user}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
