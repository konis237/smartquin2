import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/product_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'isar_service.dart';

class ProductService {
  final Isar _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  /// CREATE PRODUCT
  Future<int> createProduct(ProductModel product) async {
    product.createdAt = DateTime.now();
    product.updatedAt = DateTime.now();

    int productId = 0;

    await _isar.writeTxn(() async {
      productId = await _isar.productModels.put(product);

      final String prefix = product.name.length >= 3
          ? product.name.substring(0, 3).toUpperCase()
          : product.name.toUpperCase().padRight(3, 'X');

      final String idPart = productId.toString().padLeft(5, '0');
      product.reference = "$prefix$idPart";

      // Mise à jour avec la reference
      await _isar.productModels.put(product);
    });

    // Logging en dehors de la transaction
    await _syncTracking
        .logChange(
          table: SyncTable.ProductModel,
          action: SyncAction.insert,
          recordId: productId,
          data: product,
        )
        .catchError((e) => debugPrint("Erreur log createProduct: $e"));

    return productId;
  }

  /// GET ALL PRODUCTS
  Future<List<ProductModel>> getAllProducts() async {
    return await _isar.productModels.where().findAll();
  }

  /// GET BY ID
  Future<ProductModel?> getProductById(int id) async {
    return await _isar.productModels.get(id);
  }

  /// SEARCH PRODUCTS
  Future<List<ProductModel>> searchProducts(String query) async {
    return await _isar.productModels.filter().nameContains(query, caseSensitive: false).findAll();
  }

  /// UPDATE PRODUCT
  Future<int> updateProduct(ProductModel product) async {
    product.updatedAt = DateTime.now();

    int productId = 0;

    await _isar.writeTxn(() async {
      productId = await _isar.productModels.put(product);
    });

    // Logging apres la transaction
    await Future.delayed(Duration.zero); // Version la plus fiable
    await _syncTracking
        .logChange(
          table: SyncTable.ProductModel,
          action: SyncAction.update,
          recordId: productId,
          data: product,
        )
        .catchError((e) => debugPrint("Erreur log updateProduct: $e"));

    return productId;
  }

  /// DELETE PRODUCT
  Future<bool> deleteProduct(int id) async {
    ProductModel? productToDelete;

    final deleted = await _isar.writeTxn(() async {
      productToDelete = await _isar.productModels.get(id);
      if (productToDelete == null) return false;

      return await _isar.productModels.delete(id);
    });

    if (deleted && productToDelete != null) {
      await Future.delayed(Duration.zero);
      await _syncTracking
          .logChange(
            table: SyncTable.ProductModel,
            action: SyncAction.delete,
            recordId: id,
            data: productToDelete!,
          )
          .catchError((e) => debugPrint("Erreur log deleteProduct: $e"));
    }

    return deleted;
  }

  /// UPDATE STOCK
  Future<void> adjustStock(int productId, double quantity) async {
    ProductModel? updatedProduct;

    await _isar.writeTxn(() async {
      final product = await _isar.productModels.get(productId);
      if (product == null) return;

      product.stock += quantity;
      product.updatedAt = DateTime.now();

      await _isar.productModels.put(product);
      updatedProduct = product;
    });

    if (updatedProduct != null) {
      await Future.delayed(Duration.zero);
      await _syncTracking
          .logChange(
            table: SyncTable.ProductModel,
            action: SyncAction.update,
            recordId: productId,
            data: updatedProduct!,
          )
          .catchError((e) => debugPrint("Erreur log adjustStock: $e"));
    }
  }

  /// EXPORT TO JSON
  Future<String> exportProductsToJson() async {
    try {
      final products = await getAllProducts();
      final List<Map<String, dynamic>> jsonData = products.map((p) => p.toJson()).toList();
      final String jsonString = jsonEncode(jsonData);

      final directory = await getApplicationDocumentsDirectory();
      final file =
          File('${directory.path}/export_produits_${DateTime.now().millisecondsSinceEpoch}.json');

      await file.writeAsString(jsonString);
      return file.path;
    } catch (e) {
      throw Exception("Erreur lors de l'export: $e");
    }
  }

  /// IMPORT FROM JSON
  Future<int> importProductsFromJson(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) throw Exception("Fichier introuvable");

      final String content = await file.readAsString();
      final List<dynamic> jsonData = jsonDecode(content);

      final List<ProductModel> products =
          jsonData.map((item) => ProductModel.fromJson(item)).toList();

      int count = 0;

      await _isar.writeTxn(() async {
        for (var product in products) {
          product.id = Isar.autoIncrement;
          await _isar.productModels.put(product);
          count++;
        }
      });

      // Note : Pour l'import, on peut decider de logger ou non en masse.
      // Ici on ne log pas individuellement pour eviter de surcharger.

      return count;
    } catch (e) {
      throw Exception("Erreur lors de l'import: $e");
    }
  }
}

// ============================================================================

class ProductRepository {
  final Isar db;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  ProductRepository(this.db);

  Future<List<ProductModel>> findAll() async {
    return await db.productModels.where().findAll();
  }

  Future<int> insert(ProductModel product) async {
    int productId = 0;

    await db.writeTxn(() async {
      productId = await db.productModels.put(product);
    });

    await Future.delayed(Duration.zero);
    await _syncTracking
        .logChange(
          table: SyncTable.ProductModel,
          action: SyncAction.insert,
          recordId: productId,
          data: product,
        )
        .catchError((e) => debugPrint("Erreur log insert: $e"));

    return productId;
  }

  Future<void> update(ProductModel product) async {
    await db.writeTxn(() async {
      await db.productModels.put(product);
    });

    await Future.delayed(Duration.zero);
    await _syncTracking
        .logChange(
          table: SyncTable.ProductModel,
          action: SyncAction.update,
          recordId: product.id,
          data: product,
        )
        .catchError((e) => debugPrint("Erreur log update: $e"));
  }

  Future<bool> delete(Id id) async {
    ProductModel? productToDelete;

    final deleted = await db.writeTxn(() async {
      productToDelete = await db.productModels.get(id);
      if (productToDelete == null) return false;
      return await db.productModels.delete(id);
    });

    if (deleted && productToDelete != null) {
      await Future.delayed(Duration.zero);
      await _syncTracking
          .logChange(
            table: SyncTable.ProductModel,
            action: SyncAction.delete,
            recordId: id,
            data: productToDelete!,
          )
          .catchError((e) => debugPrint("Erreur log delete: $e"));
    }

    return deleted;
  }

  Future<List<ProductModel>> search(String query) async {
    return await db.productModels.filter().nameContains(query, caseSensitive: false).findAll();
  }

  Future<List<ProductModel>> findByCategory(String category) async {
    return await db.productModels
        .filter()
        .categoryEqualTo(category, caseSensitive: false)
        .findAll();
  }
}
