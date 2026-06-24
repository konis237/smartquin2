// lib/services/sync/intelligent_sync_service.dart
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
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:isar/isar.dart';

class IntelligentSyncService {
  final Isar _isar = IsarService.instance;

  /// Compare TOUTES les tables enregistrement par enregistrement
  Future<Map<String, List<int>>> compareWithServer(
    Map<String, int> serverCounts,
  ) async {
    final Map<String, List<int>> missingRecords = {};

    // Pour chaque table
    for (final tableName in serverCounts.keys) {
      final serverCount = serverCounts[tableName]!;
      final localRecords = await _getLocalRecordsIds(tableName);

      debugPrint('📊 $tableName : local=${localRecords.length}, serveur=$serverCount');

      if (localRecords.length < serverCount) {
        // On demande TOUS les IDs du serveur pour cette table
        missingRecords[tableName] = []; // Sera rempli par la reponse serveur
      }
    }

    return missingRecords;
  }

  Future<List<int>> _getLocalRecordsIds(String tableName) async {
    switch (tableName) {
      case 'PrintSettingsModel':
        return await _isar.printSettingsModels.where().idProperty().findAll();

      case 'CashRegisterHistoryModel':
        return await _isar.cashRegisterHistoryModels.where().idProperty().findAll();

      case 'ProformaModel':
        return await _isar.proformaModels.where().idProperty().findAll();

      case 'ProformaItemModel':
        return await _isar.proformaItemModels.where().idProperty().findAll();

      case 'ProformaSettingsModel':
        return await _isar.proformaSettingsModels.where().idProperty().findAll();

      case 'OrangeMoneyInvoiceModel':
        return await _isar.orangeMoneyInvoiceModels.where().idProperty().findAll();

      case 'TransactionModel':
        return await _isar.transactions.where().idProperty().findAll();

      case 'CommandeModel':
        return await _isar.commandes.where().idProperty().findAll();

      case 'ClientModel':
        return await _isar.clientModels.where().idProperty().findAll();

      case 'FournisseurModel':
        return await _isar.fournisseurs.where().idProperty().findAll();

      case 'ProductModel':
        return await _isar.productModels.where().idProperty().findAll();

      case 'InvoiceModel':
        return await _isar.invoiceModels.where().idProperty().findAll();

      case 'InvoiceItemModel':
        return await _isar.invoiceItemModels.where().idProperty().findAll();

      case 'StockMovementModel':
        return await _isar.stockMovementModels.where().idProperty().findAll();

      case 'ExpenseModel':
        return await _isar.expenseModels.where().idProperty().findAll();

      case 'CashRegisterModel':
        return await _isar.cashRegisterModels.where().idProperty().findAll();

      case 'InventoryModel':
        return await _isar.inventoryModels.where().idProperty().findAll();

      case 'PartnerCreditSaleItemModel':
        return await _isar.partnerCreditSaleItemModels.where().idProperty().findAll();

      case 'PartnerCreditSaleModel':
        return await _isar.partnerCreditSaleModels.where().idProperty().findAll();

      case 'PartnerAccountMovementModel':
        return await _isar.partnerAccountMovementModels.where().idProperty().findAll();

      case 'PartnerPaymentModel':
        return await _isar.partnerPaymentModels.where().idProperty().findAll();

      case 'PartnerModel':
        return await _isar.partnerModels.where().idProperty().findAll();

      case 'OrderItemModel':
        return await _isar.orderItemModels.where().idProperty().findAll();

      case 'ClientDebtModel':
        return await _isar.clientDebtModels.where().idProperty().findAll();

      case 'ClientPaymentModel':
        return await _isar.clientPaymentModels.where().idProperty().findAll();

      case 'SupplierDebtModel':
        return await _isar.supplierDebtModels.where().idProperty().findAll();

      case 'SupplierInvoiceModel':
        return await _isar.supplierInvoiceModels.where().idProperty().findAll();

      case 'SupplierModel':
        return await _isar.supplierModels.where().idProperty().findAll();

      case 'SupplierOrderItemModel':
        return await _isar.supplierOrderItemModels.where().idProperty().findAll();

      case 'SupplierOrderModel':
        return await _isar.supplierOrderModels.where().idProperty().findAll();

      case 'SupplierPaymentModel':
        return await _isar.supplierPaymentModels.where().idProperty().findAll();

      case 'TransportModel':
        return await _isar.transportModels.where().idProperty().findAll();

      case 'DeliveryNoteModel':
        return await _isar.deliveryNoteModels.where().idProperty().findAll();

      case 'CompanyModel':
        return await _isar.companyModels.where().idProperty().findAll();

      default:
        return [];
    }
  }
}
