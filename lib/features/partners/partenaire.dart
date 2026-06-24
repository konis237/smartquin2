import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_item_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/isar/partnerCreditSaleService.dart';
import 'package:flutter_application_1/services/isar/partnerPaymentService.dart';
import 'package:flutter_application_1/services/sync/sync_receive_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:intl/intl.dart';

class PartnerPaymentsLogsPage extends StatefulWidget {
  const PartnerPaymentsLogsPage({super.key});

  @override
  State<PartnerPaymentsLogsPage> createState() => _PartnerPaymentsLogsPageState();
}

class _PartnerPaymentsLogsPageState extends State<PartnerPaymentsLogsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final PartnerPaymentService _paymentService = PartnerPaymentService();
  final PartnerCreditSaleModel cccc = PartnerCreditSaleModel();
  final SyncTrackingService _syncService = SyncTrackingService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Versements & Logs'),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh_rounded),
              label: const Text("Reexecuter l'historique"),
              onPressed: () async {
                // 1. Confirmation (Action destructive/modificatrice)
                bool confirm = await _showConfirmDialog(context);
                if (!confirm) return;

                // 2. Instance du service
                final syncService = SyncReceiveService();

                // 3. Execution avec un petit loader
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(child: CircularProgressIndicator()),
                );

                final results = await syncService.replayLocalLogs();

                Navigator.pop(context); // Fermer le loader

                // 4. Feedback à l'utilisateur
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Termine : ${results['applied']} modifications reappliquees."),
                    backgroundColor: results['errors']! > 0 ? Colors.orange : Colors.green,
                  ),
                );
              },
            )
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.payment), text: 'Versements'),
            Tab(icon: Icon(Icons.sync), text: 'Credit'),
            Tab(icon: Icon(Icons.sync), text: 'Logs Sync'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          PaymentsTab(),
          PartnerCreditsTab(),
          SyncLogsTab(),
        ],
      ),
    );
  }

  Future<bool> _showConfirmDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              title: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.orange),
                  SizedBox(width: 10),
                  Text("Confirmation"),
                ],
              ),
              content: const Text(
                "Voulez-vous vraiment reexecuter tout l'historique des modifications ?\n\n"
                "Cette action va ecraser les donnees actuelles par celles contenues dans les logs.",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text("ANNULER", style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade700,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text("ReEXeCUTER"),
                ),
              ],
            );
          },
        ) ??
        false; // Retourne false si on clique en dehors de la boîte
  }
}

// ═══════════════════════════════════════════════════════════════════
// TAB 1: VERSEMENTS DES PARTENAIRES
// ═══════════════════════════════════════════════════════════════════

class PaymentsTab extends StatefulWidget {
  const PaymentsTab({super.key});

  @override
  State<PaymentsTab> createState() => _PaymentsTabState();
}

class _PaymentsTabState extends State<PaymentsTab> {
  final PartnerPaymentService _paymentService = PartnerPaymentService();
  List<PartnerPaymentModel> _allPayments = [];
  final Map<String, List<PartnerPaymentModel>> _groupedPayments = {};
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    setState(() => _isLoading = true);
    try {
      final payments = await _paymentService.getAllPayments();
      _allPayments = payments;
      _groupPaymentsByPartner(payments);
    } catch (e) {
      debugPrint('Erreur chargement versements: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _groupPaymentsByPartner(List<PartnerPaymentModel> payments) {
    _groupedPayments.clear();
    for (var payment in payments) {
      final key = payment.partnerName;
      if (!_groupedPayments.containsKey(key)) {
        _groupedPayments[key] = [];
      }
      _groupedPayments[key]!.add(payment);
    }
    setState(() {});
  }

  List<MapEntry<String, List<PartnerPaymentModel>>> get _filteredGroups {
    if (_searchQuery.isEmpty) {
      return _groupedPayments.entries.toList();
    }
    return _groupedPayments.entries
        .where((entry) => entry.key.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_allPayments.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Aucun versement enregistre', style: TextStyle(fontSize: 16)),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Barre de recherche
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Rechercher un partenaire...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[100],
            ),
            onChanged: (value) {
              setState(() => _searchQuery = value);
            },
          ),
        ),

        // Liste groupee
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadPayments,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filteredGroups.length,
              itemBuilder: (context, index) {
                final entry = _filteredGroups[index];
                final partnerName = entry.key;
                final payments = entry.value;
                final totalAmount = payments.fold<double>(
                  0.0,
                  (sum, p) => sum + p.montant,
                );

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue,
                      child: Text(
                        partnerName[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      partnerName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${payments.length} versement${payments.length > 1 ? 's' : ''} • Total: ${_formatCurrency(totalAmount)}',
                    ),
                    children: payments.map((payment) {
                      return _buildPaymentTile(payment);
                    }).toList(),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentTile(PartnerPaymentModel payment) {
    return ListTile(
      dense: true,
      leading: Icon(
        _getPaymentModeIcon(payment.modePaiement),
        color: Colors.green,
      ),
      title: Text(
        payment.numeroRecu,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat('dd/MM/yyyy HH:mm').format(payment.date),
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          if (payment.reference != null)
            Text(
              'Ref: ${payment.reference}',
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            _formatCurrency(payment.montant),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.green,
              fontSize: 14,
            ),
          ),
          Text(
            payment.modePaiement.name,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
        ],
      ),
      onTap: () => _showPaymentDetails(payment),
    );
  }

  void _showPaymentDetails(PartnerPaymentModel payment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(payment.numeroRecu),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Partenaire', payment.partnerName),
              _buildDetailRow('Date', DateFormat('dd/MM/yyyy HH:mm').format(payment.date)),
              _buildDetailRow('Montant', _formatCurrency(payment.montant)),
              _buildDetailRow('Mode', payment.modePaiement.name),
              if (payment.reference != null) _buildDetailRow('Reference', payment.reference!),
              const Divider(),
              _buildDetailRow('Solde avant', _formatCurrency(payment.soldeAvant)),
              _buildDetailRow('Solde apres', _formatCurrency(payment.soldeApres)),
              const Divider(),
              if (payment.userName != null) _buildDetailRow('Utilisateur', payment.userName!),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _confirmDeletePayment(payment);
            },
            child: const Text('Annuler', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _confirmDeletePayment(PartnerPaymentModel payment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmation'),
        content: Text(
          'Voulez-vous vraiment annuler ce versement de ${_formatCurrency(payment.montant)} ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Non'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deletePayment(payment.id);
            },
            child: const Text('Oui, annuler', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _deletePayment(int paymentId) async {
    try {
      await _paymentService.deletePayment(paymentId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Versement annule avec succes')),
      );
      _loadPayments();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  IconData _getPaymentModeIcon(PaymentMode mode) {
    switch (mode) {
      case PaymentMode.especes:
        return Icons.money;
      case PaymentMode.cheque:
        return Icons.receipt;
      case PaymentMode.virement:
        return Icons.account_balance;
      case PaymentMode.mobileMoney:
        return Icons.phone_android;
    }
  }

  String _formatCurrency(double amount) {
    return '${amount.toStringAsFixed(0)} FCFA';
  }
}

// ═══════════════════════════════════════════════════════════════════
// TAB 2: LOGS DE SYNCHRONISATION
// ═══════════════════════════════════════════════════════════════════

class SyncLogsTab extends StatefulWidget {
  const SyncLogsTab({super.key});

  @override
  State<SyncLogsTab> createState() => _SyncLogsTabState();
}

class _SyncLogsTabState extends State<SyncLogsTab> {
  final SyncTrackingService _syncService = SyncTrackingService();
  List<SyncLogModel> _allLogs = [];
  List<SyncLogModel> _filteredLogs = [];
  bool _isLoading = true;
  bool _showOnlyPending = false;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() => _isLoading = true);
    try {
      final logs = await _syncService.getAllLog();
      _allLogs = logs;
      _applyFilter();
    } catch (e) {
      debugPrint('Erreur chargement logs: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _applyFilter() {
    if (_showOnlyPending) {
      _filteredLogs = _allLogs.where((log) => !log.isSynced).toList();
    } else {
      _filteredLogs = _allLogs;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final pendingCount = _allLogs.where((log) => !log.isSynced).length;

    return Column(
      children: [
        // En-tête avec statistiques
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey[100],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatCard('Total', _allLogs.length.toString(), Colors.blue),
              _buildStatCard('En attente', pendingCount.toString(), Colors.orange),
              _buildStatCard(
                  'Synchronises', (_allLogs.length - pendingCount).toString(), Colors.green),
            ],
          ),
        ),

        // Filtre
        SwitchListTile(
          title: const Text('Afficher uniquement les logs en attente'),
          value: _showOnlyPending,
          onChanged: (value) {
            setState(() => _showOnlyPending = value);
            _applyFilter();
          },
        ),

        const Divider(height: 1),

        // Liste des logs
        Expanded(
          child: _filteredLogs.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('Aucun log à afficher', style: TextStyle(fontSize: 16)),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadLogs,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredLogs.length,
                    itemBuilder: (context, index) {
                      final log = _filteredLogs[index];
                      return _buildLogCard(log);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildLogCard(SyncLogModel log) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: log.isSynced ? Colors.green : Colors.orange,
          child: Icon(
            _getActionIcon(log.action),
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          '${log.table.name} #${log.recordId}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.edit, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  log.action.name.toUpperCase(),
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
                const SizedBox(width: 12),
                Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  DateFormat('dd/MM HH:mm').format(log.timestamp),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
            Text(
              'Device: ${log.deviceId}',
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
          ],
        ),
        trailing: Chip(
          label: Text(
            log.isSynced ? 'Sync' : 'Pending',
            style: const TextStyle(fontSize: 11),
          ),
          backgroundColor: log.isSynced ? Colors.green[100] : Colors.orange[100],
          padding: EdgeInsets.zero,
        ),
        onTap: () => _showLogDetails(log),
      ),
    );
  }

  void _showLogDetails(SyncLogModel log) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Log #${log.id}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLogDetailRow('Table', log.table.name),
              _buildLogDetailRow('Action', log.action.name),
              _buildLogDetailRow('Record ID', log.recordId.toString()),
              _buildLogDetailRow(
                  'Timestamp', DateFormat('dd/MM/yyyy HH:mm:ss').format(log.timestamp)),
              _buildLogDetailRow('Statut', log.isSynced ? 'Synchronise' : 'En attente'),
              _buildLogDetailRow('Device ID', log.deviceId),
              const Divider(),
              const Text(
                'Donnees JSON:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: SelectableText(
                  log.jsonData,
                  style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildLogDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  IconData _getActionIcon(SyncAction action) {
    switch (action) {
      case SyncAction.insert:
        return Icons.add;
      case SyncAction.update:
        return Icons.edit;
      case SyncAction.delete:
        return Icons.delete;
    }
  }
}

class PartnerCreditsTab extends StatefulWidget {
  const PartnerCreditsTab({super.key});

  @override
  State<PartnerCreditsTab> createState() => _PartnerCreditsTabState();
}

class _PartnerCreditsTabState extends State<PartnerCreditsTab> {
  final PartnerCreditSaleService _creditService = PartnerCreditSaleService();

  // Map qui regroupe : NomPartenaire -> Liste des Factures
  Map<String, List<PartnerCreditSaleModel>> _groupedCredits = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      // Recupere toutes les ventes à credit
      final allSales = await _creditService.getAllSales();

      // Groupement manuel par nom de partenaire
      final Map<String, List<PartnerCreditSaleModel>> groups = {};
      for (var sale in allSales) {
        if (!groups.containsKey(sale.partnerName)) {
          groups[sale.partnerName] = [];
        }
        groups[sale.partnerName]!.add(sale);
      }

      setState(() {
        _groupedCredits = groups;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Erreur: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_groupedCredits.isEmpty) return const Center(child: Text("Aucun credit trouve"));

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _groupedCredits.length,
        itemBuilder: (context, index) {
          String partnerName = _groupedCredits.keys.elementAt(index);
          List<PartnerCreditSaleModel> sales = _groupedCredits[partnerName]!;

          double totalDue = sales.fold(0, (sum, item) => sum + item.montantTotal);

          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 16),
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: Colors.orange[800],
                child: const Icon(Icons.person, color: Colors.white),
              ),
              title: Text(partnerName, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                '${sales.length} facture(s) • Total: ${totalDue.toStringAsFixed(0)} FCFA',
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
              ),
              children: sales.map((sale) => _buildInvoiceTile(sale)).toList(),
            ),
          );
        },
      ),
    );
  }

  // Widget pour chaque facture individuelle
  Widget _buildInvoiceTile(PartnerCreditSaleModel sale) {
    return FutureBuilder<List<PartnerCreditSaleItemModel>>(
      future: _creditService.getSaleItems(sale.id),
      builder: (context, snapshot) {
        final items = snapshot.data ?? [];

        return Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: Colors.grey[200]!)),
            color: Colors.grey[50],
          ),
          child: ExpansionTile(
            title: Text(
              sale.numeroFacture,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(sale.date)),
            trailing: Text(
              '${sale.montantTotal.toStringAsFixed(0)} FCFA',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            children: [
              if (snapshot.connectionState == ConnectionState.waiting)
                const LinearProgressIndicator(),
              ...items.map((item) => ListTile(
                    dense: true,
                    title: Text(item.productName),
                    subtitle:
                        Text('${item.quantite} x ${item.prixUnitaire.toStringAsFixed(0)} FCFA'),
                    trailing: Text(
                      '${item.total.toStringAsFixed(0)} FCFA',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  )),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
