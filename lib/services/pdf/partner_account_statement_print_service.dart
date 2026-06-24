import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/common/models/partner_account_movement_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Service d'impression d'etat de compte partenaire
class PartnerAccountStatementPrintService {
  /// Charge les polices une seule fois
  static Future<Map<String, Uint8List>> _loadFonts() async {
    final regular = await rootBundle.load("assets/fonts/Nunito-Regular.ttf");
    final bold = await rootBundle.load("assets/fonts/Nunito-Bold.ttf");
    return {
      'regular': regular.buffer.asUint8List(),
      'bold': bold.buffer.asUint8List(),
    };
  }

  /// Fonction de generation isolee
  static Future<Uint8List> _generatePdfTask(Map<String, dynamic> params) async {
    final pdf = pw.Document();

    // Reconstruction des polices dans l'isolat
    final fontData = pw.Font.ttf(ByteData.view(params['fontRegular'].buffer));
    final fontBoldData = pw.Font.ttf(ByteData.view(params['fontBold'].buffer));

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        // On passe les donnees necessaires au build
        build: (context) => [
          _buildHeader(params['partner'], params['startDate'], params['endDate'], fontData,
              fontBoldData, params['company']),
          pw.SizedBox(height: 20),
          _buildSummary(
            params['totalAchats'],
            params['totalVersements'],
            params['soldeActuel'],
            params['nombreAchats'],
            params['nombreVersements'],
            fontData,
            fontBoldData,
          ),
          pw.SizedBox(height: 20),
          _buildMovementsTable(params['movements'], fontData, fontBoldData),
        ],
      ),
    );

    return pdf.save();
  }

  static Future<void> saveAndOpenStatement({
    required PartnerModel partner,
    required List<PartnerAccountMovementModel> movements,
    required DateTime startDate,
    required DateTime endDate,
    required double totalAchats,
    required double totalVersements,
    required double soldeActuel,
    required int nombreAchats,
    required int nombreVersements,
    required CompanyModel company,
  }) async {
    try {
      // 1. Charger les polices en parallele
      final fonts = await _loadFonts();

      // 2. Lancer le calcul lourd dans un thread separe
      final pdfBytes = await compute(_generatePdfTask, {
        'partner': partner,
        'company': company,
        'movements': movements,
        'startDate': startDate,
        'endDate': endDate,
        'totalAchats': totalAchats,
        'totalVersements': totalVersements,
        'soldeActuel': soldeActuel,
        'nombreAchats': nombreAchats,
        'nombreVersements': nombreVersements,
        'fontRegular': fonts['regular'],
        'fontBold': fonts['bold'],
      });

      // --- LOGIQUE DE DOSSIERS ---
      final baseDir = await getApplicationDocumentsDirectory();

      // 1. Dossier Parent "Partenaires"
      final partnersDir = Directory('${baseDir.path}/Partenaires');
      if (!await partnersDir.exists()) await partnersDir.create();

      // 2. Dossier Specifique au Partenaire
      final sanitizedPartnerName = partner.nom.replaceAll(RegExp(r'[^\w\s-]'), '').trim();
      final specificPartnerDir = Directory('${partnersDir.path}/$sanitizedPartnerName');
      if (!await specificPartnerDir.exists()) await specificPartnerDir.create();

      // 3. Fichier final
      final timestamp = DateFormat('ddMMyyyy_HHmmss').format(DateTime.now());
      final fileName = 'Etat_${sanitizedPartnerName}_$timestamp.pdf';
      final file = File('${specificPartnerDir.path}/$fileName');

      await file.writeAsBytes(pdfBytes);
      debugPrint('✅ Sauvegarde dans : ${file.path}');

      // 4. Aperçu (Windows)
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        name: fileName,
        dynamicLayout: false, // Important pour la vitesse sur Windows
      );
    } catch (e) {
      debugPrint('❌ Erreur: $e');
      rethrow;
    }
  }

  // --- Gardez vos methodes _buildHeader, _buildSummary, _buildMovementsTable, etc. ---
  // --- Assurez-vous qu'elles sont toutes marquees 'static' ---

  // ==========================================
  // COMPOSANTS DU PDF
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

  /// En-tête du document
  static pw.Widget _buildHeader(
    PartnerModel partner,
    DateTime startDate,
    DateTime endDate,
    pw.Font font,
    pw.Font fontBold,
    CompanyModel company,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Infos entreprise
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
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
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Periode',
                  style: pw.TextStyle(font: fontBold, fontSize: 10),
                ),
                pw.Text(
                  'Du: ${_formatDate(startDate)}',
                  style: pw.TextStyle(font: font, fontSize: 9),
                ),
                pw.Text(
                  'Au: ${_formatDate(endDate)}',
                  style: pw.TextStyle(font: font, fontSize: 9),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  'edite le: ${_formatDate(DateTime.now())}',
                  style: pw.TextStyle(font: font, fontSize: 8, color: PdfColors.grey),
                ),
              ],
            ),
          ],
        ),

        pw.SizedBox(height: 15),

        // Titre
        pw.Center(
          child: pw.Text(
            'eTAT DE COMPTE PARTENAIRE',
            style: pw.TextStyle(
              font: fontBold,
              fontSize: 18,
              color: PdfColors.blue900,
            ),
          ),
        ),

        pw.SizedBox(height: 15),

        // Infos partenaire
        pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey200,
            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'PARTENAIRE',
                    style: pw.TextStyle(
                      font: fontBold,
                      fontSize: 10,
                      decoration: pw.TextDecoration.underline,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    'Nom: ${partner.nom}',
                    style: pw.TextStyle(font: fontBold, fontSize: 11),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    'Tel: ${partner.telephone}',
                    style: pw.TextStyle(font: font, fontSize: 9),
                  ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    'Adresse: ${partner.adresse}',
                    style: pw.TextStyle(font: font, fontSize: 9),
                  ),
                ],
              ),
            ],
          ),
        ),

        pw.Divider(thickness: 2, color: PdfColors.blue900),
      ],
    );
  }

  /// Resume des totaux en haut
  static pw.Widget _buildSummary(
    double totalAchats,
    double totalVersements,
    double soldeActuel,
    int nombreAchats,
    int nombreVersements,
    pw.Font font,
    pw.Font fontBold,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue50,
        border: pw.Border.all(color: PdfColors.blue700, width: 1),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryBox(
            'Total Achats',
            _formatMoney(totalAchats),
            '$nombreAchats transaction${nombreAchats > 1 ? 's' : ''}',
            PdfColors.red,
            font,
            fontBold,
          ),
          pw.Container(
            width: 1,
            height: 60,
            color: PdfColors.blue700,
          ),
          _buildSummaryBox(
            'Total Versements',
            _formatMoney(totalVersements),
            '$nombreVersements transaction${nombreVersements > 1 ? 's' : ''}',
            PdfColors.green,
            font,
            fontBold,
          ),
          pw.Container(
            width: 1,
            height: 60,
            color: PdfColors.blue700,
          ),
          _buildSummaryBox(
            soldeActuel > 0 ? 'Dette Actuelle' : 'Credit Actuel',
            _formatMoney(soldeActuel.abs()),
            soldeActuel > 0 ? 'À payer' : 'Disponible',
            soldeActuel > 0 ? PdfColors.orange : PdfColors.green,
            font,
            fontBold,
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildSummaryBox(
    String title,
    String value,
    String subtitle,
    PdfColor color,
    pw.Font font,
    pw.Font fontBold,
  ) {
    return pw.Column(
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            font: font,
            fontSize: 10,
            color: PdfColors.grey700,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          value,
          style: pw.TextStyle(
            font: fontBold,
            fontSize: 14,
            color: color,
          ),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          subtitle,
          style: pw.TextStyle(
            font: font,
            fontSize: 8,
            color: PdfColors.grey600,
          ),
        ),
      ],
    );
  }

  /// Tableau des mouvements
  static pw.Widget _buildMovementsTable(
    List<PartnerAccountMovementModel> movements,
    pw.Font font,
    pw.Font fontBold,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: {
        0: const pw.FixedColumnWidth(50), // Date
        1: const pw.FixedColumnWidth(80), // Type
        2: const pw.FlexColumnWidth(3), // Reference
        3: const pw.FixedColumnWidth(80), // Debit (Achats)
        4: const pw.FixedColumnWidth(80), // Credit (Versements)
        5: const pw.FixedColumnWidth(80), // Solde
      },
      children: [
        // En-tête
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.blue100),
          children: [
            _buildTableHeader('Date', fontBold),
            _buildTableHeader('Type', fontBold),
            _buildTableHeader('Reference', fontBold),
            _buildTableHeader('Debit\n(Achats)', fontBold),
            _buildTableHeader('Credit\n(Versements)', fontBold),
            _buildTableHeader('Solde', fontBold),
          ],
        ),

        // Lignes de donnees
        ...movements.map((movement) {
          final isDebit = movement.type == MovementType.achatCredit;

          return pw.TableRow(
            children: [
              _buildTableCell(_formatDate(movement.date), font),
              _buildTableCell(
                isDebit ? 'Achat' : 'Versement',
                font,
                color: isDebit ? PdfColors.red700 : PdfColors.green700,
              ),
              _buildTableCell(movement.reference, font),
              _buildTableCell(
                isDebit ? _formatMoney(movement.montant) : '',
                font,
                align: pw.TextAlign.right,
                color: PdfColors.red700,
              ),
              _buildTableCell(
                isDebit ? '' : _formatMoney(movement.montant),
                font,
                align: pw.TextAlign.right,
                color: PdfColors.green700,
              ),
              _buildTableCell(
                _formatMoney(movement.soldeApres),
                fontBold,
                align: pw.TextAlign.right,
                color: movement.soldeApres > 0 ? PdfColors.red900 : PdfColors.green900,
              ),
            ],
          );
        }),
      ],
    );
  }

  // ==========================================
  // HELPERS
  // ==========================================

  static pw.Widget _buildTableHeader(String text, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          font: font,
          fontSize: 10,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  static pw.Widget _buildTableCell(
    String text,
    pw.Font font, {
    pw.TextAlign align = pw.TextAlign.left,
    PdfColor? color,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          font: font,
          fontSize: 9,
          color: color,
        ),
        textAlign: align,
      ),
    );
  }

  static String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static String _formatMoney(double amount) {
    return amount.toStringAsFixed(2).replaceAll('.', ',');
  }
}
