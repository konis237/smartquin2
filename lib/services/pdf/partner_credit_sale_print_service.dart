import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_item_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/services/sync/RemotePrintService.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Service d'impression de factures de vente à credit partenaires
class PartnerCreditSalePrintService {
  /// Charge les polices une seule fois pour eviter des lectures disque repetitives
  static Future<Map<String, Uint8List>> _loadFonts() async {
    // CORRECTION 1 : S'assurer que les assets peuvent être charges
    WidgetsFlutterBinding.ensureInitialized();
    final regular = await rootBundle.load("assets/fonts/Nunito-Regular.ttf");
    final bold = await rootBundle.load("assets/fonts/Nunito-Bold.ttf");
    return {
      'regular': regular.buffer.asUint8List(),
      'bold': bold.buffer.asUint8List(),
    };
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

  static Future<Uint8List> _generatePdfTask(Map<String, dynamic> data) async {
    final pdf = pw.Document();
    final fontData = pw.Font.ttf(ByteData.view(data['fontRegular'].buffer));
    final fontBoldData = pw.Font.ttf(ByteData.view(data['fontBold'].buffer));

    // Calcul du prix en lettres
    final double totalAmount = data['sale'].montantTotal;
    final String prixEnLettres = _numberToFrench(totalAmount.round()).toUpperCase();
    double baseHeight = 100; // en mm (header + footer)
    double rowHeight = 8; // hauteur realiste d'une ligne
    List<PartnerCreditSaleItemModel> items = data['items'];

    double totalHeight = baseHeight + (items.length * rowHeight);

    final customFormat = PdfPageFormat(
      210 * PdfPageFormat.mm, // ou 80mm si papier etroit
      totalHeight * PdfPageFormat.mm,
    );
    pdf.addPage(
      pw.Page(
        pageFormat: customFormat,
        margin: const pw.EdgeInsets.all(10),
        // CORRECTION 2 : Forcer le theme pour eviter l'erreur Helvetica Unicode
        theme: pw.ThemeData.withFont(
          base: fontData,
          bold: fontBoldData,
        ),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _buildHeader(data['sale'], data['partner'], data['company'], fontData, fontBoldData,
                data['vendorName'], data['isVente']),
            _buildItemsTable(data['items'], fontData, fontBoldData),
            pw.SizedBox(height: 6),
            _buildTotal(data['sale'], fontData, fontBoldData, prixEnLettres),
            _buildFooter(fontData, fontBoldData),
          ],
        ),
      ),
    );
    return pdf.save();
  }

  static Future<void> saveAndOpenInvoice({
    required PartnerCreditSaleModel sale,
    required List<PartnerCreditSaleItemModel> items,
    required PartnerModel partner,
    required CompanyModel company,
    String? vendorName,
    NetworkService? networkService,
    bool isVente = false,
  }) async {
    try {
      final remotePrintService = RemotePrintService();
      final printViaServer = await remotePrintService.isPrintViaServerEnabled();

      if (printViaServer && networkService != null) {
        // Imprimer via le serveur
        final result = await remotePrintService.requestPrintPartnerOnServer(
          sale: sale,
          company: company,
          items: items,
          networkService: networkService,
          partner: partner,
          vendorName: vendorName,
        );

        if (result['success'] == true) {
          debugPrint('✅ ${result['message']}');
          return;
        } else {
          debugPrint('⚠️ echec impression serveur: ${result['message']}');
          debugPrint('🔄 Bascule sur impression locale...');
          // Continue vers l'impression locale en cas d'echec
        }
      }
      final fonts = await _loadFonts();

      final pdfBytes = await compute(_generatePdfTask, {
        'sale': sale,
        'isVente': isVente,
        'items': items,
        'partner': partner,
        'vendorName': vendorName,
        'company': company,
        'fontRegular': fonts['regular'],
        'fontBold': fonts['bold'],
      });

      // CORRECTION 3 : Organisation des dossiers
      final baseDir = await getApplicationDocumentsDirectory();
      final String partnerFolderName = partner.nom.replaceAll(RegExp(r'[^\w\s-]'), '').trim();
      final Directory folder = Directory('${baseDir.path}/Partenaires/$partnerFolderName');

      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }

      final fileName = 'Facture_Credit_${sale.numeroFacture}.pdf';
      final file = File('${folder.path}/$fileName');
      await file.writeAsBytes(pdfBytes);

      const double sectionHeight = (22.0 / 3.0) * PdfPageFormat.inch;
      const double pageWidth = 9.5 * PdfPageFormat.inch;

      // Calculer combien de sections sont necessaires
      // Vous pouvez determiner cela selon le nombre d'items
      int sectionsNeeded = 1;

      final PdfPageFormat customFormat = PdfPageFormat(
        pageWidth,
        sectionHeight, // La hauteur devient 3.66, 7.32 ou 11 pouces
      );
      List<Printer> printers = await Printing.listPrinters();
      final printer = printers.firstWhere(
        (p) => p.isDefault,
        orElse: () => printers.first,
      );

      // 6. Affichage de l'aperçu
      await Printing.directPrintPdf(
        printer: printer,
        format: customFormat,
        onLayout: (PdfPageFormat format) async => pdfBytes,
        usePrinterSettings: true,
        forceCustomPrintPaper: true,
        name: fileName,
        dynamicLayout: true,
      );
    } catch (e) {
      debugPrint('❌ Erreur: $e');
      rethrow;
    }
  }
  // --- Gardez vos methodes _buildHeader, _buildItemsTable, etc. inchangees ---
  // --- Assurez-vous simplement qu'elles sont toutes statiques (static) ---

  // ==========================================
  // COMPOSANTS DU PDF
  // ==========================================

  /// En-tête avec infos entreprise, partenaire et numero facture
  static pw.Widget _buildHeader(PartnerCreditSaleModel sale, PartnerModel partner,
      CompanyModel company, pw.Font font, pw.Font fontBold, String? vendorName, bool isVente) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            // Infos entreprise
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  company.name.toUpperCase(), // Dynamique
                  style: pw.TextStyle(font: fontBold, fontSize: 12),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  company.subtitle, // Dynamique
                  style: pw.TextStyle(font: fontBold, fontSize: 8),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  company.address, // Dynamique
                  style: pw.TextStyle(font: fontBold, fontSize: 8),
                ),
                pw.SizedBox(height: 2),
                pw.Row(
                  children: [
                    pw.Text(
                      'Tel: ${company.phone}', // Dynamique
                      style: pw.TextStyle(fontSize: 8, font: fontBold),
                    ),
                    pw.SizedBox(width: 2),
                    pw.Text(
                      'RC: ${company.rc}', // Dynamique
                      style: pw.TextStyle(fontSize: 8, font: fontBold),
                    ),
                  ],
                ),
              ],
            ),
            // Date, heure et vendeur
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.RichText(
                  text: pw.TextSpan(
                    children: [
                      pw.TextSpan(
                        text: 'Date : ',
                        style: pw.TextStyle(font: font, fontSize: 10),
                      ),
                      pw.TextSpan(
                        text: _formatDate(sale.date),
                        style: pw.TextStyle(font: fontBold, fontSize: 10),
                      ),
                      pw.TextSpan(
                        text: '                         ',
                        style: pw.TextStyle(font: fontBold, fontSize: 10),
                      ),
                      pw.TextSpan(
                        text: _formatTime(sale.date),
                        style: pw.TextStyle(font: fontBold, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  'Vendeur: ${vendorName ?? 'Inconnu'}',
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 10,
                  ),
                ),
                pw.Text(
                  'Partenaire: ${partner.nom}',
                  style: pw.TextStyle(font: fontBold, fontSize: 10),
                ),
              ],
            ),
          ],
        ),

        pw.SizedBox(height: 2),

        // Numero de facture et type
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.RichText(
              text: pw.TextSpan(
                children: [
                  pw.TextSpan(
                    text: 'FACTURE À CReDIT N° ',
                    style: pw.TextStyle(
                      font: fontBold,
                      fontSize: 11,
                    ),
                  ),
                  pw.TextSpan(
                    text: sale.numeroFacture,
                    style: pw.TextStyle(
                      font: fontBold,
                      fontSize: 11,
                      color: PdfColors.blue900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Tableau des articles
  static pw.Widget _buildItemsTable(
    List<PartnerCreditSaleItemModel> items,
    pw.Font font,
    pw.Font fontBold,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey700, width: 1),
      columnWidths: {
        0: const pw.FlexColumnWidth(2), // Reference
        1: const pw.FlexColumnWidth(5), // Designation
        2: const pw.FlexColumnWidth(1.2), // Qte
        3: const pw.FlexColumnWidth(1.8), // P.U.
        4: const pw.FlexColumnWidth(2.2), // Mt. TOTAL
      },
      children: [
        // En-tête
        pw.TableRow(
          decoration: pw.BoxDecoration(
            color: PdfColors.grey200,
          ),
          children: [
            _buildTableHeader('Reference', fontBold),
            _buildTableHeader('Designation', fontBold),
            _buildTableHeader('Qte', fontBold),
            _buildTableHeader('P.U', fontBold),
            _buildTableHeader('Mt. TOTAL', fontBold),
          ],
        ),

        // Lignes des articles
        ...items.map((item) {
          return pw.TableRow(
            children: [
              _buildTableCell(
                item.productReference ?? '-',
                font,
              ),
              _buildTableCell(
                item.productName.toUpperCase(),
                font,
                align: pw.TextAlign.left,
              ),
              _buildTableCell(
                item.quantite.toStringAsFixed(2),
                font,
              ),
              _buildTableCell(
                _formatMoney(item.prixUnitaire),
                font,
              ),
              _buildTableCell(
                _formatMoney(item.total),
                fontBold,
              ),
            ],
          );
        }),
      ],
    );
  }

  /// Total
  static pw.Widget _buildTotal(
      PartnerCreditSaleModel sale, pw.Font font, pw.Font fontBold, String prixEnLettres) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          'Arrête la presente facture à la somme de : $prixEnLettres FRANCS CFA',
          style: pw.TextStyle(font: font, fontSize: 9, fontStyle: pw.FontStyle.italic),
        ),
        pw.Text(
          'MONTANT TOTAL',
          style: pw.TextStyle(
            font: fontBold,
            fontSize: 10,
          ),
        ),
        pw.Text(
          _formatMoney(sale.montantTotal),
          style: pw.TextStyle(
            font: fontBold,
            fontSize: 12,
            color: PdfColors.blue900,
          ),
        ),
      ],
    );
  }

  /// Pied de page avec signatures
  static pw.Widget _buildFooter(pw.Font font, pw.Font fontBold) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Signature contrôleur
        pw.Container(
          width: 150,
          child: pw.Text(
            'Caissiere',
            style: pw.TextStyle(
              fontSize: 11,
            ),
          ),
        ),
        // Signature contrôleur
        pw.Container(
          width: 150,
          child: pw.Text(
            'Contrôleur',
            style: pw.TextStyle(
              fontSize: 11,
            ),
          ),
        ),

        // Signature client
        pw.Container(
          width: 150,
          child: pw.Text(
            'Client',
            style: pw.TextStyle(
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // HELPERS
  // ==========================================

  static pw.Widget _buildTableHeader(String text, pw.Font font) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(3),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 10,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static pw.Widget _buildTableCell(
    String text,
    pw.Font font, {
    pw.TextAlign align = pw.TextAlign.center,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(2),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 9),
        textAlign: align,
      ),
    );
  }

  static String _formatMoney(double amount) {
    return amount.toStringAsFixed(2).replaceAll('.', ',');
  }

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  static String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}:${date.second.toString().padLeft(2, '0')}';
  }

  static PdfColor _getStatusColor(SaleStatus status) {
    switch (status) {
      case SaleStatus.impayee:
        return PdfColors.red;
      case SaleStatus.partiellementPayee:
        return PdfColors.orange;
      case SaleStatus.soldee:
        return PdfColors.green;
    }
  }

  static String _getStatusLabel(SaleStatus status) {
    switch (status) {
      case SaleStatus.impayee:
        return 'IMPAYeE';
      case SaleStatus.partiellementPayee:
        return 'PARTIELLE';
      case SaleStatus.soldee:
        return 'SOLDeE';
    }
  }
}
