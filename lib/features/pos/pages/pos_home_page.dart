import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/invoice_item_model.dart';
import 'package:flutter_application_1/common/models/invoice_model.dart';
import 'package:flutter_application_1/common/models/orange_money_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/common/models/proforma_item_model.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/common/repositories/cash_register_provider.dart';
import 'package:flutter_application_1/common/repositories/company_provider.dart';
import 'package:flutter_application_1/common/repositories/invoice_item_provider.dart';
import 'package:flutter_application_1/common/repositories/invoice_provider.dart';
import 'package:flutter_application_1/common/repositories/orange_money_provider.dart';
import 'package:flutter_application_1/common/repositories/partnerCreditSaleProvider.dart';
import 'package:flutter_application_1/common/repositories/partnerProvider.dart';
import 'package:flutter_application_1/common/repositories/pending_orders_provider.dart';
import 'package:flutter_application_1/common/repositories/product_provider.dart';
import 'package:flutter_application_1/common/repositories/proforma_provider.dart';
import 'package:flutter_application_1/common/repositories/proforma_settings_provider.dart';
import 'package:flutter_application_1/common/repositories/settings_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/common/widgets/widgetProductPage.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/services/isar/partnerPaymentProvider.dart';
import 'package:flutter_application_1/services/pdf/invoice_print_service.dart';
import 'package:flutter_application_1/services/pdf/partner_credit_sale_print_service.dart';
import 'package:flutter_application_1/services/pdf/partner_payment_print_service.dart';
import 'package:flutter_application_1/services/pdf/proforma_print_service.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class PosHomePage extends StatefulWidget {
  const PosHomePage({super.key});

  @override
  State<PosHomePage> createState() => _PosHomePageState();
}

class _PosHomePageState extends State<PosHomePage> {
  final TextEditingController _searchController = TextEditingController();
  final List<CartItem> _cart = [];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool isload = false;
// ⭐ GESTION DES COMMANDES EN ATTENTE

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<SettingsProvider>().loadSettings();
      context.read<ProductProvider>().loadProducts();

      context.read<CashRegisterProvider>().loadOpenRegister();
      final company = context.read<CompanyProvider>();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildPendingOrdersDropdown() {
    return Consumer<PendingOrdersProvider>(
      builder: (context, provider, _) {
        if (provider.orders.isEmpty) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.orange100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.orange100),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.clock, size: 16, color: AppColors.orange500),
                  const SizedBox(width: 8),
                  Text(
                    'Commandes en attente (${provider.count})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.orange500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...provider.orders.map((order) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.slate200),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _retrievePendingOrder(order),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Commande #${order.orderNumber}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '${order.items.length} article(s) • ${order.total.toStringAsFixed(0)} F',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.slate500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(LucideIcons.trash2, size: 16, color: Colors.red.shade400),
                        onPressed: () => _deletePendingOrder(order),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

// Supprime ces variables locales :
// final List<PendingOrder> _pendingOrders = [];
// int _nextOrderNumber = 1;

// Remplace _putCartOnHold :
  void _putCartOnHold() {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le panier est vide')),
      );
      return;
    }

    final provider = context.read<PendingOrdersProvider>();
    provider.addOrder(_cart, _total);
    final orderNumber = provider.orders.last.orderNumber;

    setState(() => _cart.clear());

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ Commande #$orderNumber mise en attente'),
        backgroundColor: Colors.green,
      ),
    );
  }

// Remplace _retrievePendingOrder :
  void _retrievePendingOrder(PendingOrder order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Récupérer la commande'),
        content: Text(
          _cart.isEmpty
              ? 'Charger la commande #${order.orderNumber} ?'
              : 'Le panier actuel sera remplacé par la commande #${order.orderNumber}. Continuer ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _cart.clear();
                for (var item in order.items) {
                  final productCopy = ProductModel()
                    ..id = item.product.id
                    ..reference = item.product.reference
                    ..name = item.product.name
                    ..price = item.product.price
                    ..stock = item.product.stock
                    ..category = item.product.category
                    ..minStockLevel = item.product.minStockLevel
                    ..buyingPrice = item.product.buyingPrice;

                  _cart.add(CartItem(product: productCopy, quantity: item.quantity));
                }
              });

              context.read<PendingOrdersProvider>().removeOrder(order);
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('✅ Commande #${order.orderNumber} chargée'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }

// Remplace _deletePendingOrder :
  void _deletePendingOrder(PendingOrder order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la commande'),
        content: Text('Supprimer la commande #${order.orderNumber} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<PendingOrdersProvider>().removeOrder(order);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  List<ProductModel> _filterProducts(List<ProductModel> allProducts) {
    return allProducts.where((product) {
      if (product.stock <= 0) {
        return false; // Ne pas afficher les produits en rupture de stock
      }
      // 1. Logique de recherche (Nom OU Reference)
      final query = _searchQuery.toLowerCase();

      // Securite sur la reference car elle peut être nulle (String?)
      final productRef = product.reference?.toLowerCase() ?? '';
      final productName = product.name.toLowerCase();

      final matchesSearch =
          _searchQuery.isEmpty || productName.contains(query) || productRef.contains(query);

      // 2. Logique de categorie
      final matchesCategory = _selectedCategory == 'All' || // Securite si nul
          product.category == _selectedCategory;

      // 3. Le produit doit respecter les DEUX conditions
      return matchesSearch && matchesCategory;
    }).toList();
  }

  void _addToCart(ProductModel product) {
    // ⭐ Ouvrir le dialogue au lieu d'ajouter directement
    _showAddToCartDialog(product);
  }
// ==========================================
// DIALOGUE D'AJOUT AU PANIER
// ==========================================

  Future<void> _showAddToCartDialog(ProductModel product) async {
    final quantityController = TextEditingController(text: '1');
    final priceController = TextEditingController(
      text: product.price.toStringAsFixed(0),
    );

    double quantity = 1;
    double stock = product.stock;
    double unitPrice = product.price;
    double buyingPrice = product.buyingPrice;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final total = quantity * unitPrice;

          return Dialog(
            child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
              width: 470,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(10), topRight: Radius.circular(10)),
                      color: AppColors.slate50,
                    ),
                    padding: EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Ajouter au panier',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Categorie
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    margin: const EdgeInsets.symmetric(
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      product.category,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.primary600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Nom du produit
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 2),

                  // Stock actuel
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      'Stock actuel: ${product.stock.toInt()}',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.slate600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Quantite
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Quantite',
                          style: TextStyle(
                            color: AppColors.slate500,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            // Bouton -
                            ShadButton.outline(
                              onPressed: () {
                                if (quantity > 1) {
                                  setDialogState(() {
                                    quantity--;
                                    quantityController.text = quantity.toInt().toString();
                                  });
                                }
                              },
                              child: const Icon(LucideIcons.minus, size: 16),
                            ),

                            // Input quantite
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: ShadInput(
                                  controller: quantityController,
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  onChanged: (value) {
                                    final parsed = double.tryParse(value);
                                    if (parsed != null && parsed > 0) {
                                      setDialogState(() {
                                        quantity = parsed;
                                      });
                                    }
                                  },
                                ),
                              ),
                            ),

                            // Bouton +
                            ShadButton(
                              onPressed: () {
                                setDialogState(() {
                                  quantity++;
                                  quantityController.text = quantity.toInt().toString();
                                });
                              },
                              backgroundColor: AppColors.primary500,
                              child: const Icon(
                                LucideIcons.plus,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Prix de vente unitaire
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Prix de vente (Unitaire)',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.slate500,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Input(
                          background: AppColors.slate50,
                          controller: priceController,
                          placeholder: '',
                          onChanged: (value) {
                            final parsed = double.tryParse(value);
                            if (parsed != null && parsed > 0) {
                              setDialogState(() {
                                unitPrice = parsed;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Info prix de gros
                  if (product.buyingPrice > 0) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: AppColors.primary50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.primary100,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.info,
                            size: 16,
                            color: AppColors.primary600,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primary600,
                                ),
                                children: [
                                  const TextSpan(
                                    text: 'Information Prix de Gros\n',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        'Le prix de gros conseille est de ${product.buyingPrice.toStringAsFixed(0)} FCFA.',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  ShadSeparator.horizontal(
                    margin: EdgeInsets.all(0),
                  ),
                  // Total ligne
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Ligne',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.slate400,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        Text(
                          '${total.toStringAsFixed(0)} F',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.slate800,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bouton confirmer

                  Container(
                    padding: EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: AppColors.slate50,
                    ),
                    width: double.infinity,
                    child: ShadButton(
                      onPressed: () {
                        if (unitPrice < buyingPrice ||
                            stock < double.parse(quantityController.text.toString())) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                backgroundColor: Colors.redAccent,
                                duration: Duration(seconds: 3),
                                content: Text('le prix ou stock est incorrects')),
                          );
                          Navigator.pop(context);
                        } else {
                          // Creer une copie du produit avec le prix modifie
                          final modifiedProduct = ProductModel()
                            ..id = product.id
                            ..reference = product.reference
                            ..name = product.name
                            ..price = unitPrice // ⭐ Prix modifie
                            ..stock = product.stock
                            ..category = product.category
                            ..minStockLevel = product.minStockLevel
                            ..buyingPrice = product.buyingPrice;

                          // Ajouter au panier
                          _addToCartWithQuantity(modifiedProduct, quantity);

                          Navigator.pop(context);
                        }
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            LucideIcons.shoppingCart,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            "Confirmer l'ajout",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

// ==========================================
// NOUVELLE MeTHODE POUR AJOUTER AVEC QUANTITe
// ==========================================

  void _addToCartWithQuantity(ProductModel product, double quantity) {
    setState(() {
      final existingIndex = _cart.indexWhere(
        (item) => item.product.id == product.id && item.product.price == product.price, // Même prix
      );

      if (existingIndex != -1) {
        // Existe dejà avec le même prix, ajouter la quantite
        _cart[existingIndex].quantity += quantity;
      } else {
        // Nouveau ou prix different
        debugPrint('reference : ');
        debugPrint(product.reference);
        _cart.add(CartItem(
          product: product,
          quantity: quantity,
        ));
      }
    });
  }

  void _updateQuantity(int index, double newQuantity) {
    setState(() {
      if (newQuantity <= 0) {
        _cart.removeAt(index);
      } else {
        _cart[index].quantity = newQuantity;
      }
    });
  }

  void _clearCart() {
    setState(() {
      _cart.clear();
    });
  }

  double get _subtotal => _cart.fold(0, (sum, item) => sum + item.total);

  double get _total => _subtotal;
  // ==========================================
// WORKFLOW CORRECT : Preview → Imprimer → Enregistrer BD
// ==========================================
  Future<void> _validateSale() async {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le panier est vide')),
      );
      return;
    }

    final cashProvider = context.read<CashRegisterProvider>();
    if (!cashProvider.isRegisterOpen) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez ouvrir la caisse')),
      );
      return;
    }

    setState(() => isload = true);

    final settingsProvider = context.read<SettingsProvider>();
    final bool askClientName = settingsProvider.showClientNameOnInvoice;
    final bool askOrangeMoney = settingsProvider.enableOrangeMoneyPayment;

    // Si aucun des deux parametres n'est actif, on vend directement
    if (!askClientName && !askOrangeMoney) {
      await _showInvoicePreviewDialog(clientName: 'Client Divers');
      setState(() => isload = false);
      return;
    }

    final result = await _showSaleDialog(
      askClientName: askClientName,
      askOrangeMoney: askOrangeMoney,
    );

    if (result == null) {
      setState(() => isload = false);
      return;
    }

    await _showInvoicePreviewDialog(
      clientName: result.clientName,
      omResult: result.isOrangeMoney ? result : null,
    );

    setState(() => isload = false);
  }

  /// Dialogue unifie : nom client + mode de paiement Orange Money
  Future<_SaleDialogResult?> _showSaleDialog({
    required bool askClientName,
    required bool askOrangeMoney,
  }) async {
    final clientNameController = TextEditingController();
    final omReferenceController = TextEditingController();
    final omPhoneController = TextEditingController();

    bool isOrangeMoney = false;
    bool isMixed = false; // paiement mixte : especes + OM
    double omAmount = _total;

    return await showDialog<_SaleDialogResult>(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final cashAmount =
              isMixed ? (_total - omAmount).clamp(0, _total) : (isOrangeMoney ? 0.0 : _total);
          final currentOmAmount = isOrangeMoney ? (isMixed ? omAmount : _total) : 0.0;

          return Dialog(
            child: Container(
              width: 480,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── En-tête ──────────────────────────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.slate50,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Row(
                      children: [
                        Icon(LucideIcons.shoppingBag, color: AppColors.primary600, size: 20),
                        const SizedBox(width: 10),
                        const Text(
                          'Finaliser la vente',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => Navigator.pop(context, null),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),

                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Nom du client ──────────────────────────────
                          if (askClientName) ...[
                            const Text(
                              'Nom du client',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.slate600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ShadInput(
                              controller: clientNameController,
                              placeholder: const Text('Client Divers'),
                              autofocus: true,
                            ),
                            const SizedBox(height: 20),
                          ],

                          // ── Mode de paiement OM ────────────────────────
                          if (askOrangeMoney) ...[
                            const Text(
                              'Mode de paiement',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.slate600,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Choix Especes / Orange Money / Mixte
                            Row(
                              children: [
                                _PaymentModeChip(
                                  label: 'Especes',
                                  icon: LucideIcons.banknote,
                                  selected: !isOrangeMoney,
                                  onTap: () => setDialogState(() {
                                    isOrangeMoney = false;
                                    isMixed = false;
                                  }),
                                ),
                                const SizedBox(width: 8),
                                _PaymentModeChip(
                                  label: 'Orange Money',
                                  icon: LucideIcons.smartphone,
                                  color: Colors.orange,
                                  selected: isOrangeMoney && !isMixed,
                                  onTap: () => setDialogState(() {
                                    isOrangeMoney = true;
                                    isMixed = false;
                                    omAmount = _total;
                                  }),
                                ),
                                const SizedBox(width: 8),
                                _PaymentModeChip(
                                  label: 'Mixte',
                                  icon: LucideIcons.arrowRightLeft,
                                  color: AppColors.primary600,
                                  selected: isMixed,
                                  onTap: () => setDialogState(() {
                                    isOrangeMoney = true;
                                    isMixed = true;
                                    omAmount = _total / 2;
                                  }),
                                ),
                              ],
                            ),

                            // ── Champs OM ──────────────────────────────────
                            if (isOrangeMoney) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.orange.shade200),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(LucideIcons.smartphone,
                                            size: 15, color: Colors.orange.shade700),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Informations Orange Money',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.orange.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),

                                    // Montant OM (si mixte)
                                    if (isMixed) ...[
                                      Text(
                                        'Montant Orange Money',
                                        style: TextStyle(fontSize: 12, color: AppColors.slate600),
                                      ),
                                      const SizedBox(height: 6),
                                      ShadInput(
                                        initialValue: omAmount.toStringAsFixed(0),
                                        keyboardType: TextInputType.number,
                                        placeholder: const Text('Montant OM'),
                                        onChanged: (v) {
                                          final parsed = double.tryParse(v);
                                          if (parsed != null) {
                                            setDialogState(() {
                                              omAmount = parsed.clamp(0, _total);
                                            });
                                          }
                                        },
                                      ),
                                      const SizedBox(height: 6),
                                      // Resume especes restantes
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('Especes',
                                              style: TextStyle(
                                                  fontSize: 12, color: AppColors.slate500)),
                                          Text(
                                            '${cashAmount.toStringAsFixed(0)} F',
                                            style: const TextStyle(
                                                fontSize: 12, fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                    ],

                                    // Telephone OM
                                    Text(
                                      'Numero Orange Money',
                                      style: TextStyle(fontSize: 12, color: AppColors.slate600),
                                    ),
                                    const SizedBox(height: 6),
                                    ShadInput(
                                      controller: omPhoneController,
                                      keyboardType: TextInputType.phone,
                                      placeholder: const Text('6X XXX XXX'),
                                    ),
                                    const SizedBox(height: 10),

                                    // Reference OM
                                    Text(
                                      'Reference transaction (optionnel)',
                                      style: TextStyle(fontSize: 12, color: AppColors.slate600),
                                    ),
                                    const SizedBox(height: 6),
                                    ShadInput(
                                      controller: omReferenceController,
                                      placeholder: const Text('Ex: OM2025XXXX'),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],

                          // ── Resume total ───────────────────────────────
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.slate100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total', style: TextStyle(fontWeight: FontWeight.w600)),
                                Text(
                                  '${_total.toStringAsFixed(0)} F',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Pied de page ─────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.slate50,
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: ShadButton.outline(
                            onPressed: () => Navigator.pop(context, null),
                            child: const Text('Annuler'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ShadButton(
                            backgroundColor: AppColors.primary500,
                            onPressed: () {
                              final name = askClientName
                                  ? (clientNameController.text.trim().isEmpty
                                      ? 'Client Divers'
                                      : StringSanitizer.sanitize(clientNameController.text.trim())!)
                                  : 'Client Divers';

                              Navigator.pop(
                                context,
                                _SaleDialogResult(
                                  clientName: name,
                                  isOrangeMoney: isOrangeMoney,
                                  omReference:
                                      StringSanitizer.sanitize(omReferenceController.text.trim())!,
                                  omPhoneNumber:
                                      StringSanitizer.sanitize(omPhoneController.text.trim())!,
                                  cashAmount: (isOrangeMoney ? cashAmount : _total).toDouble(),
                                  omAmount: currentOmAmount,
                                ),
                              );
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(LucideIcons.printer, size: 16, color: Colors.white),
                                const SizedBox(width: 8),
                                const Text('Valider', style: TextStyle(color: Colors.white)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Dialog de selection du partenaire avant vente à credit
  Future<void> _showPartnerSelectionDialog() async {
    // Charger les partenaires
    await context.read<PartnerProvider>().loadPartners();

    final partnerProvider = context.read<PartnerProvider>();
    PartnerModel? selectedPartner;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Row(
              children: [
                Icon(LucideIcons.handshake, color: AppColors.orange500),
                const SizedBox(width: 12),
                const Text('Vente à credit'),
              ],
            ),
            content: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selectionnez le partenaire :',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate700,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Select Partenaire
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.slate200),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Consumer<PartnerProvider>(
                      builder: (context, provider, _) {
                        if (provider.isLoading) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        if (provider.partners.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              'Aucun partenaire disponible',
                              style: TextStyle(color: AppColors.slate500),
                            ),
                          );
                        }

                        return ShadSelect<PartnerModel>(
                          placeholder: const Text('Selectionner un partenaire'),
                          options: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              child: Text(
                                'Partenaires',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.slate700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            ...provider.partners.map((partner) {
                              return ShadOption(
                                value: partner,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      partner.nom,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      partner.telephone,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.slate500,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                          selectedOptionBuilder: (context, partner) => Text(partner.nom),
                          onChanged: (partner) {
                            setDialogState(() {
                              selectedPartner = partner;
                            });
                          },
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Infos partenaire selectionne
                  if (selectedPartner != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.primary100),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(LucideIcons.info, size: 16, color: AppColors.blue600),
                              const SizedBox(width: 8),
                              Text(
                                'Informations partenaire',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: AppColors.blue600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _InfoRowPartner(
                              'Solde actuel', '${selectedPartner!.solde.toStringAsFixed(0)} FCFA'),
                          _InfoRowPartner('Adresse', selectedPartner!.adresse),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Recapitulatif panier
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.slate50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recapitulatif',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: AppColors.slate700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _InfoRowPartner('Articles', '${_cart.length}'),
                        _InfoRowPartner(
                          'Montant total',
                          '${_total.toStringAsFixed(0)} FCFA',
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              ShadButton.outline(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              ShadButton(
                onPressed: selectedPartner == null ? null : () => Navigator.pop(context, true),
                backgroundColor: AppColors.orange500,
                child: const Text('Confirmer'),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed != true || selectedPartner == null) return;

    // Proceder à la vente à credit avec le partenaire selectionne
    await _processCreditSale(selectedPartner!);
  }

  /// Dialog de selection du partenaire avant vente à credit
  Future<void> _showPartnerSelectionDialogVente() async {
    // Charger les partenaires
    await context.read<PartnerProvider>().loadPartners();

    final partnerProvider = context.read<PartnerProvider>();
    PartnerModel? selectedPartner;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Row(
              children: [
                Icon(LucideIcons.handshake, color: AppColors.orange500),
                const SizedBox(width: 12),
                const Text('Vente'),
              ],
            ),
            content: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selectionnez le partenaire :',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate700,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Select Partenaire
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.slate200),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Consumer<PartnerProvider>(
                      builder: (context, provider, _) {
                        if (provider.isLoading) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        if (provider.partners.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              'Aucun partenaire disponible',
                              style: TextStyle(color: AppColors.slate500),
                            ),
                          );
                        }

                        return ShadSelect<PartnerModel>(
                          placeholder: const Text('Selectionner un partenaire'),
                          options: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              child: Text(
                                'Partenaires',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.slate700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            ...provider.partners.map((partner) {
                              return ShadOption(
                                value: partner,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      partner.nom,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      partner.telephone,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.slate500,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                          selectedOptionBuilder: (context, partner) => Text(partner.nom),
                          onChanged: (partner) {
                            setDialogState(() {
                              selectedPartner = partner;
                            });
                          },
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Infos partenaire selectionne
                  if (selectedPartner != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.primary100),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(LucideIcons.info, size: 16, color: AppColors.blue600),
                              const SizedBox(width: 8),
                              Text(
                                'Informations partenaire',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: AppColors.blue600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _InfoRowPartner(
                              'Solde actuel', '${selectedPartner!.solde.toStringAsFixed(0)} FCFA'),
                          _InfoRowPartner('Adresse', selectedPartner!.adresse),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Recapitulatif panier
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.slate50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recapitulatif',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: AppColors.slate700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _InfoRowPartner('Articles', '${_cart.length}'),
                        _InfoRowPartner(
                          'Montant total',
                          '${_total.toStringAsFixed(0)} FCFA',
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              ShadButton.outline(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              ShadButton(
                onPressed: selectedPartner == null ? null : () => Navigator.pop(context, true),
                backgroundColor: AppColors.orange500,
                child: const Text('Confirmer'),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed != true || selectedPartner == null) return;

    // Proceder à la vente à credit avec le partenaire selectionne
    await _processVenteSale(selectedPartner!);
  }

  /// Traiter la vente à credit avec le partenaire selectionne
  Future<void> _processVenteSale(PartnerModel partner) async {
    try {
      setState(() => isload = true);

      // 1. Recuperer l'utilisateur connecte
      final user = context.read<AuthProvider>().currentUser;
      if (user == null) {
        throw Exception('Utilisateur non connecte');
      }

      // 2. Creer les items pour le provider
      final salesProvider = context.read<PartnerCreditSaleProvider>();

      // Vider le panier du provider et ajouter les items du panier POS
      salesProvider.clearCart();

      for (var cartItem in _cart) {
        salesProvider.addToCart(
          cartItem.product,
          cartItem.quantity,
          cartItem.product.price,
        );
      }

      // 3. Creer la vente à credit
      final PartnerCreditSaleModel? sale = await salesProvider.createCreditSale(
        partnerId: partner.id,
        partnerName: partner.nom,
        userId: user.id,
        userName: user.name,
      );

      final paymentProvider = context.read<PartnerPaymentProvider>();

      if (sale == null) {
        throw Exception(salesProvider.errorMessage ?? 'Erreur lors de l\'enregistrement');
      } else {
        final payment = await paymentProvider.createPayment(
          partnerId: partner.id,
          partnerName: partner.nom,
          montant: sale.montantTotal,
          modePaiement: PaymentMode.especes,
          reference: 'Vente-${sale.id}',
          userName: user.name,
          userId: user.id,
        );
      }

      // 4. Recuperer les items de la vente
      final saleItems = await salesProvider.getSaleItems(sale.id);

      // 5. Ajuster les stocks
      for (var item in saleItems) {
        await context.read<ProductProvider>().adjustStock(
              item.productId,
              -item.quantite,
            );
      }

      // 6. Recharger les donnees
      await context.read<PartnerProvider>().loadPartners();

      // 7. Vider le panier POS
      _clearCart();

      // 8. Afficher le dialog d'impression
      if (mounted) {
        try {
          final company = context.read<CompanyProvider>().company;
          // todo : faire un service d'impression pour les ventes normales et les ventes à credit
          final networkService = context.read<NetworkService>();
          await PartnerCreditSalePrintService.saveAndOpenInvoice(
            sale: sale,
            items: saleItems,
            partner: partner,
            company: company,
            vendorName: user.name,
            isVente: true,
            networkService: networkService,
          );

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Facture prête pour l\'impression'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Erreur d\'impression: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }

      // 9. Message de succes
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Vente à credit enregistree pour ${partner.nom}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Erreur vente à credit: $e');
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
        setState(() => isload = false);
      }
    }
  }

  /// Traiter la vente à credit avec le partenaire selectionne
  Future<void> _processCreditSale(PartnerModel partner) async {
    try {
      setState(() => isload = true);

      // 1. Recuperer l'utilisateur connecte
      final user = context.read<AuthProvider>().currentUser;
      if (user == null) {
        throw Exception('Utilisateur non connecte');
      }

      // 2. Creer les items pour le provider
      final salesProvider = context.read<PartnerCreditSaleProvider>();

      // Vider le panier du provider et ajouter les items du panier POS
      salesProvider.clearCart();

      for (var cartItem in _cart) {
        salesProvider.addToCart(
          cartItem.product,
          cartItem.quantity,
          cartItem.product.price,
        );
      }

      // 3. Creer la vente à credit
      final sale = await salesProvider.createCreditSale(
        partnerId: partner.id,
        partnerName: partner.nom,
        userId: user.id,
        userName: user.name,
      );

      if (sale == null) {
        throw Exception(salesProvider.errorMessage ?? 'Erreur lors de l\'enregistrement');
      }

      // 4. Recuperer les items de la vente
      final saleItems = await salesProvider.getSaleItems(sale.id);

      // 5. Ajuster les stocks
      for (var item in saleItems) {
        await context.read<ProductProvider>().adjustStock(
              item.productId,
              -item.quantite,
            );
      }

      // 6. Recharger les donnees
      await context.read<PartnerProvider>().loadPartners();

      // 7. Vider le panier POS
      _clearCart();

      // 8. Afficher le dialog d'impression
      if (mounted) {
        try {
          final company = context.read<CompanyProvider>().company;
          final networkService = context.read<NetworkService>();
          await PartnerCreditSalePrintService.saveAndOpenInvoice(
            sale: sale,
            items: saleItems,
            partner: partner,
            company: company,
            vendorName: user.name,
            networkService: networkService,
          );

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Facture prête pour l\'impression'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Erreur d\'impression: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Vente à credit enregistree pour ${partner.nom}'),
            backgroundColor: Colors.green,
          ),
        );

        // ⭐ AJOUT : Recharger les donnees du partenaire si on est sur la page partenaires
        final partnerProvider = context.read<PartnerProvider>();
        if (partnerProvider.selectedPartner?.id == partner.id) {
          await partnerProvider.loadPartners();
          final updatedPartner = partnerProvider.partners.firstWhere(
            (p) => p.id == partner.id,
            orElse: () => partner,
          );
          partnerProvider.selectPartner(updatedPartner);

          // Recharger les ventes
          await context.read<PartnerCreditSaleProvider>().loadPartnerSales(partner.id);
        }
      }
    } catch (e) {
      debugPrint('❌ Erreur vente à credit: $e');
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
        setState(() => isload = false);
      }
    }
  }

  /// Dialog de selection du partenaire pour versement
  Future<void> _showPartnerPaymentDialog() async {
    // Charger les partenaires
    await context.read<PartnerProvider>().loadPartners();

    final partnerProvider = context.read<PartnerProvider>();
    PartnerModel? selectedPartner;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return ShadDialog(
            title: Row(
              children: [
                Icon(LucideIcons.wallet, color: AppColors.green500),
                const SizedBox(width: 12),
                const Text('Enregistrer un versement'),
              ],
            ),
            actions: [
              ShadButton.outline(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              ShadButton(
                onPressed: selectedPartner == null ? null : () => Navigator.pop(context, true),
                backgroundColor: AppColors.green500,
                child: const Text('Continuer'),
              ),
            ],
            child: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selectionnez le partenaire :',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate700,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Select Partenaire
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.slate200),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Consumer<PartnerProvider>(
                      builder: (context, provider, _) {
                        if (provider.isLoading) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        if (provider.partners.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              'Aucun partenaire disponible',
                              style: TextStyle(color: AppColors.slate500),
                            ),
                          );
                        }

                        return ShadSelect<PartnerModel>(
                          placeholder: const Text('Selectionner un partenaire'),
                          options: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              child: Text(
                                'Partenaires',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.slate700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            ...provider.partners.map((partner) {
                              final solde = partner.solde;
                              final isDette = solde > 0;

                              return ShadOption(
                                value: partner,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            partner.nom,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      partner.telephone,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.slate500,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                          selectedOptionBuilder: (context, partner) => Text(partner.nom),
                          onChanged: (partner) {
                            setDialogState(() {
                              selectedPartner = partner;
                            });
                          },
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Infos partenaire selectionne
                  if (selectedPartner != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: selectedPartner!.solde > 0 ? Colors.red[50] : Colors.green[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: selectedPartner!.solde > 0 ? Colors.red[200]! : Colors.green[200]!,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                LucideIcons.info,
                                size: 16,
                                color: selectedPartner!.solde > 0
                                    ? Colors.red[700]
                                    : Colors.green[700],
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Informations partenaire',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: selectedPartner!.solde > 0
                                      ? Colors.red[700]
                                      : Colors.green[700],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _InfoRowPartner('Adresse', selectedPartner!.adresse),
                          _InfoRowPartner('Telephone', selectedPartner!.telephone),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );

    if (confirmed != true || selectedPartner == null) return;

    // Afficher le formulaire de versement
    await _showPaymentFormDialog(selectedPartner!);
  }

  /// Formulaire de saisie du versement
  Future<void> _showPaymentFormDialog(PartnerModel partner) async {
    final montantController = TextEditingController();
    final referenceController = TextEditingController();
    PaymentMode modePaiement = PaymentMode.especes;
    final modes = ['Especes', 'Cheque', 'Virement', 'Mobile Money'];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Row(
              children: [
                Icon(LucideIcons.banknote, color: AppColors.green500),
                const SizedBox(width: 12),
                const Text('Saisir le versement'),
              ],
            ),
            content: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info partenaire
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.slate50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            partner.nom,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          _InfoRowPartner(
                            partner.solde > 0 ? 'Dette' : 'Credit',
                            '${partner.solde.abs().toStringAsFixed(0)} FCFA',
                            isBold: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Montant
                    Text(
                      'Montant *',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: montantController,
                      keyboardType: TextInputType.number,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: 'Entrer le montant',
                        suffixText: 'FCFA',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: AppColors.slate50,
                      ),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Mode de paiement
                    Text(
                      'Mode de paiement *',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.slate200),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ShadSelect<String>(
                        placeholder: const Text('Selectionner'),
                        initialValue: modePaiement.toString(),
                        options: modes.map((mode) {
                          IconData icon;
                          switch (mode) {
                            case 'Especes':
                              icon = LucideIcons.banknote;
                              break;
                            case 'Mobile Money':
                              icon = LucideIcons.smartphone;
                              break;
                            case 'Virement':
                              icon = LucideIcons.arrowRightLeft;
                              break;
                            case 'Cheque':
                              icon = LucideIcons.fileText;
                              break;
                            default:
                              icon = LucideIcons.wallet;
                          }

                          return ShadOption(
                            value: mode,
                            child: Row(
                              children: [
                                Icon(icon, size: 16, color: AppColors.slate600),
                                const SizedBox(width: 8),
                                Text(mode),
                              ],
                            ),
                          );
                        }).toList(),
                        selectedOptionBuilder: (context, value) => Row(
                          children: [
                            Icon(
                              value == 'Especes'
                                  ? LucideIcons.banknote
                                  : value == 'Mobile Money'
                                      ? LucideIcons.smartphone
                                      : value == 'Virement'
                                          ? LucideIcons.arrowRightLeft
                                          : LucideIcons.fileText,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(value),
                          ],
                        ),
                        onChanged: (value) {
                          setDialogState(() {
                            switch (value) {
                              case 'Especes':
                                modePaiement = PaymentMode.especes;

                                break;
                              case 'Mobile Money':
                                modePaiement = PaymentMode.mobileMoney;

                                break;
                              case 'Virement':
                                modePaiement = PaymentMode.virement;

                                break;
                              case 'Cheque':
                                modePaiement = PaymentMode.cheque;

                                break;
                              default:
                                modePaiement = PaymentMode.especes;
                            }
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Reference (optionnelle)
                    Text(
                      'Reference (optionnel)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: referenceController,
                      decoration: InputDecoration(
                        hintText: 'N° transaction, cheque...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: AppColors.slate50,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Info
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.primary500),
                      ),
                      child: Row(
                        children: [
                          Icon(LucideIcons.info, size: 16, color: AppColors.blue600),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              partner.solde > 0
                                  ? 'Ce versement reduira la dette du partenaire.'
                                  : 'Ce versement augmentera le credit du partenaire.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.blue600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              ShadButton.outline(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              ShadButton(
                onPressed: () {
                  if (montantController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Veuillez saisir un montant'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  Navigator.pop(context, true);
                },
                backgroundColor: AppColors.green500,
                child: const Text('Enregistrer'),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed != true) return;

    // Traiter le versement
    await _processPayment(
      partner: partner,
      montant: double.tryParse(montantController.text) ?? 0,
      modePaiement: modePaiement,
      reference: referenceController.text.isEmpty
          ? null
          : StringSanitizer.sanitize(referenceController.text),
    );
  }

  Future<void> _processPayment({
    required PartnerModel partner,
    required double montant,
    required PaymentMode modePaiement,
    String? reference,
  }) async {
    try {
      setState(() => isload = true);

      // 1. Recuperer l'utilisateur connecte
      final user = context.read<AuthProvider>().currentUser;
      if (user == null) {
        throw Exception('Utilisateur non connecte');
      }

      // 2. Creer le versement
      final paymentProvider = context.read<PartnerPaymentProvider>();

      final payment = await paymentProvider.createPayment(
        partnerId: partner.id,
        partnerName: partner.nom,
        montant: montant,
        modePaiement: modePaiement,
        reference: reference,
        userName: user.name,
        userId: user.id,
      );

      if (payment == null) {
        throw Exception(paymentProvider.errorMessage ?? 'Erreur lors de l\'enregistrement');
      }

      // 3. Recharger les donnees
      await context.read<PartnerProvider>().loadPartners();

      // 4. Recuperer le partenaire mis à jour
      final updatedPartner = await context.read<PartnerProvider>().getPartnerById(partner.id);

      // 5. Afficher le dialog d'impression
      if (mounted && updatedPartner != null) {
        await _showPaymentPrintDialog(payment, updatedPartner, montant);
      }

      // 6. Message de succes
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Versement de ${montant.toStringAsFixed(0)} FCFA enregistre'),
            backgroundColor: Colors.green,
          ),
        );

        // ⭐ AJOUT : Recharger les donnees du partenaire si on est sur la page partenaires
        final partnerProvider = context.read<PartnerProvider>();
        if (partnerProvider.selectedPartner?.id == partner.id) {
          await partnerProvider.loadPartners();
          final updatedPartner = partnerProvider.partners.firstWhere(
            (p) => p.id == partner.id,
            orElse: () => partner,
          );
          partnerProvider.selectPartner(updatedPartner);

          // Recharger les paiements
          await context.read<PartnerPaymentProvider>().loadPartnerPayments(partner.id);
        }
      }
    } catch (e) {
      debugPrint('❌ Erreur versement: $e');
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
        setState(() => isload = false);
      }
    }
  }

  /// Dialog d'impression pour versement
  Future<void> _showPaymentPrintDialog(
    PartnerPaymentModel payment,
    PartnerModel partner,
    double montant,
  ) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Versement enregistre'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              color: AppColors.green500,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              'Reçu N° ${payment.numeroRecu}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text('Partenaire: ${partner.nom}'),
            Text('Montant: ${montant.toStringAsFixed(0)} FCFA'),
            const SizedBox(height: 8),
            const Text('Voulez-vous imprimer le reçu ?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Plus tard'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              // 1. Sauvegarder le context AVANT de fermer le dialog
              final navigator = Navigator.of(context);
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final partnerProvider = context.read<PartnerProvider>();
              final company = context.read<CompanyProvider>().company;

              // 2. Selectionner le partenaire
              partnerProvider.selectPartner(partner);

              // 3. Fermer le dialog
              navigator.pop();

              // 4. Essayer d'imprimer
              try {
                final networkService = context.read<NetworkService>();

                await PartnerPaymentPrintService.saveAndOpenReceipt(
                  payment: payment,
                  partner: partner,
                  company: company,
                  networkService: networkService,
                );

                // Utiliser la reference sauvegardee
                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Text('Reçu prêt pour l\'impression'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                // Utiliser la reference sauvegardee
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text('Erreur d\'impression: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            icon: const Icon(Icons.print),
            label: const Text('Imprimer'),
          ),
        ],
      ),
    );
  }

  /// Widget helper pour afficher une ligne d'information
  Widget _InfoRowPartner(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.slate600,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: AppColors.slate700,
            ),
          ),
        ],
      ),
    );
  }

// ==========================================
// DIALOGUE DE PReVISUALISATION (AVANT ENREGISTREMENT)
// ==========================================
  Future<void> _showInvoicePreviewDialog({
    String? clientName,
    _SaleDialogResult? omResult,
  }) async {
    // Par — dans _showInvoicePreviewDialog :
    final deviceId = await SyncTrackingService().getDeviceId();
    final shortDevice = deviceId.substring(deviceId.length - 4); // 4 derniers chars
    final tempInvoice = InvoiceModel()
      ..invoiceNumber = 'FAC-$shortDevice-${DateTime.now().millisecondsSinceEpoch}'
      ..total = _total
      ..createdAt = DateTime.now()
      ..isCancelled = false
      ..client = clientName ?? 'Client Divers'
      ..vendeur = context.read<AuthProvider>().currentUser?.name;

    final List<InvoiceItemModel> tempItems = _cart.map((cartItem) {
      return InvoiceItemModel()
        ..productId = cartItem.product.id
        ..reference = cartItem.product.reference ?? ''
        ..productName = cartItem.product.name
        ..quantity = cartItem.quantity
        ..price = cartItem.product.price
        ..total = cartItem.total;
    }).toList();

    // Si paiement OM, enregistrer dans OrangeMoneyProvider avant d'imprimer
    if (omResult != null && omResult.isOrangeMoney) {
      final omInvoice = OrangeMoneyInvoiceModel()
        ..invoiceNumber = tempInvoice.invoiceNumber
        ..totalAmount = _total
        ..cashAmount = omResult.cashAmount
        ..orangeMoneyAmount = omResult.omAmount
        ..paymentType = omResult.cashAmount > 0 ? PaymentType.mixed : PaymentType.orangeMoney
        ..omReference = omResult.omReference
        ..omPhoneNumber = omResult.omPhoneNumber
        ..clientName = omResult.clientName
        ..createdAt = DateTime.now()
        ..isCancelled = false;

      await context.read<OrangeMoneyProvider>().createInvoice(omInvoice);
    }

    await _saveInvoiceAnddebugPrint(
      tempInvoice,
      tempItems,
      clientName: clientName ?? 'Client Divers',
    );
  }

// ==========================================
// ENREGISTRER EN BD ET IMPRIMER
// ==========================================
  Future<void> _saveInvoiceAnddebugPrint(
    InvoiceModel tempInvoice,
    List<InvoiceItemModel> tempItems, {
    required String clientName,
  }) async {
    try {
      // 1. ENREGISTRER LA FACTURE
      final invoiceId = await context.read<InvoiceProvider>().createInvoice(tempInvoice);

      // 2. ENREGISTRER TOUS LES ITEMS — collecter les erreurs sans s'arrêter
      final List<InvoiceItemModel> savedItems = [];
      final List<String> failedItems = [];

      for (var tempItem in tempItems) {
        try {
          final invoiceItem = InvoiceItemModel()
            ..invoiceId = invoiceId
            ..reference = tempItem.reference ?? ''
            ..productId = tempItem.productId
            ..productName = tempItem.productName
            ..quantity = tempItem.quantity
            ..price = tempItem.price
            ..total = tempItem.total;

          await context.read<InvoiceItemProvider>().addItem(invoiceItem);
          savedItems.add(invoiceItem);

          await context.read<ProductProvider>().adjustStock(
                tempItem.productId,
                -tempItem.quantity,
              );
        } catch (e) {
          // ⚠️ On note l'échec mais on continue les autres items
          debugPrint('❌ Échec item ${tempItem.productName}: $e');
          failedItems.add(tempItem.productName);
        }
      }

      // 3. BLOQUER L'IMPRESSION si des items n'ont pas été sauvegardés
      if (failedItems.isNotEmpty) {
        throw Exception(
          '${failedItems.length} article(s) non enregistré(s) : ${failedItems.join(', ')}.\n'
          'La vente a été annulée. Veuillez réessayer.',
        );
      }

      // 4. TOUT EST OK → mettre à jour les totaux
      await context.read<InvoiceProvider>().calculateTotalSalesToday();

      // 5. IMPRIMER seulement si savedItems est complet
      final company = context.read<CompanyProvider>().company;
      final networkService = context.read<NetworkService>();

      await InvoicePrintService.saveAndOpenInvoice(
        vendorName: context.read<AuthProvider>().currentUser?.name,
        invoice: tempInvoice,
        company: company,
        items: savedItems,
        clientName: clientName,
        networkService: networkService,
      );

      // 6. VIDER LE PANIER seulement après succès complet
      _clearCart();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Vente enregistrée pour $clientName'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Erreur lors de l\'enregistrement: $e');
      // ❌ PAS de _clearCart() ici — le panier reste intact pour réessayer
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _showProformaDialog() async {
    final clientNameController = TextEditingController();
    final clientPhoneController = TextEditingController();
    final clientAddressController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        child: Container(
          width: 460,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Row(
                  children: [
                    Icon(LucideIcons.fileText, color: AppColors.primary600, size: 20),
                    const SizedBox(width: 10),
                    const Text('Creer une Proforma',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => Navigator.pop(context, false),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),

              // Champs
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Nom du client *',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.slate600)),
                    const SizedBox(height: 8),
                    ShadInput(
                      controller: clientNameController,
                      placeholder: const Text('Nom complet'),
                      autofocus: true,
                    ),
                    const SizedBox(height: 16),
                    const Text('Telephone',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.slate600)),
                    const SizedBox(height: 8),
                    ShadInput(
                      controller: clientPhoneController,
                      keyboardType: TextInputType.phone,
                      placeholder: const Text('6X XXX XXX (optionnel)'),
                    ),
                    const SizedBox(height: 16),
                    const Text('Adresse',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.slate600)),
                    const SizedBox(height: 8),
                    ShadInput(
                      controller: clientAddressController,
                      placeholder: const Text('Adresse (optionnel)'),
                    ),
                    const SizedBox(height: 20),
                    // Resume panier
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.slate100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${_cart.length} article(s)',
                              style: const TextStyle(color: AppColors.slate600)),
                          Text('${_total.toStringAsFixed(0)} F',
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Footer
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ShadButton.outline(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Annuler'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ShadButton(
                        backgroundColor: AppColors.primary500,
                        onPressed: () {
                          if (clientNameController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Le nom du client est requis')),
                            );
                            return;
                          }
                          Navigator.pop(context, true);
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.printer, size: 16, color: Colors.white),
                            SizedBox(width: 8),
                            Text('Generer', style: TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true) return;

    await _generateProforma(
      clientName: StringSanitizer.sanitize(clientNameController.text.trim())!,
      clientPhone: clientPhoneController.text.trim().isEmpty
          ? null
          : StringSanitizer.sanitize(clientPhoneController.text.trim())!,
      clientAddress: clientAddressController.text.trim().isEmpty
          ? null
          : StringSanitizer.sanitize(clientAddressController.text.trim())!,
    );
    _clearCart();
  }

  Future<void> _generateProforma({
    required String clientName,
    String? clientPhone,
    String? clientAddress,
  }) async {
    try {
      setState(() => isload = true);

      final items = _cart
          .map((c) => ProformaItemModel()
            ..productName = c.product.name
            ..reference = c.product.reference
            ..quantity = c.quantity
            ..unitPrice = c.product.price
            ..total = c.total)
          .toList();

      final proforma = await context.read<ProformaProvider>().createProforma(
            clientName: clientName,
            clientPhone: clientPhone,
            clientAddress: clientAddress,
            total: _total,
            items: items,
          );

      if (proforma == null) throw Exception('Erreur creation proforma');

      final savedItems = await context.read<ProformaProvider>().getItems(proforma.id);
      final company = context.read<CompanyProvider>().company;
      final settings = context.read<ProformaSettingsProvider>().settings;
      final vendorName = context.read<AuthProvider>().currentUser?.name;

      await ProformaPrintService.saveAnddebugPrint(
        proforma: proforma,
        items: savedItems,
        company: company,
        settings: settings,
        vendorName: vendorName,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Proforma ${proforma.proformaNumber} generee'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => isload = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, child) {
          final allProducts = productProvider.products;
          final filteredProducts = _filterProducts(allProducts);

          // Obtenir les categories uniques
          final categories = ['All', ...allProducts.map((p) => p.category).toSet()];

          return Row(
            children: [
              // ========== SECTION GAUCHE: PRODUITS ==========
              Expanded(
                flex: 7,
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    children: [
                      // Barre de recherche

                      Container(
                        padding: EdgeInsets.all(10),
                        child: Column(
                          children: [
                            Input(
                              controller: _searchController,
                              onChanged: (value) {
                                setState(() {
                                  _searchQuery = value;
                                });
                              },
                              icon: LucideIcons.search,
                              placeholder: "Rechercher...",
                              background: AppColors.secondary,
                            ),
                            const SizedBox(height: 20),
                            // Filtres categories
                            SizedBox(
                              height: 30,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: categories.length,
                                itemBuilder: (context, index) {
                                  final category = categories[index];
                                  final isSelected = _selectedCategory == category;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ShadButton(
                                      shadows: [
                                        isSelected
                                            ? BoxShadow(
                                                color: AppColors.backgroundCard,
                                                blurRadius: 0.2,
                                                spreadRadius: 1,
                                                offset: Offset(0, 1))
                                            : BoxShadow(
                                                color: Colors.transparent,
                                                blurRadius: 0.2,
                                                spreadRadius: 1,
                                                offset: Offset(0, 1))
                                      ],
                                      onPressed: () {
                                        setState(() => _selectedCategory = category);
                                      },
                                      backgroundColor: isSelected
                                          ? AppColors.backgroundCard
                                          : AppColors.slate100,
                                      hoverBackgroundColor: isSelected
                                          ? AppColors.backgroundCard
                                          : AppColors.slate100,
                                      child: Text(
                                        category,
                                        style: TextStyle(
                                          color: isSelected ? Colors.white : AppColors.slate700,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Grille de produits
                      Expanded(
                        child: filteredProducts.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(LucideIcons.package, size: 64, color: AppColors.slate400),
                                    const SizedBox(height: 16),
                                    const Text('Aucun produit trouve'),
                                  ],
                                ),
                              )
                            : Center(
                                child: SizedBox(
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
                                        'Stock',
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
                                  ],
                                  onRowTap: (row) => _addToCart(filteredProducts[row]),
                                  columnSpanExtent: (index) {
                                    if (index == 0) return const FractionalSpanExtent(1 / 6);
                                    if (index == 1) return const FractionalSpanExtent(1 / 2);
                                    if (index == 2) return const FractionalSpanExtent(1 / 6);
                                    if (index == 3) return const FractionalSpanExtent(1 / 6);

                                    return null;
                                  },
                                  children: filteredProducts.map((product) {
                                    return [
                                      // Reference du produit
                                      ShadTableCell(
                                        child: Text(product.reference ?? ''),
                                      ),
                                      // Nom du produit
                                      ShadTableCell(
                                        child: InkWell(
                                            onTap: () => _addToCart(product),
                                            child: SizedBox(
                                                width: double.infinity,
                                                height: double.infinity,
                                                child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                    children: [
                                                      Text(
                                                        product.name,
                                                        style:
                                                            TextStyle(overflow: TextOverflow.clip),
                                                        textAlign: TextAlign.justify,
                                                      ),
                                                    ]))),
                                      ),
                                      ShadTableCell(
                                        child: InkWell(
                                            onTap: () => _addToCart(product),
                                            child: SizedBox(
                                                width: double.infinity,
                                                height: double.infinity,
                                                child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                    children: [
                                                      Text(
                                                        product.stock.toString(),
                                                        style: TextStyle(color: AppColors.slate500),
                                                        textAlign: TextAlign.justify,
                                                      ),
                                                    ]))),
                                      ),
                                      ShadTableCell(
                                        child: InkWell(
                                            onTap: () => _addToCart(product),
                                            child: SizedBox(
                                                width: double.infinity,
                                                height: double.infinity,
                                                child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                    children: [
                                                      Text(
                                                        '${product.price.toStringAsFixed(0)} F',
                                                        style: const TextStyle(
                                                            fontWeight: FontWeight.w200),
                                                        textAlign: TextAlign.justify,
                                                      ),
                                                    ]))),
                                      ),
                                    ];
                                  }).toList(),
                                ),
                              )),
                      ),
                    ],
                  ),
                ),
              ),

              // ========== SECTION DROITE: PANIER ==========
              Container(
                width: 400,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.slate200,
                        offset: Offset(0, -4),
                        spreadRadius: 1,
                        blurRadius: 3)
                  ],
                  color: AppColors.backgroundColor,
                ),
                child: Column(
                  children: [
                    // Header panier
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(10),
                          topRight: Radius.circular(10),
                        ),
                        border: Border(bottom: BorderSide(color: AppColors.slate200)),
                      ),
                      child: Row(
                        children: [
                          Icon(LucideIcons.shoppingCart, color: AppColors.primary600),
                          const SizedBox(width: 12),
                          Text(
                            'Panier Actuel',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.slate700,
                            ),
                          ),
                          const Spacer(),
                          if (_cart.isNotEmpty)
                            TextButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => ShadDialog(
                                    title: const Text('Vider le panier'),
                                    description: const Text('Voulez-vous vider le panier ?'),
                                    actions: [
                                      ShadButton.outline(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Annuler'),
                                      ),
                                      ShadButton(
                                        onPressed: () {
                                          _clearCart();
                                          Navigator.pop(context);
                                        },
                                        backgroundColor: Colors.red,
                                        child: const Text('Vider'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    LucideIcons.trash2,
                                    color: Colors.red.shade300,
                                    size: 12,
                                  ),
                                  SizedBox(
                                    width: 3,
                                  ),
                                  Text(
                                    'Vider',
                                    style: TextStyle(
                                        color: Colors.red.shade300,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w300),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    // ⭐ COMMANDES EN ATTENTE
                    _buildPendingOrdersDropdown(),
                    // Liste du panier
                    Expanded(
                      child: _cart.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(LucideIcons.shoppingCart,
                                      size: 64, color: AppColors.slate300),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Votre panier est vide',
                                    style: TextStyle(color: AppColors.slate500),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _cart.length,
                              itemBuilder: (context, index) {
                                final cartItem = _cart[index];
                                return _CartItemWidget(
                                  cartItem: cartItem,
                                  onQuantityChanged: (newQty) => _updateQuantity(index, newQty),
                                  onRemove: () => _updateQuantity(index, 0),
                                );
                              },
                            ),
                    ),

                    // Totaux et validation
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.slate50,
                        border: Border(top: BorderSide(color: AppColors.slate200)),
                      ),
                      child: Column(
                        children: [
                          _TotalRow(
                            label: 'Total ',
                            value: _total,
                            isTotal: true,
                          ),
                          const SizedBox(height: 10),
                          Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  ShadButton.outline(
                                    onPressed: _cart.isEmpty || isload
                                        ? null
                                        : _showPartnerSelectionDialogVente,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(LucideIcons.import,
                                            size: 12, color: AppColors.orange500),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'Partenaire',
                                          style: TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ShadButton.outline(
                                    onPressed: _cart.isEmpty ? null : _putCartOnHold,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(LucideIcons.clock,
                                            size: 12, color: AppColors.orange500),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'Mettre en attente',
                                          style: TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Dans la Row des boutons du panier, apres "Mettre en attente"
                                  ShadButton.outline(
                                    onPressed: _cart.isEmpty ? null : _showProformaDialog,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(LucideIcons.fileText,
                                            size: 12, color: AppColors.primary600),
                                        const SizedBox(width: 8),
                                        const Text('Proforma', style: TextStyle(fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  ShadButton(
                                    onPressed: _cart.isEmpty || isload ? null : _validateSale,
                                    hoverBackgroundColor: AppColors.backgroundCard,
                                    backgroundColor: AppColors.backgroundCard,
                                    size: ShadButtonSize.lg,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(LucideIcons.circleCheck, color: Colors.white),
                                        const SizedBox(width: 12),
                                        !isload
                                            ? const Text(
                                                'Imprimer ',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              )
                                            : const SizedBox(
                                                width: 16,
                                                height: 16,
                                                child: CircularProgressIndicator(
                                                  color: Colors.white,
                                                  strokeWidth: 2,
                                                ),
                                              ),
                                      ],
                                    ),
                                  ),
                                  ShadButton(
                                    onPressed: () {
                                      if (_cart.isEmpty) {
                                        isload ? null : _showPartnerPaymentDialog();
                                      } else {
                                        isload ? null : _showPartnerSelectionDialog();
                                      }
                                    },
                                    hoverBackgroundColor: _cart.isEmpty
                                        ? AppColors.green500.withOpacity(0.7)
                                        : AppColors.orange500.withOpacity(0.7),
                                    backgroundColor:
                                        _cart.isEmpty ? AppColors.green500 : AppColors.orange500,
                                    size: ShadButtonSize.lg,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          _cart.isEmpty
                                              ? LucideIcons.wallet
                                              : LucideIcons.handshake,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          _cart.isEmpty ? 'Versement' : 'Credit',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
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
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ========== WIDGETS AUXILIAIRES ==========

class _CartItemWidget extends StatelessWidget {
  final CartItem cartItem;
  final Function(double) onQuantityChanged;
  final VoidCallback onRemove;

  const _CartItemWidget({
    required this.cartItem,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cartItem.product.name,
                  style: const TextStyle(fontWeight: FontWeight.w400),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${cartItem.total.toStringAsFixed(0)} F',
                      style: const TextStyle(
                          fontWeight: FontWeight.w500, fontSize: 12, color: AppColors.primary600),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '(',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w200,
                        color: AppColors.slate400,
                      ),
                    ),
                    Text(
                      '${cartItem.product.price.toStringAsFixed(0)} ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w200,
                        color: AppColors.slate400,
                      ),
                    ),
                    Text(
                      ')',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w200,
                        color: AppColors.slate400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Contrôles quantite
          Container(
            width: 120,
            height: 30,
            padding: EdgeInsets.all(2),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.white,
                boxShadow: [BoxShadow(color: AppColors.slate100, blurRadius: 0.1, spreadRadius: 1)],
                border: Border.all(width: 1, color: AppColors.slate200)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShadIconButton.ghost(
                  icon: Icon(LucideIcons.minus, size: 10),
                  onPressed: () => onQuantityChanged(cartItem.quantity - 1),
                ),
                Text(
                  cartItem.quantity.toInt().toString(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                ShadIconButton.ghost(
                  icon: Icon(LucideIcons.plus, size: 10),
                  onPressed: () => onQuantityChanged(cartItem.quantity + 1),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Total et supprimer
          IconButton(
            onPressed: onRemove,
            icon: Icon(LucideIcons.trash2, size: 16, color: AppColors.slate300),
            style: IconButton.styleFrom(
              padding: const EdgeInsets.all(4),
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isTotal;

  const _TotalRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? AppColors.slate700 : AppColors.slate600,
          ),
        ),
        Text(
          '${value.toStringAsFixed(0)} F',
          style: TextStyle(
            fontSize: isTotal ? 20 : 14,
            fontWeight: FontWeight.bold,
            color: isTotal ? AppColors.primary600 : AppColors.slate700,
          ),
        ),
      ],
    );
  }
}
// ========== WIDGETS AUXILIAIRES ==========

/// Resultat combine du dialogue client + paiement
class _SaleDialogResult {
  final String clientName;
  final bool isOrangeMoney;
  final String? omReference;
  final String? omPhoneNumber;
  final double cashAmount;
  final double omAmount;

  _SaleDialogResult({
    required this.clientName,
    required this.isOrangeMoney,
    this.omReference,
    this.omPhoneNumber,
    required this.cashAmount,
    required this.omAmount,
  });
}

class _PaymentModeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  const _PaymentModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary600;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? activeColor.withOpacity(0.1) : AppColors.slate50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? activeColor : AppColors.slate200,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: selected ? activeColor : AppColors.slate400),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  color: selected ? activeColor : AppColors.slate500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
