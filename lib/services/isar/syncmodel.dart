import 'package:isar/isar.dart';
import 'package:uuid/uuid.dart';

/// Mixin pour ajouter les champs de synchronisation à tous les modeles
mixin SyncMixin {
  /// ID unique de synchronisation (UUID)
  /// Identique sur toutes les machines pour le même enregistrement
  late String syncId;

  /// Date de creation
  late DateTime createdAt;

  /// Date de derniere modification
  late DateTime updatedAt;

  /// Version pour resolution de conflits (incremente à chaque modification)
  late int version;

  /// A-t-il besoin d'être synchronise ?
  late bool needsSync;

  /// Derniere machine qui a modifie (ex: "PC-CAISSE-1")
  late String lastModifiedBy;

  /// Est-il supprime ? (soft delete pour la sync)
  @Index()
  late bool isDeleted;

  /// Initialiser les champs de sync pour un nouvel enregistrement
  void initSync(String machineId) {
    syncId = const Uuid().v4();
    createdAt = DateTime.now();
    updatedAt = DateTime.now();
    version = 1;
    needsSync = true;
    lastModifiedBy = machineId;
    isDeleted = false;
  }

  /// Mettre à jour les champs lors d'une modification
  void updateSync(String machineId) {
    updatedAt = DateTime.now();
    version += 1;
    needsSync = true;
    lastModifiedBy = machineId;
  }

  /// Marquer comme supprime
  void markDeleted(String machineId) {
    isDeleted = true;
    updateSync(machineId);
  }

  /// Marquer comme synchronise
  void markSynced() {
    needsSync = false;
  }

  /// Convertir les champs de sync en JSON
  Map<String, dynamic> syncToJson() => {
        'sync_id': syncId,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'version': version,
        'needs_sync': needsSync,
        'last_modified_by': lastModifiedBy,
        'is_deleted': isDeleted,
      };

  /// Charger les champs de sync depuis JSON
  void syncFromJson(Map<String, dynamic> json) {
    syncId = json['sync_id'];
    createdAt = DateTime.parse(json['created_at']);
    updatedAt = DateTime.parse(json['updated_at']);
    version = json['version'];
    needsSync = json['needs_sync'] ?? false;
    lastModifiedBy = json['last_modified_by'];
    isDeleted = json['is_deleted'] ?? false;
  }
}

// ==========================================
// EXEMPLE : PRODUCT MODEL AVEC SYNC
// ==========================================
@collection
class ProductModelSync with SyncMixin {
  Id id = Isar.autoIncrement;

  @override
  @Index()
  late String syncId; // ⭐ Pour retrouver sur les autres machines

  late String name;
  late double price;
  late double stock;
  late String category;
  late String? barcode;

  // ⭐ Champs de synchronisation
  @override
  late DateTime createdAt;
  @override
  late DateTime updatedAt;
  @override
  late int version;
  @override
  late bool needsSync;
  @override
  late String lastModifiedBy;
  @override
  @Index()
  late bool isDeleted;

  ProductModelSync();

  /// Convertir en JSON pour l'envoi reseau
  Map<String, dynamic> toJson() => {
        ...syncToJson(),
        'name': name,
        'price': price,
        'stock': stock,
        'category': category,
        'barcode': barcode,
      };

  /// Creer depuis JSON reçu du reseau
  static ProductModelSync fromJson(Map<String, dynamic> json) {
    final product = ProductModelSync()
      ..name = json['name']
      ..price = json['price']
      ..stock = json['stock']
      ..category = json['category']
      ..barcode = json['barcode'];

    product.syncFromJson(json);
    return product;
  }
}

// ==========================================
// EXPENSE MODEL AVEC SYNC
// ==========================================

@collection
class ExpenseModelSync with SyncMixin {
  Id id = Isar.autoIncrement;

  @override
  @Index()
  late String syncId;

  late String label;
  late double amount;
  late String category;
  late DateTime date;

  // Champs de synchronisation
  @override
  late DateTime createdAt;
  @override
  late DateTime updatedAt;
  @override
  late int version;
  @override
  late bool needsSync;
  @override
  late String lastModifiedBy;
  @override
  @Index()
  late bool isDeleted;

  ExpenseModelSync();

  Map<String, dynamic> toJson() => {
        ...syncToJson(),
        'label': label,
        'amount': amount,
        'category': category,
        'date': date.toIso8601String(),
      };

  static ExpenseModelSync fromJson(Map<String, dynamic> json) {
    final expense = ExpenseModelSync()
      ..label = json['label']
      ..amount = json['amount']
      ..category = json['category']
      ..date = DateTime.parse(json['date']);

    expense.syncFromJson(json);
    return expense;
  }
}

// ==========================================
// INVOICE MODEL AVEC SYNC
// ==========================================

@collection
class InvoiceModelSync with SyncMixin {
  Id id = Isar.autoIncrement;

  @override
  @Index()
  late String syncId;

  late String invoiceNumber;
  late DateTime date;
  late double totalAmount;
  late String customerName;
  late String? customerPhone;

  // Champs de synchronisation
  @override
  late DateTime createdAt;
  @override
  late DateTime updatedAt;
  @override
  late int version;
  @override
  late bool needsSync;
  @override
  late String lastModifiedBy;
  @override
  @Index()
  late bool isDeleted;

  InvoiceModelSync();

  Map<String, dynamic> toJson() => {
        ...syncToJson(),
        'invoice_number': invoiceNumber,
        'date': date.toIso8601String(),
        'total_amount': totalAmount,
        'customer_name': customerName,
        'customer_phone': customerPhone,
      };

  static InvoiceModelSync fromJson(Map<String, dynamic> json) {
    final invoice = InvoiceModelSync()
      ..invoiceNumber = json['invoice_number']
      ..date = DateTime.parse(json['date'])
      ..totalAmount = json['total_amount']
      ..customerName = json['customer_name']
      ..customerPhone = json['customer_phone'];

    invoice.syncFromJson(json);
    return invoice;
  }
}

// ==========================================
// STOCK MOVEMENT MODEL AVEC SYNC
// ==========================================

enum StockMovementType { entry, exit }

@collection
class StockMovementModelSync with SyncMixin {
  Id id = Isar.autoIncrement;

  @override
  @Index()
  late String syncId;

  late int productId;
  late String productSyncId; // ⭐ Pour retrouver le produit sur les autres machines
  @Enumerated(EnumType.name)
  late StockMovementType type;
  late double quantity;
  late String user;
  late DateTime date;

  // Champs de synchronisation
  @override
  late DateTime createdAt;
  @override
  late DateTime updatedAt;
  @override
  late int version;
  @override
  late bool needsSync;
  @override
  late String lastModifiedBy;
  @override
  @Index()
  late bool isDeleted;

  StockMovementModelSync();

  Map<String, dynamic> toJson() => {
        ...syncToJson(),
        'product_sync_id': productSyncId,
        'type': type.name,
        'quantity': quantity,
        'user': user,
        'date': date.toIso8601String(),
      };

  static StockMovementModelSync fromJson(Map<String, dynamic> json) {
    final movement = StockMovementModelSync()
      ..productSyncId = json['product_sync_id']
      ..type = StockMovementType.values.firstWhere(
        (e) => e.name == json['type'],
      )
      ..quantity = json['quantity']
      ..user = json['user']
      ..date = DateTime.parse(json['date']);

    movement.syncFromJson(json);
    return movement;
  }
}

// ==========================================
// GUIDE D'UTILISATION
// ==========================================

/// COMMENT UTILISER :
/// 
/// 1. CReATION D'UN NOUVEAU PRODUIT
/// ```dart
/// final product = ProductModelSync()
///   ..name = 'Marteau'
///   ..price = 5000
///   ..stock = 10
///   ..category = 'Outils';
/// 
/// product.initSync('PC-CAISSE-1'); // ⭐ Initialiser la sync
/// 
/// await isar.writeTxn(() async {
///   await isar.productModelSyncs.put(product);
/// });
/// ```
/// 
/// 2. MODIFICATION D'UN PRODUIT
/// ```dart
/// product.price = 6000;
/// product.updateSync('PC-CAISSE-1'); // ⭐ Marquer modifie
/// 
/// await isar.writeTxn(() async {
///   await isar.productModelSyncs.put(product);
/// });
/// ```
/// 
/// 3. SUPPRESSION D'UN PRODUIT
/// ```dart
/// product.markDeleted('PC-CAISSE-1'); // ⭐ Soft delete
/// 
/// await isar.writeTxn(() async {
///   await isar.productModelSyncs.put(product);
/// });
/// ```
/// 
/// 4. ReCUPeRER LES eLeMENTS À SYNCHRONISER
/// ```dart
/// final itemsToSync = await isar.productModelSyncs
///   .filter()
///   .needsSyncEqualTo(true)
///   .findAll();
/// ```
/// 
/// 5. MARQUER COMME SYNCHRONISe
/// ```dart
/// product.markSynced();
/// await isar.writeTxn(() async {
///   await isar.productModelSyncs.put(product);
/// });
/// ```