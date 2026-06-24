import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/transport_model.dart';
import 'package:flutter_application_1/common/repositories/transport_provider.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/theme/theme.dart';

class TransportManagementPage extends StatefulWidget {
  const TransportManagementPage({super.key});

  @override
  State<TransportManagementPage> createState() => _TransportManagementPageState();
}

class _TransportManagementPageState extends State<TransportManagementPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<TransportProvider>().loadAllTransports());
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
                      "Gestion des Transports",
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Gestion des tout les Transports.',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.slate400,
                      ),
                    ),
                  ],
                ),
                ShadButton(
                  leading: Icon(LucideIcons.plus),
                  onPressed: () => _createTransport(),
                  backgroundColor: AppColors.primary600,
                  pressedBackgroundColor: AppColors.primary500,
                  hoverBackgroundColor: AppColors.primary500,
                  child: Text("Transports"),
                )
              ],
            ),
          ),

          // Liste des transports
          Expanded(
            child: Consumer<TransportProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return Center(child: CircularProgressIndicator());
                }

                if (provider.transports.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.local_shipping_outlined, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('Aucun transport trouve'),
                      ],
                    ),
                  );
                }

                return Container(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: ShadTable.list(
                      header: [
                        ShadTableCell.header(
                          child: Text('N°', style: TextStyle(color: AppColors.slate400)),
                        ),
                        ShadTableCell.header(
                          child: Text('Coût', style: TextStyle(color: AppColors.slate400)),
                        ),
                        ShadTableCell.header(
                          child: Text('Date Prevue', style: TextStyle(color: AppColors.slate400)),
                        ),
                        ShadTableCell.header(
                          alignment: Alignment.centerRight,
                          child: Text('Actions', style: TextStyle(color: AppColors.slate400)),
                        ),
                      ],
                      columnSpanExtent: (index) {
                        if (index == 0) return const FixedTableSpanExtent(180); // N° Transport
                        if (index == 1) return const FixedTableSpanExtent(180); // Type Lie
                        if (index == 2) return const FixedTableSpanExtent(150); // Destination
                        if (index == 3) return const FixedTableSpanExtent(130); // Vehicule
                        if (index == 4) return const FixedTableSpanExtent(150); // Chauffeur

                        return null;
                      },
                      children: provider.transports.map((transport) {
                        return [
                          // N° Transport
                          ShadTableCell(
                            child: Text(
                              transport.transportNumber,
                              style: TextStyle(
                                fontWeight: FontWeight.w300,
                                fontSize: 11,
                                color: AppColors.slate500,
                              ),
                            ),
                          ),

                          // Coût
                          ShadTableCell(
                            child: Text(
                              '${transport.cost.toStringAsFixed(0)} F',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
                              ),
                            ),
                          ),

                          // Date Prevue / Livree
                          ShadTableCell(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _formatDate(transport.scheduledDate),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Actions
                          ShadTableCell(
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                // Voir details
                                ShadButton.ghost(
                                  onPressed: () => _showTransportDetails(transport),
                                  size: ShadButtonSize.sm,
                                  leading: const Icon(LucideIcons.eye, size: 16),
                                ),
                                const SizedBox(width: 4),
                                // Menu actions
                              ],
                            ),
                          ),
                        ];
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

// Dialog details transport
  void _showTransportDetails(TransportModel transport) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(LucideIcons.truck, color: Colors.blue),
            SizedBox(width: 8),
            Text(transport.transportNumber),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('ID lie', '#${transport.linkedToId}'),
              Divider(),
              _buildDetailRow('Coût', '${transport.cost.toStringAsFixed(0)} F'),
              _buildDetailRow('Date prevue', _formatDate(transport.scheduledDate)),
              if (transport.notes != null) ...[
                Divider(),
                Text('Notes:', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text(transport.notes!),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Fermer'),
          ),
        ],
      ),
    );
  }

// Row detail
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(fontWeight: FontWeight.w500, color: Colors.grey[700]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

// Format date
  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

  void _createTransport() {
    final transportFormKey = GlobalKey<FormState>();
    double cost = 0;
    DateTime scheduledDate = DateTime.now();
    String? notes;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Creer Transport'),
        content: SingleChildScrollView(
          child: Form(
            key: transportFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Destination

                // Coût
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Coût transport *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.attach_money),
                    suffixText: 'F',
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) => cost = double.tryParse(value) ?? 0,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Coût requis';
                    if (double.tryParse(value) == null || double.parse(value) <= 0) {
                      return 'Coût invalide';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 12),

                // Date prevue
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.calendar_today),
                  title: Text('Date prevue'),
                  subtitle:
                      Text('${scheduledDate.day}/${scheduledDate.month}/${scheduledDate.year}'),
                  trailing: Icon(Icons.edit),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: scheduledDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(Duration(days: 365)),
                    );
                    if (picked != null) {
                      scheduledDate = picked;
                    }
                  },
                ),
                SizedBox(height: 12),

                // Notes
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Notes',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.note),
                  ),
                  maxLines: 2,
                  onChanged: (value) => notes = value.isEmpty ? null : value,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (transportFormKey.currentState!.validate()) {
                // Generer numero transport
                final transportNumber =
                    await context.read<TransportProvider>().generateTransportNumber();

                // Creer le transport (sera lie apres creation commande)
                final transport = TransportModel()
                  ..transportNumber = transportNumber
                  ..linkedToId = 0 // Sera mis à jour apres creation commande
                  ..cost = cost
                  ..scheduledDate = scheduledDate
                  ..createdAt = DateTime.now()
                  ..notes = notes;

                // Stocker temporairement dans le state
                // setState(() {
                //   _pendingTransport = transport;
                //   _hasTransport = true;
                //   _transportCostSupplier = cost;
                // });

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Transport ajoute. Sera cree avec la commande.'),
                    backgroundColor: Colors.blue,
                  ),
                );
              }
            },
            child: Text('Creer'),
          ),
        ],
      ),
    );
  }
}
