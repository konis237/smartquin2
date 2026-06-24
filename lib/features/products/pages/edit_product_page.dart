import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/repositories/product_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../common/models/product_model.dart';
import '../../../common/widgets/widgetProductPage.dart';
import '../../../core/theme/theme.dart';

class EditProductPage extends StatefulWidget {
  final ProductModel product;

  const EditProductPage({
    super.key,
    required this.product,
  });

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  // Controllers
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _buyingPriceController;
  late final TextEditingController _categoryController;
  late final TextEditingController _stockController;
  late final TextEditingController _minStockController;
  late final TextEditingController _unitController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialiser les controllers avec les valeurs actuelles
    _nameController = TextEditingController(text: widget.product.name);
    _priceController = TextEditingController(text: widget.product.price.toString());
    _buyingPriceController = TextEditingController(text: widget.product.buyingPrice.toString());
    _categoryController = TextEditingController(text: widget.product.category);
    _stockController = TextEditingController(text: widget.product.stock.toString());
    _minStockController = TextEditingController(text: widget.product.minStockLevel.toString());
    _unitController = TextEditingController(text: widget.product.unitOfMeasure);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _buyingPriceController.dispose();
    _categoryController.dispose();
    _stockController.dispose();
    _minStockController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  Future<void> _updateProduct() async {
    // Valider uniquement les champs modifies qui ne sont pas vides
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Mettre à jour uniquement les champs modifies (non vides)
      if (StringSanitizer.sanitize(_nameController.text)!.trim().isNotEmpty) {
        widget.product.name = StringSanitizer.sanitize(_nameController.text)!.trim();
      }

      if (_priceController.text.trim().isNotEmpty) {
        widget.product.price = double.parse(_priceController.text.trim());
      }

      if (_buyingPriceController.text.trim().isNotEmpty) {
        widget.product.buyingPrice = double.parse(_buyingPriceController.text.trim());
      }

      if (_categoryController.text.trim().isNotEmpty) {
        widget.product.category = StringSanitizer.sanitize(_categoryController.text.trim())!;
      }

      if (_stockController.text.trim().isNotEmpty) {
        widget.product.stock = double.parse(_stockController.text.trim());
      }

      if (_minStockController.text.trim().isNotEmpty) {
        widget.product.minStockLevel = double.parse(_minStockController.text.trim());
      }

      if (_unitController.text.trim().isNotEmpty) {
        widget.product.unitOfMeasure = StringSanitizer.sanitize(_unitController.text.trim())!;
      }

      // Mettre à jour via le provider
      await context.read<ProductProvider>().updateProduct(widget.product);

      if (mounted) {
        // Afficher un message de succes
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Produit modifie avec succes'),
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

  @override
  Widget build(BuildContext context) {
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
                    'Modifier le Produit',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textHeading,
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
                      text: "Nom du produit",
                      placeholder: "Ex: Ciment 50kg",
                      background: Colors.transparent,
                      controller: _nameController,
                      validator: (value) {
                        // Validation uniquement si le champ est rempli
                        if (value != null && value.trim().isNotEmpty && value.trim().isEmpty) {
                          return 'Le nom ne peut pas être vide';
                        }
                        return null;
                      },
                    ),

                    // Prix de vente & Prix d'achat
                    Row(
                      children: [
                        Expanded(
                          child: InputWithText(
                            text: "Prix de vente",
                            placeholder: "Ex: 5000",
                            background: Colors.transparent,
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value != null && value.trim().isNotEmpty) {
                                if (double.tryParse(value) == null) {
                                  return 'Nombre invalide';
                                }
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
                              if (value != null && value.trim().isNotEmpty) {
                                if (double.tryParse(value) == null) {
                                  return 'Nombre invalide';
                                }
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),

                    // Categorie & Unite de mesure
                    Row(
                      children: [
                        Expanded(
                          child: InputWithText(
                            text: "Categorie",
                            placeholder: "Ex: Materiaux",
                            background: Colors.transparent,
                            controller: _categoryController,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: InputWithText(
                            text: "Unite",
                            placeholder: "Ex: Sac, Kg, L",
                            background: Colors.transparent,
                            controller: _unitController,
                          ),
                        ),
                      ],
                    ),

                    // Stock actuel & Stock minimum
                    Row(
                      children: [
                        Expanded(
                          child: InputWithText(
                            text: "Stock actuel",
                            placeholder: "Ex: 100",
                            background: Colors.transparent,
                            controller: _stockController,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value != null && value.trim().isNotEmpty) {
                                if (double.tryParse(value) == null) {
                                  return 'Nombre invalide';
                                }
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: InputWithText(
                            text: "Stock minimum",
                            placeholder: "Ex: 10",
                            background: Colors.transparent,
                            controller: _minStockController,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value != null && value.trim().isNotEmpty) {
                                if (double.tryParse(value) == null) {
                                  return 'Nombre invalide';
                                }
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),

                    // Info text
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Modifiez uniquement les champs que vous souhaitez changer',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.slate500,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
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
                    onPressed: _isLoading ? null : _updateProduct,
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
