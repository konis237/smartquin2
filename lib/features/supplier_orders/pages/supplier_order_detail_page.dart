import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/supplier_order_model.dart' show PaymentStatus;
import 'package:flutter_application_1/common/repositories/supplier_order_provider.dart'
    show SupplierOrderProvider;
import 'package:provider/provider.dart';

class SupplierOrderDetailPage extends StatefulWidget {
  final int orderId;

  const SupplierOrderDetailPage({super.key, required this.orderId});

  @override
  State<SupplierOrderDetailPage> createState() => _SupplierOrderDetailPageState();
}

class _SupplierOrderDetailPageState extends State<SupplierOrderDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SupplierOrderProvider>().loadOrder(widget.orderId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            onPressed: () => Navigator.pop(context), icon: Icon(Icons.add_ic_call_outlined)),
        title: Text('Details Commande'),
        actions: [
          IconButton(icon: Icon(Icons.print), onPressed: () {}),
          PopupMenuButton<String>(
            onSelected: (value) {},
            itemBuilder: (context) => [
              PopupMenuItem(value: 'edit', child: Text('Modifier')),
              PopupMenuItem(value: 'cancel', child: Text('Annuler')),
            ],
          ),
        ],
      ),
      body: Consumer<SupplierOrderProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          final order = provider.selectedOrder;
          if (order == null) {
            return Center(child: Text('Commande non trouvee'));
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // En-tête
                Card(
                  margin: EdgeInsets.all(16),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                                child: Text(order.orderNumber,
                                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
                            // _buildStatusChip(order.status as OrderStatus),
                          ],
                        ),
                        Divider(),
                        _buildInfoRow('Date', _formatDate(order.createdAt)),
                        _buildInfoRow('Client', order.clientName),
                        _buildInfoRow('Fournisseur', order.supplierName),
                        _buildInfoRow('Vendeur', order.vendorName),
                      ],
                    ),
                  ),
                ),

                // Articles
                Card(
                  margin: EdgeInsets.all(16),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Articles',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Divider(),
                        ...provider.orderItems.map((item) => Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.productName,
                                      style: TextStyle(fontWeight: FontWeight.bold)),
                                  SizedBox(height: 4),
                                  Container(
                                    padding: EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.blue[50],
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text('Profit: ${_formatMoney(item.total - item.total)}',
                                        style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.blue[700])),
                                  ),
                                  Divider(),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                ),

                // Transport
                if (order.hasTransport)
                  Card(
                    margin: EdgeInsets.all(16),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Transport',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Divider(),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('COÛT FOURNISSEUR', style: TextStyle(fontSize: 10)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                // Paiement Client
                Card(
                  margin: EdgeInsets.all(16),
                  color: Colors.green[50],
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.account_balance_wallet, color: Colors.green[700]),
                            SizedBox(width: 8),
                            Text('Paiement CLIENT',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Divider(),
                      ],
                    ),
                  ),
                ),

                // Paiement Fournisseur
                Card(
                  margin: EdgeInsets.all(16),
                  color: Colors.red[50],
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.payment, color: Colors.red[700]),
                            SizedBox(width: 8),
                            Text('Paiement FOURNISSEUR',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Divider(),
                      ],
                    ),
                  ),
                ),

                // Resume financier
                Card(
                  margin: EdgeInsets.all(16),
                  color: Colors.blue[50],
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Resume Financier',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Divider(),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('Total Client'),
                          Text(_formatMoney(order.subtotalClient),
                              style: TextStyle(color: Colors.green[700]))
                        ]),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('Total Fournisseur'),
                          Text(_formatMoney(order.subtotalSupplier),
                              style: TextStyle(color: Colors.red[700]))
                        ]),
                        Divider(),
                      ],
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

  Widget _buildInfoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: valueColor)),
        ],
      ),
    );
  }

  // Widget _buildStatusChip(OrderStatus status) {
  //   Color color;
  //   String label;
  //   switch (status) {
  //     case OrderStatus.draft:
  //       color = Colors.orange;
  //       label = 'En attente';
  //       break;
  //     case OrderStatus.confirmed:
  //       color = Colors.blue;
  //       label = 'Confirmee';
  //       break;
  //     case OrderStatus.completed:
  //       color = Colors.green;
  //       label = 'Livree';
  //       break;
  //     case OrderStatus.cancelled:
  //       color = Colors.red;
  //       label = 'Annulee';
  //       break;
  //     case OrderStatus.preparing:
  //       // TODO: Handle this case.
  //       throw UnimplementedError();
  //     case OrderStatus.ready:
  //       // TODO: Handle this case.
  //       throw UnimplementedError();
  //     case OrderStatus.inDelivery:
  //       // TODO: Handle this case.
  //       throw UnimplementedError();
  //     case OrderStatus.delivered:
  //       // TODO: Handle this case.
  //       throw UnimplementedError();
  //     case OrderStatus.pending:
  //       // TODO: Handle this case.
  //       throw UnimplementedError();
  //   }
  //   return Chip(
  //       label: Text(label, style: TextStyle(color: Colors.white, fontSize: 10)),
  //       backgroundColor: color);
  // }

  String _getPaymentStatusLabel(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.unpaid:
        return 'Non paye';
      case PaymentStatus.partial:
        return 'Partiel';
      case PaymentStatus.paid:
        return 'Paye';
    }
  }

  Color _getPaymentStatusColor(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.unpaid:
        return Colors.red;
      case PaymentStatus.partial:
        return Colors.orange;
      case PaymentStatus.paid:
        return Colors.green;
    }
  }

  String _formatMoney(double amount) => '${amount.toStringAsFixed(0)} F';
  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
