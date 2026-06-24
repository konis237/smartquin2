import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/cash_register_history_model.dart';
import 'package:flutter_application_1/common/models/cash_register_model.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/common/models/client_payment_model.dart';
import 'package:flutter_application_1/common/models/commande.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/common/models/delivery_note_model.dart';
import 'package:flutter_application_1/common/models/expense_model.dart';
import 'package:flutter_application_1/common/models/inventory_model.dart';
import 'package:flutter_application_1/common/models/invoice_item_model.dart';
import 'package:flutter_application_1/common/models/invoice_model.dart';
import 'package:flutter_application_1/common/models/orange_money_sale_model.dart';
import 'package:flutter_application_1/common/models/order_item_model.dart';
import 'package:flutter_application_1/common/models/partner_account_movement_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_item_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/models/print_settings_model.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/common/models/proforma_item_model.dart';
import 'package:flutter_application_1/common/models/proforma_model.dart';
import 'package:flutter_application_1/common/models/proforma_settings_model.dart';
import 'package:flutter_application_1/common/models/stock_movement_model.dart';
import 'package:flutter_application_1/common/models/supplier_debt_model.dart';
import 'package:flutter_application_1/common/models/supplier_invoice_model.dart';
import 'package:flutter_application_1/common/models/supplier_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_item_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_model.dart';
import 'package:flutter_application_1/common/models/supplier_payment_model.dart';
import 'package:flutter_application_1/common/models/transaction.dart';
import 'package:flutter_application_1/common/models/transport_model.dart';
import 'package:flutter_application_1/common/models/user_model.dart';
import 'package:flutter_application_1/features/machine_setup/model/machine_config_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:isar/isar.dart';
import 'package:provider/provider.dart';

// ═══════════════════════════════════════════════════════════════════
// MODeLE LOCAL : resume d'un partenaire avec ses donnees agregees
// ═══════════════════════════════════════════════════════════════════

class _PartnerSummary {
  final PartnerModel partner;
  final int creditSalesCount;
  final double totalCredit;
  final double totalPaid;
  final double balance;
  final int movementsCount;
  final int paymentsCount;

  _PartnerSummary({
    required this.partner,
    required this.creditSalesCount,
    required this.totalCredit,
    required this.totalPaid,
    required this.balance,
    required this.movementsCount,
    required this.paymentsCount,
  });
}

// ═══════════════════════════════════════════════════════════════════
// MODeLE LOCAL : comparaison d'une table entre local et distant
// ═══════════════════════════════════════════════════════════════════

class _TableComparison {
  final String tableName;
  final String displayName;
  final int localCount;
  final int remoteCount;
  final bool isSynced;

  _TableComparison({
    required this.tableName,
    required this.displayName,
    required this.localCount,
    required this.remoteCount,
  }) : isSynced = localCount == remoteCount;

  int get diff => (remoteCount ?? 0) - (localCount ?? 0);
}

// ═══════════════════════════════════════════════════════════════════
// PAGE PRINCIPALE
// ═══════════════════════════════════════════════════════════════════

class PartnerSyncPage extends StatefulWidget {
  const PartnerSyncPage({super.key});

  @override
  State<PartnerSyncPage> createState() => _PartnerSyncPageState();
}

class _PartnerSyncPageState extends State<PartnerSyncPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Donnees partenaires
  List<_PartnerSummary> _summaries = [];
  bool _loadingPartners = true;

  // Comparaison BD
  List<_TableComparison> _comparisons = [];
  bool _loadingComparisons = false;
  bool _comparisonDone = false;
  Map<String, int>? _remoteCountsCache;

  // Sync partenaires
  bool _isSyncingPartners = false;
  String? _syncResult;

  // Filtre / recherche
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final Isar _isar = IsarService.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadPartners();
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // ─── Chargement partenaires ──────────────────────────────────────

  Future<void> _loadPartners() async {
    setState(() => _loadingPartners = true);
    try {
      final partners = await _isar.partnerModels.where().findAll();
      final creditSales = await _isar.partnerCreditSaleModels.where().findAll();
      final payments = await _isar.partnerPaymentModels.where().findAll();
      final movements = await _isar.partnerAccountMovementModels.where().findAll();

      final summaries = partners.map((partner) {
        final pSales = creditSales.where((s) => s.partnerId == partner.id).toList();
        final pPayments = payments.where((p) => p.partnerId == partner.id).toList();
        final pMovements = movements.where((m) => m.partnerId == partner.id).toList();

        final totalCredit = pSales.fold<double>(0, (acc, s) => acc + (s.montantTotal ?? 0));
        final totalPaid = pPayments.fold<double>(0, (acc, p) => acc + (p.montant ?? 0));

        return _PartnerSummary(
          partner: partner,
          creditSalesCount: pSales.length,
          totalCredit: totalCredit,
          totalPaid: totalPaid,
          balance: totalCredit - totalPaid,
          movementsCount: pMovements.length,
          paymentsCount: pPayments.length,
        );
      }).toList();

      // Tri : solde decroissant (ceux qui doivent le plus en premier)
      summaries.sort((a, b) => b.balance.compareTo(a.balance));

      setState(() {
        _summaries = summaries;
        _loadingPartners = false;
      });
    } catch (e) {
      setState(() => _loadingPartners = false);
      debugPrint('❌ Erreur chargement partenaires: $e');
    }
  }

  // ─── Comparaison BD (demande les comptages au serveur/client) ───

  Future<void> _requestComparison(NetworkService ns) async {
    if (!ns.isConnected) {
      _showSnack('Non connecte au reseau', Colors.orange);
      return;
    }

    setState(() {
      _loadingComparisons = true;
      _comparisonDone = false;
      _comparisons = [];
    });

    // Comptages locaux immediats
    final localCounts = await _getLocalCounts();

    // Demander les comptages distants via NetworkService
    // On enregistre un listener temporaire dans le NetworkService
    // puis on demande les comptages
    try {
      await ns.requestTableCountsForComparison((remoteCounts) async {
        if (!mounted) return;

        _remoteCountsCache = remoteCounts;
        final tableDisplayNames = {
          'PartnerModel': 'Partenaires',
          'PartnerCreditSaleModel': 'Ventes à credit',
          'PartnerCreditSaleItemModel': 'Articles ventes credit',
          'PartnerPaymentModel': 'Paiements partenaires',
          'PartnerAccountMovementModel': 'Mouvements de compte',
          'ClientModel': 'Clients',
          'ProductModel': 'Produits',
          'InvoiceModel': 'Factures',
          'InvoiceItemModel': 'Articles factures',
          'StockMovementModel': 'Mouvements stock',
          'ExpenseModel': 'Depenses',
          'SupplierModel': 'Fournisseurs',
          'TransactionModel': 'Transactions',
          'CommandeModel': 'Commandes',
          'OrderItemModel': 'Articles commandes',
          'UserModel': 'Utilisateurs',
          'CompanyModel': 'Entreprise',
          'DeliveryNoteModel': 'Bons de livraison',
          'CashRegisterModel': 'Caisse',
          'CashRegisterHistoryModel': 'Historique caisse',
          'ProformaModel': 'Proformas',
          'ProformaItemModel': 'Articles proforma',
          'ProformaSettingsModel': 'Parametres proforma',
          'PrintSettingsModel': 'Parametres impression',
          'OrangeMoneyInvoiceModel': 'Ventes Orange Money',
        };
        final comparisons = <_TableComparison>[];

        for (final entry in localCounts.entries) {
          final displayName = tableDisplayNames[entry.key] ?? entry.key;
          final remoteCount = remoteCounts[entry.key] ?? 0;
          comparisons.add(_TableComparison(
            tableName: entry.key,
            displayName: displayName,
            localCount: entry.value,
            remoteCount: remoteCount,
          ));
        }

        // Trier : non synchronises en premier
        comparisons.sort((a, b) {
          if (a.isSynced == b.isSynced) {
            return b.diff.abs().compareTo(a.diff.abs());
          }
          return a.isSynced ? 1 : -1;
        });

        setState(() {
          _comparisons = comparisons;
          _loadingComparisons = false;
          _comparisonDone = true;
        });
      });

      _showSnack('Demande de comparaison envoyee...', Colors.blue);
    } catch (e) {
      setState(() => _loadingComparisons = false);
      _showSnack('Erreur: $e', Colors.red);
    }
  }

  Future<Map<String, int>> _getLocalCounts() async {
    return {
      'PartnerModel': await _isar.partnerModels.count(),
      'PartnerCreditSaleModel': await _isar.partnerCreditSaleModels.count(),
      'PartnerCreditSaleItemModel': await _isar.partnerCreditSaleItemModels.count(),
      'PartnerPaymentModel': await _isar.partnerPaymentModels.count(),
      'PartnerAccountMovementModel': await _isar.partnerAccountMovementModels.count(),
      'ClientModel': await _isar.clientModels.count(),
      'ProductModel': await _isar.productModels.count(),
      'InvoiceModel': await _isar.invoiceModels.count(),
      'InvoiceItemModel': await _isar.invoiceItemModels.count(),
      'StockMovementModel': await _isar.stockMovementModels.count(),
      'ExpenseModel': await _isar.expenseModels.count(),
      'SupplierModel': await _isar.supplierModels.count(),
      'TransactionModel': await _isar.transactions.count(),
      'CommandeModel': await _isar.commandes.count(),
      'OrderItemModel': await _isar.orderItemModels.count(),
      'UserModel': await _isar.userModels.count(),
      'CompanyModel': await _isar.companyModels.count(),
      'DeliveryNoteModel': await _isar.deliveryNoteModels.count(),
      'CashRegisterModel': await _isar.cashRegisterModels.count(),
      'CashRegisterHistoryModel': await _isar.cashRegisterHistoryModels.count(),
      'MachineConfigModel': await _isar.machineConfigModels.count(),
      'InventoryModel': await _isar.inventoryModels.count(),
      'TransportModel': await _isar.transportModels.count(),
      'SupplierDebtModel': await _isar.supplierDebtModels.count(),
      'SupplierInvoiceModel': await _isar.supplierInvoiceModels.count(),
      'SupplierOrderModel': await _isar.supplierOrderModels.count(),
      'SupplierOrderItemModel': await _isar.supplierOrderItemModels.count(),
      'SupplierPaymentModel': await _isar.supplierPaymentModels.count(),
      'ClientDebtModel': await _isar.clientDebtModels.count(),
      'ClientPaymentModel': await _isar.clientPaymentModels.count(),
      // Nouvelles tables Proforma
      'ProformaModel': await _isar.proformaModels.count(),
      'ProformaItemModel': await _isar.proformaItemModels.count(),
      'ProformaSettingsModel': await _isar.proformaSettingsModels.count(),
      'PrintSettingsModel': await _isar.printSettingsModels.count(),
      'OrangeMoneyInvoiceModel': await _isar.orangeMoneyInvoiceModels.count(),
    };
  }

  // ─── Sync partenaires uniquement ────────────────────────────────

  Future<void> _syncPartnersOnly(NetworkService ns) async {
    if (!ns.isConnected) {
      _showSnack('Non connecté au réseau', Colors.orange);
      return;
    }

    setState(() {
      _isSyncingPartners = true;
      _syncResult = null;
    });

    try {
      await ns.runFullSyncForTables([
        'PartnerModel',
        'PartnerCreditSaleModel',
        'PartnerCreditSaleItemModel',
        'PartnerPaymentModel',
        'PartnerAccountMovementModel',
      ]);

      setState(() {
        _isSyncingPartners = false;
        _syncResult = '✅ Synchronisation partenaires terminée';
      });

      await _loadPartners();
      _showSnack(_syncResult!, Colors.green);
    } catch (e) {
      setState(() {
        _isSyncingPartners = false;
        _syncResult = '❌ Erreur: $e';
      });
      _showSnack(_syncResult!, Colors.red);
    }
  }

  Future<void> _syncSingleTable(NetworkService ns, String tableName) async {
    if (!ns.isConnected) {
      _showSnack('Non connecté', Colors.orange);
      return;
    }

    _showSnack('🔄 Sync $tableName...', Colors.blue);

    try {
      await ns.runFullSyncForTables([tableName]);
      _showSnack('✅ $tableName synchronisée', Colors.green);

      await _loadPartners();

      if (_comparisonDone) {
        await Future.delayed(const Duration(milliseconds: 600));
        await _requestComparison(ns);
      }
    } catch (e) {
      _showSnack('❌ Erreur: $e', Colors.red);
    }
  }

  void _showSnack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
    ));
  }

  // ═══════════════════════════════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Consumer<NetworkService>(
      builder: (context, ns, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F7F4),
          appBar: _buildAppBar(ns),
          body: Column(
            children: [
              _buildConnectionBanner(ns),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPartnersTab(ns),
                    _buildSyncTab(ns),
                    _buildComparisonTab(ns),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(NetworkService ns) {
    return AppBar(
      backgroundColor: const Color(0xFFF8F7F4),
      scrolledUnderElevation: 0,
      elevation: 0,
      title: const Text(
        'Partenaires & Sync',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 20,
          letterSpacing: -0.5,
        ),
      ),
      bottom: TabBar(
        controller: _tabController,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w400,
          fontSize: 13,
        ),
        labelColor: const Color(0xFF1A1A2E),
        unselectedLabelColor: const Color(0xFF9E9E9E),
        indicatorColor: const Color(0xFF4361EE),
        indicatorWeight: 3,
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.people_outline, size: 16),
                const SizedBox(width: 6),
                Text('Partenaires (${_summaries.length})'),
              ],
            ),
          ),
          const Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.sync, size: 16),
                SizedBox(width: 6),
                Text('Synchronisation'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.compare_arrows, size: 16),
                const SizedBox(width: 6),
                const Text('Comparaison'),
                if (_comparisonDone) ...[
                  const SizedBox(width: 4),
                  _buildUnsyncedBadge(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnsyncedBadge() {
    final unsyncedCount = _comparisons.where((c) => !c.isSynced).length;
    if (unsyncedCount == 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFEF4444),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$unsyncedCount',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildConnectionBanner(NetworkService ns) {
    if (ns.isConnected) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: const Color(0xFFFFF3CD),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, size: 14, color: Color(0xFF856404)),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Non connecte — synchronisation impossible',
              style: TextStyle(fontSize: 12, color: Color(0xFF856404)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
            ),
            child: const Text(
              'Configurer',
              style: TextStyle(fontSize: 12, color: Color(0xFF856404)),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // ONGLET 1 : PARTENAIRES
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildPartnersTab(NetworkService ns) {
    return RefreshIndicator(
      onRefresh: _loadPartners,
      color: const Color(0xFF4361EE),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Barre de recherche
          _buildSearchBar(),
          const SizedBox(height: 12),

          // Statistiques globales
          _buildGlobalStats(),
          const SizedBox(height: 16),

          // Liste des partenaires
          if (_loadingPartners)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(color: Color(0xFF4361EE)),
              ),
            )
          else if (_filteredSummaries.isEmpty)
            _buildEmptyState()
          else
            ..._filteredSummaries.map((s) => _buildPartnerCard(s, ns)),
        ],
      ),
    );
  }

  List<_PartnerSummary> get _filteredSummaries {
    if (_searchQuery.isEmpty) return _summaries;
    final q = _searchQuery.toLowerCase();
    return _summaries.where((s) {
      final name = (s.partner.nom ?? '').toLowerCase();
      final phone = (s.partner.telephone ?? '').toLowerCase();
      return name.contains(q) || phone.contains(q);
    }).toList();
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _searchQuery = v),
        decoration: InputDecoration(
          hintText: 'Rechercher un partenaire...',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          prefixIcon: Icon(Icons.search, color: Colors.grey.shade400, size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildGlobalStats() {
    final totalCredit = _summaries.fold<double>(0, (acc, s) => acc + s.totalCredit);
    final totalPaid = _summaries.fold<double>(0, (acc, s) => acc + s.totalPaid);
    final totalBalance = totalCredit - totalPaid;
    final withDebt = _summaries.where((s) => s.balance > 0).length;

    return Row(
      children: [
        _buildStatCard(
            'Total credit', _formatAmount(totalCredit), const Color(0xFF4361EE), Icons.credit_card),
        const SizedBox(width: 8),
        _buildStatCard('Total paye', _formatAmount(totalPaid), const Color(0xFF10B981),
            Icons.check_circle_outline),
        const SizedBox(width: 8),
        _buildStatCard(
            'Solde dû',
            _formatAmount(totalBalance),
            totalBalance > 0 ? const Color(0xFFEF4444) : const Color(0xFF10B981),
            Icons.account_balance_wallet_outlined),
        const SizedBox(width: 8),
        _buildStatCard(
            'En dette', '$withDebt', const Color(0xFFF59E0B), Icons.warning_amber_outlined),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPartnerCard(_PartnerSummary s, NetworkService ns) {
    final hasDebt = s.balance > 0;
    final progressValue = s.totalCredit > 0 ? (s.totalPaid / s.totalCredit).clamp(0.0, 1.0) : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasDebt ? const Color(0xFFEF4444).withOpacity(0.2) : Colors.grey.shade100,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        leading: _buildPartnerAvatar(s.partner.nom ?? '?'),
        title: Row(
          children: [
            Expanded(
              child: Text(
                s.partner.nom ?? 'Sans nom',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
            if (hasDebt)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _formatAmount(s.balance),
                  style: const TextStyle(
                    color: Color(0xFFEF4444),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              s.partner.telephone,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
            if (s.totalCredit > 0) ...[
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progressValue,
                  backgroundColor: Colors.grey.shade100,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    progressValue >= 1.0 ? const Color(0xFF10B981) : const Color(0xFF4361EE),
                  ),
                  minHeight: 4,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${(progressValue * 100).toStringAsFixed(0)}% rembourse',
                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
              ),
            ],
          ],
        ),
        children: [
          _buildPartnerDetails(s),
        ],
      ),
    );
  }

  Widget _buildPartnerAvatar(String name) {
    final initials = name.length >= 2 ? name.substring(0, 2).toUpperCase() : name.toUpperCase();
    final colors = [
      const Color(0xFF4361EE),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFFEF4444),
      const Color(0xFF8B5CF6),
    ];
    final colorIndex = name.codeUnitAt(0) % colors.length;

    return CircleAvatar(
      backgroundColor: colors[colorIndex].withOpacity(0.15),
      child: Text(
        initials,
        style: TextStyle(
          color: colors[colorIndex],
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildPartnerDetails(_PartnerSummary s) {
    return Column(
      children: [
        const Divider(height: 1),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildDetailChip(
              '${s.creditSalesCount} ventes credit',
              Icons.receipt_long_outlined,
              const Color(0xFF4361EE),
            ),
            const SizedBox(width: 8),
            _buildDetailChip(
              '${s.paymentsCount} paiements',
              Icons.payments_outlined,
              const Color(0xFF10B981),
            ),
            const SizedBox(width: 8),
            _buildDetailChip(
              '${s.movementsCount} mouvements',
              Icons.swap_horiz,
              const Color(0xFFF59E0B),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildAmountRow('Credit total', s.totalCredit, const Color(0xFF4361EE)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildAmountRow('Total paye', s.totalPaid, const Color(0xFF10B981)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildAmountRow('Solde restant', s.balance,
                  s.balance > 0 ? const Color(0xFFEF4444) : const Color(0xFF10B981)),
            ),
          ],
        ),
        ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 14, color: Colors.grey.shade400),
              const SizedBox(width: 4),
              Text(
                s.partner.adresse,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildDetailChip(String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountRow(String label, double amount, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          _formatAmount(amount),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: color,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(Icons.people_outline, size: 48, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Aucun partenaire trouve pour "$_searchQuery"'
                  : 'Aucun partenaire enregistre',
              style: TextStyle(color: Colors.grey.shade500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // ONGLET 2 : SYNCHRONISATION
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildSyncTab(NetworkService ns) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ── Statut connexion ────────────────────────────────────────
        _buildSyncStatusCard(ns),
        const SizedBox(height: 16),

        // ── Sync partenaires uniquement ─────────────────────────────
        _buildPartnerSyncCard(ns),
        const SizedBox(height: 16),

        // ── Tables partenaires detail ───────────────────────────────
        _buildPartnerTablesDetail(ns),
        const SizedBox(height: 16),

        // ── Sync globale ─────────────────────────────────────────────
        _buildGlobalSyncCard(ns),
        Consumer<NetworkService>(
          builder: (context, ns, _) => _buildSyncStatsWidget(ns),
        ),
      ],
    );
  }

  Widget _buildSyncStatsWidget(NetworkService ns) {
    if (ns.syncStats.isEmpty) return const SizedBox.shrink();

    final stats = ns.syncStats;
    final tables = stats.keys.toList();

    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Détail par table',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
          const Divider(height: 1),
          ...tables.map((table) {
            final s = stats[table]!;
            final ok = s['ackOk'] as int? ?? 0;
            final total = s['total'] as int? ?? 0;
            final errors = s['errors'] as int? ?? 0;
            final failedIds = s['failedIds'] as List? ?? [];
            final isDone = ok + errors == total;
            final hasError = errors > 0;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Icon(
                        isDone
                            ? (hasError ? Icons.warning_amber_rounded : Icons.check_circle)
                            : Icons.sync,
                        size: 16,
                        color: isDone
                            ? (hasError ? Colors.orange : const Color(0xFF10B981))
                            : const Color(0xFF4361EE),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(table, style: const TextStyle(fontSize: 13)),
                      ),
                      Text(
                        '$ok/$total',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: hasError ? Colors.orange : const Color(0xFF10B981),
                        ),
                      ),
                      if (hasError) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$errors err',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                // Afficher les IDs en erreur
                if (failedIds.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: 40, right: 16, bottom: 8),
                    child: Text(
                      'IDs échoués: ${failedIds.join(', ')}',
                      style: TextStyle(fontSize: 11, color: Colors.red.shade400),
                    ),
                  ),
                if (total > 0)
                  Padding(
                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: total > 0 ? ok / total : 0,
                        backgroundColor: Colors.grey.shade100,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          hasError ? Colors.orange : const Color(0xFF10B981),
                        ),
                        minHeight: 3,
                      ),
                    ),
                  ),
                const Divider(height: 1),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSyncStatusCard(NetworkService ns) {
    final color = ns.isConnected ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    final icon = ns.isConnected ? Icons.wifi : Icons.wifi_off;
    final title =
        ns.isConnected ? (ns.isServer ? 'Serveur actif' : 'Connecte au serveur') : 'Non connecte';
    final subtitle = ns.isConnected
        ? (ns.isServer
            ? '${ns.connectedClientsCount} client(s) · ${ns.localIp}:${ns.port}'
            : 'Serveur : ${ns.connectedServerIp}:${ns.port}')
        : 'Aucune synchronisation possible';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: color,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          if (ns.pendingChangesCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${ns.pendingChangesCount} en attente',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFF59E0B),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPartnerSyncCard(NetworkService ns) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4361EE).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.people_outline, color: Color(0xFF4361EE), size: 20),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sync partenaires',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        'Synchronise uniquement les donnees partenaires',
                        style: TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Tables concernees
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildTableTag('Partenaires', const Color(0xFF4361EE)),
                _buildTableTag('Ventes credit', const Color(0xFF8B5CF6)),
                _buildTableTag('Paiements', const Color(0xFF10B981)),
                _buildTableTag('Mouvements', const Color(0xFFF59E0B)),
                _buildTableTag('Articles credit', const Color(0xFFEF4444)),
              ],
            ),
            const SizedBox(height: 14),

            if (_syncResult != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _syncResult!.startsWith('✅')
                      ? const Color(0xFF10B981).withOpacity(0.08)
                      : const Color(0xFFEF4444).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _syncResult!,
                  style: TextStyle(
                    fontSize: 13,
                    color: _syncResult!.startsWith('✅')
                        ? const Color(0xFF10B981)
                        : const Color(0xFFEF4444),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed:
                    (!ns.isConnected || _isSyncingPartners) ? null : () => _syncPartnersOnly(ns),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4361EE),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                icon: _isSyncingPartners
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.sync, size: 18),
                label: Text(
                  _isSyncingPartners ? 'Synchronisation...' : 'Synchroniser les partenaires',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildPartnerTablesDetail(NetworkService ns) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detail par table partenaire',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(height: 12),
            _buildTableSyncRow(
              'PartnerModel',
              'Partenaires',
              Icons.people,
              const Color(0xFF4361EE),
              ns,
            ),
            _buildTableSyncRow(
              'PartnerCreditSaleModel',
              'Ventes à credit',
              Icons.receipt_long,
              const Color(0xFF8B5CF6),
              ns,
            ),
            _buildTableSyncRow(
              'PartnerCreditSaleItemModel',
              'Articles ventes credit',
              Icons.list_alt,
              const Color(0xFFEC4899),
              ns,
            ),
            _buildTableSyncRow(
              'PartnerPaymentModel',
              'Paiements',
              Icons.payments,
              const Color(0xFF10B981),
              ns,
            ),
            _buildTableSyncRow(
              'PartnerAccountMovementModel',
              'Mouvements de compte',
              Icons.swap_horiz,
              const Color(0xFFF59E0B),
              ns,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableSyncRow(
    String tableName,
    String displayName,
    IconData icon,
    Color color,
    NetworkService ns,
  ) {
    // Chercher dans les comparaisons si disponible
    final comparison = _comparisons.firstWhere(
      (c) => c.tableName == tableName,
      orElse: () => _TableComparison(
        tableName: tableName,
        displayName: displayName,
        localCount: 0,
        remoteCount: 0,
      ),
    );

    final hasComparison = _comparisonDone && _comparisons.any((c) => c.tableName == tableName);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              displayName,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
          if (hasComparison) ...[
            Text(
              'Local: ${comparison.localCount}',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
            const SizedBox(width: 6),
            if (!comparison.isSynced)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${comparison.diff > 0 ? '+' : ''}${comparison.diff}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFEF4444),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              const Icon(Icons.check_circle, size: 16, color: Color(0xFF10B981)),
            const SizedBox(width: 8),
          ],
          if (ns.isConnected)
            InkWell(
              onTap: () => _syncSingleTable(ns, tableName),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.sync, size: 12, color: color),
                    const SizedBox(width: 4),
                    Text(
                      'Sync',
                      style: TextStyle(
                        fontSize: 11,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGlobalSyncCard(NetworkService ns) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.sync_alt, color: Color(0xFF10B981), size: 20),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Synchronisation globale',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                      Text(
                        'Envoyer toutes les modifications en attente',
                        style: TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (ns.lastSyncTime != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Icon(Icons.access_time, size: 13, color: Colors.grey.shade400),
                    const SizedBox(width: 4),
                    Text(
                      'Derniere sync : ${_formatTime(ns.lastSyncTime!)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: (!ns.isConnected || ns.isSyncing) ? null : () => ns.syncNow(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                icon: ns.isSyncing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.sync_alt, size: 18),
                label: Text(
                  ns.isSyncing ? 'Synchronisation en cours...' : 'Forcer la synchronisation',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // ONGLET 3 : COMPARAISON BD
  // ═══════════════════════════════════════════════════════════════════

  Widget _buildComparisonTab(NetworkService ns) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ── Machine connectee ────────────────────────────────────────
        _buildConnectedMachinesCard(ns),
        const SizedBox(height: 16),

        // ── Bouton lancer comparaison ─────────────────────────────────
        _buildCompareButton(ns),
        const SizedBox(height: 16),

        // ── Resultats comparaison ────────────────────────────────────
        if (_loadingComparisons)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: Column(
                children: [
                  CircularProgressIndicator(color: Color(0xFF4361EE)),
                  SizedBox(height: 12),
                  Text(
                    'Comparaison en cours...',
                    style: TextStyle(color: Color(0xFF9E9E9E)),
                  ),
                ],
              ),
            ),
          )
        else if (_comparisonDone)
          _buildComparisonResults(ns)
        else
          _buildComparisonEmpty(),
      ],
    );
  }

  Widget _buildConnectedMachinesCard(NetworkService ns) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.devices, size: 16, color: Color(0xFF4361EE)),
                const SizedBox(width: 8),
                Text(
                  ns.isServer
                      ? 'Machines connectees (${ns.connectedClientsCount})'
                      : 'Machine connectee',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!ns.isConnected)
              const Text(
                'Aucune machine connectee',
                style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 13),
              )
            else if (ns.isServer) ...[
              // Liste des clients connectes
              if (ns.connectedClientsCount == 0)
                const Text(
                  'En attente de clients...',
                  style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 13),
                )
              else
                ...ns.connectedClientsInfo.map((client) {
                  final connectedAt = DateTime.tryParse(client['connectedAt'] as String);
                  return _buildMachineRow(
                    client['ip'] as String,
                    'Client',
                    const Color(0xFF4361EE),
                    connectedAt,
                  );
                }),
            ] else ...[
              // Client — afficher le serveur
              _buildMachineRow(
                ns.connectedServerIp,
                'Serveur',
                const Color(0xFF10B981),
                null,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMachineRow(String ip, String role, Color color, DateTime? connectedAt) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              role,
              style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            ip,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const Spacer(),
          if (connectedAt != null)
            Text(
              'Depuis ${_formatTime(connectedAt)}',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
            ),
        ],
      ),
    );
  }

  Widget _buildCompareButton(NetworkService ns) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: (!ns.isConnected || _loadingComparisons) ? null : () => _requestComparison(ns),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4361EE),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        icon: _loadingComparisons
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : const Icon(Icons.compare_arrows, size: 20),
        label: Text(
          _loadingComparisons
              ? 'Comparaison en cours...'
              : _comparisonDone
                  ? 'Relancer la comparaison'
                  : 'Comparer les bases de donnees',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
    );
  }

  Widget _buildComparisonEmpty() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(Icons.compare_arrows, size: 48, color: Colors.grey.shade200),
          const SizedBox(height: 12),
          Text(
            'Lancez une comparaison pour voir\nles differences entre les bases de donnees',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonResults(NetworkService ns) {
    final synced = _comparisons.where((c) => c.isSynced).length;
    final unsynced = _comparisons.where((c) => !c.isSynced).length;

    return Column(
      children: [
        // Resume
        Row(
          children: [
            Expanded(
              child: _buildComparisonStat(
                'Synchronisees',
                '$synced',
                const Color(0xFF10B981),
                Icons.check_circle_outline,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildComparisonStat(
                'Desynchronisees',
                '$unsynced',
                const Color(0xFFEF4444),
                Icons.sync_problem,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildComparisonStat(
                'Total tables',
                '${_comparisons.length}',
                const Color(0xFF4361EE),
                Icons.table_chart_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Bouton sync tout ce qui manque
        if (unsynced > 0)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            child: ElevatedButton.icon(
              onPressed: ns.isConnected ? () => _syncAllUnsynced(ns) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.sync_problem, size: 18),
              label: Text(
                'Synchroniser les $unsynced tables desynchronisees',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),

        // Liste des tables
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    const Expanded(
                      flex: 3,
                      child: Text(
                        'Table',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF9E9E9E),
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 60,
                      child: Text(
                        'Local',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF9E9E9E),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(
                      width: 60,
                      child: Text(
                        'Distant',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF9E9E9E),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(
                      width: 70,
                      child: Text(
                        ns.isConnected ? 'Action' : 'Statut',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF9E9E9E),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ..._comparisons.asMap().entries.map((entry) {
                final i = entry.key;
                final c = entry.value;
                return _buildComparisonRow(c, ns, isLast: i == _comparisons.length - 1);
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildComparisonStat(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Color(0xFF9E9E9E)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(_TableComparison c, NetworkService ns, {required bool isLast}) {
    final isPartnerTable = c.tableName.startsWith('Partner');

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Row(
                  children: [
                    if (isPartnerTable)
                      Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4361EE).withOpacity(0.5),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        margin: const EdgeInsets.only(right: 8),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.displayName,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isPartnerTable ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                          if (isPartnerTable)
                            const Text(
                              'Partenaire',
                              style: TextStyle(fontSize: 10, color: Color(0xFF4361EE)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 60,
                child: Text(
                  '${c.localCount}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(
                width: 60,
                child: Text(
                  '${c.remoteCount}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: c.isSynced ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(
                width: 70,
                child: c.isSynced
                    ? const Icon(Icons.check_circle, size: 18, color: Color(0xFF10B981))
                    : (ns.isConnected
                        ? InkWell(
                            onTap: () => _showMissingRecordsDialog(c, ns),
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF4444).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Voir',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFFEF4444),
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        : Text(
                            c.diff > 0 ? '+${c.diff}' : '${c.diff}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFEF4444),
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          )),
              ),
            ],
          ),
        ),
        if (!isLast) const Divider(height: 1, indent: 16),
      ],
    );
  }

  Future<void> _showMissingRecordsDialog(_TableComparison c, NetworkService ns) async {
    // diff > 0 : le distant a plus → on doit PULL
    // diff < 0 : nous avons plus → on doit PUSH
    final isPull = c.diff > 0;
    final count = c.diff.abs();
    final action = isPull ? 'Insérer' : 'Envoyer';
    final icon = isPull ? Icons.download_rounded : Icons.upload_rounded;
    final color = isPull ? const Color(0xFF4361EE) : const Color(0xFF10B981);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                c.displayName,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Résumé
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Local', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      Text('${c.localCount}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Distant', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      Text('${c.remoteCount}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    ],
                  ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isPull
                            ? '$count enregistrement(s) à récupérer'
                            : '$count enregistrement(s) à envoyer',
                        style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isPull ? '↓ $count' : '↑ $count',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isPull
                  ? 'Le serveur distant possède $count enregistrement(s) que vous n\'avez pas localement. Cliquez sur "$action" pour les récupérer.'
                  : 'Vous possédez $count enregistrement(s) que le serveur distant n\'a pas. Cliquez sur "$action" pour les envoyer.',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton.icon(
            icon: Icon(icon, size: 16),
            label: Text(action),
            style: FilledButton.styleFrom(backgroundColor: color),
            onPressed: () {
              Navigator.pop(ctx);
              _syncSingleTable(ns, c.tableName);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _syncAllUnsynced(NetworkService ns) async {
    if (!ns.isConnected) {
      _showSnack('Non connecte', Colors.red);
      return;
    }

    _showSnack('Lancement de la synchronisation complete...', Colors.blue);

    try {
      await ns.syncNow(); // Utilise la version robuste runFullSync()

      await Future.delayed(const Duration(seconds: 2));
      await _requestComparison(ns); // Rafraîchir la comparaison

      _showSnack('✅ Synchronisation complete lancee', Colors.green);
    } catch (e) {
      _showSnack('Erreur lors du sync complet: $e', Colors.red);
    }
  }

  // Future<void> _syncAllUnsynced(NetworkService ns) async {
  //   final unsyncedComparisons = _comparisons.where((c) => !c.isSynced).toList();
  //   if (unsyncedComparisons.isEmpty) return;

  //   // Separer les tables selon le sens de la difference
  //   final toPush = unsyncedComparisons.where((c) => c.diff < 0).toList(); // nous avons plus
  //   final toPull = unsyncedComparisons.where((c) => c.diff > 0).toList(); // le distant a plus

  //   try {
  //     int totalSent = 0;
  //     int pullRequests = 0;

  //     // ── PUSH : envoyer ce que nous avons en plus ──────────────────
  //     for (final comparison in toPush) {
  //       final missingCount = comparison.diff.abs();
  //       final result = await ns.syncTableByComparison(
  //         comparison.tableName,
  //         missingCount,
  //       );
  //       if (result['success'] == true) {
  //         totalSent += (result['count'] as int? ?? 0);
  //       }
  //     }

  //     // ── PULL : demander ce que le distant a en plus ───────────────
  //     if (toPull.isNotEmpty) {
  //       final pullTableNames = toPull.map((c) => c.tableName).toList();
  //       final localCounts = Map.fromEntries(
  //         toPull.map((c) => MapEntry(c.tableName, c.localCount)),
  //       );
  //       await ns.requestPullForTables(pullTableNames, localCounts);
  //       pullRequests = toPull.length;
  //     }

  //     // Feedback utilisateur
  //     String msg = '';
  //     if (totalSent > 0) msg += '⬆️ $totalSent enreg. pousses. ';
  //     if (pullRequests > 0) msg += '⬇️ Pull demande pour $pullRequests table(s).';
  //     if (msg.isEmpty) msg = '✅ Toutes les tables sont synchronisees';

  //     _showSnack(msg, Colors.green);

  //     await _loadPartners();

  //     // Attendre que les pulls soient traites avant de relancer la comparaison
  //     if (pullRequests > 0) {
  //       await Future.delayed(const Duration(seconds: 1));
  //     }

  //     await _requestComparison(ns);
  //   } catch (e) {
  //     _showSnack('Erreur: $e', Colors.red);
  //   }
  // }

  // ═══════════════════════════════════════════════════════════════════
  // HELPERS
  // ═══════════════════════════════════════════════════════════════════

  String _formatAmount(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K';
    }
    return amount.toStringAsFixed(0);
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}:'
        '${dt.second.toString().padLeft(2, '0')}';
  }
}
