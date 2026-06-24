import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/services/isar/report_service.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class SupplierPurchasePdfService {
  /// Genere un PDF du rapport d'achats fournisseur
  Future<String> generateSupplierPurchasePdf({
    required SupplierPurchaseReport report,
    required String supplierName,
    required DateTime startDate,
    required DateTime endDate,
    required CompanyModel company, // Passer l'objet Isar ici
  }) async {
    final pdf = pw.Document();
    final now = DateTime.now();
    final dateFormatter = DateFormat('dd/MM/yyyy');
    final timeFormatter = DateFormat('HH:mm');

    // 1. Chargement des polices (Indispensable pour le support des caracteres/symboles)
    final fontData = await rootBundle.load("assets/fonts/Nunito-Regular.ttf");
    final fontBoldData = await rootBundle.load("assets/fonts/Nunito-Bold.ttf");
    final fontRegular = pw.Font.ttf(fontData);
    final fontBold = pw.Font.ttf(fontBoldData);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(30),
        // Appliquer le theme de police global
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 10),
          child: pw.Text(
            'Page ${context.pageNumber} sur ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
          ),
        ),
        build: (context) => [
          _buildHeader(supplierName, startDate, endDate, now, dateFormatter, timeFormatter,
              fontBold, company // Passer l'objet company au header
              ),
          pw.SizedBox(height: 20),
          _buildTable(report, dateFormatter, fontBold),
          pw.SizedBox(height: 20),
          _buildSummary(report, fontBold),
        ],
      ),
    );

    // 2. Generation du chemin et sauvegarde
    final filePath = await _generateFilePath(supplierName, now);
    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());

    return file.path;
  }

  // ═══════════════════════════════════════════════════════════════════
  // EN-TÊTE (DYNAMIQUE ISAR)
  // ═══════════════════════════════════════════════════════════════════
  pw.Widget _buildHeader(
    String supplierName,
    DateTime startDate,
    DateTime endDate,
    DateTime now,
    DateFormat dateFormatter,
    DateFormat timeFormatter,
    pw.Font fontBold,
    dynamic company,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(company?.name ?? "ENTREPRISE",
                    style: pw.TextStyle(font: fontBold, fontSize: 12)),
                pw.Text(company?.subtitle ?? "", style: const pw.TextStyle(fontSize: 8)),
                pw.Text(company?.address ?? "", style: const pw.TextStyle(fontSize: 8)),
                pw.Text('Tel: ${company?.phone ?? ""}', style: const pw.TextStyle(fontSize: 8)),
                pw.Text('RC: ${company?.rc ?? ""}', style: const pw.TextStyle(fontSize: 8)),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text('Genere le ${dateFormatter.format(now)}',
                    style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
                pw.Text('à ${timeFormatter.format(now)}',
                    style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 15),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: PdfColors.orange50,
            border: pw.Border.all(color: PdfColors.orange200),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('eTAT DES ACHATS FOURNISSEUR',
                      style:
                          pw.TextStyle(font: fontBold, fontSize: 13, color: PdfColors.orange900)),
                  pw.Text('Fournisseur : ${supplierName.toUpperCase()}',
                      style: pw.TextStyle(font: fontBold, fontSize: 10)),
                ],
              ),
              pw.Text(
                'Periode : ${dateFormatter.format(startDate)} au ${dateFormatter.format(endDate)}',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey800),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // TABLEAU (SeCURISe)
  // ═══════════════════════════════════════════════════════════════════
  pw.Widget _buildTable(SupplierPurchaseReport report, DateFormat dateFormatter, pw.Font fontBold) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      columnWidths: const {
        0: pw.FixedColumnWidth(55),
        1: pw.FixedColumnWidth(80),
        2: pw.FlexColumnWidth(80),
        3: pw.FixedColumnWidth(80),
        4: pw.FixedColumnWidth(80),
        5: pw.FixedColumnWidth(65),
        6: pw.FixedColumnWidth(80),
        7: pw.FixedColumnWidth(70),
        8: pw.FixedColumnWidth(60),
        9: pw.FixedColumnWidth(60),
      },
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.orange100),
          children: [
            _buildHeaderCell('Date', fontBold),
            _buildHeaderCell('Client', fontBold),
            _buildHeaderCell('fournisseur', fontBold),
            _buildHeaderCell('Designation', fontBold),
            _buildHeaderCell('P.U', fontBold),
            _buildHeaderCell('Qte', fontBold),
            _buildHeaderCell('Montant', fontBold),
            _buildHeaderCell('Trspt', fontBold),
            _buildHeaderCell('Bord_liv', fontBold),
            _buildHeaderCell('Vendeur', fontBold),
          ],
        ),
        ...report.lines.map((line) => pw.TableRow(
              children: [
                _buildCell(dateFormatter.format(line.date)),
                _buildCell(line.clientName ?? "N/A"),
                _buildCell(line.supplierName ?? "N/A"),
                _buildCell(line.designation ?? ""),
                _buildCell(_formatMoney(line.unitPrice), align: pw.Alignment.centerRight),
                _buildCell(line.quantity.toStringAsFixed(0), align: pw.Alignment.center),
                _buildCell(_formatMoney(line.amount),
                    align: pw.Alignment.centerRight, color: PdfColors.blue800, isBold: true),
                _buildCell(_formatMoney(line.transport),
                    align: pw.Alignment.centerRight, color: PdfColors.orange800),
                _buildCell(line.deliveryNote ?? '-'),
                _buildCell(line.vendorName ?? "N/A"),
              ],
            )),
      ],
    );
  }

  pw.Widget _buildSummary(SupplierPurchaseReport report, pw.Font fontBold) {
    final totalAmount = report.lines.fold(0.0, (sum, item) => sum + (item.amount));
    final totalTransport = report.lines.fold(0.0, (sum, item) => sum + (item.transport));

    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Container(
          width: 220,
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey400),
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
          ),
          child: pw.Column(
            children: [
              _buildSummaryRow('Total Articles :', _formatMoney(totalAmount), fontBold),
              _buildSummaryRow('Total Transport :', _formatMoney(totalTransport), fontBold),
              pw.Divider(color: PdfColors.grey400),
              _buildSummaryRow(
                  'TOTAL GeNeRAL :', _formatMoney(totalAmount + totalTransport), fontBold,
                  isGrandTotal: true),
            ],
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // HELPERS (REFACTORED)
  // ═══════════════════════════════════════════════════════════════════

  pw.Widget _buildSummaryRow(String label, String value, pw.Font fontBold,
      {bool isGrandTotal = false}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label,
            style: pw.TextStyle(
                fontSize: isGrandTotal ? 9 : 8,
                fontWeight: isGrandTotal ? pw.FontWeight.bold : null)),
        pw.Text(value,
            style: pw.TextStyle(
                fontSize: isGrandTotal ? 10 : 9,
                font: fontBold,
                color: isGrandTotal ? PdfColors.red900 : PdfColors.black)),
      ],
    );
  }

  pw.Widget _buildHeaderCell(String text, pw.Font font) {
    return pw.Padding(
        padding: const pw.EdgeInsets.all(5),
        child: pw.Text(text,
            style: pw.TextStyle(fontSize: 8, font: font), textAlign: pw.TextAlign.center));
  }

  pw.Widget _buildCell(String text, {pw.Alignment? align, PdfColor? color, bool isBold = false}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(4),
      alignment: align ?? pw.Alignment.centerLeft,
      child: pw.Text(text,
          style: pw.TextStyle(
              fontSize: 7.5,
              color: color ?? PdfColors.black,
              fontWeight: isBold ? pw.FontWeight.bold : null)),
    );
  }

  String _formatMoney(double amount) {
    final formatter = NumberFormat('#,###', 'fr_FR');
    return '${formatter.format(amount.round())} F';
  }

  Future<String> _generateFilePath(String supplierName, DateTime date) async {
    final directory = await getApplicationDocumentsDirectory();
    final cleanName =
        supplierName.toUpperCase().replaceAll(RegExp(r'[^\w\s-]'), '').trim().replaceAll(' ', '_');

    final folder = Directory('${directory.path}/Commandes/$cleanName');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    final dateStr = DateFormat('ddMMyyyy_HHmmss').format(date);
    return '${folder.path}/achat-$cleanName-$dateStr.pdf';
  }
}
