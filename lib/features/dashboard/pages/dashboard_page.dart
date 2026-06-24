import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/common/models/supplier_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_model.dart';
import 'package:flutter_application_1/common/models/transport_model.dart';
import 'package:flutter_application_1/common/repositories/company_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_order_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_purchase_pdf_provider.dart';
import 'package:flutter_application_1/common/repositories/transport_provider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/features/supplier_orders/pages/supplier_order_form_page.dart';
import 'package:flutter_application_1/services/isar/report_service.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../common/repositories/report_provider.dart';

class SupplierPurchaseTablePage extends StatefulWidget {
  const SupplierPurchaseTablePage({super.key});

  @override
  State<SupplierPurchaseTablePage> createState() => _SupplierPurchaseTablePageState();
}

class _SupplierPurchaseTablePageState extends State<SupplierPurchaseTablePage> {
  DateTime _startDate = DateTime.now().subtract(Duration(days: 30));
  DateTime _endDate = DateTime.now();
  int? _selectedSupplierId;
  String? _selectedSupplierName;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SupplierProvider>().loadSuppliers();
      context.read<TransportProvider>().loadAllTransports();
      context.read<SupplierOrderProvider>().loadAllOrders();
      _generateReport();
    });
  }

  void _showDeleteline(SupplierPurchaseReportLine line) async {
    debugPrint('🗑️ [Dashboard] Tentative suppression ligne: ${line.clientName}');

    // 1. Trouver la commande correspondante
    final orderProvider = context.read<SupplierOrderProvider>();
    final transport = context.read<TransportProvider>();
    await transport.loadAllTransports();
    await orderProvider.loadAllOrders();

    final commandes = orderProvider.orders;

    SupplierOrderModel? commandeToDelete;

    for (var commande in commandes) {
      await transport.loadTransport(commande.transportId!);
      TransportModel transportid = transport.selectedTransport!;

      if (commande.clientName == line.clientName &&
          _isSameDay(line.date, commande.createdAt) &&
          line.supplierName == commande.supplierName &&
          line.transport == transportid.cost) {
        commandeToDelete = commande;
        break;
      }
    }

    if (commandeToDelete == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Commande introuvable'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    debugPrint('📦 [Dashboard] Commande trouvee: ${commandeToDelete.orderNumber}');

    // 2. Confirmation
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.orange),
            const SizedBox(width: 8),
            const Text('Confirmer la suppression'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Commande: ${commandeToDelete!.orderNumber}'),
            Text('Client: ${commandeToDelete.clientName}'),
            Text('Montant: ${_formatMoney(commandeToDelete.subtotalClient)}'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.red[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cette action supprimera :\n• La commande\n• Les dettes client/fournisseur\n• Le transport lie',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red[700],
                      ),
                    ),
                  ),
                ],
              ),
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
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    // 3. Charger les items de la commande
    await orderProvider.loadOrderItems(commandeToDelete.id);
    final items = orderProvider.orderItems;

    debugPrint('📋 [Dashboard] ${items.length} items à supprimer');

    // 4. Supprimer la commande
    final success = await orderProvider.deleteOrder(commandeToDelete.id, items);

    if (!mounted) return;

    if (success) {
      // 5. Recharger le rapport pour mise à jour temps reel
      debugPrint('🔄 [Dashboard] Rechargement du rapport...');
      _generateReport();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Commande supprimee avec succes'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Erreur: ${orderProvider.error ?? "Suppression echouee"}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

// Helper pour comparer les dates
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
  }

  // ✅ FONCTION DE GeNeRATION PDF
  void _generatePdf() async {
    final reportProvider = context.read<ReportProvider>();
    final pdfProvider = context.read<SupplierPurchasePdfProvider>();

    final report = reportProvider.supplierPurchaseReport;

    if (report == null || report.lines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Aucune donnee à exporter'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Nom du fournisseur
    final supplierName = _selectedSupplierName ?? 'TOUS_FOURNISSEURS';
    final CompanyModel company = context.read<CompanyProvider>().company ?? CompanyModel();
    // Generer le PDF
    final pdfPath = await pdfProvider.generateSupplierPurchasePdf(
      report: report,
      supplierName: supplierName,
      startDate: _startDate,
      endDate: _endDate,
      company: company,
    );

    if (!mounted) return;

    if (pdfPath != null) {
      // Dialogue de succes
      showShadDialog(
        context: context,
        builder: (context) => ShadDialog(
          title: Row(
            children: [
              Icon(LucideIcons.circleCheck, color: Colors.green, size: 24),
              SizedBox(width: 8),
              Text('PDF Genere'),
            ],
          ),
          description: Text('Le rapport a ete exporte avec succes.'),
          actions: [
            ShadButton.outline(
              child: Text('Fermer'),
              onPressed: () => Navigator.pop(context),
            ),
            // ShadButton(
            //   child: Text('Ouvrir'),
            //   onPressed: () async {
            //     Navigator.pop(context);
            //     await OpenFile.open(pdfPath);
            //   },
            // ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pdfProvider.error ?? 'Erreur lors de la generation du PDF'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _generateReport() {
    if (_selectedSupplierId != null) {
      context.read<ReportProvider>().generateSupplierPurchaseReport(
            _startDate,
            _endDate,
            supplierId: _selectedSupplierId,
          );
    } else {
      context.read<ReportProvider>().generateSupplierPurchaseReport(
            _startDate,
            _endDate,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // EN-TÊTE
          Container(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Titre
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "etat des Achats chez les Fournisseurs",
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.slate700,
                              ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Vente en Gros & Detail des materiaux de construction',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.slate400,
                          ),
                        ),
                      ],
                    ),

                    // Selection periode
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: _selectPeriod,
                          icon: Icon(LucideIcons.calendar),
                          label: Text(
                            '${_formatDate(_startDate)} - ${_formatDate(_endDate)}',
                          ),
                        ),
                        SizedBox(width: 8),
                        ShadButton.outline(
                          onPressed: () {
                            context.read<ReportProvider>().generateSupplierPurchaseReport(
                                  _startDate,
                                  _endDate,
                                );
                          },
                          leading: Icon(LucideIcons.refreshCw),
                          child: Text(''),
                        ),
                        SizedBox(width: 8),
                        ShadButton(
                          onPressed: () => _showCreateDialog(context),
                          leading: Icon(LucideIcons.plus),
                          backgroundColor: AppColors.primary600,
                          pressedBackgroundColor: AppColors.primary500,
                          hoverBackgroundColor: AppColors.primary500,
                          child: Text("Commandes"),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 16),

                // Barre de recherche fournisseur
                Row(
                  children: [
                    // todo: bouton "Tous les fournisseurs"
                    SizedBox(
                      child: Consumer<SupplierPurchasePdfProvider>(
                        builder: (context, pdfProvider, _) {
                          if (pdfProvider.isGenerating) {
                            return ShadButton.outline(
                              onPressed: null,
                              leading: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              child: Text('Generation...'),
                            );
                          }

                          return ShadButton(
                            onPressed: _generatePdf,
                            leading: Icon(LucideIcons.fileDown),
                            backgroundColor: Colors.red[600],
                            pressedBackgroundColor: Colors.red[700],
                            hoverBackgroundColor: Colors.red[500],
                            child: Text('Export PDF'),
                          );
                        },
                      ),
                    ),
                    SizedBox(width: 16),
                    SizedBox(
                      height: 40,
                      child: Consumer<SupplierProvider>(
                        builder: (context, provider, _) {
                          return ShadSelect<SupplierModel>.withSearch(
                            minWidth: 300,
                            decoration: ShadDecoration(
                              color: AppColors.slate50,
                              border: ShadBorder.all(width: 2, color: AppColors.primary100),
                              secondaryFocusedBorder:
                                  ShadBorder.all(width: 2, color: AppColors.primary100),
                            ),
                            placeholder: const Text('Tous les fournisseurs'),
                            searchPlaceholder: const Text('Rechercher un fournisseur'),
                            onSearchChanged: (value) => provider.searchSuppliers(value),
                            onChanged: (SupplierModel? supplier) {
                              setState(() {
                                _selectedSupplierId = supplier?.id;
                                _selectedSupplierName = supplier?.name;
                              });
                              _generateReport();
                            },
                            options: [
                              // Option "Tous"

                              if (provider.suppliers.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 24),
                                  child: Text('Aucun fournisseur trouve'),
                                ),
                              ...provider.suppliers.map((supplier) {
                                return Offstage(
                                  offstage: !provider.suppliers.contains(supplier),
                                  child: ShadOption(
                                    value: supplier,
                                    child: Text(supplier.name),
                                  ),
                                );
                              }),
                            ],
                            selectedOptionBuilder: (context, supplier) => Text(supplier.name),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // TABLEAU
          Expanded(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.slate200, width: 1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Consumer<ReportProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return Center(child: CircularProgressIndicator());
                  }

                  final report = provider.supplierPurchaseReport;

                  if (report == null || report.lines.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.inbox, size: 64, color: AppColors.slate400),
                          SizedBox(height: 16),
                          Text(
                            'Aucun achat pour cette periode',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slate400,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  double transportTotal =
                      report.lines.fold<double>(0, (sum, item) => sum + item.transport);

                  return ShadTable.list(
                    header: const [
                      ShadTableCell.header(
                        child: Text('Date', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text('Client', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text('Designation', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        alignment: Alignment.centerRight,
                        child: Text('P.U', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        alignment: Alignment.centerRight,
                        child: Text('Qte', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        alignment: Alignment.centerRight,
                        child: Text('Montant', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        alignment: Alignment.centerRight,
                        child: Text('Trspt', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text('Fournisseur', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text('Bord_liv', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text('Vendeur', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text('Action', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                    columnSpanExtent: (index) {
                      if (index == 0) return const FixedTableSpanExtent(100); // Date
                      if (index == 1) return const FixedTableSpanExtent(120); // Client
                      if (index == 2) return const FixedTableSpanExtent(120); // Designation
                      if (index == 4) return const FixedTableSpanExtent(100); // Qte
                      if (index == 5) return const FixedTableSpanExtent(100); // Montant
                      if (index == 6) return const FixedTableSpanExtent(90); // Transport
                      if (index == 7) return const FixedTableSpanExtent(130); // Fournisseur
                      if (index == 8) return const FixedTableSpanExtent(100); // Bord_liv
                      if (index == 9) return const FixedTableSpanExtent(100); // Vendeur
                      if (index == 10) return const FixedTableSpanExtent(200); // Vendeur
                      return null;
                    },
                    footer: [
                      ShadTableCell.header(
                        child: Text(' ', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text(' ', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text(' ', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text(' ', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text(' ', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text(' ', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text(transportTotal.toString(),
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text(' ', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text(' ', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text(' ', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      ShadTableCell.header(
                        child: Text(' ', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                    children: report.lines
                        .map((line) => [
                              // Date
                              ShadTableCell(
                                child: Text(
                                  _formatDate(line.date),
                                  style: TextStyle(fontSize: 11, color: AppColors.slate600),
                                ),
                              ),
                              // Client
                              ShadTableCell(
                                child: Text(
                                  line.clientName,
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                                ),
                              ),
                              // Designation
                              ShadTableCell(
                                child: Text(
                                  line.designation,
                                  style: TextStyle(fontSize: 11),
                                ),
                              ),
                              // P.U
                              ShadTableCell(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  _formatMoney(line.unitPrice),
                                  style: TextStyle(fontSize: 11),
                                ),
                              ),
                              // Qte
                              ShadTableCell(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  line.quantity.toStringAsFixed(0),
                                  style: TextStyle(fontSize: 11),
                                ),
                              ),
                              // Montant
                              ShadTableCell(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  _formatMoney(line.amount),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green[700],
                                  ),
                                ),
                              ),
                              // Transport
                              ShadTableCell(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  _formatMoney(line.transport),
                                  style: TextStyle(fontSize: 11, color: Colors.orange[700]),
                                ),
                              ),
                              // Fournisseur
                              ShadTableCell(
                                child: Text(
                                  line.supplierName,
                                  style: TextStyle(fontSize: 11, color: AppColors.slate600),
                                ),
                              ),
                              // Bord_liv (Bon de livraison)
                              ShadTableCell(
                                child: Text(
                                  line.deliveryNote ?? '-',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary600,
                                  ),
                                ),
                              ),
                              // Vendeur
                              ShadTableCell(
                                child: Text(
                                  line.vendorName,
                                  style: TextStyle(fontSize: 11, color: AppColors.slate600),
                                ),
                              ),
                              ShadTableCell(
                                child: ShadButton(
                                  backgroundColor: AppColors.red600,
                                  onPressed: () => _showDeleteline(line),
                                  child: Text(
                                    'supprimer',
                                    style: TextStyle(
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ),
                            ])
                        .toList(),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _selectPeriod() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _generateReport();
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String _formatMoney(double amount) {
    final formatter = NumberFormat('#,###', 'fr_FR');
    return '${formatter.format(amount.round())} F';
  }

  void _showCreateDialog(BuildContext context) {
    showShadDialog(
      context: context,
      builder: (context) => ShadDialog(
        padding: EdgeInsets.all(10),
        title: const Text(
          'Ajouter une commande',
          style: TextStyle(color: AppColors.slate700, fontSize: 16),
        ),
        child: Material(
          child: SupplierOrderFormPage(
            onOrderCreated: () {
              // ✅ CALLBACK POUR RECHARGER LE RAPPORT
              debugPrint('🔄 [Dashboard] Rechargement apres creation commande...');
              if (mounted) {
                // Fermer le dialog

                // Recharger les donnees
                context.read<SupplierOrderProvider>().loadAllOrders();
                _generateReport();

                // Message de succes
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Commande creee avec succes'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
          ),
        ),
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => _loadInitialData(),
    );
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      context.read<SupplierProvider>().loadSuppliers(),
      context.read<SupplierOrderProvider>().loadAllOrders(),
      context.read<TransportProvider>().loadAllTransports(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SupplierPurchaseTablePage(),
    );
  }
}
