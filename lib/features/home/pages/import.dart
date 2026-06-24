import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/common/models/client_payment_model.dart';
import 'package:flutter_application_1/common/models/invoice_item_model.dart';
import 'package:flutter_application_1/common/models/invoice_model.dart';
import 'package:flutter_application_1/common/models/partner_account_movement_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_item_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/common/models/supplier_debt_model.dart';
import 'package:flutter_application_1/common/models/supplier_model.dart';
import 'package:flutter_application_1/common/models/transport_model.dart';
import 'package:flutter_application_1/common/models/user_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

class ExportImportDatabasePage extends StatefulWidget {
  const ExportImportDatabasePage({super.key});

  @override
  State<ExportImportDatabasePage> createState() => _ExportImportDatabasePageState();
}

class _ExportImportDatabasePageState extends State<ExportImportDatabasePage> {
  final bool _isProcessing = false;
  final Map<String, bool> _processingStatus = {};

  final List<Map<String, dynamic>> _models = [
    {
      'name': 'Produits',
      'icon': Icons.inventory_2,
      'color': Colors.blue,
      'collection': 'productModels',
    },
    {
      'name': 'Factures',
      'icon': Icons.receipt_long,
      'color': Colors.green,
      'collection': 'invoiceModels',
    },
    {
      'name': 'Articles Factures',
      'icon': Icons.list_alt,
      'color': Colors.teal,
      'collection': 'invoiceItemModels',
    },
    {
      'name': 'Clients',
      'icon': Icons.people,
      'color': Colors.cyan,
      'collection': 'clientModels',
    },
    {
      'name': 'Dettes Clients',
      'icon': Icons.account_balance_wallet,
      'color': Colors.pink,
      'collection': 'clientDebtModels',
    },
    {
      'name': 'Dettes fournisseurs',
      'icon': Icons.account_balance_wallet,
      'color': Colors.pink,
      'collection': 'supplierDebtModels',
    },
    {
      'name': 'Paiements Clients',
      'icon': Icons.payment,
      'color': Colors.lightGreen,
      'collection': 'clientPaymentModels',
    },
    {
      'name': 'Fournisseurs',
      'icon': Icons.business,
      'color': Colors.brown,
      'collection': 'supplierModels',
    },
    {
      'name': 'Partenaires',
      'icon': Icons.handshake,
      'color': Colors.indigo,
      'collection': 'partnerModels',
    },
    {
      'name': 'Ventes Credit Partenaires',
      'icon': Icons.shopping_bag,
      'color': Colors.orange,
      'collection': 'partnerCreditSaleModels',
    },
    {
      'name': 'Articles Ventes Partenaires',
      'icon': Icons.list,
      'color': Colors.amber,
      'collection': 'partnerCreditSaleItemModels',
    },
    {
      'name': 'Versements Partenaires',
      'icon': Icons.attach_money,
      'color': Colors.green,
      'collection': 'partnerPaymentModels',
    },
    {
      'name': 'Mouvements Compte Partenaires',
      'icon': Icons.account_tree,
      'color': Colors.purple,
      'collection': 'partnerAccountMovementModels',
    },
    {
      'name': 'Transports',
      'icon': Icons.local_shipping,
      'color': Colors.deepPurple,
      'collection': 'transportModels',
    },
    {
      'name': 'Utilisateurs',
      'icon': Icons.person,
      'color': Colors.blue,
      'collection': 'userModels',
    },
  ];
// 1. Mettre les noms en MAJUSCULE
  Future<void> _uppercaseProductNames() async {
    final isar = IsarService.instance;
    await isar.writeTxn(() async {
      final products = await isar.productModels.where().findAll();
      for (var product in products) {
        product.name = product.name.toUpperCase();
        await isar.productModels.put(product);
      }
    });
    setState(() {});
  }

// 2. Mettre les stocks à 0
  Future<void> _resetStocks() async {
    final isar = IsarService.instance;
    await isar.writeTxn(() async {
      final products = await isar.productModels.where().findAll();
      for (var product in products) {
        product.stock = 0; // Assurez-vous que le champ s'appelle 'stock' dans votre modele
        await isar.productModels.put(product);
      }
    });
    setState(() {});
  }

// 3. Supprimer les doublons (par nom)
  Future<void> _removeDuplicateProducts() async {
    final isar = IsarService.instance;
    await isar.writeTxn(() async {
      final products = await isar.productModels.where().findAll();
      final seenNames = <String>{};
      final idsToDelete = <int>[];

      for (var product in products) {
        final name = product.name.trim().toLowerCase() ?? "";
        if (seenNames.contains(name)) {
          idsToDelete.add(product.id); // Isar utilise 'id' par defaut
        } else {
          seenNames.add(name);
        }
      }

      if (idsToDelete.isNotEmpty) {
        await isar.productModels.deleteAll(idsToDelete);
      }
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export / Import Base de Donnees'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // En-tête d'information
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.blue[50],
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[700], size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Export & Import de Donnees',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Exportez vos donnees en JSON pour sauvegarde ou importez des donnees existantes.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Liste des modeles
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _models.length,
              itemBuilder: (context, index) {
                final model = _models[index];
                return _buildModelCard(model);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModelCard(Map<String, dynamic> model) {
    final collectionName = model['collection'] as String;
    final isProcessing = _processingStatus[collectionName] == true;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: (model['color'] as Color).withOpacity(0.2),
          child: Icon(
            model['icon'] as IconData,
            color: model['color'] as Color,
          ),
        ),
        title: Text(
          model['name'] as String,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: FutureBuilder<int>(
          future: _getCollectionCount(collectionName),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return Text('${snapshot.data} enregistrement(s)');
            }
            return const Text('Chargement...');
          },
        ),
        trailing: isProcessing
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : null,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Bouton Export
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: isProcessing ? null : () => _exportCollection(model),
                    icon: const Icon(Icons.download),
                    label: const Text('Exporter en JSON'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Bouton Import
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: isProcessing ? null : () => _importCollection(model),
                    icon: const Icon(Icons.upload),
                    label: const Text('Importer depuis JSON'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                // À inserer dans le Column des children du ExpansionTile, apres les boutons Export/Import
                if (collectionName == 'productModels') ...[
                  const Divider(),
                  const Text("Actions Speciales",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _uppercaseProductNames,
                        icon: const Icon(Icons.abc),
                        label: const Text('NOMS EN MAJUSCULE'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange, foregroundColor: Colors.white),
                      ),
                      ElevatedButton.icon(
                        onPressed: _resetStocks,
                        icon: const Icon(Icons.exposure_zero),
                        label: const Text('STOCKS À 0'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                      ),
                      ElevatedButton.icon(
                        onPressed: _removeDuplicateProducts,
                        icon: const Icon(Icons.co2),
                        label: const Text('SUPPRIMER DOUBLONS'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple, foregroundColor: Colors.white),
                      ),
                    ],
                  ),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<int> _getCollectionCount(String collectionName) async {
    try {
      final isar = IsarService.instance;

      switch (collectionName) {
        case 'productModels':
          return await isar.productModels.count();
        case 'invoiceModels':
          return await isar.invoiceModels.count();
        case 'invoiceItemModels':
          return await isar.invoiceItemModels.count();
        case 'clientModels':
          return await isar.clientModels.count();
        case 'clientDebtModels':
          return await isar.clientDebtModels.count();
        case 'supplierDebtModels':
          return await isar.supplierDebtModels.count();
        case 'clientPaymentModels':
          return await isar.clientPaymentModels.count();
        case 'supplierModels':
          return await isar.supplierModels.count();
        case 'partnerModels':
          return await isar.partnerModels.count();
        case 'partnerCreditSaleModels':
          return await isar.partnerCreditSaleModels.count();
        case 'partnerCreditSaleItemModels':
          return await isar.partnerCreditSaleItemModels.count();
        case 'partnerPaymentModels':
          return await isar.partnerPaymentModels.count();
        case 'partnerAccountMovementModels':
          return await isar.partnerAccountMovementModels.count();
        case 'transportModels':
          return await isar.transportModels.count();
        case 'userModels':
          return await isar.userModels.count();
        default:
          return 0;
      }
    } catch (e) {
      debugPrint('❌ Erreur count $collectionName: $e');
      return 0;
    }
  }

  Future<void> _exportCollection(Map<String, dynamic> model) async {
    final collectionName = model['collection'] as String;

    setState(() {
      _processingStatus[collectionName] = true;
    });

    try {
      debugPrint('📤 Export de $collectionName...');
      final isar = IsarService.instance;
      List<Map<String, dynamic>> data = [];

      // Recuperer les donnees selon la collection
      switch (collectionName) {
        case 'productModels':
          final items = await isar.productModels.where().findAll();
          data = items.map((e) => e.toJson()).toList();
          break;
        case 'invoiceModels':
          final items = await isar.invoiceModels.where().findAll();
          data = items.map((e) => e.toJson()).toList();
          break;
        case 'invoiceItemModels':
          final items = await isar.invoiceItemModels.where().findAll();
          data = items.map((e) => e.toJson()).toList();
          break;
        case 'clientModels':
          final items = await isar.clientModels.where().findAll();
          data = items.map((e) => e.toJson()).toList();
          break;
        case 'clientDebtModels':
          final items = await isar.clientDebtModels.where().findAll();
          data = items.map((e) => e.toJson()).toList();
          break;
        case 'supplierDebtModels':
          final items = await isar.supplierDebtModels.where().findAll();
          data = items.map((e) => e.toJson()).toList();
          break;
        case 'clientPaymentModels':
          final items = await isar.clientPaymentModels.where().findAll();
          data = items.map((e) => e.toJson()).toList();
          break;
        case 'supplierModels':
          final items = await isar.supplierModels.where().findAll();
          data = items.map((e) => e.toJson()).toList();
          break;
        case 'partnerModels':
          final items = await isar.partnerModels.where().findAll();
          data = items.map((e) => e.toJson()).toList();
          break;
        case 'partnerCreditSaleModels':
          final items = await isar.partnerCreditSaleModels.where().findAll();
          data = items.map((e) => e.toJson()).toList();
          break;
        case 'partnerCreditSaleItemModels':
          final items = await isar.partnerCreditSaleItemModels.where().findAll();
          data = items.map((e) => e.toJson()).toList();
          break;
        case 'partnerPaymentModels':
          final items = await isar.partnerPaymentModels.where().findAll();
          data = items.map((e) => e.toJson()).toList();
          break;
        case 'partnerAccountMovementModels':
          final items = await isar.partnerAccountMovementModels.where().findAll();
          data = items.map((e) => e.toJson()).toList();
          break;
        case 'transportModels':
          final items = await isar.transportModels.where().findAll();
          data = items.map((e) => e.toJson()).toList();
          break;
      }

      // Creer le fichier JSON
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName = '${collectionName}_$timestamp.json';

      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');

      final jsonString = const JsonEncoder.withIndent('  ').convert({
        'collection': collectionName,
        'exportDate': DateTime.now().toIso8601String(),
        'count': data.length,
        'data': data,
      });

      await file.writeAsString(jsonString);

      debugPrint('✅ Export reussi: ${file.path}');
      debugPrint('📊 ${data.length} enregistrements exportes');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('✅ Export reussi: ${model['name']}'),
                Text(
                  '${data.length} enregistrements • $fileName',
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  'Chemin: ${file.path}',
                  style: const TextStyle(fontSize: 10),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('❌ Erreur export $collectionName: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _processingStatus[collectionName] = false;
        });
      }
    }
  }

  Future<void> _importCollection(Map<String, dynamic> model) async {
    final collectionName = model['collection'] as String;

    try {
      // Selectionner un fichier JSON
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      final filePath = result.files.first.path;
      if (filePath == null) {
        throw Exception('Chemin de fichier invalide');
      }

      setState(() {
        _processingStatus[collectionName] = true;
      });

      debugPrint('📥 Import de $collectionName depuis $filePath...');

      // Lire le fichier
      final file = File(filePath);
      final jsonString = await file.readAsString();
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;

      // Verifier la collection
      if (jsonData['collection'] != collectionName) {
        throw Exception(
          'Mauvais fichier: attendu $collectionName, trouve ${jsonData['collection']}',
        );
      }

      final dataList = jsonData['data'] as List;
      debugPrint('📊 ${dataList.length} enregistrements à importer');

      // Demander confirmation
      if (!mounted) return;
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirmer l\'import'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Table: ${model['name']}'),
              Text('Enregistrements: ${dataList.length}'),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: Colors.orange[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Les donnees existantes seront conservees. Les doublons seront ignores.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Importer'),
            ),
          ],
        ),
      );

      if (confirm != true) {
        setState(() {
          _processingStatus[collectionName] = false;
        });
        return;
      }

      // Importer les donnees
      final isar = IsarService.instance;
      int imported = 0;

      await isar.writeTxn(() async {
        for (var jsonItem in dataList) {
          try {
            switch (collectionName) {
              case 'productModels':
                final item = ProductModel.fromJson(jsonItem);
                await isar.productModels.put(item);
                break;
              case 'invoiceModels':
                final item = InvoiceModel.fromJson(jsonItem);
                await isar.invoiceModels.put(item);
                break;
              case 'invoiceItemModels':
                final item = InvoiceItemModel.fromJson(jsonItem);
                await isar.invoiceItemModels.put(item);
                break;
              case 'clientModels':
                final item = ClientModel.fromJson(jsonItem);
                await isar.clientModels.put(item);
                break;
              case 'clientDebtModels':
                final item = ClientDebtModel.fromJson(jsonItem);
                await isar.clientDebtModels.put(item);
                break;
              case 'supplierDebtModels':
                final item = SupplierDebtModel.fromJson(jsonItem);
                await isar.supplierDebtModels.put(item);
                break;
              case 'clientPaymentModels':
                final item = ClientPaymentModel.fromJson(jsonItem);
                await isar.clientPaymentModels.put(item);
                break;
              case 'supplierModels':
                final item = SupplierModel.fromJson(jsonItem);
                await isar.supplierModels.put(item);
                break;
              case 'partnerModels':
                final item = PartnerModel.fromJson(jsonItem);
                await isar.partnerModels.put(item);
                break;
              case 'partnerCreditSaleModels':
                final item = PartnerCreditSaleModel.fromJson(jsonItem);
                await isar.partnerCreditSaleModels.put(item);
                break;
              case 'partnerCreditSaleItemModels':
                final item = PartnerCreditSaleItemModel.fromJson(jsonItem);
                await isar.partnerCreditSaleItemModels.put(item);
                break;
              case 'partnerPaymentModels':
                final item = PartnerPaymentModel.fromJson(jsonItem);
                await isar.partnerPaymentModels.put(item);
                break;
              case 'partnerAccountMovementModels':
                final item = PartnerAccountMovementModel.fromJson(jsonItem);
                await isar.partnerAccountMovementModels.put(item);
                break;
              case 'transportModels':
                final item = TransportModel.fromJson(jsonItem);
                await isar.transportModels.put(item);
                break;
            }
            imported++;
          } catch (e) {
            debugPrint('⚠️ Erreur import item: $e');
          }
        }
      });

      debugPrint('✅ Import reussi: $imported enregistrements');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('✅ Import reussi: ${model['name']}'),
                Text(
                  '$imported enregistrements importes',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
        setState(() {});
      }
    } catch (e) {
      debugPrint('❌ Erreur import $collectionName: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _processingStatus[collectionName] = false;
        });
      }
    }
  }
}
