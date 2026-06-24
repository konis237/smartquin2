import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/common/repositories/product_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/common/widgets/widgetProductPage.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/features/products/pages/add_product_page.dart';
import 'package:flutter_application_1/features/products/pages/edit_product_page.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Gestion de Produit",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textHeading,
                  ),
            ),
            const SizedBox(height: 4),
            const SizedBox(height: 20),
            TabsExample(),
          ],
        ),
      ),
    );
  }
}

class TabsExample extends StatefulWidget {
  const TabsExample({super.key});

  @override
  State<TabsExample> createState() => _TabsExampleState();
}

class _TabsExampleState extends State<TabsExample> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  ProductSortOption _selectedSort = ProductSortOption.nameAsc; // Ajout du tri

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _addProduct(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shadowColor: AppColors.slate500,
          backgroundColor: AppColors.backgroundColor,
          content: AddProductPage(),
          contentPadding: EdgeInsets.all(0),
        );
      },
    );
  }

  void _addMultipleProducts(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shadowColor: AppColors.slate500,
          backgroundColor: AppColors.backgroundColor,
          content: AddMultipleProductsPage(),
          contentPadding: EdgeInsets.all(0),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ShadCard(
        backgroundColor: AppColors.backgroundColor,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            // search section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.all(15),
                  height: 70,
                  width: 550,
                  child: Input(
                    background: AppColors.slate50,
                    icon: LucideIcons.search,
                    placeholder: "Rechercher...",
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),
                // Ajout du selecteur de tri
                Container(
                  padding: EdgeInsets.all(15),
                  child: ShadSelect<ProductSortOption>(
                    placeholder: const Text('Trier par'),
                    initialValue: _selectedSort,
                    options: ProductSortOption.values
                        .map((sort) => ShadOption(
                              value: sort,
                              child: Row(
                                children: [
                                  Icon(
                                    _getSortIcon(sort),
                                    size: 16,
                                    color: AppColors.slate600,
                                  ),
                                  SizedBox(width: 8),
                                  Text(sort.label),
                                ],
                              ),
                            ))
                        .toList(),
                    selectedOptionBuilder: (context, value) => Row(
                      children: [
                        Icon(
                          _getSortIcon(value),
                          size: 16,
                          color: AppColors.slate600,
                        ),
                        SizedBox(width: 8),
                        Text(value.label),
                      ],
                    ),
                    onChanged: (value) {
                      setState(() {
                        _selectedSort = value!;
                      });
                    },
                  ),
                ),
                Row(
                  children: [
                    ShadButton(
                      onPressed: () => _addProduct(context),
                      backgroundColor: AppColors.backgroundCard,
                      hoverBackgroundColor: AppColors.backgroundCard,
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.plus,
                            color: AppColors.primary100,
                          ),
                          SizedBox(width: 10),
                          Text(
                            "Ajouter Produit",
                            style: TextStyle(color: AppColors.backgroundColor),
                          )
                        ],
                      ),
                    ),
                    SizedBox(width: 10),
                    ShadButton(
                      onPressed: () => _addMultipleProducts(context),
                      backgroundColor: AppColors.slate100,
                      hoverBackgroundColor: AppColors.slate200,
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.packagePlus,
                            color: AppColors.slate700,
                          ),
                          SizedBox(width: 10),
                          Text(
                            "Produits+",
                            style: TextStyle(color: AppColors.slate700),
                          )
                        ],
                      ),
                    ),
                    SizedBox(width: 15),
                  ],
                ),
              ],
            ),

            // produits section list
            ProductListPage2(
              searchQuery: _searchQuery,
              sortOption: _selectedSort, // Passer l'option de tri
            ),
          ],
        ),
      ),
    );
  }

  IconData _getSortIcon(ProductSortOption sort) {
    switch (sort) {
      case ProductSortOption.nameAsc:
      case ProductSortOption.nameDesc:
        return LucideIcons.textCursorInput;
      case ProductSortOption.priceAsc:
      case ProductSortOption.priceDesc:
        return LucideIcons.dollarSign;
      case ProductSortOption.stockAsc:
      case ProductSortOption.stockDesc:
        return LucideIcons.package;
    }
  }
}

class AddMultipleProductsPage extends StatefulWidget {
  const AddMultipleProductsPage({super.key});

  @override
  State<AddMultipleProductsPage> createState() => _AddMultipleProductsPageState();
}

class _AddMultipleProductsPageState extends State<AddMultipleProductsPage> {
  final List<ProductRowData> _products = List.generate(
    10,
    (index) => ProductRowData(index: index),
  );

  bool _isLoading = false;

  Future<void> _saveProducts() async {
    // Filtrer les produits qui ont au moins un nom et une categorie
    final validProducts = _products
        .where((p) => p.nameController.text.trim().isNotEmpty && p.selectedCategory != null)
        .toList();

    if (validProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Veuillez remplir au moins un produit avec nom et categorie'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final provider = context.read<ProductProvider>();
      int successCount = 0;
      int errorCount = 0;

      for (var productData in validProducts) {
        try {
          final product = ProductModel()
            ..name = StringSanitizer.sanitize(productData.nameController.text.trim())!
            ..category = StringSanitizer.sanitize(productData.selectedCategory!)!
            ..reference = StringSanitizer.sanitize(productData.referenceController.text.trim())!
            ..price = double.tryParse(productData.priceController.text) ?? 0
            ..buyingPrice = 0
            ..stock = double.tryParse(productData.stockController.text) ?? 0
            ..minStockLevel = double.tryParse(productData.minStockController.text) ?? 5
            ..unitOfMeasure = StringSanitizer.sanitize(productData.unitController.text.trim())!;

          await provider.addProduct(product);
          successCount++;
        } catch (e) {
          errorCount++;
          debugPrint('❌ Erreur produit ligne ${productData.index + 1}: $e');
        }
      }

      if (mounted) {
        Navigator.pop(context);

        if (errorCount == 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ $successCount produit(s) enregistre(s) avec succes'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('⚠️ $successCount enregistre(s), $errorCount echec(s)'),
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
    for (var product in _products) {
      product.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 1200,
      height: 700,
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
                      'Ajouter plusieurs produits',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textHeading,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Remplissez au moins le nom et la categorie pour chaque produit',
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

            // Table Header
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.slate100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  SizedBox(
                      width: 40,
                      child:
                          Text('#', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                  Expanded(
                      flex: 2,
                      child: Text('Nom *',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                  SizedBox(width: 8),
                  Expanded(
                      flex: 2,
                      child: Text('Categorie *',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                  SizedBox(width: 8),
                  Expanded(
                      flex: 1,
                      child: Text('Reference',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                  SizedBox(width: 8),
                  Expanded(
                      flex: 1,
                      child: Text('Prix',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                  SizedBox(width: 8),
                  Expanded(
                      flex: 1,
                      child: Text('Stock',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                  SizedBox(width: 8),
                  Expanded(
                      flex: 1,
                      child: Text('Stock min',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                  SizedBox(width: 8),
                  Expanded(
                      flex: 1,
                      child: Text('Unite',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                ],
              ),
            ),
            SizedBox(height: 12),

            // Table Body
            Expanded(
              child: ListView.builder(
                itemCount: _products.length,
                itemBuilder: (context, index) {
                  return ProductRow(
                    productData: _products[index],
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
                  onPressed: _isLoading ? null : _saveProducts,
                  backgroundColor: AppColors.backgroundCard,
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
                      : Text('Enregistrer les produits'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ProductRowData {
  final int index;
  final TextEditingController nameController;
  final TextEditingController referenceController;
  final TextEditingController priceController;
  final TextEditingController stockController;
  final TextEditingController minStockController;
  final TextEditingController unitController;
  String? selectedCategory;

  ProductRowData({required this.index})
      : nameController = TextEditingController(),
        referenceController = TextEditingController(),
        priceController = TextEditingController(text: '0'),
        stockController = TextEditingController(text: '0'),
        minStockController = TextEditingController(text: '5'),
        unitController = TextEditingController(text: 'unite');

  void dispose() {
    nameController.dispose();
    referenceController.dispose();
    priceController.dispose();
    stockController.dispose();
    minStockController.dispose();
    unitController.dispose();
  }
}

class ProductRow extends StatelessWidget {
  final ProductRowData productData;
  final VoidCallback onChanged;

  const ProductRow({
    super.key,
    required this.productData,
    required this.onChanged,
  });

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
          // Numero
          SizedBox(
            width: 40,
            child: Text(
              '${productData.index + 1}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.slate600,
              ),
            ),
          ),

          // Nom (requis)
          Expanded(
            flex: 2,
            child: _buildTextField(
              controller: productData.nameController,
              placeholder: 'Nom du produit',
              isRequired: true,
            ),
          ),
          SizedBox(width: 8),

          // Categorie (requis)
          Expanded(
            flex: 2,
            child: _buildCategoryDropdown(context),
          ),
          SizedBox(width: 8),

          // Reference
          Expanded(
            flex: 1,
            child: _buildTextField(
              controller: productData.referenceController,
              placeholder: 'REF',
            ),
          ),
          SizedBox(width: 8),

          // Prix
          Expanded(
            flex: 1,
            child: _buildTextField(
              controller: productData.priceController,
              placeholder: 'Prix',
              keyboardType: TextInputType.number,
            ),
          ),
          SizedBox(width: 8),

          // Stock
          Expanded(
            flex: 1,
            child: _buildTextField(
              controller: productData.stockController,
              placeholder: 'Stock',
              keyboardType: TextInputType.number,
            ),
          ),
          SizedBox(width: 8),

          // Stock min
          Expanded(
            flex: 1,
            child: _buildTextField(
              controller: productData.minStockController,
              placeholder: 'Min',
              keyboardType: TextInputType.number,
            ),
          ),
          SizedBox(width: 8),

          // Unite
          Expanded(
            flex: 1,
            child: _buildTextField(
              controller: productData.unitController,
              placeholder: 'Unite',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String placeholder,
    TextInputType? keyboardType,
    bool isRequired = false,
  }) {
    return ShadInput(
      controller: controller,
      placeholder: Text(placeholder),
      keyboardType: keyboardType,
      decoration: ShadDecoration(
        border: ShadBorder.all(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          color: isRequired && controller.text.isEmpty ? Colors.red.shade200 : AppColors.slate300,
        ),
      ),
      style: TextStyle(fontSize: 13),
    );
  }

  Widget _buildCategoryDropdown(BuildContext context) {
    final categories = ['Materiaux', 'electricite', 'Plomberie', 'Outillage', 'Peinture'];

    return ShadSelect<String>(
      placeholder: Text('Categorie'),
      options: categories.map((cat) => ShadOption(value: cat, child: Text(cat))).toList(),
      selectedOptionBuilder: (context, value) => Text(value),
      onChanged: (value) {
        productData.selectedCategory = value;
        onChanged();
      },
    );
  }
}

class ProductListPage2 extends StatefulWidget {
  final String searchQuery;
  final ProductSortOption sortOption; // Ajout du parametre

  const ProductListPage2({
    super.key,
    this.searchQuery = '',
    required this.sortOption, // Requis
  });

  @override
  State<ProductListPage2> createState() => _ProductListPage2State();
}

class _ProductListPage2State extends State<ProductListPage2> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ProductProvider>().loadProducts());
  }

  void _showAddProductDialog() {
    showDialog(
      context: context,
      builder: (context) => const Dialog(
        backgroundColor: Colors.transparent,
        child: AddProductPage(),
      ),
    );
  }

  void _showEditProductDialog(ProductModel product) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: EditProductPage(product: product),
      ),
    );
  }

  Future<void> _deleteProduct(ProductModel product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ShadDialog(
        title: const Text('Supprimer le produit'),
        description: Text('Voulez-vous vraiment supprimer "${product.name}" ?'),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ShadButton(
            onPressed: () => Navigator.pop(context, true),
            backgroundColor: Colors.red,
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await context.read<ProductProvider>().deleteProduct(product.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Produit supprime'),
              backgroundColor: Colors.green,
            ),
          );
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
      }
    }
  }

  // Fonction de filtrage des produits
  List<ProductModel> _filterProducts(List<ProductModel> products) {
    if (widget.searchQuery.isEmpty) {
      return products;
    }

    return products.where((product) {
      final query = widget.searchQuery.toLowerCase();
      return product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query) ||
          product.unitOfMeasure.toLowerCase().contains(query);
    }).toList();
  }

// Nouvelle fonction de tri
  List<ProductModel> _sortProducts(List<ProductModel> products) {
    final sorted = List<ProductModel>.from(products);

    switch (widget.sortOption) {
      case ProductSortOption.nameAsc:
        sorted.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case ProductSortOption.nameDesc:
        sorted.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
        break;
      case ProductSortOption.priceAsc:
        sorted.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSortOption.priceDesc:
        sorted.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ProductSortOption.stockAsc:
        sorted.sort((a, b) => a.stock.compareTo(b.stock));
        break;
      case ProductSortOption.stockDesc:
        sorted.sort((a, b) => b.stock.compareTo(a.stock));
        break;
    }

    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Consumer<ProductProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (provider.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      LucideIcons.circleAlert,
                      size: 64,
                      color: Colors.red.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Erreur: ${provider.error}',
                      style: TextStyle(color: Colors.red.shade700),
                    ),
                    const SizedBox(height: 16),
                    ShadButton(
                      onPressed: () => provider.loadProducts(),
                      child: const Text('Reessayer'),
                    ),
                  ],
                ),
              );
            }

            // Filtrer les produits selon la recherche
            final allProducts = provider.products;
            final filteredProducts = _filterProducts(allProducts);
            final sortedProducts = _sortProducts(filteredProducts);

            if (sortedProducts.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      widget.searchQuery.isEmpty ? LucideIcons.package : LucideIcons.search,
                      size: 64,
                      color: AppColors.slate400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.searchQuery.isEmpty ? 'Aucun produit' : 'Aucun resultat',
                      style: TextStyle(
                        fontSize: 18,
                        color: AppColors.slate600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.searchQuery.isEmpty
                          ? 'Commencez par ajouter votre premier produit'
                          : 'Essayez une autre recherche',
                      style: TextStyle(color: AppColors.slate500),
                    ),
                    if (widget.searchQuery.isEmpty) ...[
                      const SizedBox(height: 24),
                      ShadButton(
                        onPressed: _showAddProductDialog,
                        leading: const Icon(LucideIcons.plus, size: 18),
                        child: const Text('Ajouter un produit'),
                      ),
                    ],
                  ],
                ),
              );
            }

            return ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ShadTable.list(
                header: [
                  ShadTableCell.header(
                    child: Text(
                      'Reference',
                      style: TextStyle(
                        color: AppColors.slate700,
                      ),
                    ),
                  ),
                  ShadTableCell.header(
                    child: Text(
                      'Nom du produit',
                      style: TextStyle(
                        color: AppColors.slate700,
                      ),
                    ),
                  ),
                  ShadTableCell.header(
                    child: Text(
                      'Categorie',
                      style: TextStyle(
                        color: AppColors.slate700,
                      ),
                    ),
                  ),
                  ShadTableCell.header(
                    child: Text(
                      'Prix',
                      style: TextStyle(
                        color: AppColors.slate700,
                      ),
                    ),
                  ),
                  ShadTableCell.header(
                    alignment: Alignment.center,
                    child: Text(
                      'Stock',
                      style: TextStyle(
                        color: AppColors.slate700,
                      ),
                    ),
                  ),
                  ShadTableCell.header(
                    alignment: Alignment.center,
                    child: Text(
                      'Statut',
                      style: TextStyle(
                        color: AppColors.slate700,
                      ),
                    ),
                  ),
                  ShadTableCell.header(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Actions',
                      style: TextStyle(
                        color: AppColors.slate700,
                      ),
                    ),
                  ),
                ],
                columnSpanExtent: (index) {
                  if (index == 0) return const FractionalSpanExtent(1 / 9);
                  if (index == 1) return const FractionalSpanExtent(2 / 9);
                  if (index == 2) return const FractionalSpanExtent(1 / 9);
                  if (index == 3) return const FractionalSpanExtent(1 / 9);
                  if (index == 4) return const FractionalSpanExtent(1 / 9);
                  if (index == 5) return const FractionalSpanExtent(1 / 9);
                  if (index == 6) return const FractionalSpanExtent(2 / 9);
                  return null;
                },
                children: sortedProducts.map((product) {
                  final isCritical = product.stock <= product.minStockLevel;

                  return [
                    // Reference du produit
                    ShadTableCell(
                      child: Text(product.reference ?? ''),
                    ),
                    // Nom du produit
                    ShadTableCell(
                      child: Text(product.name),
                    ),

                    // Categorie
                    ShadTableCell(
                      child: Text(
                        product.category,
                        style: TextStyle(color: AppColors.slate500),
                      ),
                    ),

                    // Prix
                    ShadTableCell(
                      child: Text(
                        '${product.price.toStringAsFixed(0)} F',
                        style: const TextStyle(fontWeight: FontWeight.w200),
                      ),
                    ),
                    // stock
                    ShadTableCell(
                      child: Center(
                        child: Text(
                          '${product.stock} ',
                          style: const TextStyle(fontWeight: FontWeight.w200),
                        ),
                      ),
                    ),

                    // Statut (indicateur visuel)
                    ShadTableCell(
                      alignment: Alignment.center,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isCritical ? Colors.red : Colors.green,
                        ),
                      ),
                    ),

                    // Actions
                    ShadTableCell(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ShadButton.ghost(
                            onPressed: () => _showEditProductDialog(product),
                            size: ShadButtonSize.sm,
                            leading: Icon(
                              LucideIcons.squarePen,
                              size: 16,
                              color: AppColors.primary600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          ShadButton.ghost(
                            onPressed: () => _deleteProduct(product),
                            size: ShadButtonSize.sm,
                            leading: const Icon(
                              LucideIcons.trash2,
                              size: 16,
                              color: Colors.red,
                            ),
                            child: const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ];
                }).toList(),
              ),
            );
          },
        ),
      ),
    );
  }
}

enum ProductSortOption {
  nameAsc,
  nameDesc,
  priceAsc,
  priceDesc,
  stockAsc,
  stockDesc,
}

extension ProductSortOptionExtension on ProductSortOption {
  String get label {
    switch (this) {
      case ProductSortOption.nameAsc:
        return 'Nom (A-Z)';
      case ProductSortOption.nameDesc:
        return 'Nom (Z-A)';
      case ProductSortOption.priceAsc:
        return 'Prix croissant';
      case ProductSortOption.priceDesc:
        return 'Prix decroissant';
      case ProductSortOption.stockAsc:
        return 'Stock croissant';
      case ProductSortOption.stockDesc:
        return 'Stock decroissant';
    }
  }
}
