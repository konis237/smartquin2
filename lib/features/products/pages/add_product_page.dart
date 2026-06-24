import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/stock_movement_model.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/common/repositories/product_provider.dart';
import 'package:flutter_application_1/common/repositories/stock_movement_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../common/models/product_model.dart';
import '../../../common/widgets/widgetProductPage.dart';
import '../../../core/theme/theme.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  // Controllers
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _buyingPriceController = TextEditingController();
  final _categoryController = TextEditingController();
  final _stockController = TextEditingController();
  final _minStockController = TextEditingController();
  final categories = {
    'Materiaux': 'Materiaux',
    'electricite': 'electricite',
    'Plomberie': 'Plomberie',
    'Outillage': 'Outillage',
    'Peinture': 'Peinture'
  };
  String? _selectedCategory;

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _buyingPriceController.dispose();
    _categoryController.dispose();
    _stockController.dispose();
    _minStockController.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    // Valider le formulaire
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Creer le produit
      final product = ProductModel()
        ..name = StringSanitizer.sanitize(_nameController.text)!.trim()
        ..price = double.parse(_priceController.text.trim())
        ..buyingPrice = double.parse(_buyingPriceController.text.trim())
        ..category = _categoryController.text.trim()
        ..stock = double.parse(_stockController.text.trim())
        ..minStockLevel = double.parse(_minStockController.text.trim())
        ..reference = ''
        ..unitOfMeasure = 'kg';

      // Ajouter via le provider
      await context.read<ProductProvider>().addProduct(product);
      final productMouvement = StockMovementModel()
        ..date = DateTime.now()
        ..productId = product.id
        ..user = context.read<AuthProvider>().currentUser?.name ?? 'Inconnu'
        ..quantity = product.stock
        ..type = StockMovementType.entry;
      await context.read<StockMovementProvider>().addMovement(productMouvement);

      if (mounted) {
        // Afficher un message de succes
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Produit ajoute avec succes'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        // Fermer la page
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<Widget> getCategoryWidgets(ShadThemeData theme) {
    return categories.entries.map((entry) {
      return ShadOption<String>(
        value: entry.value, // La valeur qui sera stockee
        child: Text(entry.key), // Ce qui sera affiche dans la liste
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      height: 550,
      width: 530,
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // ========== HEAD ==========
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
                    'Nouveau Produit',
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

            // ========== CONTENT ==========
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nom du produit
                    InputWithText(
                      text: "Nom du produit *",
                      placeholder: "Ex: Ciment 50kg",
                      background: Colors.transparent,
                      controller: _nameController,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Le nom est obligatoire';
                        }
                        return null;
                      },
                    ),

                    // Prix de vente & Prix d'achat
                    Row(
                      children: [
                        Expanded(
                          child: InputWithText(
                            text: "Prix de vente *",
                            placeholder: "Ex: 5000",
                            background: Colors.transparent,
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Prix requis';
                              }
                              if (double.tryParse(value) == null) {
                                return 'Invalide';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: InputWithText(
                            text: "Dernier Prix *",
                            placeholder: "Ex: 4000",
                            background: Colors.transparent,
                            controller: _buyingPriceController,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Prix requis';
                              }
                              if (double.tryParse(value) == null) {
                                return 'Invalide';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Categorie & Unite de mesure
                    Row(
                      children: [
                        Expanded(
                          child: // Ajoutez cette variable en haut de votre classe _AddProductPageState

// Dans votre build, remplacez le ShadSelect par celui-ci :
                              ShadSelect<String>(
                            initialValue: _selectedCategory, // Lier à la variable d'etat
                            decoration: ShadDecoration(
                              color: Colors.transparent,
                              secondaryBorder: ShadBorder.none,
                              secondaryFocusedBorder: ShadBorder.all(
                                color: AppColors.primary500,
                                width: 2,
                              ),
                            ),
                            placeholder: const Text('Selectionner une categorie'),
                            options: getCategoryWidgets(theme),
                            selectedOptionBuilder: (context, value) => Text(categories[value]!),
                            onChanged: (value) {
                              setState(() {
                                _selectedCategory = value;
                                _categoryController.text = value ?? '';
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Stock initial & Stock minimum
                    Row(
                      children: [
                        Expanded(
                          child: InputWithText(
                            text: "Stock initial *",
                            placeholder: "Ex: 100",
                            background: Colors.transparent,
                            controller: _stockController,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Stock requis';
                              }
                              if (double.tryParse(value) == null) {
                                return 'Invalide';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: InputWithText(
                            text: "Stock minimum *",
                            placeholder: "Ex: 10",
                            background: Colors.transparent,
                            controller: _minStockController,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Stock min requis';
                              }
                              if (double.tryParse(value) == null) {
                                return 'Invalide';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ========== FOOTER ==========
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
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    child: const Text('Annuler'),
                  ),
                  const SizedBox(width: 15),
                  ShadButton(
                    onPressed: _isLoading ? null : _saveProduct,
                    backgroundColor: AppColors.backgroundCard,
                    hoverBackgroundColor: AppColors.backgroundCard,
                    child: _isLoading
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.backgroundCard,
                            ),
                          )
                        : Text(
                            'Enregistrer',
                            style: TextStyle(color: AppColors.primary50),
                          ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
