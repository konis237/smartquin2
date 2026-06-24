import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/cash_register_model.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/common/models/client_payment_model.dart';
import 'package:flutter_application_1/common/models/delivery_note_model.dart';
import 'package:flutter_application_1/common/models/expense_model.dart';
import 'package:flutter_application_1/common/models/inventory_model.dart';
import 'package:flutter_application_1/common/models/invoice_model.dart';
import 'package:flutter_application_1/common/models/partner_account_movement_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_item_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/common/models/stock_movement_model.dart';
import 'package:flutter_application_1/common/models/supplier_invoice_model.dart';
import 'package:flutter_application_1/common/models/supplier_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_item_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_model.dart';
import 'package:flutter_application_1/common/models/supplier_payment_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/common/models/transport_model.dart';
import 'package:flutter_application_1/common/models/user_model.dart';
import 'package:flutter_application_1/features/machine_setup/model/machine_config_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';

class ResetDatabasePage extends StatefulWidget {
  const ResetDatabasePage({super.key});

  @override
  State<ResetDatabasePage> createState() => _ResetDatabasePageState();
}

class _ResetDatabasePageState extends State<ResetDatabasePage> {
  bool _isResetting = false;
  final Map<String, bool> _resetStatus = {};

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
      'name': 'Articles Factures yyyyyyyy',
      'icon': Icons.list_alt,
      'color': Colors.teal,
      'collection': 'supplierOrderItemModels',
    },
    {
      'name': 'Mouvements Stock',
      'icon': Icons.swap_horiz,
      'color': Colors.orange,
      'collection': 'stockMovementModels',
    },
    {
      'name': 'Depenses',
      'icon': Icons.money_off,
      'color': Colors.red,
      'collection': 'expenseModels',
    },
    {
      'name': 'Caisse',
      'icon': Icons.point_of_sale,
      'color': Colors.purple,
      'collection': 'cashRegisterModels',
    },
    {
      'name': 'Inventaires',
      'icon': Icons.fact_check,
      'color': Colors.indigo,
      'collection': 'inventoryModels',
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
      'name': 'Dettes Fournisseurs globall ',
      'icon': Icons.account_balance,
      'color': Colors.deepOrange,
      'collection': 'supplierOrderModels',
    },
    {
      'name': 'Factures Fournisseurs',
      'icon': Icons.description,
      'color': Colors.amber,
      'collection': 'supplierInvoiceModels',
    },
    {
      'name': 'Paiements Fournisseurs',
      'icon': Icons.credit_card,
      'color': Colors.lime,
      'collection': 'supplierPaymentModels',
    },
    {
      'name': 'Commandes Fournisseurs',
      'icon': Icons.shopping_cart,
      'color': Colors.blueGrey,
      'collection': 'supplierOrderModels',
    },
    {
      'name': 'Articles Commandes',
      'icon': Icons.format_list_bulleted,
      'color': Colors.teal,
      'collection': 'supplierOrderItemModels',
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
    {
      'name': 'Bons de Livraison',
      'icon': Icons.assignment,
      'color': Colors.green,
      'collection': 'deliveryNoteModels',
    },
    {
      'name': 'Logs Sync',
      'icon': Icons.sync,
      'color': Colors.grey,
      'collection': 'syncLogModels',
    },
    {
      'name': 'Configuration Machine',
      'icon': Icons.settings,
      'color': Colors.blueGrey,
      'collection': 'machineConfigModels',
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
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reinitialisation Base de Donnees'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: _showResetAllConfirmation,
            tooltip: 'Tout reinitialiser',
          ),
        ],
      ),
      body: Column(
        children: [
          // En-tête d'avertissement
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.red[50],
            child: Row(
              children: [
                Icon(Icons.warning, color: Colors.red[700], size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ATTENTION : Action Irreversible',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red[700],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'La reinitialisation supprimera definitivement toutes les donnees du modele selectionne.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.red[600],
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
    final isResetting = _resetStatus[collectionName] == true;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ListTile(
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
              return Column(
                children: [
                  Text('${snapshot.data} enregistrement(s)'),
                ],
              );
            }
            return const Text('Chargement...');
          },
        ),
        trailing: isResetting
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : IconButton(
                icon: const Icon(Icons.delete_sweep, color: Colors.red),
                onPressed: () => _showResetConfirmation(model),
              ),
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
        case 'supplierOrderItemModels':
          return await isar.supplierOrderItemModels.count();
        case 'stockMovementModels':
          return await isar.stockMovementModels.count();
        case 'expenseModels':
          return await isar.expenseModels.count();
        case 'cashRegisterModels':
          return await isar.cashRegisterModels.count();
        case 'inventoryModels':
          return await isar.inventoryModels.count();
        case 'clientModels':
          return await isar.clientModels.count();
        case 'clientDebtModels':
          return await isar.clientDebtModels.count();
        case 'clientPaymentModels':
          return await isar.clientPaymentModels.count();
        case 'supplierModels':
          return await isar.supplierModels.count();
        case 'supplierOrderModels':
          return await isar.supplierOrderModels.count();
        case 'supplierInvoiceModels':
          return await isar.supplierInvoiceModels.count();
        case 'supplierPaymentModels':
          return await isar.supplierPaymentModels.count();
        case 'supplierOrderModels':
          return await isar.supplierOrderModels.count();
        case 'supplierOrderItemModels':
          return await isar.supplierOrderItemModels.count();
        case 'transportModels':
          return await isar.transportModels.count();
        case 'userModels':
          return await isar.userModels.count();
        case 'deliveryNoteModels':
          return await isar.deliveryNoteModels.count();
        case 'syncLogModels':
          return await isar.syncLogModels.count();
        case 'machineConfigModels':
          return await isar.machineConfigModels.count();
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
        default:
          return 0;
      }
    } catch (e) {
      debugPrint('❌ Erreur count $collectionName: $e');
      return 0;
    }
  }

  void _showResetConfirmation(Map<String, dynamic> model) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red[700]),
            const SizedBox(width: 8),
            const Text('Confirmer la reinitialisation'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Voulez-vous vraiment supprimer toutes les donnees de :',
              style: TextStyle(color: Colors.grey[700]),
            ),
            const SizedBox(height: 8),
            Text(
              model['name'] as String,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.red[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cette action est irreversible !',
                      style: TextStyle(
                        color: Colors.red[700],
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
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
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _resetCollection(model);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reinitialiser'),
          ),
        ],
      ),
    );
  }

  void _showResetAllConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red[900], size: 32),
            const SizedBox(width: 8),
            const Text('TOUT ReINITIALISER'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ATTENTION : Cette action va supprimer TOUTES les donnees de TOUS les modeles !',
              style: TextStyle(
                color: Colors.red[900],
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[900]!, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.delete_forever, color: Colors.red[900]),
                      const SizedBox(width: 8),
                      Text(
                        'Sera supprime :',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red[900],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Tous les produits\n'
                    '• Toutes les factures\n'
                    '• Tous les clients et fournisseurs\n'
                    '• Tous les partenaires\n'
                    '• Toutes les transactions\n'
                    '• TOUT le reste...',
                    style: TextStyle(color: Colors.red[800]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Cette action est IRReVERSIBLE !',
              style: TextStyle(
                color: Colors.red[900],
                fontWeight: FontWeight.bold,
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _resetAllCollections();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[900],
              foregroundColor: Colors.white,
            ),
            child: const Text('TOUT SUPPRIMER'),
          ),
        ],
      ),
    );
  }

  Future<void> _resetCollection(Map<String, dynamic> model) async {
    final collectionName = model['collection'] as String;

    setState(() {
      _resetStatus[collectionName] = true;
    });

    try {
      debugPrint('🗑️ Reinitialisation de $collectionName...');
      final isar = IsarService.instance;

      await isar.writeTxn(() async {
        switch (collectionName) {
          case 'productModels':
            await isar.productModels.clear();
            break;
          case 'invoiceModels':
            await isar.invoiceModels.clear();
            break;
          case 'supplierOrderItemModels':
            await isar.supplierOrderItemModels.clear();
            break;
          case 'stockMovementModels':
            await isar.stockMovementModels.clear();
            break;
          case 'expenseModels':
            await isar.expenseModels.clear();
            break;
          case 'cashRegisterModels':
            await isar.cashRegisterModels.clear();
            break;
          case 'inventoryModels':
            await isar.inventoryModels.clear();
            break;
          case 'clientModels':
            await isar.clientModels.clear();
            break;
          case 'clientDebtModels':
            await isar.clientDebtModels.clear();
            break;
          case 'clientPaymentModels':
            await isar.clientPaymentModels.clear();
            break;
          case 'supplierModels':
            await isar.supplierModels.clear();
            break;
          case 'supplierOrderModels':
            await isar.supplierOrderModels.clear();
            break;
          case 'supplierInvoiceModels':
            await isar.supplierInvoiceModels.clear();
            break;
          case 'supplierPaymentModels':
            await isar.supplierPaymentModels.clear();
            break;
          case 'supplierOrderModels':
            await isar.supplierOrderModels.clear();
            break;
          case 'supplierOrderItemModels':
            await isar.supplierOrderItemModels.clear();
            break;
          case 'transportModels':
            await isar.transportModels.clear();
            break;
          case 'userModels':
            await isar.userModels.clear();
            break;
          case 'deliveryNoteModels':
            await isar.deliveryNoteModels.clear();
            break;
          case 'syncLogModels':
            await isar.syncLogModels.clear();
            break;
          case 'machineConfigModels':
            await isar.machineConfigModels.clear();
            break;
          case 'partnerModels':
            await isar.partnerModels.clear();
            break;
          case 'partnerCreditSaleModels':
            await isar.partnerCreditSaleModels.clear();
            break;
          case 'partnerCreditSaleItemModels':
            await isar.partnerCreditSaleItemModels.clear();
            break;
          case 'partnerPaymentModels':
            await isar.partnerPaymentModels.clear();
            break;
          case 'partnerAccountMovementModels':
            await isar.partnerAccountMovementModels.clear();
            break;
        }
      });

      debugPrint('✅ $collectionName reinitialise');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${model['name']} reinitialise avec succes'),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {});
      }
    } catch (e) {
      debugPrint('❌ Erreur reinitialisation $collectionName: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _resetStatus[collectionName] = false;
        });
      }
    }
  }

  Future<void> _resetAllCollections() async {
    setState(() {
      _isResetting = true;
    });

    try {
      debugPrint('🗑️ Reinitialisation TOTALE...');
      final isar = IsarService.instance;

      await isar.writeTxn(() async {
        await isar.productModels.clear();
        await isar.invoiceModels.clear();
        await isar.supplierOrderItemModels.clear();
        await isar.stockMovementModels.clear();
        await isar.expenseModels.clear();
        await isar.cashRegisterModels.clear();
        await isar.inventoryModels.clear();
        await isar.clientModels.clear();
        await isar.clientDebtModels.clear();
        await isar.clientPaymentModels.clear();
        await isar.supplierModels.clear();
        await isar.supplierOrderModels.clear();
        await isar.supplierInvoiceModels.clear();
        await isar.supplierPaymentModels.clear();
        await isar.supplierOrderModels.clear();
        await isar.supplierOrderItemModels.clear();
        await isar.transportModels.clear();
        await isar.userModels.clear();
        await isar.deliveryNoteModels.clear();
        await isar.syncLogModels.clear();
        await isar.machineConfigModels.clear();
        await isar.partnerModels.clear();
        await isar.partnerCreditSaleModels.clear();
        await isar.partnerCreditSaleItemModels.clear();
        await isar.partnerPaymentModels.clear();
        await isar.partnerAccountMovementModels.clear();
      });

      debugPrint('✅ Base de donnees entierement reinitialisee');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Toute la base de donnees a ete reinitialisee'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
        setState(() {});
      }
    } catch (e) {
      debugPrint('❌ Erreur reinitialisation totale: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isResetting = false;
        });
      }
    }
  }
}
