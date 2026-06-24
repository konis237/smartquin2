import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/repositories/PrivilegeProvider.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/common/repositories/cash_history_provider.dart';
import 'package:flutter_application_1/common/repositories/cash_register_provider.dart';
import 'package:flutter_application_1/common/repositories/client_account_pdf_provider.dart';
import 'package:flutter_application_1/common/repositories/client_debt_provider.dart';
import 'package:flutter_application_1/common/repositories/client_payment_provider.dart';
import 'package:flutter_application_1/common/repositories/client_provider.dart';
import 'package:flutter_application_1/common/repositories/company_provider.dart';
import 'package:flutter_application_1/common/repositories/delivery_note_provider.dart';
import 'package:flutter_application_1/common/repositories/expense_provider.dart';
import 'package:flutter_application_1/common/repositories/inventory_provider.dart';
import 'package:flutter_application_1/common/repositories/invoice_item_provider.dart';
import 'package:flutter_application_1/common/repositories/invoice_provider.dart';
import 'package:flutter_application_1/common/repositories/orange_money_provider.dart';
import 'package:flutter_application_1/common/repositories/partnerCreditSaleProvider.dart';
import 'package:flutter_application_1/common/repositories/partnerProvider.dart';
import 'package:flutter_application_1/common/repositories/partnerReportProvider.dart';
import 'package:flutter_application_1/common/repositories/pending_orders_provider.dart';
import 'package:flutter_application_1/common/repositories/product_provider.dart';
import 'package:flutter_application_1/common/repositories/proforma_provider.dart';
import 'package:flutter_application_1/common/repositories/proforma_settings_provider.dart';
import 'package:flutter_application_1/common/repositories/report_provider.dart';
import 'package:flutter_application_1/common/repositories/settings_provider.dart';
import 'package:flutter_application_1/common/repositories/stock_movement_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_account_pdf_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_debt_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_order_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_payment_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_purchase_pdf_provider.dart';
import 'package:flutter_application_1/common/repositories/transport_provider.dart';
import 'package:flutter_application_1/common/repositories/user_provider.dart';
import 'package:flutter_application_1/common/repositories/vente_ext_providers.dart';
import 'package:flutter_application_1/features/machine_setup/provider/machine_setup_provider.dart';
import 'package:flutter_application_1/services/isar/company_service.dart';
import 'package:flutter_application_1/services/isar/expense_service.dart';
import 'package:flutter_application_1/services/isar/inventory_service.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/isar/partnerPaymentProvider.dart';
import 'package:flutter_application_1/services/isar/product_service.dart';
import 'package:flutter_application_1/services/isar/vente_ext_services.dart';
import 'package:flutter_application_1/services/pdf/client_pdf.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:window_manager/window_manager.dart';

import 'core/routing/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await windowManager.ensureInitialized();
  FlutterError.onError = (FlutterErrorDetails details) {
    if (details.exception.toString().contains('printing')) {
      return; // Ignorer
    }
    FlutterError.presentError(details);
  };

  WindowOptions windowOptions = WindowOptions(
    size: Size(1366, 768),
    center: true,
    // maximumSize: Size(1366, 768),
    minimumSize: Size(1266, 760),
    windowButtonVisibility: true,
    // backgroundColor: Colors.white,
  );
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
    windowManager.setTitle('Gestion Quincaillerie');
  });
  final isar = await IsarService.openIsar();
  // On instancie le service ici
  final companyService = CompanyService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PendingOrdersProvider()),
        ChangeNotifierProvider(create: (_) => PrivilegeProvider()),
        ChangeNotifierProvider(create: (_) => NetworkService()),
        ChangeNotifierProvider(create: (_) => CashHistoryProvider(isar)),
        ChangeNotifierProvider(create: (_) => ProformaProvider(isar)),
        ChangeNotifierProvider(create: (_) => ProformaSettingsProvider(isar)),
        ChangeNotifierProvider(create: (_) => OrangeMoneyProvider(isar)),
        // Dans la liste des providers de MultiProvider
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        // Nouveaux providers Partenaires

        ChangeNotifierProvider(create: (_) => CompanyProvider(companyService)),
        ChangeNotifierProvider(
            create: (_) => ClientProvider2(ClientService2(isar), TransactionService(isar))),
        ChangeNotifierProvider(
            create: (_) => FournisseurProvider(FournisseurService(isar), TransactionService(isar))),
        ChangeNotifierProvider(create: (_) => CommandeProvider(CommandeService(isar))),
        ChangeNotifierProvider(create: (_) => TransactionProvider(TransactionService(isar))),
        ChangeNotifierProvider(create: (_) => PartnerProvider()),
        ChangeNotifierProvider(create: (_) => PartnerCreditSaleProvider()),
        ChangeNotifierProvider(create: (_) => PartnerPaymentProvider()),
        ChangeNotifierProvider(create: (_) => PartnerReportProvider()),
        // sync
        ChangeNotifierProvider(create: (_) => NetworkService()),
        ChangeNotifierProvider(create: (_) => ClientPdfProvider(ClientPdfService())),
        // bon de commande

        ChangeNotifierProvider(create: (_) => DeliveryNoteProvider()),
        // pdf rapport
        ChangeNotifierProvider(create: (_) => SupplierPurchasePdfProvider()),
        // login
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        // pdf fournisseur
        ChangeNotifierProvider(create: (_) => SupplierAccountPdfProvider()),
        // pdf client
        ChangeNotifierProvider(create: (_) => ClientAccountPdfProvider()),
        // NOUVEAUX - CLIENTS
        ChangeNotifierProvider(create: (_) => ClientProvider()),
        ChangeNotifierProvider(create: (_) => ClientDebtProvider()),
        ChangeNotifierProvider(create: (_) => ClientPaymentProvider()),

        // NOUVEAUX - FOURNISSEURS
        ChangeNotifierProvider(create: (_) => SupplierProvider()),
        ChangeNotifierProvider(create: (_) => SupplierDebtProvider()),
        ChangeNotifierProvider(create: (_) => SupplierPaymentProvider()),

        // NOUVEAUX - TRANSACTIONS
        ChangeNotifierProvider(create: (_) => SupplierOrderProvider()),
        ChangeNotifierProvider(create: (_) => TransportProvider()),

        // NOUVEAUX - RAPPORTS
        ChangeNotifierProvider(create: (_) => ReportProvider()),
        ChangeNotifierProvider(create: (_) => MachineSetupProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => InvoiceProvider()),
        ChangeNotifierProvider(create: (_) => InvoiceProvider()),
        ChangeNotifierProvider(
            create: (_) => InventoryProvider(
                  InventoryService(),
                  ProductService(),
                )),
        ChangeNotifierProvider(create: (_) => InvoiceItemProvider()),
        ChangeNotifierProvider(create: (_) => StockMovementProvider()),
        ChangeNotifierProvider(create: (_) => ExpenseProvider(ExpenseService())),
        ChangeNotifierProvider(create: (_) => CashRegisterProvider()),
      ],
      child: const QuincaillerieApp(),
    ),
  );
}

class QuincaillerieApp extends StatelessWidget {
  const QuincaillerieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ShadApp.custom(
      themeMode: ThemeMode.light,
      theme: ShadThemeData(
        brightness: Brightness.light,
        colorScheme: ShadSlateColorScheme.light(),
      ),
      darkTheme: ShadThemeData(
        brightness: Brightness.dark,
        colorScheme: ShadSlateColorScheme.dark(),
      ),
      appBuilder: (context) {
        return MaterialApp.router(
          routerConfig: AppRouter.router,
          theme: Theme.of(context),

          // ⭐ AJOUTER CES LIGNES
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('fr', 'FR'),
            Locale('en', 'US'),
          ],
          locale: const Locale('fr', 'FR'),

          builder: (context, child) {
            return ShadAppBuilder(child: child!);
          },
        );
      },
    );
  }
}
