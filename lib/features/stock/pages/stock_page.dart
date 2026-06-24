import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/common/models/stock_movement_model.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/common/repositories/product_provider.dart';
import 'package:flutter_application_1/common/repositories/stock_movement_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/common/widgets/widgetStock.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/features/stock/pages/stock_entry_page.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

// enum StockMovementType { entry, exit, transfer }

class StockPage extends StatefulWidget {
  const StockPage({super.key});

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  final _searchController = TextEditingController();
  String _searchQuery = "";
  @override
  void initState() {
    super.initState();
    // On ecoute les changements du texte
    _searchController.addListener(_onSearchChanged);
    Future.microtask(() => _load());
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.trim().toLowerCase();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await context.read<ProductProvider>().loadProducts();
    await context.read<StockMovementProvider>().loadMouvement();
  }

  /// 🟢 OUVRIR LE DIALOGUE D'ENTReE
  Future<void> _openEntryDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const StockEntryDialog(),
    );

    if (result == true) {
      await _load(); // Rafraîchir
    }
  }

  /// 🔴 OUVRIR LE DIALOGUE DE SORTIE
  Future<void> _openExitDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const StockExitDialog(),
    );

    if (result == true) {
      await _load(); // Rafraîchir
    }
  }

  /// 🔵 OUVRIR LE DIALOGUE DE TRANSFERT
  Future<void> _openTransferDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const StockTransferDialog(),
    );

    if (result == true) {
      await _load(); // Rafraîchir
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Consumer2<StockMovementProvider, ProductProvider>(
        builder: (context, stockMovementProvider, productProvider, child) {
          if (stockMovementProvider.isLoading || productProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // --- LOGIQUE DE FILTRAGE SeCURISeE ---
          final movements = stockMovementProvider.movements.reversed.toList();

          final filteredMovements = movements.where((mouv) {
            if (_searchQuery.isEmpty) return true;

            // On recupere le produit dans la liste globale
            final product = productProvider.products.firstWhere(
              (p) => p.id == mouv.productId,
              orElse: () => ProductModel()..id = -1,
            );

            // Si le produit n'existe pas ou si le nom ne correspond pas
            if (product.id == -1) return false;
            return product.name.toLowerCase().contains(_searchQuery);
          }).toList();

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Mouvements de Stock",
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textHeading,
                            ),
                      ),
                      // Barre de recherche ShadcnUI
                      SizedBox(
                        width: 600,
                        child: ShadInput(
                          controller: _searchController,
                          placeholder: const Text("Rechercher un produit..."),
                          leading: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(LucideIcons.search, size: 16),
                          ),
                          trailing: _searchQuery.isNotEmpty
                              ? GestureDetector(
                                  onTap: () => _searchController.clear(),
                                  child: const Icon(LucideIcons.x, size: 16),
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(30.0),
                    child: ShadCard(
                      padding: const EdgeInsets.all(0.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              // ⭐ ENTReE DE STOCK
                              // Remplacer le cardStock actuel par celui-ci
                              cardStock(
                                iconData: LucideIcons.plus,
                                title: "Entree Stock",
                                description: "Ajouter des articles.",
                                buttonDescription: "Nouvelle Entree",
                                color: AppColors.green500,
                                onTap: _openEntryDialog,
                              ),
                              cardStock(
                                iconData: LucideIcons.plus,
                                title: "Stock",
                                description: "Ajouter des articles.",
                                buttonDescription: " Entree Plusieurs",
                                color: AppColors.green100,
                                onTap: _openMultipleEntryDialog,
                              ),
                              SizedBox(width: 20),
// Nouveau bouton Stock+

                              // ⭐ SORTIE DE STOCK
                              cardStock(
                                iconData: LucideIcons.download,
                                title: "Sortie / Perte",
                                description: "Declarer une perte, vol ou casse.",
                                buttonDescription: "Declarer Sortie",
                                onTap: _openExitDialog, // ⭐ Fonction liee
                                color: AppColors.red500,
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              // ⭐ TRANSFERT
                              cardStock(
                                iconData: LucideIcons.refreshCcw,
                                title: "Transfert",
                                description: "Deplacer du stock vers un autre depôt.",
                                buttonDescription: "Nouveau Transfert",
                                color: AppColors.primary500,
                                onTap: _openTransferDialog, // ⭐ Fonction liee
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Expanded(
                            child: filteredMovements.isEmpty
                                ? const Center(child: Text("Aucun mouvement trouve"))
                                : ShadTable.list(
                                    header: [
                                      ShadTableCell.header(
                                        child: Text(
                                          'Date',
                                          style: TextStyle(
                                            color: AppColors.slate500,
                                          ),
                                        ),
                                      ),
                                      ShadTableCell.header(
                                        child: Text(
                                          'Type',
                                          style: TextStyle(
                                            color: AppColors.slate500,
                                          ),
                                        ),
                                      ),
                                      ShadTableCell.header(
                                        child: Text(
                                          'Produit',
                                          style: TextStyle(
                                            color: AppColors.slate500,
                                          ),
                                        ),
                                      ),
                                      ShadTableCell.header(
                                        child: Text('Quantite',
                                            style: TextStyle(
                                              color: AppColors.slate500,
                                            )),
                                      ),
                                      ShadTableCell.header(
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Auteur',
                                          style: TextStyle(
                                            color: AppColors.slate500,
                                          ),
                                        ),
                                      ),
                                    ],
                                    columnSpanExtent: (index) {
                                      if (index == 0) return const FractionalSpanExtent(2 / 8);
                                      if (index == 1) return const FractionalSpanExtent(1 / 8);
                                      if (index == 2) return const FractionalSpanExtent(3 / 8);
                                      if (index == 3) return const FractionalSpanExtent(1 / 8);
                                      if (index == 4) return const FractionalSpanExtent(1 / 8);
                                      return null;
                                    },
                                    children: filteredMovements.map((stockMouvement) {
                                      // ⭐ TROUVER LE NOM DU PRODUIT
                                      String productName = 'Produit inconnu';
                                      try {
                                        final product =
                                            context.read<ProductProvider>().products.firstWhere(
                                                  (p) => p.id == stockMouvement.productId,
                                                );
                                        productName = product.name;
                                      } catch (e) {
                                        productName = 'Produit #${stockMouvement.productId}';
                                      }

                                      // ⭐ FORMATTER LA DATE
                                      final date = stockMouvement.date;
                                      final dateStr =
                                          '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

                                      // ⭐ COULEUR ET ICÔNE SELON LE TYPE
                                      Color typeColor;
                                      IconData typeIcon;
                                      String typeLabel;

                                      switch (stockMouvement.type) {
                                        case StockMovementType.entry:
                                          typeColor = Colors.green;
                                          typeIcon = Icons.add_box;
                                          typeLabel = 'Entree';
                                          break;
                                        case StockMovementType.exit:
                                          typeColor = Colors.red;
                                          typeIcon = Icons.remove_circle;
                                          typeLabel = 'Sortie';
                                          break;
                                      }

                                      return [
                                        ShadTableCell(
                                          child: Text(
                                            dateStr,
                                            style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w200,
                                                color: AppColors.slate500),
                                          ),
                                        ),
                                        ShadTableCell(
                                          child: Container(
                                            padding: EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                                color: typeColor.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(15)),
                                            child: Text(
                                              typeLabel,
                                              style: TextStyle(
                                                color: typeColor,
                                                fontWeight: FontWeight.w200,
                                              ),
                                            ),
                                          ),
                                        ),
                                        ShadTableCell(
                                          child: Text(
                                            productName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                        ShadTableCell(
                                          child: Row(
                                            children: [
                                              Text(stockMouvement.type == StockMovementType.entry
                                                  ? "+"
                                                  : "-"),
                                              Text(
                                                '${stockMouvement.quantity.toInt()}',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w300,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        ShadTableCell(
                                          child: Text(
                                            stockMouvement.user,
                                            style: TextStyle(
                                              color: AppColors.slate500,
                                            ),
                                          ),
                                        ),
                                      ];
                                    }).toList(),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 🟢 OUVRIR LE DIALOGUE D'ENTReE MULTIPLE
  Future<void> _openMultipleEntryDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const MultipleStockEntryDialog(),
    );

    if (result == true) {
      await _load(); // Rafraîchir
    }
  }
}

class MultipleStockEntryDialog extends StatefulWidget {
  const MultipleStockEntryDialog({super.key});

  @override
  State<MultipleStockEntryDialog> createState() => _MultipleStockEntryDialogState();
}

class _MultipleStockEntryDialogState extends State<MultipleStockEntryDialog> {
  final List<StockEntryRowData> _entries = [];
  bool _isLoading = false;

  void _addRow() {
    setState(() {
      _entries.add(StockEntryRowData());
    });
  }

  void _removeRow(int index) {
    setState(() {
      _entries[index].dispose();
      _entries.removeAt(index);
    });
  }

  Future<void> _saveEntries() async {
    // Filtrer les entrees valides (produit selectionne + quantite > 0)
    final validEntries = _entries
        .where((e) =>
            e.selectedProduct != null && (double.tryParse(e.quantityController.text) ?? 0) > 0)
        .toList();

    if (validEntries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Veuillez selectionner au moins un produit avec une quantite'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final stockProvider = context.read<StockMovementProvider>();
      final productProvider = context.read<ProductProvider>();
      final user = context.read<AuthProvider>().currentUser;

      if (user == null) {
        throw Exception('Utilisateur non connecte');
      }

      int successCount = 0;
      int errorCount = 0;

      for (var entry in validEntries) {
        try {
          final quantity = double.parse(entry.quantityController.text);
          final product = entry.selectedProduct!;
          final note = StringSanitizer.sanitize(entry.noteController.text.trim())!;

          // Creer le mouvement de stock
          final movement = StockMovementModel()
            ..productId = product.id
            ..type = StockMovementType.entry
            ..quantity = quantity
            ..date = DateTime.now()
            ..user = user.name;

          await stockProvider.addMovement(movement);

          // Mettre à jour le stock du produit
          final updatedProduct = product..stock = product.stock + quantity;
          await productProvider.updateProduct(updatedProduct);

          successCount++;
        } catch (e) {
          errorCount++;
          debugPrint('❌ Erreur entree ${entry.selectedProduct?.name}: $e');
        }
      }

      if (mounted) {
        Navigator.pop(context, true);

        if (errorCount == 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ $successCount entree(s) de stock enregistree(s)'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('⚠️ $successCount reussi(s), $errorCount echec(s)'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    for (var entry in _entries) {
      entry.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>().products;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: SizedBox(
        width: 900,
        height: 600,
        child: ShadCard(
          backgroundColor: AppColors.backgroundColor,
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Entree de stock multiple',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textHeading,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Selectionnez les produits et entrez les quantites',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.slate500,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(LucideIcons.x, color: AppColors.slate500),
                  ),
                ],
              ),
              SizedBox(height: 20),

              // Bouton Ajouter ligne
              ShadButton.outline(
                onPressed: _addRow,
                leading: Icon(LucideIcons.plus, size: 16),
                child: Text('Ajouter une ligne'),
              ),
              SizedBox(height: 16),

              // Table Header
              if (_entries.isNotEmpty) ...[
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.slate100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                          flex: 3,
                          child: Text('Produit',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                      SizedBox(width: 8),
                      Expanded(
                          flex: 2,
                          child: Text('Stock actuel',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                      SizedBox(width: 8),
                      Expanded(
                          flex: 2,
                          child: Text('Quantite',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                      SizedBox(width: 8),
                      Expanded(
                          flex: 3,
                          child: Text('Note (optionnel)',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                      SizedBox(width: 40),
                    ],
                  ),
                ),
                SizedBox(height: 12),
              ],

              // Table Body
              Expanded(
                child: _entries.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.packagePlus, size: 48, color: AppColors.slate400),
                            SizedBox(height: 16),
                            Text(
                              'Cliquez sur "Ajouter une ligne" pour commencer',
                              style: TextStyle(color: AppColors.slate500),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _entries.length,
                        itemBuilder: (context, index) {
                          return StockEntryRow(
                            entryData: _entries[index],
                            products: products,
                            onRemove: () => _removeRow(index),
                            onChanged: () => setState(() {}),
                          );
                        },
                      ),
              ),

              SizedBox(height: 20),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ShadButton.outline(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    child: Text('Annuler'),
                  ),
                  SizedBox(width: 12),
                  ShadButton(
                    onPressed: _isLoading || _entries.isEmpty ? null : _saveEntries,
                    backgroundColor: AppColors.green500,
                    child: _isLoading
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(Colors.white),
                                ),
                              ),
                              SizedBox(width: 8),
                              Text('Enregistrement...'),
                            ],
                          )
                        : Text('Enregistrer les entrees'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StockEntryRowData {
  ProductModel? selectedProduct;
  final TextEditingController quantityController;
  final TextEditingController noteController;

  StockEntryRowData()
      : quantityController = TextEditingController(text: '0'),
        noteController = TextEditingController();

  void dispose() {
    quantityController.dispose();
    noteController.dispose();
  }
}

class StockEntryRow extends StatefulWidget {
  final StockEntryRowData entryData;
  final List<ProductModel> products;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  const StockEntryRow({
    super.key,
    required this.entryData,
    required this.products,
    required this.onRemove,
    required this.onChanged,
  });

  @override
  State<StockEntryRow> createState() => _StockEntryRowState();
}

class _StockEntryRowState extends State<StockEntryRow> {
  String _searchValue = '';

  List<ProductModel> get _filteredProducts {
    if (_searchValue.isEmpty) return widget.products;

    return widget.products.where((product) {
      return product.name.toLowerCase().contains(_searchValue.toLowerCase()) ||
          (product.reference?.toLowerCase().contains(_searchValue.toLowerCase()) ?? false) ||
          product.category.toLowerCase().contains(_searchValue.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Row(
        children: [
          // Selection du produit avec recherche
          Expanded(
            flex: 3,
            child: ShadSelect<ProductModel>.withSearch(
              placeholder: const Text('Selectionner un produit'),
              onSearchChanged: (value) => setState(() => _searchValue = value),
              searchPlaceholder: const Text('Rechercher un produit...'),
              options: [
                if (_filteredProducts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('Aucun produit trouve'),
                  ),
                ...widget.products.map((product) {
                  return Offstage(
                    offstage: !_filteredProducts.contains(product),
                    child: ShadOption(
                      value: product,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            product.name,
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          if (product.reference != null)
                            Text(
                              'Ref: ${product.reference}',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.slate500,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
              selectedOptionBuilder: (context, value) => Text(value.name),
              onChanged: (product) {
                widget.entryData.selectedProduct = product;
                widget.onChanged();
              },
            ),
          ),
          SizedBox(width: 8),

          // Stock actuel (lecture seule)
          Expanded(
            flex: 2,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.slate100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                widget.entryData.selectedProduct != null
                    ? '${widget.entryData.selectedProduct!.stock.toInt()}'
                    : '-',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.slate600,
                ),
              ),
            ),
          ),
          SizedBox(width: 8),

          // Quantite à ajouter
          Expanded(
            flex: 2,
            child: ShadInput(
              controller: widget.entryData.quantityController,
              placeholder: Text('Quantite'),
              keyboardType: TextInputType.number,
              decoration: ShadDecoration(
                border: ShadBorder.all(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  color: AppColors.slate300,
                ),
              ),
              style: TextStyle(fontSize: 13),
            ),
          ),
          SizedBox(width: 8),

          // Note
          Expanded(
            flex: 3,
            child: ShadInput(
              controller: widget.entryData.noteController,
              placeholder: Text('Note'),
              decoration: ShadDecoration(
                border: ShadBorder.all(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  color: AppColors.slate300,
                ),
              ),
              style: TextStyle(fontSize: 13),
            ),
          ),
          SizedBox(width: 8),

          // Bouton Supprimer
          IconButton(
            onPressed: widget.onRemove,
            icon: Icon(LucideIcons.trash2, size: 16, color: Colors.red),
            tooltip: 'Supprimer',
          ),
        ],
      ),
    );
  }
}
