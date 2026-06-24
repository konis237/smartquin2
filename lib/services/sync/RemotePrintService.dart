import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/common/models/invoice_item_model.dart';
import 'package:flutter_application_1/common/models/invoice_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_item_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/models/print_settings_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:isar/isar.dart';

class RemotePrintService {
  final Isar _isar = IsarService.instance;

  /// Verifie si l'impression via serveur est activee
  Future<bool> isPrintViaServerEnabled() async {
    final settings = await _isar.printSettingsModels.where().findFirst();
    return settings?.printViaServer ?? false;
  }

  /// Active/desactive l'impression via serveur
  Future<void> setPrintViaServer(bool enabled) async {
    await _isar.writeTxn(() async {
      var settings = await _isar.printSettingsModels.where().findFirst();

      if (settings == null) {
        settings = PrintSettingsModel()
          ..printViaServer = enabled
          ..updatedAt = DateTime.now();
      } else {
        settings.printViaServer = enabled;
        settings.updatedAt = DateTime.now();
      }

      await _isar.printSettingsModels.put(settings);
    });

    debugPrint('✅ Impression via serveur ${enabled ? "activee" : "desactivee"}');
  }

  /// Envoie une demande d'impression au serveur
  Future<Map<String, dynamic>> requestPrintOnServer({
    required InvoiceModel invoice,
    required CompanyModel company,
    required List<InvoiceItemModel> items,
    required NetworkService networkService,
    String? clientName,
    String? vendorName,
  }) async {
    try {
      // Verifier si connecte
      if (!networkService.isConnected) {
        return {
          'success': false,
          'message': 'Non connecte au serveur',
        };
      }

      // Verifier le rôle
      if (networkService.isServer) {
        return {
          'success': false,
          'message': 'Vous êtes le serveur, impossible d\'imprimer à distance',
        };
      }

      debugPrint('📤 Envoi de la demande d\'impression au serveur...');

      // Preparer le payload
      final payload = {
        'type': 'print_request',
        'timestamp': DateTime.now().toIso8601String(),
        'invoice': invoice.toJson(),
        'company': company.toJson(),
        'items': items.map((item) => item.toJson()).toList(),
        'clientName': clientName,
        'vendorName': vendorName,
      };

      // Envoyer au serveur
      final message = jsonEncode(payload);
      await networkService.sendMessage(message);

      debugPrint('✅ Demande d\'impression envoyee au serveur');

      return {
        'success': true,
        'message': 'Demande envoyee au serveur',
      };
    } catch (e) {
      debugPrint('❌ Erreur requestPrintOnServer: $e');
      return {
        'success': false,
        'message': 'Erreur: $e',
      };
    }
  }

  /// Envoie une demande d'impression au serveur partenaire
  Future<Map<String, dynamic>> requestPrintPartnerOnServer({
    required PartnerCreditSaleModel sale,
    required List<PartnerCreditSaleItemModel> items,
    required PartnerModel partner,
    required CompanyModel company,
    String? vendorName,
    required NetworkService networkService,
  }) async {
    try {
      // Verifier si connecte
      if (!networkService.isConnected) {
        return {
          'success': false,
          'message': 'Non connecte au serveur',
        };
      }
      // Verifier le rôle
      if (networkService.isServer) {
        return {
          'success': false,
          'message': 'Vous êtes le serveur, impossible d\'imprimer à distance',
        };
      }
      debugPrint('📤 Envoi de la demande d\'impression au serveur...');

      // Preparer le payload
      final payload = {
        'type': 'print_partner_request',
        'timestamp': DateTime.now().toIso8601String(),
        'items': items.map((item) => item.toJson()).toList(),
        'sale': sale.toJson(),
        'partner': partner.toJson(),
        'company': company.toJson(),
        'vendorName': vendorName,
      };

      // Envoyer au serveur
      final message = jsonEncode(payload);
      await networkService.sendMessage(message);

      debugPrint('✅ Demande d\'impression envoyee au serveur');

      return {
        'success': true,
        'message': 'Demande envoyee au serveur',
      };
    } catch (e) {
      debugPrint('❌ Erreur requestPrintOnServer: $e');
      return {
        'success': false,
        'message': 'Erreur: $e',
      };
    }
  }

// envoie de payement
  /// Envoie une demande d'impression au serveur
  Future<Map<String, dynamic>> requestPrintPayementOnServer({
    required PartnerPaymentModel payment,
    required PartnerModel partner,
    required CompanyModel company,
    required NetworkService networkService,
  }) async {
    try {
      // Verifier si connecte
      if (!networkService.isConnected) {
        return {
          'success': false,
          'message': 'Non connecte au serveur',
        };
      }
      // Verifier le rôle
      if (networkService.isServer) {
        return {
          'success': false,
          'message': 'Vous êtes le serveur, impossible d\'imprimer à distance',
        };
      }
      debugPrint('📤 Envoi de la demande d\'impression au serveur...');

      // Preparer le payload
      final payload = {
        'type': 'print_payement_request',
        'timestamp': DateTime.now().toIso8601String(),
        'payement': payment.toJson(),
        'partner': partner.toJson(),
        'company': company.toJson(),
      };

      // Envoyer au serveur
      final message = jsonEncode(payload);
      await networkService.sendMessage(message);

      debugPrint('✅ Demande d\'impression envoyee au serveur');

      return {
        'success': true,
        'message': 'Demande envoyee au serveur',
      };
    } catch (e) {
      debugPrint('❌ Erreur requestPrintOnServer: $e');
      return {
        'success': false,
        'message': 'Erreur: $e',
      };
    }
  }
}
