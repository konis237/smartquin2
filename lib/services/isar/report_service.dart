// ═══════════════════════════════════════════════════════════════════
// STRUCTURES DE DONNeES POUR LES RAPPORTS
// ═══════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/common/models/client_payment_model.dart';
import 'package:flutter_application_1/common/models/delivery_note_model.dart';
import 'package:flutter_application_1/common/models/supplier_debt_model.dart';
import 'package:flutter_application_1/common/models/supplier_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_item_model.dart';
import 'package:flutter_application_1/common/models/supplier_order_model.dart';
import 'package:flutter_application_1/common/models/supplier_payment_model.dart';
import 'package:flutter_application_1/common/models/transport_model.dart';
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:isar/isar.dart';

class ClientAccountReport {
  final ClientModel client;
  final DateTime periodStart;
  final DateTime periodEnd;
  final List<AccountTransaction> transactions;
  final double totalDebits;
  final double totalCredits;
  final double finalBalance;

  ClientAccountReport({
    required this.client,
    required this.periodStart,
    required this.periodEnd,
    required this.transactions,
    required this.totalDebits,
    required this.totalCredits,
    required this.finalBalance,
  });
}

class AccountTransaction {
  final DateTime date;
  final String reference;
  final String label;
  final double? debit;
  final double? credit;
  final double balance;

  AccountTransaction({
    required this.date,
    required this.reference,
    required this.label,
    this.debit,
    this.credit,
    required this.balance,
  });
}

class SupplierAccountReport {
  final SupplierModel supplier;
  final DateTime periodStart;
  final DateTime periodEnd;
  final List<AccountTransaction> transactions;
  final double totalDebits;
  final double totalCredits;
  final double finalBalance;

  SupplierAccountReport({
    required this.supplier,
    required this.periodStart,
    required this.periodEnd,
    required this.transactions,
    required this.totalDebits,
    required this.totalCredits,
    required this.finalBalance,
  });
}

class SupplierPurchaseReportLine {
  final DateTime date;
  final String clientName;
  final String designation;
  final double unitPrice;
  final double quantity;
  final double amount;
  final double transport;
  final String supplierName;
  final String? deliveryNote;
  final String vendorName;

  SupplierPurchaseReportLine({
    required this.date,
    required this.clientName,
    required this.designation,
    required this.unitPrice,
    required this.quantity,
    required this.amount,
    required this.transport,
    required this.supplierName,
    this.deliveryNote,
    required this.vendorName,
  });
}

class SupplierPurchaseReport {
  final DateTime periodStart;
  final DateTime periodEnd;
  final List<SupplierPurchaseReportLine> lines;
  final double totalAmount;
  final double totalTransport;
  final double grandTotal;

  SupplierPurchaseReport({
    required this.periodStart,
    required this.periodEnd,
    required this.lines,
    required this.totalAmount,
    required this.totalTransport,
    required this.grandTotal,
  });
}

class BalanceReport {
  final double totalClientDebts;
  final double totalSupplierDebts;
  final double netPosition;
  final int clientsWithDebt;
  final int suppliersWithDebt;

  BalanceReport({
    required this.totalClientDebts,
    required this.totalSupplierDebts,
    required this.netPosition,
    required this.clientsWithDebt,
    required this.suppliersWithDebt,
  });
}

// ═══════════════════════════════════════════════════════════════════
// SERVICE
// ═══════════════════════════════════════════════════════════════════

class ReportService {
  final Isar _isar = IsarService.instance;

  // ================================================================
  // Methodes utilitaires
  // ================================================================

  Future<String?> getClientNameByOrderReference(String orderReference) async {
    try {
      final order =
          await _isar.supplierOrderModels.filter().orderNumberEqualTo(orderReference).findFirst();

      return order?.clientName;
    } catch (e) {
      debugPrint('❌ Erreur getClientNameByOrderReference: $e');
      return null;
    }
  }

  Future deleteOrderById(int id) async {
    try {
      // Chercher la commande fournisseur par numero de commande
      await _isar.supplierOrderModels.delete(id);
    } catch (e) {
      debugPrint('❌ Erreur getClientNameByOrderReference: $e');
      return null;
    }
  }

  Future<Map<String, String>?> getOrderInfoByReference(String orderReference) async {
    try {
      final order =
          await _isar.supplierOrderModels.filter().orderNumberEqualTo(orderReference).findFirst();

      if (order == null) return null;

      return {
        'clientName': order.clientName,
        'supplierName': order.supplierName,
        'vendorName': order.vendorName,
      };
    } catch (e) {
      debugPrint('❌ Erreur getOrderInfoByReference: $e');
      return null;
    }
  }

  Future<SupplierOrderModel?> getOrderByReference(String orderReference) async {
    try {
      return await _isar.supplierOrderModels
          .filter()
          .orderNumberEqualTo(orderReference)
          .findFirst();
    } catch (e) {
      debugPrint('❌ Erreur getOrderByReference: $e');
      return null;
    }
  }

  // ================================================================
  // RAPPORT COMPTE CLIENT
  // ================================================================

  Future<ClientAccountReport> generateClientAccountReport(
    int clientId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final client = await _isar.clientModels.get(clientId);
    if (client == null) throw Exception('Client non trouve');

    final transactions = <AccountTransaction>[];
    double balance = 0.0;

    // Dettes (debits)
    final debts = await _isar.clientDebtModels
        .filter()
        .clientIdEqualTo(clientId)
        .and()
        .createdAtBetween(startDate, endDate)
        .sortByCreatedAt()
        .findAll();

    for (final debt in debts) {
      balance += debt.totalAmount;
      transactions.add(AccountTransaction(
        date: debt.createdAt,
        reference: debt.sourceReference ?? '',
        label: _getDebtLabel(debt.source, client.name),
        debit: debt.totalAmount,
        credit: null,
        balance: balance,
      ));
    }

    // Paiements (credits)
    final payments = await _isar.clientPaymentModels
        .filter()
        .clientIdEqualTo(clientId)
        .and()
        .paymentDateBetween(startDate, endDate)
        .sortByPaymentDate()
        .findAll();

    for (final payment in payments) {
      balance -= payment.amount;
      transactions.add(AccountTransaction(
        date: payment.paymentDate,
        reference: payment.referenceNumber ?? '',
        label: 'Paiement ${payment.method.name}',
        debit: null,
        credit: payment.amount,
        balance: balance,
      ));
    }

    // Tri final par date
    transactions.sort((a, b) => a.date.compareTo(b.date));

    // Calcul des totaux
    final totalDebits = transactions.fold<double>(0, (sum, t) => sum + (t.debit ?? 0));
    final totalCredits = transactions.fold<double>(0, (sum, t) => sum + (t.credit ?? 0));

    return ClientAccountReport(
      client: client,
      periodStart: startDate,
      periodEnd: endDate,
      transactions: transactions,
      totalDebits: totalDebits,
      totalCredits: totalCredits,
      finalBalance: totalDebits - totalCredits,
    );
  }

  String _getDebtLabel(DebtSource source, String clientName) {
    switch (source) {
      case DebtSource.invoice:
        return 'Facture';
      case DebtSource.order:
        return 'Bon de commande';
      case DebtSource.supplierOrder:
        return 'Fact ${clientName.toUpperCase()}';
    }
  }

  // ================================================================
  // RAPPORT COMPTE FOURNISSEUR
  // ================================================================

  Future<SupplierAccountReport> generateSupplierAccountReport(
    int supplierId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final supplier = await _isar.supplierModels.get(supplierId);
    if (supplier == null) throw Exception('Fournisseur non trouve');

    final transactions = <AccountTransaction>[];
    double balance = 0.0;

    // Achats (debits)
    final debts = await _isar.supplierDebtModels
        .filter()
        .supplierIdEqualTo(supplierId)
        .and()
        .createdAtBetween(startDate, endDate)
        .sortByCreatedAt()
        .findAll();

    for (final debt in debts) {
      balance += debt.totalAmount;
      transactions.add(AccountTransaction(
        date: debt.createdAt,
        reference: debt.sourceReference ?? '',
        label: 'Achat ${debt.sourceType}',
        debit: debt.totalAmount,
        credit: null,
        balance: balance,
      ));
    }

    // Paiements (credits)
    final payments = await _isar.supplierPaymentModels
        .filter()
        .supplierIdEqualTo(supplierId)
        .and()
        .paymentDateBetween(startDate, endDate)
        .sortByPaymentDate()
        .findAll();

    for (final payment in payments) {
      balance -= payment.amount;
      transactions.add(AccountTransaction(
        date: payment.paymentDate,
        reference: payment.referenceNumber ?? '',
        label: 'Paiement ${payment.method.name}',
        debit: null,
        credit: payment.amount,
        balance: balance,
      ));
    }

    transactions.sort((a, b) => a.date.compareTo(b.date));

    final totalDebits = transactions.fold<double>(0, (sum, t) => sum + (t.debit ?? 0));
    final totalCredits = transactions.fold<double>(0, (sum, t) => sum + (t.credit ?? 0));

    return SupplierAccountReport(
      supplier: supplier,
      periodStart: startDate,
      periodEnd: endDate,
      transactions: transactions,
      totalDebits: totalDebits,
      totalCredits: totalCredits,
      finalBalance: totalDebits - totalCredits,
    );
  }

  // ================================================================
  // RAPPORT ACHATS FOURNISSEURS
  // ================================================================

  Future<SupplierPurchaseReport> generateSupplierPurchaseReport(
    DateTime startDate,
    DateTime endDate, {
    int? supplierId,
    int? clientId,
  }) async {
    var query = _isar.supplierOrderModels.filter().createdAtBetween(startDate, endDate);

    if (supplierId != null) query = query.and().supplierIdEqualTo(supplierId);
    if (clientId != null) query = query.and().clientIdEqualTo(clientId);

    final orders = await query.findAll();

    final lines = <SupplierPurchaseReportLine>[];
    double totalAmount = 0.0;
    double totalTransport = 0.0;

    for (final order in orders) {
      final items = await _isar.supplierOrderItemModels.filter().orderIdEqualTo(order.id).findAll();

      final transport =
          await _isar.transportModels.filter().linkedToIdEqualTo(order.id).findFirst();

      final deliveryNote =
          await _isar.deliveryNoteModels.filter().linkedToIdEqualTo(order.id).findFirst();

      for (final item in items) {
        final line = SupplierPurchaseReportLine(
          date: order.createdAt,
          clientName: order.clientName,
          designation: item.productName,
          unitPrice: item.quantity > 0 ? item.total / item.quantity : 0,
          quantity: item.quantity,
          amount: item.total,
          transport: transport?.cost ?? 0,
          supplierName: order.supplierName,
          deliveryNote: deliveryNote?.deliveryNumber,
          vendorName: order.vendorName,
        );

        lines.add(line);
        totalAmount += item.total;
        totalTransport += transport?.cost ?? 0;
      }
    }

    return SupplierPurchaseReport(
      periodStart: startDate,
      periodEnd: endDate,
      lines: lines,
      totalAmount: totalAmount,
      totalTransport: totalTransport,
      grandTotal: totalAmount + totalTransport,
    );
  }

  // ================================================================
  // RAPPORT BALANCE GeNeRALE
  // ================================================================

  Future<BalanceReport> generateBalanceReport() async {
    final clientDebts =
        await _isar.clientDebtModels.filter().not().statusEqualTo(DebtStatus.settled).findAll();

    final totalClientDebts = clientDebts.fold<double>(0, (sum, d) => sum + d.remainingAmount);

    final clientsWithDebt = clientDebts.map((d) => d.clientId).toSet().length;

    final supplierDebts =
        await _isar.supplierDebtModels.filter().not().statusEqualTo(DebtStatus.settled).findAll();

    final totalSupplierDebts = supplierDebts.fold<double>(0, (sum, d) => sum + d.remainingAmount);

    final suppliersWithDebt = supplierDebts.map((d) => d.supplierId).toSet().length;

    return BalanceReport(
      totalClientDebts: totalClientDebts,
      totalSupplierDebts: totalSupplierDebts,
      netPosition: totalClientDebts - totalSupplierDebts,
      clientsWithDebt: clientsWithDebt,
      suppliersWithDebt: suppliersWithDebt,
    );
  }
}
