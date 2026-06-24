import 'package:isar/isar.dart';

part 'sync_log_model.g.dart';

@collection
class SyncLogModel {
  Id id = Isar.autoIncrement;

  @Index()
  @Enumerated(EnumType.name)
  late SyncTable table;

  @Enumerated(EnumType.name)
  late SyncAction action;

  @Index()
  late int recordId;

  late String jsonData;

  @Index()
  late DateTime timestamp;

  @Index()
  late bool isSynced;

  late String deviceId;

  SyncLogModel();
}

enum SyncTable {
  TransactionModel,
  CommandeModel,
  ClientModel,
  SupplierModel,
  ProductModel,
  InvoiceModel,
  InvoiceItemModel,
  StockMovementModel,
  ExpenseModel,
  CashRegisterModel,
  MachineConfigModel,
  InventoryModel,
  PartnerCreditSaleItemModel,
  PartnerCreditSaleModel,
  PartnerAccountMovementModel,
  PartnerPaymentModel,
  PartnerModel,
  OrderItemModel,
  ClientDebtModel,
  ClientPaymentModel,
  SupplierDebtModel,
  SupplierInvoiceModel,
  SupplierOrderItemModel,
  SupplierOrderModel,
  SupplierPaymentModel,
  TransportModel,
  DeliveryNoteModel,
  CompanyModel,
  Client,
  Fournisseur,
  CashRegisterHistoryModel,
  ProformaModel,
  ProformaItemModel,
  ProformaSettingsModel,
  PrintSettingsModel,
  OrangeMoneyInvoiceModel,
  UserModel,
  SyncLogModel,
}

enum SyncAction {
  insert,

  update,
  delete,
}
