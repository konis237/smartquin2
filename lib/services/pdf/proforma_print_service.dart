// lib/features/proforma/services/proforma_print_service.dart
//
// Modifications par rapport à la version originale :
//   • Utilisation de settings.fontSizeTitle / fontSizeBody / fontSizeSmall
//     à la place des valeurs codees en dur.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/common/models/proforma_item_model.dart';
import 'package:flutter_application_1/common/models/proforma_model.dart';
import 'package:flutter_application_1/common/models/proforma_settings_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ProformaPrintService {
  static Future<Map<String, Uint8List>> _loadFonts() async {
    final regular = await rootBundle.load("assets/fonts/Nunito-Regular.ttf");
    final bold = await rootBundle.load("assets/fonts/Nunito-Bold.ttf");
    return {
      'regular': regular.buffer.asUint8List(),
      'bold': bold.buffer.asUint8List(),
    };
  }

  static Future<Uint8List> _generatePdf(Map<String, dynamic> params) async {
    final proforma = params['proforma'] as ProformaModel;
    final items = params['items'] as List<ProformaItemModel>;
    final company = params['company'] as CompanyModel;
    final settings = params['settings'] as ProformaSettingsModel;
    final vendorName = params['vendorName'] as String?;
    final fontRegularData = params['fontRegular'] as Uint8List;
    final fontBoldData = params['fontBold'] as Uint8List;

    final font = pw.Font.ttf(ByteData.view(fontRegularData.buffer));
    final fontBold = pw.Font.ttf(ByteData.view(fontBoldData.buffer));

    final pdf = pw.Document();

    final margin = pw.EdgeInsets.fromLTRB(
      settings.marginLeft * PdfPageFormat.mm,
      settings.marginTop * PdfPageFormat.mm,
      settings.marginRight * PdfPageFormat.mm,
      settings.marginBottom * PdfPageFormat.mm,
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: margin,
        build: (context) {
          final amountInWords = _numberToFrench(proforma.total.round()).toUpperCase();

          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(proforma, company, settings, font, fontBold, vendorName),
              pw.SizedBox(height: 10),
              _buildClientInfo(proforma, font, fontBold, settings),
              pw.SizedBox(height: 10),
              // Hauteur fixe : 1 ligne header (20) + N lignes × 16 + 2 marges
              pw.Expanded(
                child: _buildTable(items, settings, font, fontBold),
              ),
              pw.SizedBox(height: 6),
              _buildTotal(proforma, font, fontBold, settings),
              pw.SizedBox(height: 4),
              pw.Text(
                'Arrêter la presente Facture Proforma à la somme de : $amountInWords FRANCS CFA',
                style: pw.TextStyle(
                  font: font,
                  fontSize: settings.fontSizeSmall, // ← dynamique
                  fontStyle: pw.FontStyle.italic,
                ),
              ),

              _buildFooter(settings, font, fontBold),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  // ── En-tête ────────────────────────────────────────────────────────────────

  static pw.Widget _buildHeader(
    ProformaModel proforma,
    CompanyModel company,
    ProformaSettingsModel settings,
    pw.Font font,
    pw.Font fontBold,
    String? vendorName,
  ) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                company.name.toUpperCase(),
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: settings.fontSizeTitle, // ← dynamique
                ),
              ),
              if (settings.showCompanySubtitle) ...[
                pw.SizedBox(height: 3),
                pw.Text(
                  company.subtitle,
                  style: pw.TextStyle(
                    font: font,
                    fontSize: settings.fontSizeSmall, // ← dynamique
                  ),
                ),
              ],
              if (settings.showCompanyAddress) ...[
                pw.SizedBox(height: 2),
                pw.Text(
                  'Situe à ${company.address}',
                  style: pw.TextStyle(
                    font: font,
                    fontSize: settings.fontSizeSmall, // ← dynamique
                  ),
                ),
              ],
              if (settings.showCompanyPhone || settings.showCompanyRC) ...[
                pw.SizedBox(height: 2),
                pw.Row(
                  children: [
                    if (settings.showCompanyPhone)
                      pw.Text(
                        'Tel: ${company.phone}',
                        style: pw.TextStyle(
                          font: fontBold,
                          fontSize: settings.fontSizeBody, // ← dynamique
                        ),
                      ),
                    if (settings.showCompanyPhone && settings.showCompanyRC) pw.SizedBox(width: 8),
                    if (settings.showCompanyRC)
                      pw.Text(
                        'RC: ${company.rc}',
                        style: pw.TextStyle(
                          font: fontBold,
                          fontSize: settings.fontSizeBody, // ← dynamique
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(width: 1),
              ),
              child: pw.Text(
                settings.documentTitle,
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: settings.fontSizeTitle, // ← dynamique
                ),
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Text(
              'N°: ${proforma.proformaNumber}',
              style: pw.TextStyle(
                font: fontBold,
                fontSize: settings.fontSizeBody + 1,
              ),
            ),
            pw.SizedBox(height: 3),
            pw.Text(
              'Date: ${_formatDate(proforma.createdAt)}',
              style: pw.TextStyle(
                font: font,
                fontSize: settings.fontSizeBody,
              ),
            ),
            if (vendorName != null) ...[
              pw.SizedBox(height: 3),
              pw.Text(
                'Vendeur: $vendorName',
                style: pw.TextStyle(
                  font: font,
                  fontSize: settings.fontSizeBody,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // ── Infos client ───────────────────────────────────────────────────────────

  static pw.Widget _buildClientInfo(
    ProformaModel proforma,
    pw.Font font,
    pw.Font fontBold,
    ProformaSettingsModel settings,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(width: 0.5),
      ),
      child: pw.Row(
        children: [
          pw.Text(
            'Doit : ',
            style: pw.TextStyle(
              font: fontBold,
              fontSize: settings.fontSizeBody,
            ),
          ),
          pw.Text(
            proforma.clientName.toUpperCase(),
            style: pw.TextStyle(
              font: fontBold,
              fontSize: settings.fontSizeBody + 1,
            ),
          ),
          if (proforma.clientPhone != null) ...[
            pw.SizedBox(width: 20),
            pw.Text(
              'Tel: ${proforma.clientPhone}',
              style: pw.TextStyle(
                font: font,
                fontSize: settings.fontSizeBody,
              ),
            ),
          ],
          if (proforma.clientAddress != null) ...[
            pw.SizedBox(width: 20),
            pw.Text(
              proforma.clientAddress!,
              style: pw.TextStyle(
                font: font,
                fontSize: settings.fontSizeBody,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Tableau des articles ───────────────────────────────────────────────────

  static pw.Widget _buildTable(
    List<ProformaItemModel> items,
    ProformaSettingsModel settings,
    pw.Font font,
    pw.Font fontBold,
  ) {
    final Map<int, pw.TableColumnWidth> columnWidths = {};
    final List<String> headers = [];
    int colIndex = 0;

    if (settings.showQuantity) {
      columnWidths[colIndex++] = const pw.FlexColumnWidth(1.2);
      headers.add('QTE');
    }
    if (settings.showReference) {
      columnWidths[colIndex++] = const pw.FlexColumnWidth(1.8);
      headers.add('Ref.');
    }
    columnWidths[colIndex++] = const pw.FlexColumnWidth(5);
    headers.add('DeSIGNATION');
    if (settings.showUnitPrice) {
      columnWidths[colIndex++] = const pw.FlexColumnWidth(2);
      headers.add('P.U.');
    }
    if (settings.showTotal) {
      columnWidths[colIndex++] = const pw.FlexColumnWidth(2.2);
      headers.add('P. TOTAL');
    }

    final pw.BorderSide borderSide = pw.BorderSide(
      color: PdfColors.black,
      width: settings.borderWidth,
    );
    final pw.BorderSide noBorder = pw.BorderSide.none;

    final pw.TableBorder tableBorder = pw.TableBorder(
      top: settings.showBorders ? borderSide : noBorder,
      bottom: settings.showBorders ? borderSide : noBorder,
      left: settings.showBorders ? borderSide : noBorder,
      right: settings.showBorders ? borderSide : noBorder,
      horizontalInside: settings.showHorizontalLines ? borderSide : noBorder,
      verticalInside: settings.showVerticalLines ? borderSide : noBorder,
    );

    return pw.Table(
      border: tableBorder,
      columnWidths: columnWidths,
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.grey200),
          children: headers.map((h) => _headerCell(h, fontBold, settings.fontSizeBody)).toList(),
        ),
        ...items.map((item) {
          final cells = <pw.Widget>[];
          if (settings.showQuantity) {
            cells.add(_cell(
                item.quantity
                    .toStringAsFixed(item.quantity == item.quantity.roundToDouble() ? 0 : 2),
                font,
                settings.fontSizeBody));
          }
          if (settings.showReference) {
            cells.add(_cell(item.reference ?? '-', font, settings.fontSizeBody));
          }
          cells.add(_cell(
            item.productName.toUpperCase(),
            font,
            settings.fontSizeBody,
            align: pw.TextAlign.left,
          ));
          if (settings.showUnitPrice) {
            cells.add(_cell(_fmt(item.unitPrice), font, settings.fontSizeBody));
          }
          if (settings.showTotal) {
            cells.add(_cell(_fmt(item.total), fontBold, settings.fontSizeBody));
          }
          return pw.TableRow(children: cells);
        }),
        ...List.generate(
          (30 - items.length).clamp(0, 30),
          (_) {
            final emptyCells = <pw.Widget>[];
            if (settings.showQuantity) emptyCells.add(_emptyCell());
            if (settings.showReference) emptyCells.add(_emptyCell());
            emptyCells.add(_emptyCell());
            if (settings.showUnitPrice) emptyCells.add(_emptyCell());
            if (settings.showTotal) emptyCells.add(_emptyCell());
            return pw.TableRow(children: emptyCells);
          },
        ),
      ],
    );
  }

  // ── Total ──────────────────────────────────────────────────────────────────

  static pw.Widget _buildTotal(
    ProformaModel proforma,
    pw.Font font,
    pw.Font fontBold,
    ProformaSettingsModel settings,
  ) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Container(
          width: 200,
          decoration: pw.BoxDecoration(
            border: pw.Border.all(width: settings.borderWidth),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text(
                  'TOTAL',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: settings.fontSizeBody + 2,
                  ),
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text(
                  _fmt(proforma.total),
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: settings.fontSizeBody + 3,
                    color: PdfColors.blue900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Pied de page ───────────────────────────────────────────────────────────

  static pw.Widget _buildFooter(
    ProformaSettingsModel settings,
    pw.Font font,
    pw.Font fontBold,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        if (settings.mentionLegale1.isNotEmpty) ...[
          pw.Text(
            settings.mentionLegale1,
            style: pw.TextStyle(
              font: font,
              fontSize: settings.fontSizeSmall,
            ),
          ),
          pw.SizedBox(height: 2),
        ],
        if (settings.mentionLegale2.isNotEmpty) ...[
          pw.Text(
            settings.mentionLegale2,
            style: pw.TextStyle(
              font: font,
              fontSize: settings.fontSizeSmall,
            ),
          ),
          pw.SizedBox(height: 6),
        ],
        pw.SizedBox(height: 6),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            if (settings.showSignatureVendeur)
              pw.Text(
                settings.signatureVendeurLabel,
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: settings.fontSizeBody + 1,
                ),
              ),
            if (settings.showSignatureClient)
              pw.Text(
                settings.signatureClientLabel,
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: settings.fontSizeBody + 1,
                ),
              ),
          ],
        ),
      ],
    );
  }

  // ── Cellules ───────────────────────────────────────────────────────────────

  static pw.Widget _headerCell(String text, pw.Font font, double fontSize) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 4),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: font, fontSize: fontSize),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static pw.Widget _cell(
    String text,
    pw.Font font,
    double fontSize, {
    pw.TextAlign align = pw.TextAlign.center,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: font, fontSize: fontSize),
        textAlign: align,
      ),
    );
  }

  static pw.Widget _emptyCell() {
    return pw.Container(
      height: 18,
      padding: const pw.EdgeInsets.all(4),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  static String _fmt(double v) => '${v.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]} ',
      )} F';

  static String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

static String _numberToFrench(int number) {
  if (number == 0) return "zéro";

  const units = [
    "", "un", "deux", "trois", "quatre", "cinq",
    "six", "sept", "huit", "neuf", "dix",
    "onze", "douze", "treize", "quatorze", "quinze",
    "seize", "dix-sept", "dix-huit", "dix-neuf"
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
  // ── Point d'entree public ──────────────────────────────────────────────────

  static Future<void> saveAnddebugPrint({
    required ProformaModel proforma,
    required List<ProformaItemModel> items,
    required CompanyModel company,
    required ProformaSettingsModel settings,
    String? vendorName,
  }) async {
    try {
      final fonts = await _loadFonts();

      final pdfBytes = await compute(_generatePdf, {
        'proforma': proforma,
        'items': items,
        'company': company,
        'settings': settings,
        'vendorName': vendorName,
        'fontRegular': fonts['regular'],
        'fontBold': fonts['bold'],
      });

      final baseDir = await getApplicationDocumentsDirectory();
      final folderPath = '${baseDir.path}/Proformas';
      final folder = Directory(folderPath);
      if (!await folder.exists()) await folder.create(recursive: true);

      final fileName = 'Proforma_${proforma.proformaNumber}.pdf';
      final file = File('$folderPath/$fileName');
      await file.writeAsBytes(pdfBytes);

      final printers = await Printing.listPrinters();
      final printer = printers.firstWhere(
        (p) => p.isDefault,
        orElse: () => printers.first,
      );

      await Printing.directPrintPdf(
        printer: printer,
        format: PdfPageFormat.a4,
        onLayout: (_) async => pdfBytes,
        // usePrinterSettings: true,
        name: fileName,
      );
    } catch (e) {
      debugPrint('❌ Erreur impression proforma: $e');
      rethrow;
    }
  }
}
