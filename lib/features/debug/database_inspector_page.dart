import 'dart:convert';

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
import 'package:flutter_application_1/features/machine_setup/model/machine_config_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:isar/isar.dart';

// ═══════════════════════════════════════════════════════════════
// UTILITAIRE : DeTECTION & CORRECTION D'ENCODAGE
// ═══════════════════════════════════════════════════════════════

class EncodingUtils {
  /// Detecte si une chaîne contient des caracteres mal encodes
  /// (sequences UTF-8 interpretees en Latin-1 ou caracteres de remplacement)
  static bool hasBrokenEncoding(String? value) {
    if (value == null || value.isEmpty) return false;

    // Patterns typiques d'un double-encodage UTF-8→Latin-1
    // ex: "e" → "Ã©", "e" → "Ã¨", "à" → "Ã ", "ê" → "Ãª", "ô" → "Ã´", etc.
    final brokenPatterns = RegExp(
      r'Ã©|Ã¨|Ã |Ãª|Ã®|Ã´|Ã»|Ã§|Ã‰|Ã€|ÃŠ|Ã™|Ã"|Ã‡|â€™|â€œ|â€|Â°|Â«|Â»'
      r'|[\xc0-\xc5][\x80-\xbf]' // sequences Latin-1 brutes
      r'|\xef\xbf\xbd', // caractere de remplacement UTF-8 (�)
      caseSensitive: true,
    );
    return brokenPatterns.hasMatch(value);
  }

  static String attemptFix(String value) {
    final replacements = <String, String>{
      'Ã©': 'e',
      'Ã¨': 'e',
      'Ã ': 'a',
      'Ã¢': 'a',
      'Ãª': 'e',
      'Ã®': 'i',
      'Ã´': 'o',
      'Ã»': 'u',
      'Ã§': 'c',
      'Ã¹': 'u',
      'Ã‰': 'E',
      'Ã€': 'A',
      'ÃŠ': 'E',
      'Ã™': 'U',
      'Ã"': 'O',
      'Ã‡': 'C',
      'Ã«': 'e',
      'Ã': 'E',
      'Ã¯': 'i',
      'Ã¼': 'u',
      'Ã¶': 'o',
      'â€™': "'",
      'â€œ': '"',
      'â€': '"',
      'Â°': '°',
      'Â«': '«',
      'Â»': '»',
      'â€¦': '...',
      'â€"': '-',
      'Ã±': 'n',
      'Ã¦': 'ae',
    };

    String result = value;
    for (final entry in replacements.entries) {
      result = result.replaceAll(entry.key, entry.value);
    }

    // Supprime toute séquence de caractères non-ASCII restants (cassés)
    result = result.replaceAll(RegExp(r'[^\x00-\x7FÀ-ÿ°«»\s]'), '');

    return result;
  }

  /// Verifie si un champ contient des valeurs à probleme
  static bool fieldHasBrokenEncoding(dynamic value) {
    if (value is String) return hasBrokenEncoding(value);
    if (value is List) {
      return value.any((v) => v is String && hasBrokenEncoding(v));
    }
    return false;
  }

  /// Corrige recursivement tous les champs d'un Map
  static Map<String, dynamic> fixMapEncoding(Map<String, dynamic> data) {
    return data.map((key, value) {
      if (value is String) {
        return MapEntry(key, attemptFix(value));
      } else if (value is List) {
        return MapEntry(
          key,
          value.map((v) => v is String ? attemptFix(v) : v).toList(),
        );
      } else if (value is Map<String, dynamic>) {
        return MapEntry(key, fixMapEncoding(value));
      }
      return MapEntry(key, value);
    });
  }
}

// ═══════════════════════════════════════════════════════════════
// PAGE PRINCIPALE
// ═══════════════════════════════════════════════════════════════

class DatabaseInspectorPage extends StatefulWidget {
  const DatabaseInspectorPage({super.key});

  @override
  State<DatabaseInspectorPage> createState() => _DatabaseInspectorPageState();
}

class _DatabaseInspectorPageState extends State<DatabaseInspectorPage>
    with SingleTickerProviderStateMixin {
  final Isar _isar = IsarService.instance;

  // ── etat general ──
  String? _selectedTable;
  List<Map<String, dynamic>> _allRecords = [];
  List<Map<String, dynamic>> _displayedRecords = [];
  bool _loading = false;

  // ── Filtres ──
  bool _showOnlyNulls = false;
  bool _showOnlyBroken = false;

  // ── Selection ──
  final Set<int> _selectedIds = {};
  bool _selectAll = false;

  // ── Stats rapides ──
  int _nullCount = 0;
  int _brokenCount = 0;

  // ── Animation ──
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  // ─────────────────────────────────────────
  final List<String> allTables = [
    'PartnerModel',
    'PartnerCreditSaleModel',
    'PartnerCreditSaleItemModel',
    'PartnerPaymentModel',
    'PartnerAccountMovementModel',
    'ProductModel',
    'InvoiceModel',
    'InvoiceItemModel',
    'StockMovementModel',
    'ExpenseModel',
    'TransactionModel',
    'CommandeModel',
    'ClientModel',
    'SupplierModel',
    'CashRegisterModel',
    'CashRegisterHistoryModel',
    'ProformaModel',
    'ProformaItemModel',
    'ClientDebtModel',
    'ClientPaymentModel',
    'SupplierDebtModel',
    'SupplierInvoiceModel',
    'SupplierOrderModel',
    'SupplierOrderItemModel',
    'SupplierPaymentModel',
    'OrderItemModel',
    'InventoryModel',
    'TransportModel',
    'DeliveryNoteModel',
    'MachineConfigModel',
    'OrangeMoneyInvoiceModel',
    'PrintSettingsModel',
    'ProformaSettingsModel',
    'CompanyModel',
    'Client',
    'Fournisseur',
  ];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  // ═══════════════════════════════════════════════════════════════
  // CHARGEMENT DES DONNeES
  // ═══════════════════════════════════════════════════════════════

  Future<void> _loadRecords(String tableName) async {
    setState(() {
      _loading = true;
      _selectedTable = tableName;
      _selectedIds.clear();
      _selectAll = false;
    });
    _animCtrl.reset();

    try {
      debugPrint('⏳ Chargement de $tableName...');

      final rawRecords = await _safeFindAll(tableName);

      debugPrint('✅ $tableName : ${rawRecords.length} enregistrements chargés');

      final List<Map<String, dynamic>> result = [];
      for (final e in rawRecords) {
        try {
          final json = e.toJson() as Map<String, dynamic>;
          result.add(_sanitizeJsonMap(json));
        } catch (e) {
          debugPrint('⚠️ toJson échoué: $e');
        }
      }

      _allRecords = result;
      _computeStats();
      _applyFilters();
      _animCtrl.forward();
    } catch (e) {
      if (mounted) {
        _showSnack('Erreur chargement: $e', Colors.red);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _deleteDuplicates() async {
    if (_selectedTable == null) return;

    final confirm = await _confirmDialog(
      'Supprimer les doublons ?',
      'Les enregistrements en double seront supprimés (seul le premier sera conservé).',
    );
    if (confirm != true) return;

    setState(() => _loading = true);

    try {
      // Grouper par contenu (sans l'id)
      final Map<String, List<int>> groups = {};

      for (final record in _allRecords) {
        final withoutId = Map<String, dynamic>.from(record)..remove('id');
        final key = jsonEncode(withoutId);
        final id = record['id'] as int? ?? 0;
        groups.putIfAbsent(key, () => []).add(id);
      }

      // Garder le premier id, supprimer les autres
      final List<int> toDelete = [];
      for (final ids in groups.values) {
        if (ids.length > 1) {
          ids.sort(); // garder le plus petit id
          toDelete.addAll(ids.skip(1));
        }
      }

      if (toDelete.isEmpty) {
        _showSnack('Aucun doublon trouvé', Colors.green);
        setState(() => _loading = false);
        return;
      }

      await _isar.writeTxn(() async {
        for (final id in toDelete) {
          await _deleteFromTable(_selectedTable!, id);
        }
      });

      _showSnack('${toDelete.length} doublon(s) supprimé(s)', Colors.green);
      await _loadRecords(_selectedTable!);
    } catch (e) {
      _showSnack('Erreur: $e', Colors.red);
      setState(() => _loading = false);
    }
  }

  Map<String, dynamic> _sanitizeJsonMap(Map<String, dynamic> json) {
    return json.map((key, value) {
      return MapEntry(key, _sanitizeValue(value));
    });
  }

  dynamic _sanitizeValue(dynamic value) {
    if (value == null) return null;

    if (value is String) {
      // Vérifier si la string contient des octets invalides
      // en passant par Latin-1 → UTF-8
      try {
        // Tenter de réencoder proprement
        final latin1Bytes = value.codeUnits;
        final hasHighBytes = latin1Bytes.any((b) => b > 127);

        if (!hasHighBytes) return value; // ASCII pur, OK

        // Tenter de décoder comme Latin-1 mal interprété
        final reDecoded =
            latin1.decode(latin1Bytes.map((c) => c & 0xFF).toList(), allowInvalid: true);
        return reDecoded;
      } catch (_) {
        // Dernier recours : garder uniquement les caractères ASCII
        return String.fromCharCodes(
          value.codeUnits.where((c) => c < 128),
        );
      }
    }

    if (value is List) {
      return value.map(_sanitizeValue).toList();
    }

    if (value is Map<String, dynamic>) {
      return _sanitizeJsonMap(value);
    }

    return value;
  }
  // ═══════════════════════════════════════════════════════════════
  // STATS & FILTRES
  // ═══════════════════════════════════════════════════════════════

  void _computeStats() {
    _nullCount = _allRecords.where((r) => r.values.any((v) => v == null)).length;
    _brokenCount = _allRecords
        .where((r) => r.values.any((v) => EncodingUtils.fieldHasBrokenEncoding(v)))
        .length;
  }

  void _applyFilters() {
    List<Map<String, dynamic>> filtered = List.from(_allRecords);

    if (_showOnlyNulls && _showOnlyBroken) {
      filtered = filtered.where((r) {
        final hasNull = r.values.any((v) => v == null);
        final hasBroken = r.values.any((v) => EncodingUtils.fieldHasBrokenEncoding(v));
        return hasNull || hasBroken;
      }).toList();
    } else if (_showOnlyNulls) {
      filtered = filtered.where((r) => r.values.any((v) => v == null)).toList();
    } else if (_showOnlyBroken) {
      filtered = filtered
          .where((r) => r.values.any((v) => EncodingUtils.fieldHasBrokenEncoding(v)))
          .toList();
    }

    setState(() => _displayedRecords = filtered);
  }

  // ═══════════════════════════════════════════════════════════════
  // SeLECTION
  // ═══════════════════════════════════════════════════════════════

  void _toggleSelect(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
      _selectAll = _selectedIds.length == _displayedRecords.length;
    });
  }

  void _toggleSelectAll() {
    setState(() {
      _selectAll = !_selectAll;
      if (_selectAll) {
        _selectedIds.addAll(
          _displayedRecords.map((r) => r['id'] as int? ?? 0).where((id) => id != 0),
        );
      } else {
        _selectedIds.clear();
      }
    });
  }

  /// Selectionne automatiquement tous les enregistrements NULL
  void _selectAllNulls() {
    setState(() {
      _selectedIds.clear();
      for (final r in _allRecords) {
        if (r.values.any((v) => v == null)) {
          final id = r['id'] as int?;
          if (id != null) _selectedIds.add(id);
        }
      }
    });
    _showSnack('${_selectedIds.length} enregistrement(s) NULL selectionne(s)', Colors.orange);
  }

  /// Selectionne automatiquement tous les enregistrements à encodage casse
  void _selectAllBroken() {
    setState(() {
      _selectedIds.clear();
      for (final r in _allRecords) {
        if (r.values.any((v) => EncodingUtils.fieldHasBrokenEncoding(v))) {
          final id = r['id'] as int?;
          if (id != null) _selectedIds.add(id);
        }
      }
    });
    _showSnack(
        '${_selectedIds.length} enregistrement(s) à encodage casse selectionne(s)', Colors.purple);
  }

  // ═══════════════════════════════════════════════════════════════
  // SUPPRESSION
  // ═══════════════════════════════════════════════════════════════

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;
    if (_selectedTable == null) return;

    final count = _selectedIds.length;
    final confirm = await _confirmDialog(
      'Supprimer $count enregistrement(s) ?',
      'Cette action est irreversible.',
    );
    if (confirm != true) return;

    try {
      await _isar.writeTxn(() async {
        for (final id in _selectedIds) {
          await _deleteFromTable(_selectedTable!, id);
        }
      });
      _showSnack('$count enregistrement(s) supprime(s)', Colors.green);
      await _loadRecords(_selectedTable!);
    } catch (e) {
      _showSnack('Erreur suppression: $e', Colors.red);
    }
  }

  Future<void> _deleteFromTable(String tableName, int id) async {
    switch (tableName) {
      case 'StockMovementModel':
        await _isar.stockMovementModels.delete(id);
        break;
      case 'ProductModel':
        await _isar.productModels.delete(id);
        break;
      case 'InvoiceModel':
        await _isar.invoiceModels.delete(id);
        break;
      case 'InvoiceItemModel':
        await _isar.invoiceItemModels.delete(id);
        break;
      case 'PartnerModel':
        await _isar.partnerModels.delete(id);
        break;
      case 'PartnerCreditSaleModel':
        await _isar.partnerCreditSaleModels.delete(id);
        break;
      case 'PartnerCreditSaleItemModel':
        await _isar.partnerCreditSaleItemModels.delete(id);
        break;
      case 'PartnerPaymentModel':
        await _isar.partnerPaymentModels.delete(id);
        break;
      case 'PartnerAccountMovementModel':
        await _isar.partnerAccountMovementModels.delete(id);
        break;
      case 'ExpenseModel':
        await _isar.expenseModels.delete(id);
        break;
      case 'TransactionModel':
        await _isar.transactions.delete(id);
        break;
      case 'CommandeModel':
        await _isar.commandes.delete(id);
        break;
      case 'ClientModel':
        await _isar.clientModels.delete(id);
        break;
      case 'SupplierModel':
        await _isar.supplierModels.delete(id);
        break;
      case 'CashRegisterModel':
        await _isar.cashRegisterModels.delete(id);
        break;
      case 'CashRegisterHistoryModel':
        await _isar.cashRegisterHistoryModels.delete(id);
        break;
      case 'ProformaModel':
        await _isar.proformaModels.delete(id);
        break;
      case 'ProformaItemModel':
        await _isar.proformaItemModels.delete(id);
        break;
      case 'ClientDebtModel':
        await _isar.clientDebtModels.delete(id);
        break;
      case 'ClientPaymentModel':
        await _isar.clientPaymentModels.delete(id);
        break;
      case 'SupplierDebtModel':
        await _isar.supplierDebtModels.delete(id);
        break;
      case 'SupplierInvoiceModel':
        await _isar.supplierInvoiceModels.delete(id);
        break;
      case 'SupplierOrderModel':
        await _isar.supplierOrderModels.delete(id);
        break;
      case 'SupplierOrderItemModel':
        await _isar.supplierOrderItemModels.delete(id);
        break;
      case 'SupplierPaymentModel':
        await _isar.supplierPaymentModels.delete(id);
        break;
      case 'OrderItemModel':
        await _isar.orderItemModels.delete(id);
        break;
      case 'InventoryModel':
        await _isar.inventoryModels.delete(id);
        break;
      case 'TransportModel':
        await _isar.transportModels.delete(id);
        break;
      case 'DeliveryNoteModel':
        await _isar.deliveryNoteModels.delete(id);
        break;
      case 'MachineConfigModel':
        await _isar.machineConfigModels.delete(id);
        break;
      case 'OrangeMoneyInvoiceModel':
        await _isar.orangeMoneyInvoiceModels.delete(id);
        break;
      case 'PrintSettingsModel':
        await _isar.printSettingsModels.delete(id);
        break;
      case 'ProformaSettingsModel':
        await _isar.proformaSettingsModels.delete(id);
        break;
      case 'CompanyModel':
        await _isar.companyModels.delete(id);
        break;
      case 'Client':
        await _isar.clients.delete(id);
        break;
      case 'Fournisseur':
        await _isar.fournisseurs.delete(id);
        break;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // CORRECTION D'ENCODAGE EN MASSE
  // ═══════════════════════════════════════════════════════════════

  Future<void> _fixEncodingForSelected() async {
    if (_selectedIds.isEmpty || _selectedTable == null) return;

    final count = _selectedIds.length;
    final confirm = await _confirmDialog(
      'Corriger l\'encodage de $count enregistrement(s) ?',
      'Les caracteres mal encodes (ex: Ã© → e) seront corriges automatiquement.',
    );
    if (confirm != true) return;

    int fixed = 0;
    int errors = 0;

    try {
      // On recupere les enregistrements bruts à corriger
      final toFix = _allRecords.where((r) {
        final id = r['id'] as int?;
        return id != null && _selectedIds.contains(id);
      }).toList();

      for (final record in toFix) {
        try {
          final fixedRecord = EncodingUtils.fixMapEncoding(record);
          await _upsertRecord(_selectedTable!, fixedRecord);
          fixed++;
        } catch (e) {
          errors++;
          debugPrint('Fix error ID=${record['id']}: $e');
        }
      }

      _showSnack(
        '$fixed corrige(s)${errors > 0 ? ", $errors erreur(s)" : ""}',
        errors == 0 ? Colors.green : Colors.orange,
      );
      await _loadRecords(_selectedTable!);
    } catch (e) {
      _showSnack('Erreur: $e', Colors.red);
    }
  }

  /// Met à jour un enregistrement corrige via fromJson → put
  Future<void> _upsertRecord(String tableName, Map<String, dynamic> data) async {
    await _isar.writeTxn(() async {
      switch (tableName) {
        case 'ProductModel':
          await _isar.productModels.put(ProductModel.fromJson(data));
          break;
        case 'PartnerModel':
          await _isar.partnerModels.put(PartnerModel.fromJson(data));
          break;
        case 'PartnerCreditSaleModel':
          await _isar.partnerCreditSaleModels.put(PartnerCreditSaleModel.fromJson(data));
          break;
        case 'PartnerCreditSaleItemModel':
          await _isar.partnerCreditSaleItemModels.put(PartnerCreditSaleItemModel.fromJson(data));
          break;
        case 'PartnerPaymentModel':
          await _isar.partnerPaymentModels.put(PartnerPaymentModel.fromJson(data));
          break;
        case 'PartnerAccountMovementModel':
          await _isar.partnerAccountMovementModels.put(PartnerAccountMovementModel.fromJson(data));
          break;
        case 'InvoiceModel':
          await _isar.invoiceModels.put(InvoiceModel.fromJson(data));
          break;
        case 'InvoiceItemModel':
          await _isar.invoiceItemModels.put(InvoiceItemModel.fromJson(data));
          break;
        case 'StockMovementModel':
          await _isar.stockMovementModels.put(StockMovementModel.fromJson(data));
          break;
        case 'ExpenseModel':
          await _isar.expenseModels.put(ExpenseModel.fromJson(data));
          break;
        case 'TransactionModel':
          await _isar.transactions.put(Transaction.fromJson(data));
          break;
        case 'CommandeModel':
          await _isar.commandes.put(Commande.fromJson(data));
          break;
        case 'ClientModel':
          await _isar.clientModels.put(ClientModel.fromJson(data));
          break;
        case 'SupplierModel':
          await _isar.supplierModels.put(SupplierModel.fromJson(data));
          break;
        case 'CashRegisterModel':
          await _isar.cashRegisterModels.put(CashRegisterModel.fromJson(data));
          break;
        case 'CashRegisterHistoryModel':
          await _isar.cashRegisterHistoryModels.put(CashRegisterHistoryModel.fromJson(data));
          break;
        case 'ProformaModel':
          await _isar.proformaModels.put(ProformaModel.fromJson(data));
          break;
        case 'ProformaItemModel':
          await _isar.proformaItemModels.put(ProformaItemModel.fromJson(data));
          break;
        case 'ClientDebtModel':
          await _isar.clientDebtModels.put(ClientDebtModel.fromJson(data));
          break;
        case 'ClientPaymentModel':
          await _isar.clientPaymentModels.put(ClientPaymentModel.fromJson(data));
          break;
        case 'SupplierDebtModel':
          await _isar.supplierDebtModels.put(SupplierDebtModel.fromJson(data));
          break;
        case 'SupplierInvoiceModel':
          await _isar.supplierInvoiceModels.put(SupplierInvoiceModel.fromJson(data));
          break;
        case 'SupplierOrderModel':
          await _isar.supplierOrderModels.put(SupplierOrderModel.fromJson(data));
          break;
        case 'SupplierOrderItemModel':
          await _isar.supplierOrderItemModels.put(SupplierOrderItemModel.fromJson(data));
          break;
        case 'SupplierPaymentModel':
          await _isar.supplierPaymentModels.put(SupplierPaymentModel.fromJson(data));
          break;
        case 'OrderItemModel':
          await _isar.orderItemModels.put(OrderItemModel.fromJson(data));
          break;
        case 'InventoryModel':
          await _isar.inventoryModels.put(InventoryModel.fromJson(data));
          break;
        case 'TransportModel':
          await _isar.transportModels.put(TransportModel.fromJson(data));
          break;
        case 'DeliveryNoteModel':
          await _isar.deliveryNoteModels.put(DeliveryNoteModel.fromJson(data));
          break;
        case 'CompanyModel':
          await _isar.companyModels.put(CompanyModel.fromJson(data));
          break;
        case 'Client':
          await _isar.clients.put(Client.fromJson(data));
          break;
        case 'Fournisseur':
          await _isar.fournisseurs.put(Fournisseur.fromJson(data));
          break;
        // Tables sans champs texte riches : pas de correction d'encodage necessaire
        default:
          debugPrint('Upsert non implemente pour $tableName');
      }
    });
  }

  // ═══════════════════════════════════════════════════════════════
  // UI HELPERS
  // ═══════════════════════════════════════════════════════════════

  void _showSnack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Future<bool?> _confirmDialog(String title, String content) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: _buildAppBar(colorScheme),
      body: Row(
        children: [
          _buildTableList(colorScheme),
          const VerticalDivider(width: 1),
          Expanded(child: _buildMainPanel(colorScheme)),
        ],
      ),
    );
  }

  AppBar _buildAppBar(ColorScheme cs) {
    return AppBar(
      title: Row(
        children: [
          Icon(Icons.storage_rounded, color: cs.primary),
          const SizedBox(width: 10),
          const Text('Inspecteur de Base de Donnees',
              style: TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
      actions: [
        if (_selectedTable != null)
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Rafraîchir',
            onPressed: () => _loadRecords(_selectedTable!),
          ),
        const SizedBox(width: 8),
      ],
    );
  }

  // ── Panneau gauche : liste des tables ──
  Widget _buildTableList(ColorScheme cs) {
    return SizedBox(
      width: 240,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'TABLES (${allTables.length})',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: allTables.length,
              itemBuilder: (context, index) {
                final table = allTables[index];
                final isSelected = table == _selectedTable;
                return ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.table_chart_outlined,
                    size: 18,
                    color: isSelected ? cs.primary : cs.onSurfaceVariant,
                  ),
                  title: Text(
                    table,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected ? cs.primary : cs.onSurface,
                    ),
                  ),
                  selected: isSelected,
                  selectedTileColor: cs.primaryContainer.withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  onTap: () => _loadRecords(table),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ── Panneau principal ──
  Widget _buildMainPanel(ColorScheme cs) {
    if (_selectedTable == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.touch_app_rounded, size: 64, color: cs.outlineVariant),
            const SizedBox(height: 12),
            Text(
              'Selectionnez une table',
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        _buildStatsBar(cs),
        _buildFilterBar(cs),
        if (_selectedIds.isNotEmpty) _buildActionBar(cs),
        const Divider(height: 1),
        Expanded(
          child: _loading ? const Center(child: CircularProgressIndicator()) : _buildRecordList(cs),
        ),
      ],
    );
  }

  // ── Barre de statistiques ──
  Widget _buildStatsBar(ColorScheme cs) {
    return Container(
      color: cs.surfaceContainerLow,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Text(
            _selectedTable!,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(width: 12),
          _StatChip(
            label: '${_allRecords.length} total',
            color: cs.primary,
            icon: Icons.list_alt_rounded,
          ),
          const SizedBox(width: 8),
          _StatChip(
            label: '$_nullCount NULL',
            color: Colors.orange,
            icon: Icons.warning_amber_rounded,
            onTap: _selectAllNulls,
          ),
          const SizedBox(width: 8),
          _StatChip(
            label: '$_brokenCount encodage casse',
            color: Colors.purple,
            icon: Icons.text_fields_rounded,
            onTap: _selectAllBroken,
          ),
          // Dans _buildStatsBar, après le chip "encodage cassé" :
          const SizedBox(width: 8),
          _StatChip(
            label: 'Suppr. doublons',
            color: Colors.teal,
            icon: Icons.filter_list_off_rounded,
            onTap: _deleteDuplicates,
          ),
          const Spacer(),
          if (_selectedIds.isNotEmpty)
            Text(
              '${_selectedIds.length} selectionne(s)',
              style: TextStyle(
                color: cs.primary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
        ],
      ),
    );
  }

  // ── Barre de filtres ──
  Widget _buildFilterBar(ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: cs.surfaceContainerLowest,
      child: Row(
        children: [
          // Tout selectionner
          SizedBox(
            width: 140,
            child: Row(
              children: [
                Checkbox(
                  value: _selectAll,
                  onChanged: (_) => _toggleSelectAll(),
                  tristate:
                      _selectedIds.isNotEmpty && _selectedIds.length < _displayedRecords.length,
                ),
                const Text('Tout select.', style: TextStyle(fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Filtre NULL
          _FilterChip(
            label: 'Afficher NULL',
            icon: Icons.warning_amber_rounded,
            active: _showOnlyNulls,
            activeColor: Colors.orange,
            onToggle: (v) {
              _showOnlyNulls = v;
              _applyFilters();
            },
          ),
          const SizedBox(width: 8),
          // Filtre encodage casse
          _FilterChip(
            label: 'Afficher encodage casse',
            icon: Icons.text_fields_rounded,
            active: _showOnlyBroken,
            activeColor: Colors.purple,
            onToggle: (v) {
              _showOnlyBroken = v;
              _applyFilters();
            },
          ),
          const Spacer(),
          Text(
            '${_displayedRecords.length} enregistrement(s) affiche(s)',
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  // ── Barre d'actions (visible si selection active) ──
  Widget _buildActionBar(ColorScheme cs) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      color: cs.errorContainer.withOpacity(0.15),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, color: cs.primary, size: 18),
          const SizedBox(width: 8),
          Text(
            '${_selectedIds.length} enregistrement(s) selectionne(s)',
            style: TextStyle(fontWeight: FontWeight.w600, color: cs.primary),
          ),
          const SizedBox(width: 24),
          // Bouton correction encodage
          OutlinedButton.icon(
            icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
            label: const Text('Corriger l\'encodage'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.purple,
              side: const BorderSide(color: Colors.purple),
            ),
            onPressed: _fixEncodingForSelected,
          ),
          const SizedBox(width: 8),
          // Ajoute après le bouton "Corriger l'encodage" :
          const SizedBox(width: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.filter_list_off_rounded, size: 16),
            label: const Text('Supprimer doublons'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.teal,
              side: const BorderSide(color: Colors.teal),
            ),
            onPressed: _deleteDuplicates,
          ),
          const SizedBox(width: 8),

          // Bouton suppression
          FilledButton.icon(
            icon: const Icon(Icons.delete_rounded, size: 16),
            label: const Text('Supprimer la selection'),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: _deleteSelected,
          ),
          const Spacer(),
          TextButton(
            onPressed: () => setState(() {
              _selectedIds.clear();
              _selectAll = false;
            }),
            child: const Text('Deselectionner tout'),
          ),
        ],
      ),
    );
  }

  // ── Liste des enregistrements ──
  Widget _buildRecordList(ColorScheme cs) {
    if (_displayedRecords.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_rounded, size: 48, color: cs.outlineVariant),
            const SizedBox(height: 8),
            Text(
              'Aucun enregistrement',
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      );
    }

    return FadeTransition(
      opacity: _fadeAnim,
      child: ListView.builder(
        itemCount: _displayedRecords.length,
        itemBuilder: (context, index) {
          final record = _displayedRecords[index];
          final id = record['id'] as int? ?? 0;
          final isSelected = _selectedIds.contains(id);
          final hasNull = record.values.any((v) => v == null);
          final hasBroken = record.values.any((v) => EncodingUtils.fieldHasBrokenEncoding(v));

          return _RecordTile(
            record: record,
            isSelected: isSelected,
            hasNull: hasNull,
            hasBroken: hasBroken,
            onToggle: () => _toggleSelect(id),
          );
        },
      ),
    );
  }

  Future<List<dynamic>> _safeFindAll(String tableName) async {
    final List<dynamic> result = [];

    Future<List<int>> getIds() async {
      switch (tableName) {
        case 'StockMovementModel':
          return _isar.stockMovementModels.where().idProperty().findAll();
        case 'ProductModel':
          return _isar.productModels.where().idProperty().findAll();
        case 'InvoiceModel':
          return _isar.invoiceModels.where().idProperty().findAll();
        case 'InvoiceItemModel':
          return _isar.invoiceItemModels.where().idProperty().findAll();
        case 'PartnerModel':
          return _isar.partnerModels.where().idProperty().findAll();
        case 'PartnerCreditSaleModel':
          return _isar.partnerCreditSaleModels.where().idProperty().findAll();
        case 'PartnerCreditSaleItemModel':
          return _isar.partnerCreditSaleItemModels.where().idProperty().findAll();
        case 'PartnerPaymentModel':
          return _isar.partnerPaymentModels.where().idProperty().findAll();
        case 'PartnerAccountMovementModel':
          return _isar.partnerAccountMovementModels.where().idProperty().findAll();
        case 'ExpenseModel':
          return _isar.expenseModels.where().idProperty().findAll();
        case 'TransactionModel':
          return _isar.transactions.where().idProperty().findAll();
        case 'CommandeModel':
          return _isar.commandes.where().idProperty().findAll();
        case 'ClientModel':
          return _isar.clientModels.where().idProperty().findAll();
        case 'SupplierModel':
          return _isar.supplierModels.where().idProperty().findAll();
        case 'CashRegisterModel':
          return _isar.cashRegisterModels.where().idProperty().findAll();
        case 'CashRegisterHistoryModel':
          return _isar.cashRegisterHistoryModels.where().idProperty().findAll();
        case 'ProformaModel':
          return _isar.proformaModels.where().idProperty().findAll();
        case 'ProformaItemModel':
          return _isar.proformaItemModels.where().idProperty().findAll();
        case 'ClientDebtModel':
          return _isar.clientDebtModels.where().idProperty().findAll();
        case 'ClientPaymentModel':
          return _isar.clientPaymentModels.where().idProperty().findAll();
        case 'SupplierDebtModel':
          return _isar.supplierDebtModels.where().idProperty().findAll();
        case 'SupplierInvoiceModel':
          return _isar.supplierInvoiceModels.where().idProperty().findAll();
        case 'SupplierOrderModel':
          return _isar.supplierOrderModels.where().idProperty().findAll();
        case 'SupplierOrderItemModel':
          return _isar.supplierOrderItemModels.where().idProperty().findAll();
        case 'SupplierPaymentModel':
          return _isar.supplierPaymentModels.where().idProperty().findAll();
        case 'OrderItemModel':
          return _isar.orderItemModels.where().idProperty().findAll();
        case 'InventoryModel':
          return _isar.inventoryModels.where().idProperty().findAll();
        case 'TransportModel':
          return _isar.transportModels.where().idProperty().findAll();
        case 'DeliveryNoteModel':
          return _isar.deliveryNoteModels.where().idProperty().findAll();
        case 'MachineConfigModel':
          return _isar.machineConfigModels.where().idProperty().findAll();
        case 'OrangeMoneyInvoiceModel':
          return _isar.orangeMoneyInvoiceModels.where().idProperty().findAll();
        case 'PrintSettingsModel':
          return _isar.printSettingsModels.where().idProperty().findAll();
        case 'ProformaSettingsModel':
          return _isar.proformaSettingsModels.where().idProperty().findAll();
        case 'CompanyModel':
          return _isar.companyModels.where().idProperty().findAll();
        case 'Client':
          return _isar.clients.where().idProperty().findAll();
        case 'Fournisseur':
          return _isar.fournisseurs.where().idProperty().findAll();
        default:
          return [];
      }
    }

    Future<dynamic> getById(int id) async {
      switch (tableName) {
        case 'StockMovementModel':
          return _isar.stockMovementModels.get(id);
        case 'ProductModel':
          return _isar.productModels.get(id);
        case 'InvoiceModel':
          return _isar.invoiceModels.get(id);
        case 'InvoiceItemModel':
          return _isar.invoiceItemModels.get(id);
        case 'PartnerModel':
          return _isar.partnerModels.get(id);
        case 'PartnerCreditSaleModel':
          return _isar.partnerCreditSaleModels.get(id);
        case 'PartnerCreditSaleItemModel':
          return _isar.partnerCreditSaleItemModels.get(id);
        case 'PartnerPaymentModel':
          return _isar.partnerPaymentModels.get(id);
        case 'PartnerAccountMovementModel':
          return _isar.partnerAccountMovementModels.get(id);
        case 'ExpenseModel':
          return _isar.expenseModels.get(id);
        case 'TransactionModel':
          return _isar.transactions.get(id);
        case 'CommandeModel':
          return _isar.commandes.get(id);
        case 'ClientModel':
          return _isar.clientModels.get(id);
        case 'SupplierModel':
          return _isar.supplierModels.get(id);
        case 'CashRegisterModel':
          return _isar.cashRegisterModels.get(id);
        case 'CashRegisterHistoryModel':
          return _isar.cashRegisterHistoryModels.get(id);
        case 'ProformaModel':
          return _isar.proformaModels.get(id);
        case 'ProformaItemModel':
          return _isar.proformaItemModels.get(id);
        case 'ClientDebtModel':
          return _isar.clientDebtModels.get(id);
        case 'ClientPaymentModel':
          return _isar.clientPaymentModels.get(id);
        case 'SupplierDebtModel':
          return _isar.supplierDebtModels.get(id);
        case 'SupplierInvoiceModel':
          return _isar.supplierInvoiceModels.get(id);
        case 'SupplierOrderModel':
          return _isar.supplierOrderModels.get(id);
        case 'SupplierOrderItemModel':
          return _isar.supplierOrderItemModels.get(id);
        case 'SupplierPaymentModel':
          return _isar.supplierPaymentModels.get(id);
        case 'OrderItemModel':
          return _isar.orderItemModels.get(id);
        case 'InventoryModel':
          return _isar.inventoryModels.get(id);
        case 'TransportModel':
          return _isar.transportModels.get(id);
        case 'DeliveryNoteModel':
          return _isar.deliveryNoteModels.get(id);
        case 'MachineConfigModel':
          return _isar.machineConfigModels.get(id);
        case 'OrangeMoneyInvoiceModel':
          return _isar.orangeMoneyInvoiceModels.get(id);
        case 'PrintSettingsModel':
          return _isar.printSettingsModels.get(id);
        case 'ProformaSettingsModel':
          return _isar.proformaSettingsModels.get(id);
        case 'CompanyModel':
          return _isar.companyModels.get(id);
        case 'Client':
          return _isar.clients.get(id);
        case 'Fournisseur':
          return _isar.fournisseurs.get(id);
        default:
          return null;
      }
    }

    try {
      final ids = await getIds();
      debugPrint('📋 $tableName : ${ids.length} IDs trouvés');
      int corrupted = 0;

      for (final id in ids) {
        try {
          final obj = await getById(id);
          if (obj != null) result.add(obj);
        } catch (e) {
          corrupted++;
          debugPrint('🗑️ ID=$id corrompu → suppression automatique');
          try {
            await _isar.writeTxn(() async {
              await _deleteFromTable(tableName, id);
            });
            debugPrint('✅ ID=$id supprimé');
          } catch (e2) {
            debugPrint('❌ Impossible de supprimer ID=$id : $e2');
          }
        }
      }

      if (corrupted > 0) {
        _showSnack('$corrupted enregistrement(s) corrompu(s) supprimé(s)', Colors.orange);
      }
    } catch (e) {
      debugPrint('❌ Erreur _safeFindAll($tableName): $e');
    }

    return result;
  }
}

// ═══════════════════════════════════════════════════════════════
// WIDGETS ReUTILISABLES
// ═══════════════════════════════════════════════════════════════

class _StatChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  const _StatChip({
    required this.label,
    required this.color,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            Icon(Icons.touch_app_rounded, size: 12, color: color.withOpacity(0.7)),
          ],
        ],
      ),
    );

    if (onTap != null) {
      return Tooltip(
        message: 'Cliquer pour selectionner',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: chip,
        ),
      );
    }
    return chip;
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final Color activeColor;
  final ValueChanged<bool> onToggle;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.activeColor,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      avatar: Icon(icon, size: 16, color: active ? activeColor : null),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: active,
      selectedColor: activeColor.withOpacity(0.15),
      checkmarkColor: activeColor,
      side: BorderSide(color: active ? activeColor : Colors.grey.shade300),
      onSelected: onToggle,
    );
  }
}

class _RecordTile extends StatelessWidget {
  final Map<String, dynamic> record;
  final bool isSelected;
  final bool hasNull;
  final bool hasBroken;
  final VoidCallback onToggle;

  const _RecordTile({
    required this.record,
    required this.isSelected,
    required this.hasNull,
    required this.hasBroken,
    required this.onToggle,
  });

  Color _tileColor(BuildContext context) {
    if (isSelected) return Theme.of(context).colorScheme.primaryContainer.withOpacity(0.4);
    if (hasBroken) return Colors.purple.shade50;
    if (hasNull) return Colors.orange.shade50;
    return Colors.transparent;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      color: _tileColor(context),
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Checkbox
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Checkbox(
                  value: isSelected,
                  onChanged: (_) => onToggle(),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              const SizedBox(width: 8),
              // Contenu
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // En-tête : ID + badges
                    Row(
                      children: [
                        Text(
                          'ID: ${record['id']}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (hasNull) _Badge(label: 'NULL', color: Colors.orange),
                        if (hasBroken) ...[
                          const SizedBox(width: 4),
                          _Badge(label: 'ENCODAGE', color: Colors.purple),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Champs
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: record.entries
                          .where((e) => e.key != 'id')
                          .take(8)
                          .map((e) => _FieldChip(
                                fieldKey: e.key,
                                value: e.value,
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _FieldChip extends StatelessWidget {
  final String fieldKey;
  final dynamic value;

  const _FieldChip({required this.fieldKey, required this.value});

  @override
  Widget build(BuildContext context) {
    final isNull = value == null;
    final isBroken = EncodingUtils.fieldHasBrokenEncoding(value);

    Color bgColor;
    Color textColor;
    if (isNull) {
      bgColor = Colors.orange.shade100;
      textColor = Colors.orange.shade900;
    } else if (isBroken) {
      bgColor = Colors.purple.shade100;
      textColor = Colors.purple.shade900;
    } else {
      bgColor = Colors.grey.shade100;
      textColor = Colors.grey.shade800;
    }

    final displayValue = isNull
        ? 'NULL'
        : value.toString().length > 20
            ? '${value.toString().substring(0, 20)}…'
            : value.toString();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: bgColor.withOpacity(0.5)),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$fieldKey: ',
              style: TextStyle(
                fontSize: 11,
                color: textColor.withOpacity(0.6),
                fontWeight: FontWeight.w500,
              ),
            ),
            TextSpan(
              text: displayValue,
              style: TextStyle(
                fontSize: 11,
                color: textColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
