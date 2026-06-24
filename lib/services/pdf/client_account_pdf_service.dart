import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/services/isar/report_service.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ClientAccountPdfService {
  final ReportService _reportService = ReportService();

  Future<String> generateClientAccountPdf({
    required int clientId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    // 1. Recuperation des donnees (Peut être lent si bdd lourde)
    final report = await _reportService.generateClientAccountReport(clientId, startDate, endDate);

    // 2. Charger les polices une seule fois (en dehors de l'isolat ou passer les bytes)
    final fontData = await rootBundle.load("assets/fonts/Nunito-Regular.ttf");
    final fontBoldData = await rootBundle.load("assets/fonts/Nunito-Bold.ttf");

    // 3. Lancer la generation lourde dans un thread separe (compute)
    // 2. Modifiez l'appel dans generateClientAccountPdf
    final pdfBytes = await compute(_buildPdfIsolate, {
      // Assurez-vous que report ne contient pas d'instances Isar vivantes
      'report': report,
      'start': startDate,
      'end': endDate,
      'font': fontData.buffer.asUint8List(),
      'fontBold': fontBoldData.buffer.asUint8List(),
    });

    // 4. Sauvegarde
    final output = await _getOutputPath(report.client.name);
    final file = File(output);
    await file.writeAsBytes(pdfBytes);

    return output;
  }

// Cette fonction tourne sur un autre thread, l'UI ne freeze plus !
// 1. La fonction doit être STATIQUE et à l'exterieur ou en haut de la classe
// Elle ne doit pas acceder à 'this'
  static Future<Uint8List> _buildPdfIsolate(Map<String, dynamic> map) async {
    final pdf = pw.Document();

    // Utilisation correcte des polices passees en bytes
    final font = pw.Font.ttf(ByteData.view(Uint8List.fromList(map['font']).buffer));
    final fontBold = pw.Font.ttf(ByteData.view(Uint8List.fromList(map['fontBold']).buffer));

    // Extraction des donnees
    final report = map['report'];
    final DateTime start = map['start'];
    final DateTime end = map['end'];

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        // On definit le style par defaut pour utiliser nos polices
        theme: pw.ThemeData.withFont(base: font, bold: fontBold),
        build: (context) => [
          _buildHeader(report.client, start, end),
          pw.SizedBox(height: 20),
          _buildTransactionsTable(report.transactions),
          pw.SizedBox(height: 20),
          _buildTotals(report, font, fontBold),
        ],
      ),
    );
    return pdf.save();
  }

  /// En-tête du PDF
  static pw.Widget _buildHeader(ClientModel client, DateTime start, DateTime end) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'SOLDE CLIENT',
          style: pw.TextStyle(
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Client: ${client.name.toUpperCase()}',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                if (client.phone != null) pw.Text('Tel: ${client.phone}'),
                if (client.city != null) pw.Text('Ville: ${client.city}'),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Periode',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.Text('Du: ${_formatDate(start)}'),
                pw.Text('Au: ${_formatDate(end)}'),
                pw.SizedBox(height: 5),
                pw.Text(
                  'edite le: ${_formatDate(DateTime.now())}',
                  style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
                ),
              ],
            ),
          ],
        ),
        pw.Divider(thickness: 2),
      ],
    );
  }

  /// Tableau des transactions
  static pw.Widget _buildTransactionsTable(List<AccountTransaction> transactions) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: {
        0: pw.FixedColumnWidth(70), // Date
        1: pw.FixedColumnWidth(100), // Reference
        2: pw.FlexColumnWidth(3), // Libelle
        3: pw.FixedColumnWidth(80), // Debit
        4: pw.FixedColumnWidth(80), // Credit
        5: pw.FixedColumnWidth(80), // Solde
      },
      children: [
        // En-tête
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            _buildTableHeader('Date'),
            _buildTableHeader('Reference'),
            _buildTableHeader('Libelle ecriture'),
            _buildTableHeader('Debit'),
            _buildTableHeader('Credit'),
            _buildTableHeader('Solde'),
          ],
        ),
        // Lignes de donnees
        ...transactions.map((transaction) {
          return pw.TableRow(
            children: [
              _buildTableCell(_formatDate(transaction.date)),
              _buildTableCell(transaction.reference),
              _buildTableCell(transaction.label),
              _buildTableCell(
                transaction.debit != null ? _formatMoney(transaction.debit!) : '',
                align: pw.TextAlign.right,
              ),
              _buildTableCell(
                transaction.credit != null ? _formatMoney(transaction.credit!) : '',
                align: pw.TextAlign.right,
              ),
              _buildTableCell(
                _formatMoney(transaction.balance),
                align: pw.TextAlign.right,
                bold: true,
              ),
            ],
          );
        }),
      ],
    );
  }

  /// Totaux en bas
  static pw.Widget _buildTotals(ClientAccountReport report, pw.Font font, pw.Font fontBold) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300, width: 2),
        color: PdfColors.grey100,
      ),
      padding: pw.EdgeInsets.all(16),
      child: pw.Column(
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Total Debits (Achats):',
                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(
                _formatMoney(report.totalDebits),
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.red700,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Total Credits (Paiements):',
                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(
                _formatMoney(report.totalCredits),
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.green700,
                ),
              ),
            ],
          ),
          pw.Divider(thickness: 1),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'SOLDE FINAL:',
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(
                _formatMoney(report.finalBalance),
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                  color: report.finalBalance > 0 ? PdfColors.red900 : PdfColors.green900,
                ),
              ),
            ],
          ),
          _buildTotalsAndWords(report, font, fontBold),
        ],
      ),
    );
  }

  static pw.Widget _buildTotalsAndWords(dynamic report, pw.Font font, pw.Font fontBold) {
    final int totalAmount = report.finalBalance.round().abs();

    // Utilisation de notre fonction maison
    final String amountInWords = ClientAccountPdfHelper.numberToFrench(totalAmount).toUpperCase();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        // ... Ton tableau de totaux numeriques existant ...
        pw.SizedBox(height: 15),
        pw.Container(
          width: 450,
          padding: const pw.EdgeInsets.all(5),
          child: pw.Text(
            'NB: La somme est de : $amountInWords FRANCS CFA',
            style: pw.TextStyle(
              font: fontBold,
              fontSize: 10,
              fontStyle: pw.FontStyle.italic,
            ),
            textAlign: pw.TextAlign.right,
          ),
        ),
      ],
    );
  }

  /// Cellule d'en-tête de tableau
  static pw.Widget _buildTableHeader(String text) {
    return pw.Padding(
      padding: pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: pw.FontWeight.bold,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  /// Cellule de tableau
  static pw.Widget _buildTableCell(
    String text, {
    pw.TextAlign align = pw.TextAlign.left,
    bool bold = false,
  }) {
    return pw.Padding(
      padding: pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
        textAlign: align,
      ),
    );
  }

  /// Obtenir le chemin de sortie

  static Future<String> _getOutputPath(String clientName) async {
    // 1. Recuperer le dossier Documents de l'utilisateur
    final directory = await getApplicationDocumentsDirectory();

    // 2. Nettoyer le nom du client (enlever les caracteres speciaux pour Windows/Linux)
    final sanitizedName = clientName.replaceAll(RegExp(r'[^\w\s-]'), '').trim();

    // 3. Definir la hierarchie : Documents/Comptes Clients/Nom du Client
    // On utilise le separateur natif (Platform.pathSeparator) pour la compatibilite
    final String customerFolderPath = '${directory.path}/Comptes Clients/$sanitizedName';

    // 4. Creer le dossier physiquement
    final Directory customerDir = Directory(customerFolderPath);
    if (!await customerDir.exists()) {
      // recursive: true permet de creer "Comptes Clients" ET le dossier du client d'un coup
      await customerDir.create(recursive: true);
      debugPrint('📂 Nouveau dossier cree : $customerFolderPath');
    }

    // 5. Generer le nom du fichier avec horodatage
    final timestamp = DateFormat('ddMMyyyy_HHmmss').format(DateTime.now());
    final fileName = 'solde_${sanitizedName}_$timestamp.pdf';

    // 6. Retourner le chemin complet
    return '$customerFolderPath/$fileName';
  }

  /// Formater une date
  static String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  /// Formater un montant
  static String _formatMoney(double amount) {
    final formatter = NumberFormat('#,###', 'fr_FR');
    return formatter.format(amount.round());
  }
}

class ClientAccountPdfHelper {
  static const List<String> _units = [
    "",
    "un",
    "deux",
    "trois",
    "quatre",
    "cinq",
    "six",
    "sept",
    "huit",
    "neuf"
  ];
  static const List<String> _tens = [
    "",
    "dix",
    "vingt",
    "trente",
    "quarante",
    "cinquante",
    "soixante",
    "soixante-dix",
    "quatre-vingt",
    "quatre-vingt-dix"
  ];
  static const List<String> _teens = [
    "dix",
    "onze",
    "douze",
    "treize",
    "quatorze",
    "quinze",
    "seize"
  ];

  static String numberToFrench(int number) {
    if (number == 0) return "zero";
    if (number < 0) return "moins ${numberToFrench(number.abs())}";

    return _convert(number).trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  static String _convert(int n) {
    if (n < 10) return _units[n];
    if (n < 17) return _teens[n - 10];
    if (n < 20) return "dix-${_units[n - 10]}";

    if (n < 70) {
      int unit = n % 10;
      String connector = (unit == 1) ? " et " : "-";
      return _tens[n ~/ 10] + (unit > 0 ? connector + _units[unit] : "");
    }

    if (n < 80) {
      // Soixante-dix
      int unit = n % 20;
      String connector = (unit == 11) ? " et " : "-";
      return "soixante$connector${unit < 10 ? _units[unit] : _convert(unit)}";
    }

    if (n < 100) {
      // Quatre-vingt
      int unit = n % 20;
      if (n < 90) return "quatre-vingt${unit > 0 ? "-${_units[unit]}" : "s"}";
      return "quatre-vingt-${_convert(unit + 10)}";
    }

    if (n < 1000) {
      // Cents
      int cent = n ~/ 100;
      int rest = n % 100;
      String part1 = (cent == 1) ? "cent" : "${_units[cent]} cent";
      if (rest == 0 && cent > 1) part1 += "s";
      return "$part1 ${rest > 0 ? _convert(rest) : ""}";
    }

    if (n < 1000000) {
      // Mille
      int mille = n ~/ 1000;
      int rest = n % 1000;
      String part1 = (mille == 1) ? "mille" : "${_convert(mille)} mille";
      return "$part1 ${rest > 0 ? _convert(rest) : ""}";
    }

    if (n < 1000000000) {
      // Millions
      int million = n ~/ 1000000;
      int rest = n % 1000000;
      String part1 = "${_convert(million)} million${million > 1 ? "s" : ""}";
      return "$part1 ${rest > 0 ? _convert(rest) : ""}";
    }

    return n.toString(); // Securite
  }
}
