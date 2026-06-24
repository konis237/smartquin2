import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/supplier_order_model.dart'
    show SupplierOrderModel, OrderStatus;
// Au lieu de juste OrderStatus
import 'package:flutter_application_1/common/repositories/supplier_order_provider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/features/supplier_orders/pages/supplier_order_form_page.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class SupplierOrderListPage extends StatefulWidget {
  const SupplierOrderListPage({super.key});

  @override
  State<SupplierOrderListPage> createState() => _SupplierOrderListPageState();
}

class _SupplierOrderListPageState extends State<SupplierOrderListPage> {
  OrderStatus? _filterStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SupplierOrderProvider>().loadAllOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20.0),
            margin: const EdgeInsets.all(1.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Gestion des Commandes",
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Gestion des toutes les Commandes.',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.slate400,
                      ),
                    ),
                  ],
                ),
                ShadButton(
                  onPressed: () => _showCreateDialog(context),
                  leading: Icon(LucideIcons.plus),
                  backgroundColor: AppColors.primary600,
                  pressedBackgroundColor: AppColors.primary500,
                  hoverBackgroundColor: AppColors.primary500,
                  child: Text("Commandes"),
                )
              ],
            ),
          ),

          // Liste des commandes
          Consumer<SupplierOrderProvider>(builder: (context, provider, _) {
            // ✅ LOADING
            if (provider.isLoading) {
              return Center(child: CircularProgressIndicator());
            }

            // ✅ ERREUR
            if (provider.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error, size: 64, color: Colors.red),
                    SizedBox(height: 16),
                    Text(provider.error!),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => provider.loadAllOrders(),
                      child: Text('Reessayer'),
                    ),
                  ],
                ),
              );
            }

            // ✅ LISTE VIDE - CRITIQUE !
            if (provider.orders.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Aucune commande',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Creez votre premiere commande fournisseur',
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                    SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => _showCreateDialog(context),
                      icon: Icon(Icons.add),
                      label: Text('Nouvelle Commande'),
                    ),
                  ],
                ),
              );
            }
            return Expanded(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                child: Center(
                  child: ShadTable.list(
                    header: [
                      ShadTableCell.header(
                        child: Text(
                          'N°',
                          style: TextStyle(color: AppColors.slate400),
                        ),
                      ),
                      ShadTableCell.header(
                        child: Text(
                          'Client',
                          style: TextStyle(color: AppColors.slate400),
                        ),
                      ),
                      ShadTableCell.header(
                        child: Text(
                          'Fournisseur',
                          style: TextStyle(color: AppColors.slate400),
                        ),
                      ),
                      ShadTableCell.header(
                        child: Text(
                          'Transport',
                          style: TextStyle(color: AppColors.slate400),
                        ),
                      ),
                      ShadTableCell.header(
                        child: Text(
                          'Transport',
                          style: TextStyle(color: AppColors.slate400),
                        ),
                      ),
                      ShadTableCell.header(
                        child: Text(
                          'Transport',
                          style: TextStyle(color: AppColors.slate400),
                        ),
                      ),
                      ShadTableCell.header(
                        child: Text(
                          'Transport',
                          style: TextStyle(color: AppColors.slate400),
                        ),
                      ),
                      ShadTableCell.header(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Actions',
                          style: TextStyle(color: AppColors.slate400),
                        ),
                      ),
                    ],
                    columnSpanExtent: (index) {
                      if (index == 0) return const FixedTableSpanExtent(150); // N° Commande
                      if (index == 1) return const FixedTableSpanExtent(200); // Client
                      if (index == 2) return const FixedTableSpanExtent(150); // Fournisseur
                      if (index == 3) return const FixedTableSpanExtent(120); // Total Client
                      if (index == 4) return const FixedTableSpanExtent(120); // Total Fournisseur
                      if (index == 4) return const FixedTableSpanExtent(120); // Transport
                      if (index == 8) return const FixedTableSpanExtent(150); // Actions
                      return null;
                    },
                    children: context.read<SupplierOrderProvider>().orders.map((order) {
                      return [
                        // N° Commande
                        ShadTableCell(
                          child: Text(
                            order.orderNumber,
                            style: TextStyle(
                              fontWeight: FontWeight.w200,
                              fontSize: 11,
                              color: AppColors.slate700,
                            ),
                          ),
                        ),

                        // Client
                        ShadTableCell(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                order.clientName,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.slate700,
                                ),
                              ),
                              Text(
                                'Vendeur: ${order.vendorName}',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w100,
                                  color: AppColors.slate400,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Fournisseur
                        ShadTableCell(
                          child: Text(
                            order.supplierName,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: AppColors.slate700,
                            ),
                          ),
                        ),
                        // Transport
                        ShadTableCell(
                          child: Text(
                            order.orderNumber,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: AppColors.slate700,
                            ),
                          ),
                        ),
                        ShadTableCell(
                          child: Text(
                            !order.hasTransport ? "Avec" : "Sans",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: AppColors.slate700,
                            ),
                          ),
                        ),
                        ShadTableCell(
                          child: Text(
                            !order.hasTransport ? "Avec" : "Sans",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: AppColors.slate700,
                            ),
                          ),
                        ),
                        ShadTableCell(
                          child: Text(
                            !order.hasTransport ? "Avec" : "Sans",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: AppColors.slate700,
                            ),
                          ),
                        ),

                        // Actions
                        ShadTableCell(alignment: Alignment.centerRight, child: Text("voir")),
                      ];
                    }).toList(),
                  ),
                ),
              ),
            );
          })
        ],
      ),
    );
  }

// Voir details
  void _viewOrderDetails(SupplierOrderModel order) {
    Navigator.pushNamed(context, '/supplier-orders/${order.id}');
  }

  void _showCreateDialog(BuildContext context) {
    showShadDialog(
      context: context,
      builder: (context) => ShadDialog(
        padding: EdgeInsets.all(10),
        title: const Text(
          'Ajouter une commande',
          style: TextStyle(color: AppColors.slate400),
        ),
        child: Material(
          child: SupplierOrderFormPage(),
        ),
      ),
    );
  }
}
