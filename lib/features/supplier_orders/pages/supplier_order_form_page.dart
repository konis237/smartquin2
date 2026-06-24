import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/delivery_note_model.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_item_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_model.dart';
import 'package:flutter_application_1/common/models/transport_model.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/common/repositories/client_provider.dart';
import 'package:flutter_application_1/common/repositories/delivery_note_provider.dart';
import 'package:flutter_application_1/common/repositories/product_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_order_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_provider.dart';
import 'package:flutter_application_1/common/repositories/transport_provider.dart';
import 'package:flutter_application_1/common/widgets/widgetProductPage.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class SupplierOrderFormPage extends StatefulWidget {
  final int? orderId;
  final VoidCallback? onOrderCreated;

  const SupplierOrderFormPage({
    super.key,
    this.orderId,
    this.onOrderCreated,
  });

  @override
  State<SupplierOrderFormPage> createState() => _SupplierOrderFormPageState();
}

class _SupplierOrderFormPageState extends State<SupplierOrderFormPage> {
  final _formKey = GlobalKey<FormState>();

  int? _selectedClientId;
  int? _selectedSupplierId;
  String _vendorName = ' ';
  String _deliveryNoteNumber = ' ';
  bool _hasTransport = false;
  double _transportCostSupplier = 0;
  double _transportMargin = 0; // 20% par defaut
  final PaymentStatus _clientPaymentStatus = PaymentStatus.unpaid;
  final PaymentStatus _supplierPaymentStatus = PaymentStatus.unpaid;
  String _selectProduct = '';
  final List<SupplierOrderItemForm> _items = [];

  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.orderId != null;
    _vendorName = context.read<AuthProvider>().currentUser!.name;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientProvider>().loadActiveClients();
      context.read<SupplierProvider>().loadSuppliers();
    });
  }

  void selectClient(String? value) {
    if (value == null) return;

    try {
      // 1. On cherche le client dont le nom correspond à la valeur
      final client = context.read<ClientProvider>().clients.firstWhere(
            (e) => e.name == value,
          );
      // 2. On met à jour l'ID dans le state
      setState(() {
        _selectedClientId = client.id;
      });
    } catch (e) {
      // Gerer le cas où aucun client n'est trouve
    }
  }

  void selectSupplier(String? value) {
    if (value == null) return;

    try {
      // 1. On cherche le client dont le nom correspond à la valeur
      final supplier = context.read<SupplierProvider>().suppliers.firstWhere(
            (e) => e.name == value,
          );

      // 2. On met à jour l'ID dans le state
      setState(() {
        _selectedSupplierId = supplier.id;
      });
    } catch (e) {
      // Gerer le cas où aucun client n'est trouve
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 400,
      height: 520,
      child: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            // Section Client
            Text('Client',
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.slate400)),
            SizedBox(height: 4),

            Consumer<ClientProvider>(
              builder: (context, provider, _) {
                return ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 180),
                  child: ShadSelect<String>(
                    decoration: ShadDecoration(
                        border: ShadBorder.all(width: 2, color: AppColors.primary500),
                        secondaryFocusedBorder:
                            ShadBorder.all(width: 2, color: AppColors.primary100)),
                    placeholder: const Text('Client'),
                    options: [
                      ...provider.clients
                          .map((e) => ShadOption(value: e.name, child: Text(e.name))),
                    ],
                    selectedOptionBuilder: (context, value) => Text(value),
                    onChanged: (value) => selectClient(value),
                  ),
                );
              },
            ),

            SizedBox(height: 4),

            // Section Fournisseur

            Text('Fournisseur',
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.slate400)),
            SizedBox(height: 4),
            Consumer<SupplierProvider>(
              builder: (context, provider, _) {
                return ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 180),
                  child: ShadSelect<String>(
                    decoration: ShadDecoration(
                        color: AppColors.slate50,
                        border: ShadBorder.all(width: 2, color: AppColors.primary500),
                        secondaryFocusedBorder:
                            ShadBorder.all(width: 2, color: AppColors.primary100)),
                    placeholder: const Text('Fournisseur'),
                    options: [
                      ...provider.suppliers
                          .map((e) => ShadOption(value: e.name, child: Text(e.name))),
                    ],
                    selectedOptionBuilder: (context, value) => Text(value),
                    onChanged: (value) => selectSupplier(value),
                  ),
                );
              },
            ),

            SizedBox(height: 16),

            // Section Vendeur
            Text('Produit',
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.slate400)),
            // Section Articles
            Consumer<ProductProvider>(
              builder: (context, provider, _) {
                final products = provider.products; // On recupere la liste globale

                return ShadSelect<ProductModel>.withSearch(
                  minWidth: 200,
                  decoration: ShadDecoration(
                      color: AppColors.slate50,
                      border: ShadBorder.all(width: 2, color: AppColors.primary500),
                      secondaryFocusedBorder:
                          ShadBorder.all(width: 2, color: AppColors.primary100)),
                  placeholder: const Text('Selectionner un produit...'),
                  searchPlaceholder: const Text('Rechercher un produit'),

                  // 1. Filtrage en temps reel
                  onSearchChanged: (value) => provider.filterProducts(value),

                  // 2. Action lors de la selection
                  onChanged: (ProductModel? product) {
                    if (product != null) {
                      setState(() {
                        _selectProduct = product.name;
                        if (_items.isEmpty) {
                          _items.add(SupplierOrderItemForm(
                            productName: product.name,
                            quantity: 1,
                            unit: product.unitOfMeasure, // Utilise l'unite du modele
                            purchasePriceSupplier:
                                product.buyingPrice, // Utilise le prix d'achat reel
                            purchasePriceClient:
                                product.buyingPrice, // Utilise le prix d'achat reel
                            marginPercent: 0,
                          ));
                        } else {
                          _items[0].productName = product.name;
                        }
                      });
                    }
                  },

                  // 3. Construction des options (avec la logique Offstage de Shadcn)
                  options: [
                    if (provider.displayProducts.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Text('Aucun produit trouve'),
                      ),
                    ...products.map((product) {
                      return Offstage(
                        // On cache les produits qui ne correspondent pas à la recherche
                        offstage: !provider.displayProducts.contains(product),
                        child: ShadOption(
                          value: product,
                          child: Text(product.name),
                        ),
                      );
                    }),
                  ],

                  // 4. Comment le produit selectionne s'affiche dans la barre
                  selectedOptionBuilder: (context, product) => Text(product.name),
                );
              },
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16),
                if (_items.isEmpty)
                  Center(
                      child:
                          Padding(padding: EdgeInsets.all(32), child: Text('Aucun article ajoute')))
                else
                  ..._items.asMap().entries.map((entry) => _buildItemCard(entry.key, entry.value)),
              ],
            ),
            SizedBox(height: 16),

            // Section Transport
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text('Transport',
                    style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.slate400)),
                ShadSwitch(
                  checkedTrackColor: AppColors.primary100,
                  value: _hasTransport,
                  onChanged: (value) {
                    setState(() {
                      _hasTransport = value;
                      if (!value) {
                        _transportCostSupplier = 0;
                        _transportMargin = 0;
                      }
                    });
                  },
                )
              ],
            ),
            SizedBox(height: 14),
            if (_hasTransport) ...[
              Input(
                placeholder: "cout transport",
                background: Colors.transparent,
                onChanged: (value) {
                  setState(() => _transportCostSupplier = double.tryParse(value) ?? 0);
                },
              ),
            ],

            SizedBox(height: 14),
            Input(
              background: const Color.fromRGBO(0, 0, 0, 0),
              placeholder: "Bon de livaison",
              onChanged: (value) => setState(() => _deliveryNoteNumber = value),
            ),
            SizedBox(height: 14),

            // Boutons
            Row(
              children: [
                Expanded(
                  child: ShadButton.outline(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Annuler'),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ShadButton(
                    onPressed: _submit,
                    child: Text('Creer'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(int index, SupplierOrderItemForm item) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Input(
                background: Colors.transparent,
                placeholder: "Quantite",
                onChanged: (value) => setState(() => item.quantity = double.tryParse(value) ?? 0),
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Input(
          background: Colors.transparent,
          placeholder: "Prix Fournisseur",
          onChanged: (value) =>
              setState(() => item.purchasePriceSupplier = double.tryParse(value) ?? 0),
        ),
        SizedBox(height: 8),
        Input(
          background: Colors.transparent,
          placeholder: "Prix Client",
          onChanged: (value) =>
              setState(() => item.purchasePriceClient = double.tryParse(value) ?? 0),
        ),
      ],
    );
  }

  double _calculateSupplierSubtotal() {
    return _items.fold<double>(
        0, (sum, item) => sum + (item.quantity * item.purchasePriceSupplier));
  }

  double _calculateClientSubtotal() {
    return _items.fold<double>(
        0,
        (sum, item) =>
            sum + (item.quantity * item.purchasePriceClient * (1 + item.marginPercent / 100)));
  }

  double _calculateTransportClient() {
    return _transportCostSupplier * (1 + _transportMargin / 100);
  }

  double _calculateSupplierTotal() {
    return _calculateSupplierSubtotal() + (_hasTransport ? _transportCostSupplier : 0);
  }

  double _calculateClientTotal() {
    return _calculateClientSubtotal() + (_hasTransport ? _calculateTransportClient() : 0);
  }

  double _calculateProfit() {
    return _calculateClientTotal() - _calculateSupplierTotal();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ajoutez au moins un article'), backgroundColor: Colors.red),
      );
      return;
    }

    try {
      // Generer le numero de commande
      final orderNumber = await context.read<SupplierOrderProvider>().generateOrderNumber();
      // Creer les items
      final orderItemsSupplier = _items.map((item) {
        final totalSupplier = item.quantity * item.purchasePriceSupplier;

        return SupplierOrderItemModel()
          ..productName = item.productName
          ..quantity = item.quantity
          ..total = totalSupplier;
      }).toList();
      final orderItemsClient = _items.map((item) {
        final total = item.quantity * item.purchasePriceClient;

        return SupplierOrderItemModel()
          ..productName = item.productName
          ..quantity = item.quantity
          ..total = total;
      }).toList();
      // Creer le modele SupplierOrder

      final order = SupplierOrderModel()
        ..orderNumber = orderNumber
        ..subtotalClient = orderItemsClient[0].total
        ..subtotalSupplier = orderItemsSupplier[0].total
        ..hasTransport = false
        ..createdAt = DateTime.now()
        ..clientId = _selectedClientId!
        ..clientName =
            context.read<ClientProvider>().clients.firstWhere((c) => c.id == _selectedClientId).name
        ..supplierId = _selectedSupplierId!
        ..supplierName = context
            .read<SupplierProvider>()
            .suppliers
            .firstWhere((s) => s.id == _selectedSupplierId)
            .name
        ..vendorName = _vendorName;

      final orderProvider = context.read<SupplierOrderProvider>();

      // ✅ CReER LA COMMANDE
      final idOrder = order.id;
      final success = await orderProvider.createOrder(order, orderItemsSupplier);

      if (success) {
        // ✅ CReER LE TRANSPORT SI PReSENT
        if (widget.onOrderCreated != null) {
          widget.onOrderCreated!();
        }
        if (_hasTransport) {
          // Recuperer l'ID de la commande creee
          final createdOrder = orderProvider.selectedOrder;
          if (createdOrder != null) {
            // Mettre à jour le transport avec l'ID de la commande
            final transportNumber =
                await context.read<TransportProvider>().generateTransportNumber();
            final transport = TransportModel()
              ..transportNumber = transportNumber
              ..linkedToId = createdOrder.id
              ..cost = _transportCostSupplier * _items[0].quantity
              ..scheduledDate = DateTime.now()
              ..createdAt = DateTime.now();

            // Creer le transport
            final transportSuccess =
                await context.read<TransportProvider>().createTransport(transport);

            if (transportSuccess) {
              final idTransport = transport.id;
              debugPrint(idTransport.toString());
              debugPrint(idOrder.toString());
              // Recuperer l'ID du transport cree
              final createdTransport = context.read<TransportProvider>().selectedTransport;
              await orderProvider.linkTransport(idOrder, idTransport);

              if (createdTransport != null) {
                // Lier le transport à la commande
                await orderProvider.linkTransport(createdOrder.id, createdTransport.id);
              }
            }

            // creaction  du bon de livraison
            final provider = context.read<DeliveryNoteProvider>();
            final deliveryNumber = _deliveryNoteNumber;

            final deliveryNote = DeliveryNoteModel()
              ..deliveryNumber = deliveryNumber
              ..linkedToId = createdOrder.id
              ..deliveredTo = createdOrder.clientName
              ..deliveryAddress = 'Adresse de livraison'
              ..status = DeliveryStatus.pending
              ..createdAt = DateTime.now();

            await provider.createDeliveryNote(deliveryNote);
          }
        }

        // creaction du bon de commande

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Commande ${_hasTransport ? "et transport crees" : "creee"} avec succes'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de l\'enregistrement'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
      );
    }
  }

  String _formatMoney(double amount) => '${amount.toStringAsFixed(0)} F';
}

class SupplierOrderItemForm {
  String productName;
  double quantity;
  String unit;
  double purchasePriceSupplier;
  double purchasePriceClient;
  double marginPercent;

  SupplierOrderItemForm({
    required this.productName,
    required this.quantity,
    required this.unit,
    required this.purchasePriceSupplier,
    required this.purchasePriceClient,
    required this.marginPercent,
  });
}
