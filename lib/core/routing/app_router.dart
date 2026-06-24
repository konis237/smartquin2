import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/features/authentifaction.dart/login_page.dart';
import 'package:flutter_application_1/features/authentifaction.dart/signup_page.dart';
import 'package:flutter_application_1/features/cash/pages/cash_history_page.dart';
import 'package:flutter_application_1/features/cash/pages/cash_page.dart';
import 'package:flutter_application_1/features/cash/pages/close_cash_page.dart';
import 'package:flutter_application_1/features/cash/pages/open_cash_page.dart';
import 'package:flutter_application_1/features/clients/pages/client_account_report_page.dart';
import 'package:flutter_application_1/features/clients/pages/client_list_page.dart';
import 'package:flutter_application_1/features/dashboard/pages/balance_report_page.dart';
import 'package:flutter_application_1/features/expenses/pages/add_expense_page.dart';
import 'package:flutter_application_1/features/expenses/pages/expense_list_page.dart';
import 'package:flutter_application_1/features/home/pages/home_page.dart';
import 'package:flutter_application_1/features/inventory/pages/inventory_details_page.dart';
import 'package:flutter_application_1/features/inventory/pages/inventory_page.dart';
import 'package:flutter_application_1/features/invoices/pages/invoice_details_page.dart';
import 'package:flutter_application_1/features/invoices/pages/invoice_list_page.dart';
import 'package:flutter_application_1/features/machine_setup/pages/diagnostics_page.dart';
import 'package:flutter_application_1/features/machine_setup/pages/select_machine_page.dart';
import 'package:flutter_application_1/features/machine_setup/pages/server_connection_page.dart';
import 'package:flutter_application_1/features/machine_setup/pages/welcome_page.dart';
import 'package:flutter_application_1/features/orders/pages/delivery_note_list_page.dart';
import 'package:flutter_application_1/features/pos/pages/pos_home_page.dart' show PosHomePage;
import 'package:flutter_application_1/features/products/pages/product_list_page.dart';
import 'package:flutter_application_1/features/reports/pages/client_debt_report_page.dart';
import 'package:flutter_application_1/features/reports/pages/reports_page.dart';
import 'package:flutter_application_1/features/reports/pages/sales_report_page.dart';
import 'package:flutter_application_1/features/reports/pages/stock_report_page.dart';
import 'package:flutter_application_1/features/settings/pages/printer_setup_page.dart';
import 'package:flutter_application_1/features/settings/pages/settings_page.dart';
import 'package:flutter_application_1/features/settings/pages/shop_settings_page.dart';
import 'package:flutter_application_1/features/setup/initial_role_setup_page.dart';
import 'package:flutter_application_1/features/stock/pages/stock_history_page.dart';
import 'package:flutter_application_1/features/stock/pages/stock_page.dart';
import 'package:flutter_application_1/features/supplier_orders/pages/supplier_order_detail_page.dart';
import 'package:flutter_application_1/features/supplier_orders/pages/supplier_order_form_page.dart';
import 'package:flutter_application_1/features/supplier_orders/pages/supplier_order_list_page.dart';
import 'package:flutter_application_1/features/suppliers/pages/supplier_account_report_page.dart';
import 'package:flutter_application_1/features/suppliers/pages/supplier_form_page.dart';
import 'package:flutter_application_1/features/suppliers/pages/supplier_list_page.dart';
import 'package:flutter_application_1/features/sync/pages/sync_page.dart';
import 'package:flutter_application_1/features/transport/pages/transport_management_page.dart';
import 'package:flutter_application_1/features/users/user_page.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class AppRouter {
  // ✨ Animation personnalisee premium (fade + slide)
  static CustomTransitionPage<T> pageBuilderWithTransition<T>({
    required Widget child,
    required GoRouterState state,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 280),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final fade = CurvedAnimation(parent: animation, curve: Curves.easeInOut);
        final slide = Tween<Offset>(
          begin: const Offset(0.04, 0.0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));

        return FadeTransition(
          opacity: fade,
          child: SlideTransition(position: slide, child: child),
        );
      },
    );
  }

  // ------------------------------------------------------------
  // ROUTER
  // ------------------------------------------------------------
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final authProvider = context.read<AuthProvider>();
      final isAuthenticated = authProvider.isAuthenticated;

      final isAuthRoute = state.matchedLocation == '/login' || state.matchedLocation == '/signup';

      // Si non authentifie et pas sur une route d'auth
      if (!isAuthenticated && !isAuthRoute) {
        return '/login';
      }

      // Si authentifie et sur une route d'auth
      if (isAuthenticated && isAuthRoute) {
        return '/';
      }

      return null;
    },
    routes: [
      // login
      GoRoute(
        path: '/initial-setup',
        builder: (context, state) => InitialRoleSetupPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginPage(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => SignupPage(),
      ),
      // ----------------------------------------------------------
      // 1. MACHINE SETUP (Configuration initiale)
      // ----------------------------------------------------------

      GoRoute(
        path: '/',
        name: 'welcome',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const WelcomePage(), state: state),
      ),

      GoRoute(
        path: '/clients',
        name: 'clients',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: ClientListPage(), state: state),
      ),

      GoRoute(
        path: '/clients/:id/account-report',
        name: 'client-account-report',
        pageBuilder: (context, state) {
          final clientId = int.parse(state.pathParameters['id']!);
          return pageBuilderWithTransition(
            child: ClientAccountReportPage(clientId: clientId),
            state: state,
          );
        },
      ),

      // ==================== FOURNISSEURS ====================
      GoRoute(
        path: '/suppliers',
        name: 'suppliers',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: SupplierListPage(), state: state),
      ),

      GoRoute(
        path: '/suppliers/new',
        name: 'supplier-new',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: SupplierFormPage(), state: state),
      ),

      GoRoute(
        path: '/suppliers/:id/edit',
        name: 'supplier-edit',
        pageBuilder: (context, state) {
          final supplierId = int.parse(state.pathParameters['id']!);
          return pageBuilderWithTransition(
            child: SupplierFormPage(supplierId: supplierId),
            state: state,
          );
        },
      ),

      GoRoute(
        path: '/suppliers/:id/account-report',
        name: 'supplier-account-report',
        pageBuilder: (context, state) {
          final supplierId = int.parse(state.pathParameters['id']!);
          return pageBuilderWithTransition(
            child: SupplierAccountReportPage(supplierId: supplierId),
            state: state,
          );
        },
      ),
      GoRoute(
        path: '/users',
        builder: (context, state) => UserManagementPage(),
      ),

      // ==================== COMMANDES FOURNISSEURS ====================
      GoRoute(
        path: '/supplier-orders',
        name: 'supplier-orders',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: SupplierOrderListPage(), state: state),
      ),

      GoRoute(
        path: '/supplier-orders/new',
        name: 'supplier-order-new',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: SupplierOrderFormPage(), state: state),
      ),

      GoRoute(
        path: '/supplier-orders/:id',
        name: 'supplier-order-detail',
        pageBuilder: (context, state) {
          final orderId = int.parse(state.pathParameters['id']!);
          return pageBuilderWithTransition(
            child: SupplierOrderDetailPage(orderId: orderId),
            state: state,
          );
        },
      ),

      GoRoute(
        path: '/supplier-orders/:id/edit',
        name: 'supplier-order-edit',
        pageBuilder: (context, state) {
          final orderId = int.parse(state.pathParameters['id']!);
          return pageBuilderWithTransition(
            child: SupplierOrderFormPage(orderId: orderId),
            state: state,
          );
        },
      ),

      // ==================== BONS DE COMMANDE ====================
      GoRoute(
        path: '/delivery-notes',
        builder: (context, state) => DeliveryNoteListPage(),
      ),

      // ==================== RAPPORTS ====================
      GoRoute(
        path: '/reports/balance',
        name: 'report-balance',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: BalanceReportPage(), state: state),
      ),

      GoRoute(
        path: '/reports/client-debts',
        name: 'report-client-debts',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: ClientDebtReportPage(), state: state),
      ),

      // ==================== TRANSPORT ====================
      GoRoute(
        path: '/transport',
        name: 'transport',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: TransportManagementPage(), state: state),
      ),
      GoRoute(
        path: '/machine-select',
        name: 'machine_select',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const SelectMachinePage(), state: state),
      ),

      GoRoute(
        path: '/server-connection',
        name: 'server_connection',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const ServerConnectionPage(), state: state),
      ),

      GoRoute(
        path: '/diagnostics',
        name: 'diagnostics',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const DiagnosticsPage(), state: state),
      ),

      // ----------------------------------------------------------
      // 2. HOME (Dashboard principal)
      // ----------------------------------------------------------
      GoRoute(
        path: '/home',
        name: 'home',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const HomePage(), state: state),
      ),

      // ----------------------------------------------------------
      // 3. POS (VENTE)
      // ----------------------------------------------------------
      GoRoute(
        path: '/pos',
        name: 'pos_home',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const PosHomePage(), state: state),
      ),

      // ----------------------------------------------------------
      // 4. PRODUITS
      // ----------------------------------------------------------
      GoRoute(
        path: '/products',
        name: 'products',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const ProductListPage(), state: state),
      ),

      // ----------------------------------------------------------
      // 5. STOCK
      // ----------------------------------------------------------
      GoRoute(
        path: '/stock',
        name: 'stock',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const StockPage(), state: state),
      ),

      GoRoute(
        path: '/stock/history/:productId',
        name: 'stock_history',
        pageBuilder: (context, state) {
          final productId = int.parse(state.pathParameters['productId']!);
          return pageBuilderWithTransition(
            child: StockHistoryPage(productId: productId),
            state: state,
          );
        },
      ),

      // ----------------------------------------------------------
      // 6. INVENTAIRE
      // ----------------------------------------------------------
      GoRoute(
        path: '/inventory',
        name: 'inventory',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const InventoryPage(), state: state),
      ),

      GoRoute(
        path: '/inventory/details/:id',
        name: 'inventory_details',
        pageBuilder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return pageBuilderWithTransition(
            child: InventoryDetailsPage(inventoryId: id),
            state: state,
          );
        },
      ),

      // ----------------------------------------------------------
      // 7. FACTURES / VENTES
      // ----------------------------------------------------------
      GoRoute(
        path: '/invoices',
        name: 'invoices',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const InvoiceListPage(), state: state),
      ),

      GoRoute(
        path: '/invoices/details/:id',
        name: 'invoice_details',
        pageBuilder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return pageBuilderWithTransition(
            child: InvoiceDetailsPage(invoiceId: id),
            state: state,
          );
        },
      ),

      // ----------------------------------------------------------
      // 8. CAISSE
      // ----------------------------------------------------------
      GoRoute(
        path: '/cash',
        name: 'cash_home',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const CashPage(), state: state),
      ),

      GoRoute(
        path: '/cash/open',
        name: 'cash_open',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const OpenCashPage(), state: state),
      ),

      GoRoute(
        path: '/cash/close',
        name: 'cash_close',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const CloseCashPage(), state: state),
      ),

      GoRoute(
        path: '/cash/history',
        name: 'cash_history',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const CashHistoryPage(), state: state),
      ),

      // ----------------------------------------------------------
      // 9. DePENSES
      // ----------------------------------------------------------
      GoRoute(
        path: '/expenses',
        name: 'expenses',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const ExpensesPage(), state: state),
      ),

      GoRoute(
        path: '/expenses/add',
        name: 'expense_add',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const AddExpensePage(), state: state),
      ),

      // ----------------------------------------------------------
      // 10. RAPPORTS
      // ----------------------------------------------------------
      GoRoute(
        path: '/reports',
        name: 'reports',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const ReportsPage(), state: state),
      ),

      GoRoute(
        path: '/reports/sales',
        name: 'sales_report',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const SalesReportPage(), state: state),
      ),

      GoRoute(
        path: '/reports/stock',
        name: 'stock_report',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const StockReportPage(), state: state),
      ),

      // ----------------------------------------------------------
      // 11. PARAMeTRES
      // ----------------------------------------------------------
      GoRoute(
        path: '/settings',
        name: 'settings',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const SettingsPage(), state: state),
      ),

      GoRoute(
        path: '/settings/printer',
        name: 'printer_setup',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const PrinterSetupPage(), state: state),
      ),

      GoRoute(
        path: '/settings/shop',
        name: 'shop_settings',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const ShopSettingsPage(), state: state),
      ),

      // ----------------------------------------------------------
      // 12. SYNCHRONISATION
      // ----------------------------------------------------------
      GoRoute(
        path: '/sync',
        name: 'sync',
        pageBuilder: (context, state) =>
            pageBuilderWithTransition(child: const SyncPage(), state: state),
      ),
    ],

    // Gestion des erreurs 404
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              '404 - Page non trouvee',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Route demandee: ${state.uri}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.go('/home'),
              icon: const Icon(Icons.home),
              label: const Text('Retour à l\'accueil'),
            ),
          ],
        ),
      ),
    ),
  );
}

// ----------------------------------------------------------
// HELPER POUR NAVIGATION FACILE
// ----------------------------------------------------------
extension AppRouterExtension on BuildContext {
  // Navigation vers les pages principales
  void goToHome() => go('/home');
  void goToPos() => go('/pos');
  void goToProducts() => go('/products');
  void goToStock() => go('/stock');
  void goToInvoices() => go('/invoices');
  void goToCash() => go('/cash');
  void goToExpenses() => go('/expenses');
  void goToReports() => go('/reports');
  void goToSettings() => go('/settings');
  void goToSync() => go('/sync');

  // Navigation avec parametres
  void goToProductEdit(int productId) => go('/products/edit/$productId');
  void goToInvoiceDetails(int invoiceId) => go('/invoices/details/$invoiceId');
  void goToStockHistory(int productId) => go('/stock/history/$productId');
  void goToInventoryDetails(int inventoryId) => go('/inventory/details/$inventoryId');
}
