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
import 'package:flutter_application_1/features/machine_setup/model/machine_config_model.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

class IsarService {
  static Isar? _isar;

  static Isar get instance {
    if (_isar == null) {
      throw Exception("Isar n'est pas initialise ! Appelle openIsar() dans main.");
    }
    return _isar!;
  }

  static Future<Isar> openIsar() async {
    if (_isar != null) return _isar!;

    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [
        UserPrivilegeModelSchema,
        PrintSettingsModelSchema,
        CashRegisterHistoryModelSchema,
        ProformaModelSchema,
        ProformaItemModelSchema,
        ProformaSettingsModelSchema,
        OrangeMoneyInvoiceModelSchema,
        TransactionSchema,
        CommandeSchema,
        ClientSchema,
        FournisseurSchema,
        ProductModelSchema,
        InvoiceModelSchema,
        InvoiceItemModelSchema,
        StockMovementModelSchema,
        ExpenseModelSchema,
        CashRegisterModelSchema,
        MachineConfigModelSchema,
        InventoryModelSchema,
        PartnerCreditSaleItemModelSchema,
        PartnerCreditSaleModelSchema,
        PartnerAccountMovementModelSchema,
        PartnerPaymentModelSchema,
        PartnerModelSchema,
        OrderItemModelSchema,
        ClientModelSchema,
        ClientDebtModelSchema,
        ClientPaymentModelSchema,
        SupplierDebtModelSchema,
        SupplierInvoiceModelSchema,
        SupplierModelSchema,
        SupplierOrderItemModelSchema,
        SupplierOrderModelSchema,
        SupplierPaymentModelSchema,
        TransportModelSchema,
        UserModelSchema,
        DeliveryNoteModelSchema,
        SyncLogModelSchema,
        CompanyModelSchema,
      ],
      directory: dir.path,
      inspector: true,
    );

    return _isar!;
  }

  static Future<void> closeIsar() async {
    await _isar?.close();
    _isar = null;
  }
}
