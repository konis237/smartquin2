import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/common/models/invoice_item_model.dart';
import 'package:flutter_application_1/common/models/invoice_model.dart';
import 'package:flutter_application_1/services/sync/RemotePrintService.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Service d'impression de factures - Style Professionnel
/// ✅ Design epure et moderne comme l'image
/// ✅ Support Unicode complet
/// ✅ Fonctionne sur Windows Desktop
class InvoicePrintService {
  // ... vos constantes (companyName, etc.) ...

  /// Charge les polices une seule fois pour optimiser
  static Future<Map<String, Uint8List>> _loadFonts() async {
    final regular = await rootBundle.load("assets/fonts/Nunito-Regular.ttf");
    final bold = await rootBundle.load("assets/fonts/Nunito-Bold.ttf");
    return {
      'regular': regular.buffer.asUint8List(),
      'bold': bold.buffer.asUint8List(),
    };
  }

  /// La fonction de generation isolee (ne bloque pas l'UI)
  static Future<Uint8List> _generatePdfTask(Map<String, dynamic> params) async {
    final invoice = params['invoice'] as InvoiceModel;
    final items = params['items'] as List<InvoiceItemModel>;
    final company = params['company'] as CompanyModel;
    final vendorName = params['vendorName'] as String?;
    final fontRegularData = params['fontRegular'] as Uint8List;
    final fontBoldData = params['fontBold'] as Uint8List;
    final clientName = params['clientName'] as String?;

    final pdf = pw.Document();
    final fontData = pw.Font.ttf(ByteData.view(fontRegularData.buffer));
    final fontBoldDataConverted = pw.Font.ttf(ByteData.view(fontBoldData.buffer));
    double baseHeight = 60; // en mm (header + footer)
    double rowHeight = 8; // hauteur realiste d'une ligne

    double totalHeight = baseHeight + (items.length * rowHeight);

    final customFormat = PdfPageFormat(
      210 * PdfPageFormat.mm, // ou 80mm si papier etroit
      totalHeight * PdfPageFormat.mm,
    );
    pdf.addPage(
      pw.Page(
        pageFormat: customFormat,
        margin: const pw.EdgeInsets.all(20),
        build: (context) {
          final amountInWords = _numberToFrench(invoice.total.round()).toUpperCase();
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(
                  invoice, fontData, fontBoldDataConverted, vendorName, company, clientName),
              pw.SizedBox(height: 6),
              _buildItemsTable(items, fontData, fontBoldDataConverted),
              pw.SizedBox(height: 5),
              _buildTotal(invoice, fontData, fontBoldDataConverted),
              pw.SizedBox(height: 1),
              pw.Text(
                'NB: La somme est de : $amountInWords FRANCS CFA',
                style: pw.TextStyle(
                  // Utilise la police grasse
                  fontSize: 9,
                  fontStyle: pw.FontStyle.italic,
                ),
                textAlign: pw.TextAlign.right,
              ),
              pw.SizedBox(height: 5),
              _buildFooter(fontData, fontBoldDataConverted),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static Future<void> saveAndOpenInvoice({
    required InvoiceModel invoice,
    required CompanyModel company,
    required List<InvoiceItemModel> items,
    String? clientName,
    String? vendorName,
    NetworkService? networkService, // ✅ NOUVEAU
  }) async {
    try {
      // ✅ Verifier si l'impression via serveur est activee
      final remotePrintService = RemotePrintService();
      final printViaServer = await remotePrintService.isPrintViaServerEnabled();

      if (printViaServer && networkService != null) {
        // Imprimer via le serveur
        final result = await remotePrintService.requestPrintOnServer(
          invoice: invoice,
          company: company,
          items: items,
          networkService: networkService,
          clientName: clientName,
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

      // ✅ Impression locale (code existant)
      debugPrint('🔄 Chargement des ressources et calcul...');

      // 1. Charger les polices
      final fonts = await _loadFonts();

      // 2. Generer le PDF dans un Isolate
      final pdfBytes = await compute(_generatePdfTask, {
        'invoice': invoice,
        'items': items,
        'company': company,
        'vendorName': vendorName,
        'fontRegular': fonts['regular'],
        'fontBold': fonts['bold'],
        'clientName': clientName,
      });

      debugPrint('💾 Organisation du dossier et sauvegarde...');

      // 1. Recuperer le chemin de base (Documents)
      final baseDir = await getApplicationDocumentsDirectory();

      // 2. Definir le chemin du sous-dossier (ex: Factures)
      final String folderPath = '${baseDir.path}/Factures';
      final Directory folder = Directory(folderPath);

      // 3. Creer le dossier s'il n'existe pas
      if (!await folder.exists()) {
        await folder.create(recursive: true);
        debugPrint("📂 Dossier Factures cree à l'adresse: $folderPath");
      }

      // 4. Preparer le fichier final
      final fileName = 'Facture_${invoice.invoiceNumber}.pdf';
      final file = File('$folderPath/$fileName');

      // 5. ecrire les donnees
      await file.writeAsBytes(pdfBytes);
      debugPrint('✅ Fichier sauvegarde dans : ${file.path}');
      // Definition de la section de base (1/3 de 11 pouces)
      const double sectionHeight = (11.0 / 3.0) * PdfPageFormat.inch;
      const double pageWidth = 9.5 * PdfPageFormat.inch;

      // Calculer combien de sections sont necessaires
      // Vous pouvez determiner cela selon le nombre d'items
      int sectionsNeeded = 1;

      final PdfPageFormat customFormat = PdfPageFormat(
        pageWidth,
        sectionsNeeded * sectionHeight, // La hauteur devient 3.66, 7.32 ou 11 pouces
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

  // Gardez vos fonctions _buildHeader, _buildItemsTable, etc. telles quelles.
  // Assurez-vous simplement qu'elles sont statiques (static).

  // ==========================================
  // COMPOSANTS DU PDF
  // ==========================================

  /// En-tête avec infos entreprise et numero facture
  static pw.Widget _buildHeader(
    InvoiceModel invoice,
    pw.Font font,
    pw.Font fontBold,
    String? vendorName,
    CompanyModel company, // <--- AJOUT DU MODeLE ICI
    String? clientName,
  ) {
    return pw.Row(children: [
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            company.name.toUpperCase(), // Dynamique
            style: pw.TextStyle(fontSize: 12, font: fontBold),
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            company.subtitle, // Dynamique
            style: pw.TextStyle(fontSize: 7),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            company.address, // Dynamique
            style: pw.TextStyle(fontSize: 7),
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

      // Espace entre les colonnes
      pw.Spacer(),

      // reste de l'en-tête (Date, Facture N°, Vendeur)
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text(
            'Facture N°: ${invoice.invoiceNumber}',
            style: pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            'Date: ${invoice.createdAt.toLocal().toString().split(' ')[0]}, heure : ${invoice.createdAt.toLocal().toString().split(' ')[1].substring(0, 5)}',
            style: pw.TextStyle(fontSize: 9),
          ),
          if (vendorName != null) ...[
            pw.SizedBox(height: 3),
            pw.Text(
              'Vendeur: $vendorName',
              style: pw.TextStyle(fontSize: 9),
            ),
          ],
          if (clientName != null) ...[
            pw.SizedBox(height: 3),
            pw.Text(
              'Client: $clientName',
              style: pw.TextStyle(fontSize: 9),
            ),
          ],
        ],
      ),
    ]);
  }

  static pw.Widget _buildItemsTable(
    List<InvoiceItemModel> items,
    pw.Font font,
    pw.Font fontBold,
  ) {
    return pw.Table(
      // On garde uniquement les bordures exterieures
      border: pw.TableBorder(
        top: pw.BorderSide(color: PdfColors.black, width: 1, style: pw.BorderStyle.dotted),
        bottom: pw.BorderSide(color: PdfColors.black, width: 1, style: pw.BorderStyle.dotted),
        left: pw.BorderSide(color: PdfColors.black, width: 1, style: pw.BorderStyle.dotted),
        right: pw.BorderSide(color: PdfColors.black, width: 1, style: pw.BorderStyle.dotted),
        horizontalInside:
            pw.BorderSide(color: PdfColors.black, width: 1, style: pw.BorderStyle.dotted),
        verticalInside:
            pw.BorderSide(color: PdfColors.black, width: 1, style: pw.BorderStyle.dotted),
        // On NE met PAS de horizontalInside ni de verticalInside pour eviter les lignes entre produits
      ),
      columnWidths: {
        0: const pw.FlexColumnWidth(2), // Reference
        1: const pw.FlexColumnWidth(5), // Designation
        2: const pw.FlexColumnWidth(1.2), // Qte
        3: const pw.FlexColumnWidth(1.8), // P.U.
        4: const pw.FlexColumnWidth(2.2), // Mt. TOTAL
      },
      children: [
        // En-tête avec un fond gris leger et une ligne de separation en bas
        pw.TableRow(
          // decoration: pw.BoxDecoration(
          //   border: const pw.Border(bottom: pw.BorderSide(color: PdfColors.black, width: 1)),
          // ),
          children: [
            _buildTableHeader('Reference', fontBold),
            _buildTableHeader('Designation', fontBold),
            _buildTableHeader('Qte', fontBold),
            _buildTableHeader('P.U', fontBold),
            _buildTableHeader('Mt. TOTAL', fontBold),
          ],
        ),

        // Lignes des articles sans lignes de separation
        ...items.map((item) {
          return pw.TableRow(
            children: [
              _buildTableCell(item.reference?.toString() ?? '-', font),
              _buildTableCell(
                item.productName.toUpperCase(),
                font,
                align: pw.TextAlign.left,
              ),
              _buildTableCell(item.quantity.toStringAsFixed(2), font),
              _buildTableCell(_formatMoney(item.price), font),
              _buildTableCell(_formatMoney(item.total), fontBold),
            ],
          );
        }),
      ],
    );
  }

  /// Tableau des articles (style de l'image)
  // static pw.Widget _buildItemsTable(
  //   List<InvoiceItemModel> items,
  //   pw.Font font,
  //   pw.Font fontBold,
  // ) {
  //   return pw.Table(
  //     border: pw.TableBorder.all(color: PdfColors.black, width: 1, style: pw.BorderStyle.dotted),
  //     columnWidths: {
  //       0: const pw.FlexColumnWidth(2), // Reference
  //       1: const pw.FlexColumnWidth(5), // Designation
  //       2: const pw.FlexColumnWidth(1.2), // Qte
  //       3: const pw.FlexColumnWidth(1.8), // P.U.
  //       4: const pw.FlexColumnWidth(2.2), // Mt. TOTAL
  //     },
  //     children: [
  //       // En-tête
  //       pw.TableRow(
  //         decoration: pw.BoxDecoration(
  //           color: PdfColors.grey200,
  //         ),
  //         children: [
  //           _buildTableHeader('Reference', fontBold),
  //           _buildTableHeader('Designation', fontBold),
  //           _buildTableHeader('Qte', fontBold),
  //           _buildTableHeader('P.U', fontBold),
  //           _buildTableHeader('Mt. TOTAL', fontBold),
  //         ],
  //       ),

  //       // Lignes des articles
  //       ...items.map((item) {
  //         return pw.TableRow(
  //           children: [
  //             _buildTableCell(
  //               item.reference.toString() ?? '-',
  //               font,
  //             ),
  //             _buildTableCell(
  //               item.productName.toUpperCase() ?? 'Produit',
  //               font,
  //               align: pw.TextAlign.left,
  //             ),
  //             _buildTableCell(
  //               item.quantity.toStringAsFixed(2),
  //               font,
  //             ),
  //             _buildTableCell(
  //               _formatMoney(item.price),
  //               font,
  //             ),
  //             _buildTableCell(
  //               _formatMoney(item.total),
  //               fontBold,
  //             ),
  //           ],
  //         );
  //       }),
  //     ],
  //   );
  // }

  /// Total (style de l'image)
  static pw.Widget _buildTotal(
    dynamic invoice,
    pw.Font font,
    pw.Font fontBold,
  ) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Container(
          width: 250,
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'NET A PAYER',
                style: pw.TextStyle(
                  fontSize: 12,
                ),
              ),
              pw.Text(
                _formatMoney(invoice.total),
                style: pw.TextStyle(
                  fontSize: 12,
                  color: PdfColors.blue900,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Pied de page avec signatures
  static pw.Widget _buildFooter(pw.Font font, pw.Font fontBold) {
    return
        // Zone signatures
        pw.Row(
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
}
