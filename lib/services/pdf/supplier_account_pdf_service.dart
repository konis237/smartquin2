import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/common/models/supplier_model.dart';
import 'package:flutter_application_1/services/isar/report_service.dart';
// Importe ton modele d'entreprise Isar ici
// import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class SupplierAccountPdfService {
  final ReportService _reportService = ReportService();

  Future<String> generateSupplierAccountPdf({
    required int supplierId,
    required DateTime startDate,
    required DateTime endDate,
    required CompanyModel company, // Ajoute l'objet company recupere depuis Isar
  }) async {
    // 1. Charger les polices (Indispensable pour eviter l'erreur Helvetica)
    final fontData = await rootBundle.load("assets/fonts/Nunito-Regular.ttf");
    final fontBoldData = await rootBundle.load("assets/fonts/Nunito-Bold.ttf");
    final ttf = pw.Font.ttf(fontData);
    final ttfBold = pw.Font.ttf(fontBoldData);

    // 2. Recuperer les donnees
    final report = await _reportService.generateSupplierAccountReport(
      supplierId,
      startDate,
      endDate,
    );

    final pdf = pw.Document();

    // 3. Ajouter la page avec le THeME de police
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        // Appliquer la police Nunito à tout le document
        theme: pw.ThemeData.withFont(base: ttf, bold: ttfBold),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 10),
          child: pw.Text(
            'Page ${context.pageNumber} sur ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
          ),
        ),
        build: (context) => [
          _buildHeader(report.supplier, startDate, endDate, company),
          pw.SizedBox(height: 20),
          _buildTransactionsTable(report.transactions),
          pw.SizedBox(height: 20),
          _buildTotals(report, ttfBold),
        ],
      ),
    );

    // 4. Sauvegarde
    final output = await _getOutputPath(report.supplier.name);
    final file = File(output);
    await file.writeAsBytes(await pdf.save());

    return output;
  }

  pw.Widget _buildHeader(
      SupplierModel supplier, DateTime start, DateTime end, CompanyModel company) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(company.name.toUpperCase() ?? "MON ENTREPRISE",
                    style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                pw.Text(company.address ?? "", style: const pw.TextStyle(fontSize: 8)),
                pw.Text(company.phone ?? "", style: const pw.TextStyle(fontSize: 8)),
              ],
            ),
            pw.Text(
              'SOLDE FOURNISSEUR',
              style: pw.TextStyle(
                  fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.orange900),
            ),
          ],
        ),
        pw.SizedBox(height: 15),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("FOURNISSEUR :",
                    style: pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
                pw.Text(supplier.name.toUpperCase(),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text('Tel: ${supplier.phone ?? "N/A"}', style: const pw.TextStyle(fontSize: 9)),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text('Periode du ${_formatDate(start)} au ${_formatDate(end)}',
                    style: const pw.TextStyle(fontSize: 9)),
                pw.Text('edite le: ${_formatDate(DateTime.now())}',
                    style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey)),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 5),
        pw.Divider(thickness: 1, color: PdfColors.orange900),
      ],
    );
  }

  pw.Widget _buildTransactionsTable(List<AccountTransaction> transactions) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.orange100),
          children: [
            _buildTableHeader('Date'),
            _buildTableHeader('Reference'),
            _buildTableHeader('Libelle'),
            _buildTableHeader('Debit (+)'),
            _buildTableHeader('Credit (-)'),
            _buildTableHeader('Solde'),
          ],
        ),
        ...transactions.map((t) => pw.TableRow(
              children: [
                _buildTableCell(_formatDate(t.date)),
                _buildTableCell(t.reference),
                _buildTableCell(t.label),
                _buildTableCell(t.debit != null ? _formatMoney(t.debit!) : '-',
                    align: pw.TextAlign.right),
                _buildTableCell(t.credit != null ? _formatMoney(t.credit!) : '-',
                    align: pw.TextAlign.right),
                _buildTableCell(_formatMoney(t.balance), align: pw.TextAlign.right, bold: true),
              ],
            )),
      ],
    );
  }

  pw.Widget _buildTotals(SupplierAccountReport report, pw.Font fontBold) {
    final textAmount = _numberToFrench(report.finalBalance.round().abs());

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Container(
          width: 200,
          child: pw.Column(
            children: [
              _buildTotalRow('Total Debit :', _formatMoney(report.totalDebits)),
              _buildTotalRow('Total Credit :', _formatMoney(report.totalCredits)),
              pw.Divider(),
              _buildTotalRow('SOLDE FINAL :', '${_formatMoney(report.finalBalance)} FCFA',
                  isBold: true),
            ],
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Text(
          'Arrête le present solde à la somme de : ${textAmount.toUpperCase()} FRANCS CFA',
          style: pw.TextStyle(font: fontBold, fontSize: 8, fontStyle: pw.FontStyle.italic),
        ),
      ],
    );
  }

  pw.Widget _buildTotalRow(String label, String value, {bool isBold = false}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label,
            style: pw.TextStyle(fontSize: 9, fontWeight: isBold ? pw.FontWeight.bold : null)),
        pw.Text(value,
            style: pw.TextStyle(fontSize: 9, fontWeight: isBold ? pw.FontWeight.bold : null)),
      ],
    );
  }

  // --- Helpers ---
  pw.Widget _buildTableHeader(String text) => pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(text,
          style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
          textAlign: pw.TextAlign.center));
  pw.Widget _buildTableCell(String text,
          {pw.TextAlign align = pw.TextAlign.left, bool bold = false}) =>
      pw.Padding(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(text,
              style: pw.TextStyle(fontSize: 7, fontWeight: bold ? pw.FontWeight.bold : null),
              textAlign: align));

  String _formatDate(DateTime date) => DateFormat('dd/MM/yyyy').format(date);
  String _formatMoney(double amount) => NumberFormat('#,###', 'fr_FR').format(amount);

  Future<String> _getOutputPath(String supplierName) async {
    final directory = await getApplicationDocumentsDirectory();
    final sanitizedName =
        supplierName.replaceAll(RegExp(r'[^\w\s- ]'), '').trim().replaceAll(' ', '_');
    final folder = Directory('${directory.path}/Fournisseurs/$sanitizedName');
    if (!await folder.exists()) await folder.create(recursive: true);
    return '${folder.path}/Solde_${DateFormat('ddMMyy_HHmm').format(DateTime.now())}.pdf';
  }

  static String _numberToFrench(int number) {
    if (number == 0) return "zéro";

    const units = [
      "",
      "un",
      "deux",
      "trois",
      "quatre",
      "cinq",
      "six",
      "sept",
      "huit",
      "neuf",
      "dix",
      "onze",
      "douze",
      "treize",
      "quatorze",
      "quinze",
      "seize",
      "dix-sept",
      "dix-huit",
      "dix-neuf"
    ];

    String convert(int n) {
      if (n < 20) return units[n];

      if (n < 70) {
        int d = n ~/ 10;
        int u = n % 10;
        const dizaines = ["", "", "vingt", "trente", "quarante", "cinquante", "soixante"];
        String base = dizaines[d];
        if (u == 0) return base;
        if (u == 1) return "$base et un";
        return "$base-${units[u]}";
      }

      if (n < 80) {
        // 70–79 : soixante + 10..19
        int r = n - 60; // r = 10..19
        if (r == 11) return "soixante et onze";
        return "soixante-${units[r]}";
      }

      if (n < 100) {
        // 80–99 : quatre-vingt(s) + reste
        int r = n - 80;
        if (r == 0) return "quatre-vingts";
        return "quatre-vingt-${convert(r)}";
      }

      if (n < 1000) {
        int c = n ~/ 100;
        int r = n % 100;
        String centaine = c == 1 ? "cent" : "${units[c]} cent";
        if (r == 0 && c > 1) centaine += "s"; // accord : deux cents
        return r > 0 ? "$centaine ${convert(r)}" : centaine;
      }

      if (n < 1000000) {
        int m = n ~/ 1000;
        int r = n % 1000;
        // "mille" est invariable, jamais "milles"
        String millier = m == 1 ? "mille" : "${convert(m)} mille";
        return r > 0 ? "$millier ${convert(r)}" : millier;
      }

      return n.toString();
    }

    return convert(number).replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
