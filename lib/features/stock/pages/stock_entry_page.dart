import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/common/models/stock_movement_model.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/common/repositories/product_provider.dart';
import 'package:flutter_application_1/common/repositories/stock_movement_provider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 🟢 DIALOGUE 1 : ENTReE DE STOCK
class StockEntryDialog extends StatefulWidget {
  const StockEntryDialog({super.key});

  @override
  State<StockEntryDialog> createState() => _StockEntryDialogState();
}

class _StockEntryDialogState extends State<StockEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _searchController = TextEditingController();

  ProductModel? _selectedProduct;
  List<ProductModel> _searchResults = [];
  bool _isSearching = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _quantityController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _searchProducts(String query) {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    try {
      final allProducts = context.read<ProductProvider>().products;
      _searchResults =
          allProducts.where((p) => p.name.toLowerCase().contains(query.toLowerCase())).toList();
      setState(() => _isSearching = false);
    } catch (e) {
      setState(() => _isSearching = false);
    }
  }

  void _selectProduct(ProductModel product) {
    setState(() {
      _selectedProduct = product;
      _searchResults = [];
      _searchController.clear();
    });
  }

  Future<void> _submitEntry() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProduct == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Veuillez selectionner un produit')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final quantity = double.parse(_quantityController.text);

      // 1. Creer le mouvement de stock
      final authProvider = context.read<AuthProvider>();

      final movement = StockMovementModel()
        ..productId = _selectedProduct!.id
        ..type = StockMovementType.entry
        ..quantity = quantity
        ..user = authProvider.currentUser!.name
        ..date = DateTime.now();

      await context.read<StockMovementProvider>().addMovement(movement);

      // 2. Mettre à jour le stock du produit
      await context.read<ProductProvider>().adjustStock(
            _selectedProduct!.id,
            quantity,
          );

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Entree de ${quantity.toInt()} enregistree'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        height: 550,
        width: 530,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // En-tête
            Container(
              decoration: BoxDecoration(
                border: BoxBorder.fromSTEB(
                  bottom: BorderSide(width: 1, color: AppColors.slate100),
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                color: AppColors.slate50,
              ),
              padding: const EdgeInsets.all(17),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Entree de Stock',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate700,
                        ),
                  ),
                  const SizedBox(width: 15),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      LucideIcons.x,
                      color: AppColors.slate400,
                    ),
                  )
                ],
              ),
            ),

            // Contenu
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Info
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: const Row(
                        children: [
                          Icon(LucideIcons.info, color: Colors.green, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Reception de marchandises, approvisionnement',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Recherche de produit
                    const Text(
                      'Nom du Produit *',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),

                    if (_selectedProduct == null) ...[
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          labelText: 'Rechercher un produit',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          suffixIcon: _isSearching
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                )
                              : null,
                        ),
                        onChanged: _searchProducts,
                      ),
                      if (_searchResults.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          constraints: const BoxConstraints(maxHeight: 200),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: _searchResults.length,
                            itemBuilder: (context, index) {
                              final product = _searchResults[index];
                              return ListTile(
                                dense: true,
                                leading: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: Colors.green.shade100,
                                  child:
                                      const Icon(Icons.inventory_2, color: Colors.green, size: 18),
                                ),
                                title: Text(
                                  product.name,
                                  style: const TextStyle(fontSize: 14),
                                ),
                                subtitle: Text(
                                  'Stock: ${product.stock.toInt()}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                onTap: () => _selectProduct(product),
                              );
                            },
                          ),
                        ),
                    ] else ...[
                      Card(
                        elevation: 1,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.green.shade100,
                            child: const Icon(Icons.inventory_2, color: Colors.green),
                          ),
                          title: Text(
                            _selectedProduct!.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text('Stock actuel: ${_selectedProduct!.stock.toInt()}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () {
                              setState(() => _selectedProduct = null);
                            },
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // Quantite
                    TextFormField(
                      controller: _quantityController,
                      decoration: const InputDecoration(
                        labelText: 'Quantite à ajouter *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.add, color: Colors.green),
                        helperText: 'Quantite reçue',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Requis';
                        }
                        final quantity = double.tryParse(value);
                        if (quantity == null || quantity <= 0) {
                          return 'Quantite invalide';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Footer
            Container(
              decoration: BoxDecoration(
                border: BoxBorder.fromSTEB(
                  top: BorderSide(width: 1, color: AppColors.slate100),
                ),
                borderRadius: const BorderRadius.only(
                  bottomRight: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
                color: AppColors.slate50,
              ),
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ShadButton.ghost(
                    onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                    child: const Text('Annuler'),
                  ),
                  const SizedBox(width: 15),
                  ShadButton(
                    onPressed: _isSubmitting ? null : _submitEntry,
                    backgroundColor: AppColors.green500,
                    hoverBackgroundColor: AppColors.green600,
                    child: _isSubmitting
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary50,
                            ),
                          )
                        : Text(
                            'Enregistrer',
                            style: TextStyle(color: AppColors.primary50),
                          ),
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

/// 🔴 DIALOGUE 2 : SORTIE DE STOCK
class StockExitDialog extends StatefulWidget {
  const StockExitDialog({super.key});

  @override
  State<StockExitDialog> createState() => _StockExitDialogState();
}

class _StockExitDialogState extends State<StockExitDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _searchController = TextEditingController();

  ProductModel? _selectedProduct;
  List<ProductModel> _searchResults = [];
  bool _isSearching = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _quantityController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _searchProducts(String query) {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    try {
      final allProducts = context.read<ProductProvider>().products;
      _searchResults = allProducts
          .where((p) => p.name.toLowerCase().contains(query.toLowerCase()) && p.stock > 0)
          .toList();
      setState(() => _isSearching = false);
    } catch (e) {
      setState(() => _isSearching = false);
    }
  }

  void _selectProduct(ProductModel product) {
    setState(() {
      _selectedProduct = product;
      _searchResults = [];
      _searchController.clear();
    });
  }

  Future<void> _submitExit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProduct == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Veuillez selectionner un produit')),
      );
      return;
    }

    final quantity = double.parse(_quantityController.text);

    // Verifier stock
    if (quantity > _selectedProduct!.stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '❌ Stock insuffisant (Disponible: ${_selectedProduct!.stock.toInt()})',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Confirmation
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Confirmer la sortie'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Produit: ${_selectedProduct!.name}'),
            Text('Quantite: ${quantity.toInt()}'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cette action diminuera le stock.',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSubmitting = true);

    try {
      // 1. Creer le mouvement
      final authProvider = context.read<AuthProvider>();

      final movement = StockMovementModel()
        ..productId = _selectedProduct!.id
        ..type = StockMovementType.exit
        ..quantity = quantity
        ..user = authProvider.currentUser!.name
        ..date = DateTime.now();

      await context.read<StockMovementProvider>().addMovement(movement);

      // 2. Mettre à jour le stock
      await context.read<ProductProvider>().adjustStock(
            _selectedProduct!.id,
            -quantity,
          );

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Sortie de ${quantity.toInt()} enregistree'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        height: 550,
        width: 530,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // En-tête
            Container(
              decoration: BoxDecoration(
                border: BoxBorder.fromSTEB(
                  bottom: BorderSide(width: 1, color: AppColors.slate100),
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                color: AppColors.slate50,
              ),
              padding: const EdgeInsets.all(17),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Sortie de Stock',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate700,
                        ),
                  ),
                  const SizedBox(width: 15),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      LucideIcons.x,
                      color: AppColors.slate400,
                    ),
                  )
                ],
              ),
            ),

            // Contenu
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Warning
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: const Row(
                        children: [
                          Icon(LucideIcons.info, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Pertes, casses, vols ou autres sorties',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Recherche produit
                    const Text(
                      'Produit *',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),

                    if (_selectedProduct == null) ...[
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          labelText: 'Rechercher un produit',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          suffixIcon: _isSearching
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                )
                              : null,
                        ),
                        onChanged: _searchProducts,
                      ),
                      if (_searchResults.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          constraints: const BoxConstraints(maxHeight: 200),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: _searchResults.length,
                            itemBuilder: (context, index) {
                              final product = _searchResults[index];
                              return ListTile(
                                dense: true,
                                leading: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: Colors.red.shade100,
                                  child: const Icon(Icons.inventory_2, color: Colors.red, size: 18),
                                ),
                                title: Text(
                                  product.name,
                                  style: const TextStyle(fontSize: 14),
                                ),
                                subtitle: Text(
                                  'Stock: ${product.stock.toInt()}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                onTap: () => _selectProduct(product),
                              );
                            },
                          ),
                        ),
                    ] else ...[
                      Card(
                        elevation: 1,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.red.shade100,
                            child: const Icon(Icons.inventory_2, color: Colors.red),
                          ),
                          title: Text(
                            _selectedProduct!.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            'Stock disponible: ${_selectedProduct!.stock.toInt()}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.orange,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () {
                              setState(() => _selectedProduct = null);
                            },
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // Quantite
                    TextFormField(
                      controller: _quantityController,
                      decoration: const InputDecoration(
                        labelText: 'Quantite à retirer *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.remove, color: Colors.red),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Requis';
                        final quantity = double.tryParse(value);
                        if (quantity == null || quantity <= 0) {
                          return 'Quantite invalide';
                        }
                        if (_selectedProduct != null && quantity > _selectedProduct!.stock) {
                          return 'Stock insuffisant';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Footer
            Container(
              decoration: BoxDecoration(
                border: BoxBorder.fromSTEB(
                  top: BorderSide(width: 1, color: AppColors.slate100),
                ),
                borderRadius: const BorderRadius.only(
                  bottomRight: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
                color: AppColors.slate50,
              ),
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ShadButton.ghost(
                    onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                    child: const Text('Annuler'),
                  ),
                  const SizedBox(width: 15),
                  ShadButton.destructive(
                    onPressed: _isSubmitting ? null : _submitExit,
                    child: _isSubmitting
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary50,
                            ),
                          )
                        : Text(
                            'Enregistrer',
                            style: TextStyle(color: AppColors.primary50),
                          ),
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

/// 🔵 DIALOGUE 3 : TRANSFERT (Simplifie - juste un enregistrement de mouvement)
class StockTransferDialog extends StatefulWidget {
  const StockTransferDialog({super.key});

  @override
  State<StockTransferDialog> createState() => _StockTransferDialogState();
}

class _StockTransferDialogState extends State<StockTransferDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _searchController = TextEditingController();

  ProductModel? _selectedProduct;
  List<ProductModel> _searchResults = [];
  bool _isSearching = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _quantityController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _searchProducts(String query) {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);

    try {
      final allProducts = context.read<ProductProvider>().products;
      _searchResults = allProducts
          .where((p) => p.name.toLowerCase().contains(query.toLowerCase()) && p.stock > 0)
          .toList();
      setState(() => _isSearching = false);
    } catch (e) {
      setState(() => _isSearching = false);
    }
  }

  void _selectProduct(ProductModel product) {
    setState(() {
      _selectedProduct = product;
      _searchResults = [];
      _searchController.clear();
    });
  }

  Future<void> _submitTransfer() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProduct == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ Veuillez selectionner un produit')),
      );
      return;
    }

    final quantity = double.parse(_quantityController.text);

    if (quantity > _selectedProduct!.stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '❌ Stock insuffisant (Disponible: ${_selectedProduct!.stock.toInt()})',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // Note: Comme vous n'avez que 'entry' et 'exit' dans votre enum,
      // on enregistre le transfert comme une sortie
      final movement = StockMovementModel()
        ..productId = _selectedProduct!.id
        ..type = StockMovementType.exit
        ..quantity = quantity
        ..user = 'Admin - Transfert'
        ..date = DateTime.now();

      await context.read<StockMovementProvider>().addMovement(movement);

      // Ajuster le stock
      await context.read<ProductProvider>().adjustStock(
            _selectedProduct!.id,
            -quantity,
          );

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Transfert de ${quantity.toInt()} enregistre'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        height: 550,
        width: 530,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // En-tête
            Container(
              decoration: BoxDecoration(
                border: BoxBorder.fromSTEB(
                  bottom: BorderSide(width: 1, color: AppColors.slate100),
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                color: AppColors.slate50,
              ),
              padding: const EdgeInsets.all(17),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Transfert de Stock',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate700,
                        ),
                  ),
                  const SizedBox(width: 15),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      LucideIcons.x,
                      color: AppColors.slate400,
                    ),
                  )
                ],
              ),
            ),

            // Contenu
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Info
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Transfert entre magasins ou entrepôts',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Recherche produit
                    const Text(
                      'Produit *',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),

                    if (_selectedProduct == null) ...[
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          labelText: 'Rechercher un produit',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          suffixIcon: _isSearching
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                )
                              : null,
                        ),
                        onChanged: _searchProducts,
                      ),
                      if (_searchResults.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          constraints: const BoxConstraints(maxHeight: 200),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: _searchResults.length,
                            itemBuilder: (context, index) {
                              final product = _searchResults[index];
                              return ListTile(
                                dense: true,
                                leading: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: Colors.blue.shade100,
                                  child:
                                      const Icon(Icons.inventory_2, color: Colors.blue, size: 18),
                                ),
                                title: Text(
                                  product.name,
                                  style: const TextStyle(fontSize: 14),
                                ),
                                subtitle: Text(
                                  'Stock: ${product.stock.toInt()}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                onTap: () => _selectProduct(product),
                              );
                            },
                          ),
                        ),
                    ] else ...[
                      Card(
                        elevation: 1,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            child: const Icon(Icons.inventory_2, color: Colors.blue),
                          ),
                          title: Text(
                            _selectedProduct!.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text('Stock disponible: ${_selectedProduct!.stock.toInt()}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () {
                              setState(() => _selectedProduct = null);
                            },
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // Quantite
                    TextFormField(
                      controller: _quantityController,
                      decoration: const InputDecoration(
                        labelText: 'Quantite à transferer *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.swap_horiz, color: Colors.blue),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Requis';
                        final quantity = double.tryParse(value);
                        if (quantity == null || quantity <= 0) {
                          return 'Quantite invalide';
                        }
                        if (_selectedProduct != null && quantity > _selectedProduct!.stock) {
                          return 'Stock insuffisant';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Footer
            Container(
              decoration: BoxDecoration(
                border: BoxBorder.fromSTEB(
                  top: BorderSide(width: 1, color: AppColors.slate100),
                ),
                borderRadius: const BorderRadius.only(
                  bottomRight: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
                color: AppColors.slate50,
              ),
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ShadButton.ghost(
                    onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                    child: const Text('Annuler'),
                  ),
                  const SizedBox(width: 15),
                  ShadButton(
                    onPressed: _isSubmitting ? null : _submitTransfer,
                    backgroundColor: AppColors.primary600,
                    hoverBackgroundColor: AppColors.primary500,
                    child: _isSubmitting
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary50,
                            ),
                          )
                        : Text(
                            'Enregistrer',
                            style: TextStyle(color: AppColors.primary50),
                          ),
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
