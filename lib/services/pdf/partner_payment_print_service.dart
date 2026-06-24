import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/services/sync/RemotePrintService.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PartnerPaymentPrintService {
  /// Point d'entree principal
  static Future<void> saveAndOpenReceipt({
    required PartnerPaymentModel payment,
    required PartnerModel partner,
    required CompanyModel company,
    NetworkService? networkService,
  }) async {
    try {
      // ✅ Verifier si l'impression via serveur est activee
      final remotePrintService = RemotePrintService();
      final printViaServer = await remotePrintService.isPrintViaServerEnabled();

      if (printViaServer && networkService != null) {
        // Imprimer via le serveur
        final result = await remotePrintService.requestPrintPayementOnServer(
            payment: payment, partner: partner, company: company, networkService: networkService);

        if (result['success'] == true) {
          debugPrint('✅ ${result['message']}');
          return;
        } else {
          debugPrint('⚠️ echec impression serveur: ${result['message']}');
          debugPrint('🔄 Bascule sur impression locale...');
          // Continue vers l'impression locale en cas d'echec
        }
      }
      //
      final fontData = await rootBundle.load("assets/fonts/Nunito-Regular.ttf");
      final fontBoldData = await rootBundle.load("assets/fonts/Nunito-Bold.ttf");

      final pdfBytes = await compute(_generatePdfInIsolate, {
        'payment': payment,
        'partner': partner,
        'company': company, // Transmission à l'Isolate
        'font': fontData.buffer.asUint8List(),
        'fontBold': fontBoldData.buffer.asUint8List(),
      });
// 1. Recuperation du chemin de base
      final directory = await getApplicationDocumentsDirectory();

// 2. Nettoyage du nom du partenaire (evite les erreurs de caracteres speciaux sur Windows)
      final partnerName = payment.partnerName.replaceAll(RegExp(r'[^\w\s-]'), '').trim();

// 3. Creation du chemin : Documents/Partenaires/Nom_Du_Partenaire
      final String folderPath = '${directory.path}/Partenaires/$partnerName';
      final Directory partnerDir = Directory(folderPath);

// 4. Creation recursive des dossiers s'ils n'existent pas
      if (!await partnerDir.exists()) {
        await partnerDir.create(recursive: true);
      }

// 5. Chemin final du fichier
      final fileName = 'Recu_${payment.numeroRecu}.pdf';
      final file = File('${partnerDir.path}/$fileName');

// 6. Sauvegarde effective
      await file.writeAsBytes(pdfBytes);

// todo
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
      debugPrint('❌ Erreur PDF: $e');
      rethrow;
    }
  }

  static pw.Widget _buildItemsTable(
      pw.Font font, pw.Font fontBold, PartnerModel partner, PartnerPaymentModel payment) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      children: [
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            _buildTableHeader('PARTENAIRE', fontBold),
            _buildTableHeader('MONTANT VERSe', fontBold),
            _buildTableHeader('SOLDE RESTANT', fontBold),
          ],
        ),
        pw.TableRow(
          children: [
            _buildTableCell(partner.nom.toUpperCase(), font),
            _buildTableCell('${_formatMoney(payment.montant)} FCFA', fontBold),
            _buildTableCell('${_formatMoney(payment.soldeApres.abs())} FCFA', font),
          ],
        ),
      ],
    );
  }

  static pw.Widget _buildAmountDetails(
      PartnerPaymentModel payment, pw.Font font, pw.Font fontBold) {
    final textAmount = _numberToFrench(payment.montant.toInt()).toUpperCase();

    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Somme reçue en lettres :', style: pw.TextStyle(font: font, fontSize: 8)),
          pw.SizedBox(height: 4),
          pw.Text('$textAmount FRANCS CFA',
              style: pw.TextStyle(font: fontBold, fontSize: 9, fontStyle: pw.FontStyle.italic)),
          pw.Divider(color: PdfColors.grey200, thickness: 0.5),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Encaisse par : ${payment.userName ?? "Admin"}',
                  style: pw.TextStyle(font: font, fontSize: 8)),
              pw.Text('Mode : Especes', style: pw.TextStyle(font: font, fontSize: 8)),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter(pw.Font font, pw.Font fontBold) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        _buildSignZone('La Caisse', fontBold),
        _buildSignZone('Le Client', fontBold),
      ],
    );
  }

  static pw.Widget _buildSignZone(String label, pw.Font fontBold) {
    return pw.Column(
      children: [
        pw.Text(label, style: pw.TextStyle(font: fontBold, fontSize: 9)),
        pw.SizedBox(height: 15),
        pw.Container(width: 100, height: 0.5, color: PdfColors.grey700),
      ],
    );
  }

  // --- Fonctions de formatage ---

  static String _formatMoney(double amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]} ');
  }

  static String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  static String _formatTime(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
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

  // --- CONVERSION CHIFFRES EN LETTRES ---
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

  /// Fonction isolee pour la generation
  static Future<Uint8List> _generatePdfInIsolate(Map<String, dynamic> args) async {
    final payment = args['payment'] as PartnerPaymentModel;
    final partner = args['partner'] as PartnerModel;

    final pdf = pw.Document();
    final font = pw.Font.ttf(ByteData.view(args['font'].buffer));
    final fontBold = pw.Font.ttf(ByteData.view(args['fontBold'].buffer));
    double baseHeight = 60; // en mm (header + footer)
    double rowHeight = 8; // hauteur realiste d'une ligne

    double totalHeight = baseHeight + rowHeight;

    final customFormat = PdfPageFormat(
      210 * PdfPageFormat.mm, // ou 80mm si papier etroit
      totalHeight * PdfPageFormat.mm,
    );

    pdf.addPage(
      pw.Page(
        pageFormat: customFormat,
        margin: const pw.EdgeInsets.all(20),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _buildHeader(
                payment, font, fontBold, args['company']), // Passage de company à l'Isolate
            pw.SizedBox(height: 10),
            _buildItemsTable(font, fontBold, partner, payment),
            pw.SizedBox(height: 10),

            _buildFooter(font, fontBold),
          ],
        ),
      ),
    );
    return pdf.save();
  }

  static pw.Widget _buildHeader(PartnerPaymentModel payment, pw.Font font, pw.Font fontBold,
      CompanyModel company // Ajout du parametre company
      ) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Donnees venant d'Isar
            pw.Text(company.name ?? "ENTREPRISE",
                style: pw.TextStyle(font: fontBold, fontSize: 11)),
            pw.Text(company.subtitle ?? "", style: pw.TextStyle(font: font, fontSize: 7)),
            pw.Text(company.address ?? "", style: pw.TextStyle(font: font, fontSize: 7)),
            pw.Text('Tel: ${company.phone ?? ""}', style: pw.TextStyle(font: font, fontSize: 7)),
            pw.Text('RC: ${company.rc ?? ""}', style: pw.TextStyle(font: font, fontSize: 7)),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Donnees venant d'Isar
            pw.Text('Encaisse par : ${payment.userName ?? "Admin"}',
                style: pw.TextStyle(font: font, fontSize: 8)),
            // date et heure
            pw.Text('Date: ${DateTime.now().toString().split(" ")[0]}',
                style: pw.TextStyle(font: font, fontSize: 8)),
            pw.Text('Heure: ${DateTime.now().toString().split(" ")[1].substring(0, 5)}',
                style: pw.TextStyle(font: font, fontSize: 8)),
            pw.Text('Reçu N°: ${payment.numeroRecu}', style: pw.TextStyle(font: font, fontSize: 8)),
          ],
        ),

        // ... (le reste du header avec la date et le numero de reçu)
      ],
    );
  }
}
