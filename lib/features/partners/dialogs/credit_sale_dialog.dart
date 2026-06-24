import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_item_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/common/repositories/cash_register_provider.dart';
import 'package:flutter_application_1/common/repositories/company_provider.dart';
import 'package:flutter_application_1/common/repositories/partnerCreditSaleProvider.dart';
import 'package:flutter_application_1/common/repositories/partnerProvider.dart';
import 'package:flutter_application_1/common/repositories/product_provider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/services/pdf/partner_credit_sale_print_service.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class CreditSaleDialog extends StatefulWidget {
  final PartnerModel partner;

  const CreditSaleDialog({super.key, required this.partner});

  @override
  State<CreditSaleDialog> createState() => _CreditSaleDialogState();
}

class _CreditSaleDialogState extends State<CreditSaleDialog> {
  final _searchController = TextEditingController();
  List<ProductModel> _products = [];
  List<ProductModel> _filteredProducts = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    Future.microtask(() {
      context.read<ProductProvider>().loadProducts();
      context.read<CashRegisterProvider>().loadOpenRegister();
    });
    // Vider le panier au chargement

    // ── NOUVEAU : ne vider le panier QUE s'il n'y a pas de panier en attente
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<PartnerCreditSaleProvider>();
      if (provider.hasHeldCart(widget.partner.id.toString())) {
        // Reprendre automatiquement le panier suspendu
        provider.resumeCart(widget.partner.id.toString());
      } else {
        provider.clearCart();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    _products = context.read<ProductProvider>().products;
    _filteredProducts = _products;
    setState(() => _isLoading = false);
  }

  void _filterProducts(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredProducts = _products;
      } else {
        _filteredProducts = _products.where((product) {
          return product.name.toLowerCase().contains(query.toLowerCase()) ||
              (product.reference?.toLowerCase().contains(query.toLowerCase()) ?? false);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final salesProvider = context.watch<PartnerCreditSaleProvider>();
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);

    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.9,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // En-tête
            // En-tête avec badge "En attente"
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Vente à crédit',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          // ── NOUVEAU : badge si panier en cours
                          if (salesProvider.cartItems.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.orange[100],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.orange),
                              ),
                              child: Text(
                                '${salesProvider.cartItems.length} article(s)',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.orange[800],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        'Partenaire: ${widget.partner.nom}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    ],
                  ),
                ),
                // ── NOUVEAU : bouton Suspendre
                if (salesProvider.cartItems.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => _holdCurrentCart(salesProvider),
                    icon: const Icon(Icons.pause_circle_outline, color: Colors.orange),
                    label: const Text(
                      'Suspendre',
                      style: TextStyle(color: Colors.orange),
                    ),
                  ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    // Suspendre automatiquement si le panier n'est pas vide
                    if (salesProvider.cartItems.isNotEmpty) {
                      salesProvider.holdCart(widget.partner.id.toString());
                    }
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
            const Divider(),

            Expanded(
              child: Row(
                children: [
                  // Section gauche - Liste des produits
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        // Barre de recherche
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Rechercher un produit...',
                              prefixIcon: const Icon(Icons.search),
                              border: OutlineInputBorder(
                                borderSide: BorderSide(width: 1, color: AppColors.green100),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onChanged: _filterProducts,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Liste des produits
                        Expanded(
                          child: _isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : _filteredProducts.isEmpty
                                  ? const Center(child: Text('Aucun produit trouve'))
                                  : ListView.builder(
                                      itemCount: _filteredProducts.length,
                                      itemBuilder: (context, index) {
                                        final product = _filteredProducts[index];
                                        return InkWell(
                                          onTap: () => _showQuantityDialog(product, salesProvider),
                                          child: ShadCard(
                                            height: 70,
                                            padding: EdgeInsets.all(0),
                                            child: ListTile(
                                              leading: CircleAvatar(
                                                backgroundColor: AppColors.slate600,
                                                child: Text(product.name[0].toUpperCase()),
                                              ),
                                              title: Text(
                                                product.name,
                                                style: TextStyle(fontWeight: FontWeight.w500),
                                              ),
                                              subtitle: Text(
                                                ' Stock: ${product.stock}',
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

                  const VerticalDivider(width: 1),

                  // Section droite - Panier
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          color: Colors.blue[50],
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Panier',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (salesProvider.cartItems.isNotEmpty)
                                TextButton.icon(
                                  onPressed: () => salesProvider.clearCart(),
                                  icon: const Icon(Icons.delete, size: 16),
                                  label: const Text('Vider'),
                                ),
                            ],
                          ),
                        ),

                        Expanded(
                          child: salesProvider.cartItems.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.shopping_cart_outlined,
                                        size: 64,
                                        color: Colors.grey[400],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Panier vide',
                                        style: TextStyle(color: Colors.grey[600]),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.all(8),
                                  itemCount: salesProvider.cartItems.length,
                                  itemBuilder: (context, index) {
                                    final item = salesProvider.cartItems[index];
                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      child: ListTile(
                                        title: Text(
                                          item.productName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        subtitle: Text(
                                          '${item.quantite} x ${currencyFormat.format(item.prixUnitaire)}',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              currencyFormat.format(item.total),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete, size: 18),
                                              onPressed: () =>
                                                  salesProvider.removeFromCart(item.productId),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),

                        // Total et validation
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            border: Border(top: BorderSide(color: Colors.grey[300]!)),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'TOTAL:',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    currencyFormat.format(salesProvider.cartTotal),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: salesProvider.cartItems.isEmpty
                                      ? null
                                      : () => _confirmAndSaveCreditSale(salesProvider),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                  ),
                                  child: const Text(
                                    'Valider la vente',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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

  void _holdCurrentCart(PartnerCreditSaleProvider provider) {
    provider.holdCart(widget.partner.id.toString());
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Vente de ${widget.partner.nom} mise en attente',
        ),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _showQuantityDialog(ProductModel product, PartnerCreditSaleProvider provider) {
    final quantityController = TextEditingController(text: '1');
    final priceController = TextEditingController(text: product.price.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ajout '),
        content: SizedBox(
          height: 180,
          child: Column(
            children: [
              Text(
                '${product.name} ',
                style: TextStyle(color: AppColors.slate500),
              ),
              SizedBox(
                height: 20,
              ),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantite',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                autofocus: true,
              ),
              SizedBox(
                height: 10,
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(
                  labelText: 'prix',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                autofocus: true,
              ),
            ],
          ),
        ),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ShadButton(
            onPressed: () {
              final quantity = double.tryParse(quantityController.text) ?? 0;
              final price = double.tryParse(priceController.text) ?? 0;
              if (quantity > 0) {
                provider.addToCart(product, quantity, price);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${product.name} ajoute au panier'),
                    duration: const Duration(seconds: 1),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  /// Methode unique pour confirmer, enregistrer et imprimer une vente à credit
  Future<void> _confirmAndSaveCreditSale(PartnerCreditSaleProvider provider) async {
    try {
      // 1. Afficher la confirmation
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirmer la vente'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Partenaire: ${widget.partner.nom}'),
              Text('Nombre d\'articles: ${provider.cartItems.length}'),
              Text(
                'Montant total: ${NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0).format(provider.cartTotal)}',
              ),
              const SizedBox(height: 8),
              const Text(
                'Cette vente sera ajoutee au compte du partenaire.',
                style: TextStyle(color: Colors.grey),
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
              child: const Text('Confirmer'),
            ),
          ],
        ),
      );

      if (confirmed != true || !mounted) return;

      // 2. Recuperer l'utilisateur connecte
      final user = context.read<AuthProvider>().currentUser;
      if (user == null) {
        throw Exception('Utilisateur non connecte');
      }

      // 3. Enregistrer la vente
      final sale = await provider.createCreditSale(
        partnerId: widget.partner.id,
        partnerName: widget.partner.nom,
        userId: user.id,
        userName: user.name,
      );

      if (sale == null) {
        throw Exception(provider.errorMessage ?? 'Erreur lors de l\'enregistrement');
      }

      // 4. Recuperer les items de la vente
      final saleItems = await provider.getSaleItems(sale.id);
      for (var saleItems in saleItems) {
        // ⭐ 3. AJUSTER LE STOCK
        await context.read<ProductProvider>().adjustStock(
              saleItems.productId,
              -saleItems.quantite,
            );
      }

      // 5. Recharger les donnees du partenaire
      await context.read<PartnerProvider>().loadPartners();

      // 6. Fermer le dialog
      if (mounted) {
        Navigator.pop(context);
      }

      // 7. Afficher le dialog d'impression
      if (mounted) {
        await _showPrintDialog(sale, saleItems, user.name);
      }

      // 8. Message de succes
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vente enregistree avec succes'),
            backgroundColor: Colors.green,
          ),
        );
      }
      context.read<PartnerProvider>().selectPartner(widget.partner);
    } catch (e) {
      debugPrint('❌ Erreur lors de la vente: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Dialog pour choisir d'imprimer ou non
  Future<void> _showPrintDialog(
    PartnerCreditSaleModel sale,
    List<PartnerCreditSaleItemModel> items,
    String vendorName,
  ) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vente enregistree'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              'Facture N° ${sale.numeroFacture}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            const Text('Voulez-vous imprimer la facture ?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.read<PartnerProvider>().selectPartner(widget.partner);

              Navigator.pop(context);
            },
            child: const Text('Plus tard'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(context);

              try {
                final company = context.read<CompanyProvider>().company;
                final networkService = context.read<NetworkService>();
                await PartnerCreditSalePrintService.saveAndOpenInvoice(
                  sale: sale,
                  items: items,
                  partner: widget.partner,
                  company: company,
                  vendorName: vendorName,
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
                context.read<PartnerProvider>().selectPartner(widget.partner);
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
            },
            icon: const Icon(Icons.print),
            label: const Text('Imprimer'),
          ),
        ],
      ),
    );
  }
  // -------------------------------------------------------------------------------------------------------
}
