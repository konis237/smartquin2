import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/cash_register_history_model.dart';
import 'package:flutter_application_1/common/models/cash_register_model.dart';
import 'package:flutter_application_1/common/models/client.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/common/models/client_payment_model.dart';
import 'package:flutter_application_1/common/models/commande.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/common/models/delivery_note_model.dart';
import 'package:flutter_application_1/common/models/expense_model.dart';
import 'package:flutter_application_1/common/models/fournisseur.dart';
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
import 'package:flutter_application_1/common/models/privilege_model.dart';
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
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/common/models/transaction.dart';
import 'package:flutter_application_1/common/models/transport_model.dart';
import 'package:flutter_application_1/common/models/user_model.dart';
import 'package:flutter_application_1/common/repositories/PrivilegeProvider.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/features/Dashboard.dart';
import 'package:flutter_application_1/features/InvoiceDseign/InvoiceDesignerPage.dart';
import 'package:flutter_application_1/features/cash/pages/cash_page.dart';
import 'package:flutter_application_1/features/clients/pages/client_list_page.dart';
import 'package:flutter_application_1/features/dashboard/pages/balance_report_page.dart';
import 'package:flutter_application_1/features/dashboard/pages/dashboard_page.dart';
import 'package:flutter_application_1/features/debug/database_inspector_page.dart';
import 'package:flutter_application_1/features/debug/debug_logger.dart';
import 'package:flutter_application_1/features/expenses/pages/expense_list_page.dart';
import 'package:flutter_application_1/features/home/pages/company_settings_screen.dart';
import 'package:flutter_application_1/features/home/pages/import.dart';
import 'package:flutter_application_1/features/home/pages/reset.dart';
import 'package:flutter_application_1/features/home/widget/Liens.dart';
import 'package:flutter_application_1/features/invoices/pages/invoice_list_page.dart';
import 'package:flutter_application_1/features/machine_setup/model/machine_config_model.dart';
import 'package:flutter_application_1/features/orange%20money/OrangeMoneyPage.dart';
import 'package:flutter_application_1/features/orders/pages/delivery_note_list_page.dart';
import 'package:flutter_application_1/features/partners/pages/partners_dashboard_page.dart';
import 'package:flutter_application_1/features/partners/partenaire.dart';
import 'package:flutter_application_1/features/partners/partenairesyn.dart';
import 'package:flutter_application_1/features/pos/pages/pos_home_page.dart';
import 'package:flutter_application_1/features/privillege/privilleg_management.dart';
import 'package:flutter_application_1/features/products/pages/product_list_page.dart';
import 'package:flutter_application_1/features/proforma/proforma_edit.dart';
import 'package:flutter_application_1/features/reports/pages/reports_page.dart';
import 'package:flutter_application_1/features/stock/pages/stock_page.dart';
import 'package:flutter_application_1/features/supplier_orders/pages/supplier_order_list_page.dart';
import 'package:flutter_application_1/features/suppliers/pages/supplier_list_page.dart';
import 'package:flutter_application_1/features/sync/pages/sync_page.dart';
import 'package:flutter_application_1/features/users/user_page.dart';
import 'package:flutter_application_1/features/vente_ext.dart/achat/etat_achats_page.dart';
import 'package:flutter_application_1/features/vente_ext.dart/clients/gestion_clients.dart';
import 'package:flutter_application_1/features/vente_ext.dart/fournisseurs/gestion_fournisseurs.dart';
import 'package:flutter_application_1/features/vente_ext.dart/transaction/gestion_partenaires_page.dart';
import 'package:flutter_application_1/features/vente_ext.dart/transaction/gestion_transactions_page.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── Index des pages ─────────────────────────────────────────────────────────
// 0  Dashboard
// 1  POS / Vente
// 2  Produits
// 3  Stock
// 4  Factures
// 5  Caisse
// 6  Depenses
// 7  Rapports
// 8  Parametres (AnimatedAdaptiveContainer)
// 9  Sync reseau
// 10 Clients (ancien)
// 11 Fournisseurs (ancien)
// 12 DashboardPage
// 13 BalanceReport
// 14 Utilisateurs
// 15 Bons de livraison
// 16 Commandes fournisseur
// 17 Partenaires dashboard
// 18 Reset DB
// 19 Export/Import DB
// 20 Parametres compagnie
// 21 Gestion clients ext.
// 22 Gestion fournisseurs ext.
// 23 etat achats
// 24 Gestion transactions
// 25 Gestion partenaires
// 26 Invoice Designer
// 27 Orange Money
// 28 Proforma Layout
// 29 Partner Payments Logs
// 30 Partner Sync
// 31 Isar DB Stats
// 32 Console (debug)
// 33 DatabaseInspectorPage (debug)

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _autoConnectToServer();
    });
  }

  Future<void> _autoConnectToServer() async {
    final networkService = context.read<NetworkService>();
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString('device_role');

    if (role == 'server') {
      await networkService.startServer(port: 8888);
      debugPrint('✅ Serveur demarre automatiquement');
    } else if (role != null && role.startsWith('client')) {
      final serverIp = prefs.getString('server_ip');
      if (serverIp != null) {
        await networkService.connectToServer(serverIp, port: 8888);
        debugPrint('✅ Connexion automatique au serveur $serverIp');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Consumer<AuthProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = provider.currentUser;

          if (user == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(LucideIcons.userX, size: 120, color: AppColors.orange500),
                  const SizedBox(height: 16),
                  const Text('Aucun utilisateur connecte'),
                  const SizedBox(height: 36),
                  ShadButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('Se connecter'),
                  ),
                ],
              ),
            );
          }

          return BuildDashbord(user: user);
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Dashboard principal
// ─────────────────────────────────────────────────────────────────────────────

class BuildDashbord extends StatefulWidget {
  final UserModel user;
  const BuildDashbord({super.key, required this.user});

  @override
  State<BuildDashbord> createState() => _BuildDashbordState();
}

class _BuildDashbordState extends State<BuildDashbord> {
  int _selectedIndex = 0;
  bool _isVisible = true;
  bool _isExpanded = true;
  double _drawerWidth = 160;
  bool _devModeUnlocked = false;
  Future<void> _toggleDrawer() async {
    setState(() {
      _isExpanded = !_isExpanded;
      _drawerWidth = _isExpanded ? 160 : 72;
    });
    if (_isExpanded) {
      await Future.delayed(const Duration(milliseconds: 200));
    } else {
      await Future.delayed(const Duration(milliseconds: 50));
    }
    setState(() => _isVisible = _isExpanded);
  }

  List<Widget> get _pages => [
        // Ta liste complete des pages (0 à 33)
        Dashboard(), // 0
        PosHomePage(), // 1
        ProductListPage(), // 2
        StockPage(), // 3
        InvoiceListPage(), // 4
        CashPage(), // 5
        ExpensesPage(), // 6
        ReportsPage(), // 7
        AnimatedAdaptiveContainer(), // 8
        SyncPage(), // 9
        ClientListPage(), // 10
        SupplierListPage(), // 11
        DashboardPage(), // 12
        BalanceReportPage(), // 13
        UserManagementPage(), // 14
        DeliveryNoteListPage(), // 15
        SupplierOrderListPage(), // 16
        PartnersDashboardPage(), // 17
        ResetDatabasePage(), // 18
        ExportImportDatabasePage(), // 19
        CompanySettingsScreen(), // 20
        GestionClientsPage(), // 21
        GestionFournisseursPage(), // 22
        EtatAchatsPage(), // 23
        GestionTransactionsPage(), // 24
        GestionPartenairesPage(), // 25
        InvoiceDesignerPage(), // 26
        OrangeMoneyPage(), // 27
        ProformaLayoutEditorPage(), // 28
        PartnerPaymentsLogsPage(), // 29
        PartnerSyncPage(), // 30
        IsarDatabaseStatsPage(), // 31
        ConsoleApp(), // 32
        PrivilegeManagementPage(), // 33
        DatabaseInspectorPage(), // 34
      ];

  // ── Deverrouillage mode developpeur ──────────────────────────────────────

  Future<void> _requestDevPassword() async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Row(
          children: [
            Icon(LucideIcons.terminal, color: AppColors.orange500, size: 20),
            SizedBox(width: 8),
            Text('Mode Developpeur', style: TextStyle(color: Colors.white, fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Entrez le mot de passe developpeur :',
                style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              obscureText: true,
              autofocus: true,
              style: const TextStyle(color: Colors.white, fontFamily: 'monospace'),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF2A2A2A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                hintText: '••••••••',
                hintStyle: const TextStyle(color: Colors.white24),
              ),
              onSubmitted: (_) => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler', style: TextStyle(color: Colors.white38)),
          ),
          ShadButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (controller.text == 'konis1') {
        setState(() => _devModeUnlocked = true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(LucideIcons.terminal, color: Colors.white, size: 16),
                  SizedBox(width: 8),
                  Text('Mode developpeur active'),
                ],
              ),
              backgroundColor: Color(0xFF2ECC71),
              duration: Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Mot de passe incorrect'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
    controller.dispose();
  }

  void _onItemTapped(int index) => setState(() => _selectedIndex = index);

  // ====================== VeRIFICATION SIMPLE ======================
  bool hasPrivilege(AppPrivilege privilege) {
    final provider = context.watch<PrivilegeProvider>();
    final auth = context.watch<AuthProvider>();

    // L'ADMIN A TOUT
    if (auth.isAdmin) return true;

    return provider.hasPrivilege(widget.user.id, privilege);
  }

  @override
  void initState() {
    super.initState();
    // Charger les privileges de l'utilisateur
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PrivilegeProvider>().loadCurrentUserPrivileges(widget.user);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AnimatedContainer(
          width: _drawerWidth,
          duration: const Duration(milliseconds: 200),
          color: AppColors.backgroundColor,
          child: Column(
            children: [
              _buildDrawerHeader(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  children: _buildDynamicMenu(),
                ),
              ),
              if (_isVisible) PiedsDrawer(user: widget.user),
            ],
          ),
        ),
        Expanded(child: _pages[_selectedIndex]),
      ],
    );
  }

  // ====================== MENU DYNAMIQUE SIMPLE ======================
  List<Widget> _buildDynamicMenu() {
    final List<Widget> menu = [];

    // ==================== VENTES ====================
    menu.add(_sectionLabel('VENTES'));
    if (hasPrivilege(AppPrivilege.pointDeVente)) {
      menu.add(_navItem(icon: LucideIcons.shoppingCart, label: 'Point de Vente', index: 1));
    }
    if (hasPrivilege(AppPrivilege.factures)) {
      menu.add(_navItem(icon: LucideIcons.fileText, label: 'Factures', index: 4));
    }
    if (hasPrivilege(AppPrivilege.caisse)) {
      menu.add(_navItem(icon: LucideIcons.wallet, label: 'Caisse', index: 5));
    }
    if (hasPrivilege(AppPrivilege.orangeMoney)) {
      menu.add(_navItem(icon: LucideIcons.smartphone, label: 'Orange Money', index: 27));
    }
    if (hasPrivilege(AppPrivilege.partenaires)) {
      menu.add(_navItem(icon: LucideIcons.users, label: 'Partenaires', index: 17));
    }

    // ==================== SYNCHRONISATION ====================
    if (hasPrivilege(AppPrivilege.syncReseau)) {
      menu.add(_sectionLabel('SYNCHRONISATION'));
      menu.add(_navItem(icon: LucideIcons.refreshCcw, label: 'Sync reseau', index: 9));
    }

    // ==================== GESTION ====================
    if (hasPrivilege(AppPrivilege.dashboard) ||
        hasPrivilege(AppPrivilege.produits) ||
        hasPrivilege(AppPrivilege.stock)) {
      menu.add(_sectionLabel('GESTION'));
      if (hasPrivilege(AppPrivilege.dashboard)) {
        menu.add(_navItem(icon: LucideIcons.layoutDashboard400, label: 'Dashboard', index: 0));
      }
      if (hasPrivilege(AppPrivilege.produits)) {
        menu.add(_navItem(icon: LucideIcons.package, label: 'Produits', index: 2));
      }
      if (hasPrivilege(AppPrivilege.stock)) {
        menu.add(_navItem(icon: LucideIcons.layers, label: 'Stock', index: 3));
      }
      if (hasPrivilege(AppPrivilege.depenses)) {
        menu.add(_navItem(icon: LucideIcons.trendingDown, label: 'Depenses', index: 6));
      }
    }

    // ==================== PARTENAIRES ====================
    if (hasPrivilege(AppPrivilege.gestionClients) ||
        hasPrivilege(AppPrivilege.gestionFournisseurs)) {
      menu.add(_sectionLabel('PARTENAIRES'));
      if (hasPrivilege(AppPrivilege.gestionClients)) {
        menu.add(_navItem(icon: LucideIcons.contact, label: 'Clients', index: 21));
      }
      if (hasPrivilege(AppPrivilege.gestionFournisseurs)) {
        menu.add(_navItem(icon: LucideIcons.store, label: 'Fournisseurs', index: 22));
      }
      if (hasPrivilege(AppPrivilege.transactions)) {
        menu.add(_navItem(icon: LucideIcons.store, label: 'Transactions', index: 24));
      }
      if (hasPrivilege(AppPrivilege.cliFour)) {
        menu.add(_navItem(icon: LucideIcons.store, label: 'Cli/Four', index: 25));
      }
      if (hasPrivilege(AppPrivilege.etatAchats)) {
        menu.add(_navItem(icon: LucideIcons.shoppingBag, label: 'etat achats', index: 23));
      }
      if (hasPrivilege(AppPrivilege.etatAchats)) {
        menu.add(_navItem(icon: LucideIcons.shoppingBag, label: 'reset', index: 18));
        menu.add(_navItem(icon: LucideIcons.shoppingBag, label: 'import', index: 19));
      }
    }

    // ==================== PARAMeTRES ====================
    if (hasPrivilege(AppPrivilege.utilisateurs) || hasPrivilege(AppPrivilege.compagnie)) {
      menu.add(_sectionLabel('PARAMeTRES'));
      if (hasPrivilege(AppPrivilege.utilisateurs)) {
        menu.add(_navItem(icon: LucideIcons.personStanding, label: 'Utilisateurs', index: 14));
        menu.add(_navItem(icon: LucideIcons.userCheck100, label: 'Privileges', index: 33));
      }
      if (hasPrivilege(AppPrivilege.compagnie)) {
        menu.add(_navItem(icon: LucideIcons.building2, label: 'Compagnie', index: 20));
      }
      if (hasPrivilege(AppPrivilege.proforma)) {
        menu.add(_navItem(icon: LucideIcons.building2, label: 'Proforma', index: 28));
      }
      menu.add(_navItem(icon: LucideIcons.terminal, label: 'Sync', index: 30, devMode: true));
      menu.add(_navItem(icon: LucideIcons.terminal, label: 'DatabasE', index: 34, devMode: true));
    }

    // Mode Developpeur
    menu.add(_devModeButton());
    if (_devModeUnlocked) {
      menu.add(const SizedBox(height: 8));
      menu.add(_sectionLabel('DeVELOPPEUR', color: AppColors.orange500));
      menu.add(_navItem(icon: LucideIcons.terminal, label: 'Console', index: 32, devMode: true));
    }

    // Si aucun element (securite)
    if (menu.length == 1) {
      menu.add(
        const Padding(
          padding: EdgeInsets.all(30),
          child: Center(
            child: Text(
              "Aucun privilege disponible\nContactez l'administrateur",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    return menu;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Widgets helpers
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildDrawerHeader() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          if (_isVisible) ...[
            const Entete(),
            const Spacer(),
          ],
          ShadButton.ghost(
            padding: EdgeInsets.zero,
            width: 32,
            height: 32,
            onPressed: _toggleDrawer,
            child: Icon(
              _isExpanded ? LucideIcons.chevronsLeft : LucideIcons.chevronsRight,
              size: 14,
              color: AppColors.textsecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label, {Color? color}) {
    if (!_isVisible) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Divider(color: color ?? AppColors.textsecondary.withOpacity(0.2), height: 1),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 14, 8, 4),
      child: Text(
        label,
        style: TextStyle(
          color: color ?? AppColors.textsecondary,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    required int index,
    bool devMode = false,
  }) {
    final selected = _selectedIndex == index;
    final itemColor = devMode ? AppColors.orange500 : AppColors.textprimary;

    return LiensDashbord(
      leading: icon,
      title: _isVisible ? label : '',
      selected: selected,
      onTap: () => _onItemTapped(index),
    );
  }

  /// Bouton pour acceder au mode developpeur (admin seulement)
  Widget _devModeButton() {
    if (_devModeUnlocked) {
      // Bouton pour reverrouiller
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: ShadButton.outline(
          width: double.infinity,
          height: 32,
          onPressed: () => setState(() => _devModeUnlocked = false),
          leading: Icon(LucideIcons.lockOpen, size: 12, color: AppColors.orange500),
          child: _isVisible
              ? const Text('Dev ON', style: TextStyle(fontSize: 11, color: AppColors.orange500))
              : const SizedBox.shrink(),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ShadButton.ghost(
        width: double.infinity,
        height: 32,
        onDoubleTap: _requestDevPassword,
        child: const SizedBox.shrink(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Pied du drawer
// ─────────────────────────────────────────────────────────────────────────────

class PiedsDrawer extends StatelessWidget {
  final UserModel user;
  const PiedsDrawer({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          ShadBadge(
            backgroundColor: const Color.fromARGB(255, 6, 103, 148).withOpacity(0.1),
            foregroundColor: AppColors.primary500,
            child: Text(
              _getUserRole(user.role),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
                overflow: TextOverflow.clip,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            user.name,
            style: const TextStyle(color: AppColors.textprimary, fontSize: 14),
            overflow: TextOverflow.ellipsis,
          ),
          ShadButton.ghost(
            padding: const EdgeInsets.all(8),
            leading: const Icon(LucideIcons.logOut, size: 14),
            child: const Text(
              'Deconnexion',
              style: TextStyle(color: AppColors.textsecondary, fontSize: 12),
            ),
            onPressed: () {
              context.read<AuthProvider>().logout();
            },
          ),
        ],
      ),
    );
  }

  String _getUserRole(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Administrateur';
      case UserRole.cashier:
        return 'Caissier';
      case UserRole.manager:
        return 'Gestionnaire';
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// En-tête du drawer
// ─────────────────────────────────────────────────────────────────────────────

class Entete extends StatelessWidget {
  const Entete({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShadButton(
          padding: EdgeInsets.zero,
          height: 28,
          width: 28,
          backgroundColor: Colors.transparent,
          child: const Text(
            'S',
            style: TextStyle(
              color: AppColors.textHeading,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(width: 4),
        const Text(
          'Manager',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Page statistiques Isar
// ─────────────────────────────────────────────────────────────────────────────

class IsarDatabaseStatsPage extends StatefulWidget {
  const IsarDatabaseStatsPage({super.key});

  @override
  State<IsarDatabaseStatsPage> createState() => _IsarDatabaseStatsPageState();
}

class _IsarDatabaseStatsPageState extends State<IsarDatabaseStatsPage> {
  Map<String, int> _tableStats = {};
  Map<String, double> _tableSizes = {};
  bool _isLoading = true;
  String _dbPath = '';
  double _totalDbSize = 0;
  String _sortBy = 'count';
  bool _sortDescending = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    try {
      final stats = <String, int>{};
      final isar = await IsarService.openIsar();
      _dbPath = isar.directory ?? '';

      stats['PrintSettings'] = await isar.printSettingsModels.count();
      stats['CashRegisterHistory'] = await isar.cashRegisterHistoryModels.count();
      stats['Proforma'] = await isar.proformaModels.count();
      stats['ProformaItem'] = await isar.proformaItemModels.count();
      stats['ProformaSettings'] = await isar.proformaSettingsModels.count();
      stats['OrangeMoneyInvoice'] = await isar.orangeMoneyInvoiceModels.count();
      stats['Transaction'] = await isar.transactions.count();
      stats['Commande'] = await isar.commandes.count();
      stats['Client'] = await isar.clients.count();
      stats['Fournisseur'] = await isar.fournisseurs.count();
      stats['Product'] = await isar.productModels.count();
      stats['Invoice'] = await isar.invoiceModels.count();
      stats['InvoiceItem'] = await isar.invoiceItemModels.count();
      stats['StockMovement'] = await isar.stockMovementModels.count();
      stats['Expense'] = await isar.expenseModels.count();
      stats['CashRegister'] = await isar.cashRegisterModels.count();
      stats['MachineConfig'] = await isar.machineConfigModels.count();
      stats['Inventory'] = await isar.inventoryModels.count();
      stats['PartnerCreditSaleItem'] = await isar.partnerCreditSaleItemModels.count();
      stats['PartnerCreditSale'] = await isar.partnerCreditSaleModels.count();
      stats['PartnerAccountMovement'] = await isar.partnerAccountMovementModels.count();
      stats['PartnerPayment'] = await isar.partnerPaymentModels.count();
      stats['Partner'] = await isar.partnerModels.count();
      stats['OrderItem'] = await isar.orderItemModels.count();
      stats['ClientModel'] = await isar.clientModels.count();
      stats['ClientDebt'] = await isar.clientDebtModels.count();
      stats['ClientPayment'] = await isar.clientPaymentModels.count();
      stats['SupplierDebt'] = await isar.supplierDebtModels.count();
      stats['SupplierInvoice'] = await isar.supplierInvoiceModels.count();
      stats['SupplierModel'] = await isar.supplierModels.count();
      stats['SupplierOrderItem'] = await isar.supplierOrderItemModels.count();
      stats['SupplierOrder'] = await isar.supplierOrderModels.count();
      stats['SupplierPayment'] = await isar.supplierPaymentModels.count();
      stats['Transport'] = await isar.transportModels.count();
      stats['User'] = await isar.userModels.count();
      stats['DeliveryNote'] = await isar.deliveryNoteModels.count();
      stats['SyncLog'] = await isar.syncLogModels.count();
      stats['Company'] = await isar.companyModels.count();

      if (_dbPath.isNotEmpty) {
        final dbFile = File('$_dbPath/default.isar');
        if (await dbFile.exists()) {
          _totalDbSize = (await dbFile.length()) / (1024 * 1024);
        }
      }

      final totalCount = stats.values.fold<int>(0, (s, c) => s + c);
      final sizes = <String, double>{};
      if (totalCount > 0) {
        stats.forEach((key, count) {
          sizes[key] = _totalDbSize * count / totalCount;
        });
      }

      setState(() {
        _tableStats = stats;
        _tableSizes = sizes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    }
  }

  List<MapEntry<String, int>> _getSortedStats() {
    final entries = _tableStats.entries.toList();
    switch (_sortBy) {
      case 'count':
        entries.sort(
            (a, b) => _sortDescending ? b.value.compareTo(a.value) : a.value.compareTo(b.value));
      case 'size':
        entries.sort((a, b) {
          final sA = _tableSizes[a.key] ?? 0;
          final sB = _tableSizes[b.key] ?? 0;
          return _sortDescending ? sB.compareTo(sA) : sA.compareTo(sB);
        });
      case 'name':
        entries.sort((a, b) => _sortDescending ? b.key.compareTo(a.key) : a.key.compareTo(b.key));
    }
    return entries;
  }

  void _changeSortBy(String key) {
    setState(() {
      if (_sortBy == key) {
        _sortDescending = !_sortDescending;
      } else {
        _sortBy = key;
        _sortDescending = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final sorted = _getSortedStats();
    final totalCount = _tableStats.values.fold<int>(0, (s, c) => s + c);
    final nonEmpty = _tableStats.values.where((c) => c > 0).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques Base de Donnees'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStats,
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Resume global
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _summaryCard('Taille totale', '${_totalDbSize.toStringAsFixed(2)} MB',
                              Icons.storage, Colors.blue),
                          _summaryCard('Tables', '$nonEmpty / ${_tableStats.length}',
                              Icons.table_chart, Colors.green),
                          _summaryCard('Total lignes', _fmt(totalCount), Icons.format_list_numbered,
                              Colors.orange),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Chemin: $_dbPath', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                // En-têtes tri
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
                  ),
                  child: Row(
                    children: [
                      Expanded(flex: 3, child: _sortHeader('Nom de la table', 'name')),
                      Expanded(flex: 2, child: _sortHeader('Nombre', 'count')),
                      Expanded(flex: 2, child: _sortHeader('Taille est.', 'size')),
                    ],
                  ),
                ),
                // Liste
                Expanded(
                  child: ListView.builder(
                    itemCount: sorted.length,
                    itemBuilder: (_, i) {
                      final entry = sorted[i];
                      final size = _tableSizes[entry.key] ?? 0;
                      final pct = totalCount > 0 ? entry.value / totalCount * 100 : 0.0;
                      return _tableTile(entry.key, entry.value, size, pct);
                    },
                  ),
                ),
                if (_totalDbSize > 100)
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.amber.shade100,
                    child: Row(
                      children: [
                        const Icon(Icons.warning, color: Colors.orange),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('⚠️ Base de donnees volumineuse',
                                  style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(
                                'Verifiez les tables avec le plus de donnees. '
                                'Considerez l\'archivage des anciennes donnees.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(title, style: const TextStyle(fontSize: 12), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sortHeader(String label, String key) {
    final active = _sortBy == key;
    return InkWell(
      onTap: () => _changeSortBy(key),
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
                color: active ? Theme.of(context).primaryColor : null,
              )),
          if (active)
            Icon(
              _sortDescending ? Icons.arrow_downward : Icons.arrow_upward,
              size: 16,
              color: Theme.of(context).primaryColor,
            ),
        ],
      ),
    );
  }

  Widget _tableTile(String name, int count, double size, double pct) {
    final empty = count == 0;
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        color: empty ? Colors.grey.shade50 : null,
      ),
      child: ListTile(
        dense: true,
        leading: CircleAvatar(
          backgroundColor: empty ? Colors.grey : _colorForPct(pct),
          child: Text(_initials(name),
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
        title: Text(name,
            style: TextStyle(
              fontWeight: empty ? FontWeight.normal : FontWeight.w500,
              color: empty ? Colors.grey : null,
            )),
        subtitle: count > 0
            ? LinearProgressIndicator(
                value: pct / 100,
                backgroundColor: Colors.grey.shade200,
                color: _colorForPct(pct),
                minHeight: 4,
              )
            : null,
        trailing: SizedBox(
          width: 200,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(
                width: 90,
                child: Text(_fmt(count),
                    textAlign: TextAlign.right,
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: empty ? Colors.grey : Colors.black87)),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 70,
                child: Text(size > 0 ? '${size.toStringAsFixed(1)} MB' : '-',
                    textAlign: TextAlign.right,
                    style: TextStyle(color: empty ? Colors.grey : Colors.blue, fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _initials(String name) {
    final words = name.split(RegExp(r'(?=[A-Z])'));
    return words.length >= 2
        ? '${words[0][0]}${words[1][0]}'.toUpperCase()
        : name.substring(0, 2).toUpperCase();
  }

  Color _colorForPct(double pct) {
    if (pct > 20) return Colors.red;
    if (pct > 10) return Colors.orange;
    if (pct > 5) return Colors.amber;
    return Colors.green;
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}
