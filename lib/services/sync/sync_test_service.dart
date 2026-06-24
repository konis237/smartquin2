import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/common/models/expense_model.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/services/isar/client_service.dart';
import 'package:flutter_application_1/services/isar/expense_service.dart';
import 'package:flutter_application_1/services/isar/product_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';

class SyncTestService {
  final ClientService _clientService = ClientService();
  final ProductService _productService = ProductService();
  final ExpenseService _expenseService = ExpenseService();
  final SyncTrackingService _syncTracking = SyncTrackingService();

  // ═══════════════════════════════════════════════════════════════════
  // TEST 1 : CReATION D'UN CLIENT
  // ═══════════════════════════════════════════════════════════════════

  Future<Map<String, dynamic>> testClientCreation() async {
    try {
      final client = ClientModel()
        ..name = 'Client Test ${DateTime.now().millisecondsSinceEpoch}'
        ..phone = '123456789'
        ..email = 'test@example.com'
        ..type = ClientType.particulier
        ..createdAt = DateTime.now();

      final clientId = await _clientService.createClient(client);
      final pendingCount = await _syncTracking.getPendingCount();

      debugPrint('✅ Test 1: Client cree #$clientId, $pendingCount modifications en attente');

      return {
        'success': true,
        'message': 'Client cree avec succes',
        'clientId': clientId,
        'pendingCount': pendingCount,
      };
    } catch (e) {
      debugPrint('❌ Test 1 echoue: $e');
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // TEST 2 : MODIFICATION D'UN CLIENT
  // ═══════════════════════════════════════════════════════════════════

  Future<Map<String, dynamic>> testClientUpdate() async {
    try {
      // Creer un client
      final client = ClientModel()
        ..name = 'Client Update Test'
        ..phone = '111111111'
        ..type = ClientType.particulier
        ..createdAt = DateTime.now();

      final clientId = await _clientService.createClient(client);

      // Modifier le client
      client.phone = '999999999';
      client.email = 'updated@example.com';
      await _clientService.updateClient(client);

      final pendingCount = await _syncTracking.getPendingCount();

      debugPrint('✅ Test 2: Client #$clientId modifie, $pendingCount modifications en attente');

      return {
        'success': true,
        'message': 'Client modifie avec succes',
        'clientId': clientId,
        'pendingCount': pendingCount,
      };
    } catch (e) {
      debugPrint('❌ Test 2 echoue: $e');
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // TEST 3 : CReATION DE PRODUITS
  // ═══════════════════════════════════════════════════════════════════

  Future<Map<String, dynamic>> testProductCreation() async {
    try {
      final products = <int>[];

      for (int i = 0; i < 5; i++) {
        final product = ProductModel()
          ..name = 'Produit Test $i'
          ..category = 'Test'
          ..price = 1000.0 * (i + 1)
          ..buyingPrice = 500.0 * (i + 1)
          ..stock = 10.0
          ..unitOfMeasure = 'pcs'
          ..createdAt = DateTime.now()
          ..updatedAt = DateTime.now();

        final productId = await _productService.createProduct(product);
        products.add(productId);
      }

      final pendingCount = await _syncTracking.getPendingCount();

      debugPrint(
          '✅ Test 3: ${products.length} produits crees, $pendingCount modifications en attente');

      return {
        'success': true,
        'message': '${products.length} produits crees',
        'productIds': products,
        'pendingCount': pendingCount,
      };
    } catch (e) {
      debugPrint('❌ Test 3 echoue: $e');
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // TEST 4 : CReATION DE DePENSES
  // ═══════════════════════════════════════════════════════════════════

  Future<Map<String, dynamic>> testExpenseCreation() async {
    try {
      final expenses = <int>[];

      final categories = ['Loyer', 'Salaire', 'electricite', 'Internet', 'Fournitures'];

      for (int i = 0; i < categories.length; i++) {
        final expense = ExpenseModel()
          ..label = 'Test ${categories[i]}'
          ..amount = 50000.0 + (i * 10000)
          ..category = categories[i]
          ..date = DateTime.now();

        final expenseId = await _expenseService.addExpense(expense);
        expenses.add(expenseId);
      }

      final pendingCount = await _syncTracking.getPendingCount();

      debugPrint(
          '✅ Test 4: ${expenses.length} depenses creees, $pendingCount modifications en attente');

      return {
        'success': true,
        'message': '${expenses.length} depenses creees',
        'expenseIds': expenses,
        'pendingCount': pendingCount,
      };
    } catch (e) {
      debugPrint('❌ Test 4 echoue: $e');
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // TEST 5 : TEST COMPLET (TOUTES LES OPeRATIONS)
  // ═══════════════════════════════════════════════════════════════════

  Future<Map<String, dynamic>> runFullTest() async {
    try {
      debugPrint('🧪 Demarrage du test complet...');

      final results = <String, dynamic>{};

      // Test 1
      final test1 = await testClientCreation();
      results['test1'] = test1;
      await Future.delayed(const Duration(milliseconds: 500));

      // Test 2
      final test2 = await testClientUpdate();
      results['test2'] = test2;
      await Future.delayed(const Duration(milliseconds: 500));

      // Test 3
      final test3 = await testProductCreation();
      results['test3'] = test3;
      await Future.delayed(const Duration(milliseconds: 500));

      // Test 4
      final test4 = await testExpenseCreation();
      results['test4'] = test4;

      final pendingCount = await _syncTracking.getPendingCount();

      debugPrint('✅ Test complet termine: $pendingCount modifications en attente');

      return {
        'success': true,
        'message': 'Test complet reussi',
        'results': results,
        'totalPending': pendingCount,
      };
    } catch (e) {
      debugPrint('❌ Test complet echoue: $e');
      return {'success': false, 'message': 'Erreur: $e'};
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // STATISTIQUES
  // ═══════════════════════════════════════════════════════════════════

  Future<Map<String, dynamic>> getStats() async {
    try {
      final pendingCount = await _syncTracking.getPendingCount();
      final pendingLogs = await _syncTracking.getPendingChanges();

      final byTable = <String, int>{};
      for (var log in pendingLogs) {
        final tableName = log.table.name;
        byTable[tableName] = (byTable[tableName] ?? 0) + 1;
      }

      return {
        'totalPending': pendingCount,
        'byTable': byTable,
      };
    } catch (e) {
      debugPrint('❌ Erreur getStats: $e');
      return {'totalPending': 0, 'byTable': {}};
    }
  }
}
