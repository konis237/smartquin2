import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class InvoiceDesignConfig {
  // Configuration de l'en-tête
  String companyName;
  String companySubtitle;
  String companyAddress;
  String companyPhone;
  String companyRC;

  // Configuration du tableau
  bool showReference;
  bool showBorders;
  bool showHeaderBackground;
  String headerBackgroundColor; // 'grey', 'blue', 'none'

  // Configuration des colonnes
  bool showQuantity;
  bool showUnitPrice;
  bool showTotal;

  // Configuration du footer
  bool showAmountInWords;
  bool showSignatures;
  List<String> signatureLabels;

  // Polices et tailles
  double headerFontSize;
  double tableFontSize;
  double totalFontSize;

  InvoiceDesignConfig({
    this.companyName = 'VOTRE ENTREPRISE',
    this.companySubtitle = 'Votre slogan ici',
    this.companyAddress = 'Adresse de l\'entreprise',
    this.companyPhone = '+237 6XX XX XX XX',
    this.companyRC = 'RC/YAO/2024/B/XXXX',
    this.showReference = true,
    this.showBorders = true,
    this.showHeaderBackground = true,
    this.headerBackgroundColor = 'grey',
    this.showQuantity = true,
    this.showUnitPrice = true,
    this.showTotal = true,
    this.showAmountInWords = true,
    this.showSignatures = true,
    this.signatureLabels = const ['Caissiere', 'Contrôleur', 'Client'],
    this.headerFontSize = 12,
    this.tableFontSize = 9,
    this.totalFontSize = 12,
  });
}

class InvoiceDesignerPage extends StatefulWidget {
  const InvoiceDesignerPage({super.key});

  @override
  State<InvoiceDesignerPage> createState() => _InvoiceDesignerPageState();
}

class _InvoiceDesignerPageState extends State<InvoiceDesignerPage> {
  InvoiceDesignConfig config = InvoiceDesignConfig();
  Printer? selectedPrinter;
  List<Printer> availablePrinters = [];
  bool isLoadingPrinters = false;

  @override
  void initState() {
    super.initState();
    _loadPrinters();
  }

  Future<void> _loadPrinters() async {
    setState(() => isLoadingPrinters = true);
    try {
      final printers = await Printing.listPrinters();
      setState(() {
        availablePrinters = printers;
        selectedPrinter = printers.firstWhere(
          (p) => p.isDefault,
          orElse: () => printers.isNotEmpty ? printers.first : null as Printer,
        );
      });
    } catch (e) {
      debugPrint('Erreur chargement imprimantes: $e');
    } finally {
      setState(() => isLoadingPrinters = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Row(
        children: [
          // Panel de configuration (gauche)
          Expanded(
            flex: 2,
            child: _buildConfigPanel(),
          ),

          // Preview (droite)
          Expanded(
            flex: 3,
            child: _buildPreviewPanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildConfigPanel() {
    return Container(
      color: AppColors.slate50,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Configuration Facture',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textHeading,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Personnalisez l\'apparence de vos factures',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.slate500,
              ),
            ),
            SizedBox(height: 32),

            // Section Imprimante
            _buildSection(
              title: 'Imprimante',
              icon: LucideIcons.printer,
              child: Column(
                children: [
                  if (isLoadingPrinters)
                    Center(child: CircularProgressIndicator())
                  else if (availablePrinters.isEmpty)
                    Text('Aucune imprimante detectee')
                  else
                    ShadSelect<Printer>(
                      placeholder: Text('Selectionner une imprimante'),
                      initialValue: selectedPrinter,
                      options: availablePrinters
                          .map((printer) => ShadOption(
                                value: printer,
                                child: Row(
                                  children: [
                                    Icon(
                                      printer.isDefault ? LucideIcons.check : LucideIcons.printer,
                                      size: 16,
                                      color: printer.isDefault
                                          ? AppColors.green500
                                          : AppColors.slate600,
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(printer.name),
                                    ),
                                    if (printer.isDefault)
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.green100,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          'Defaut',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: AppColors.green600,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ))
                          .toList(),
                      selectedOptionBuilder: (context, value) => Text(value.name),
                      onChanged: (printer) {
                        setState(() => selectedPrinter = printer);
                      },
                    ),
                  SizedBox(height: 12),
                  ShadButton.outline(
                    onPressed: _loadPrinters,
                    leading: Icon(LucideIcons.refreshCw, size: 16),
                    child: Text('Actualiser'),
                  ),
                ],
              ),
            ),

            // Section En-tête
            _buildSection(
              title: 'En-tête de l\'entreprise',
              icon: LucideIcons.building,
              child: Column(
                children: [
                  _buildTextField(
                    label: 'Nom de l\'entreprise',
                    value: config.companyName,
                    onChanged: (v) => setState(() => config.companyName = v),
                  ),
                  SizedBox(height: 12),
                  _buildTextField(
                    label: 'Slogan/Sous-titre',
                    value: config.companySubtitle,
                    onChanged: (v) => setState(() => config.companySubtitle = v),
                  ),
                  SizedBox(height: 12),
                  _buildTextField(
                    label: 'Adresse',
                    value: config.companyAddress,
                    onChanged: (v) => setState(() => config.companyAddress = v),
                  ),
                  SizedBox(height: 12),
                  _buildTextField(
                    label: 'Telephone',
                    value: config.companyPhone,
                    onChanged: (v) => setState(() => config.companyPhone = v),
                  ),
                  SizedBox(height: 12),
                  _buildTextField(
                    label: 'N° RC',
                    value: config.companyRC,
                    onChanged: (v) => setState(() => config.companyRC = v),
                  ),
                ],
              ),
            ),

            // Section Tableau
            _buildSection(
              title: 'Structure du tableau',
              icon: LucideIcons.table,
              child: Column(
                children: [
                  _buildSwitch(
                    label: 'Afficher la reference',
                    value: config.showReference,
                    onChanged: (v) => setState(() => config.showReference = v),
                  ),
                  _buildSwitch(
                    label: 'Afficher les bordures',
                    value: config.showBorders,
                    onChanged: (v) => setState(() => config.showBorders = v),
                  ),
                  _buildSwitch(
                    label: 'Fond en-tête tableau',
                    value: config.showHeaderBackground,
                    onChanged: (v) => setState(() => config.showHeaderBackground = v),
                  ),
                  if (config.showHeaderBackground) ...[
                    SizedBox(height: 12),
                    ShadSelect<String>(
                      placeholder: Text('Couleur du fond'),
                      initialValue: config.headerBackgroundColor,
                      options: [
                        ShadOption(value: 'grey', child: Text('Gris')),
                        ShadOption(value: 'blue', child: Text('Bleu')),
                        ShadOption(value: 'green', child: Text('Vert')),
                      ],
                      selectedOptionBuilder: (context, value) {
                        final labels = {'grey': 'Gris', 'blue': 'Bleu', 'green': 'Vert'};
                        return Text(labels[value]!);
                      },
                      onChanged: (v) => setState(() => config.headerBackgroundColor = v!),
                    ),
                  ],
                ],
              ),
            ),

            // Section Colonnes
            _buildSection(
              title: 'Colonnes à afficher',
              icon: LucideIcons.code,
              child: Column(
                children: [
                  _buildSwitch(
                    label: 'Quantite',
                    value: config.showQuantity,
                    onChanged: (v) => setState(() => config.showQuantity = v),
                  ),
                  _buildSwitch(
                    label: 'Prix unitaire',
                    value: config.showUnitPrice,
                    onChanged: (v) => setState(() => config.showUnitPrice = v),
                  ),
                  _buildSwitch(
                    label: 'Total',
                    value: config.showTotal,
                    onChanged: (v) => setState(() => config.showTotal = v),
                  ),
                ],
              ),
            ),

            // Section Pied de page
            _buildSection(
              title: 'Pied de page',
              icon: LucideIcons.fileText,
              child: Column(
                children: [
                  _buildSwitch(
                    label: 'Montant en lettres',
                    value: config.showAmountInWords,
                    onChanged: (v) => setState(() => config.showAmountInWords = v),
                  ),
                  _buildSwitch(
                    label: 'Zone de signatures',
                    value: config.showSignatures,
                    onChanged: (v) => setState(() => config.showSignatures = v),
                  ),
                  if (config.showSignatures) ...[
                    SizedBox(height: 12),
                    Text(
                      'Libelles des signatures',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slate700,
                      ),
                    ),
                    SizedBox(height: 8),
                    ...List.generate(3, (index) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: _buildTextField(
                          label: 'Signature ${index + 1}',
                          value: config.signatureLabels[index],
                          onChanged: (v) {
                            setState(() {
                              final labels = List<String>.from(config.signatureLabels);
                              labels[index] = v;
                              config.signatureLabels = labels;
                            });
                          },
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),

            // Section Polices
            _buildSection(
              title: 'Tailles de police',
              icon: LucideIcons.type,
              child: Column(
                children: [
                  _buildSlider(
                    label: 'En-tête',
                    value: config.headerFontSize,
                    min: 8,
                    max: 16,
                    onChanged: (v) => setState(() => config.headerFontSize = v),
                  ),
                  _buildSlider(
                    label: 'Tableau',
                    value: config.tableFontSize,
                    min: 6,
                    max: 12,
                    onChanged: (v) => setState(() => config.tableFontSize = v),
                  ),
                  _buildSlider(
                    label: 'Total',
                    value: config.totalFontSize,
                    min: 10,
                    max: 18,
                    onChanged: (v) => setState(() => config.totalFontSize = v),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Boutons d'action
            Row(
              children: [
                Expanded(
                  child: ShadButton.outline(
                    onPressed: () {
                      setState(() => config = InvoiceDesignConfig());
                    },
                    child: Text('Reinitialiser'),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ShadButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Configuration enregistree (mode test)'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    backgroundColor: AppColors.backgroundCard,
                    child: Text('Enregistrer'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewPanel() {
    return Container(
      color: AppColors.slate100,
      padding: EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aperçu',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textHeading,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Visualisation en temps reel',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.slate500,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  ShadButton.outline(
                    onPressed: () async {
                      await Printing.layoutPdf(
                        onLayout: (format) => _generatePreviewPdf(),
                      );
                    },
                    leading: Icon(LucideIcons.printer, size: 16),
                    child: Text('Imprimer test'),
                  ),
                  SizedBox(width: 12),
                  ShadButton(
                    onPressed: () async {
                      await Printing.sharePdf(
                        bytes: await _generatePreviewPdf(),
                        filename: 'facture_test.pdf',
                      );
                    },
                    backgroundColor: AppColors.backgroundCard,
                    leading: Icon(LucideIcons.download, size: 16),
                    child: Text('Telecharger'),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 24),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: PdfPreview(
                  build: (format) => _generatePreviewPdf(),
                  canChangePageFormat: false,
                  canChangeOrientation: false,
                  canDebug: false,
                  pdfFileName: 'facture_test.pdf',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<Uint8List> _generatePreviewPdf() async {
    // Import au niveau de la fonction si necessaire
    final pdf = pw.Document();

    // Donnees de test
    final testItems = [
      {'ref': 'REF001', 'name': 'PRODUIT EXEMPLE 1', 'qty': 2.0, 'price': 5000.0},
      {'ref': 'REF002', 'name': 'PRODUIT EXEMPLE 2', 'qty': 1.0, 'price': 15000.0},
      {'ref': 'REF003', 'name': 'PRODUIT EXEMPLE 3', 'qty': 3.0, 'price': 2500.0},
    ];

    final total = testItems.fold<double>(
      0,
      (sum, item) => sum + (item['qty'] as double) * (item['price'] as double),
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(20),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // En-tête
              _buildPdfHeader(),
              pw.SizedBox(height: 20),

              // Tableau
              _buildPdfTable(testItems),
              pw.SizedBox(height: 15),

              // Total
              _buildPdfTotal(total),

              // Montant en lettres
              if (config.showAmountInWords) ...[
                pw.SizedBox(height: 10),
                pw.Text(
                  'Arrête la presente facture à la somme de TRENTE DEUX MILLE CINQ CENTS FRANCS CFA',
                  style: pw.TextStyle(fontSize: 9, fontStyle: pw.FontStyle.italic),
                ),
              ],

              // Signatures
              if (config.showSignatures) ...[
                _buildPdfSignatures(),
              ],
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildPdfHeader() {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              config.companyName.toUpperCase(),
              style: pw.TextStyle(
                fontSize: config.headerFontSize,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 3),
            pw.Text(config.companySubtitle, style: pw.TextStyle(fontSize: 8)),
            pw.SizedBox(height: 2),
            pw.Text(config.companyAddress, style: pw.TextStyle(fontSize: 8)),
            pw.SizedBox(height: 2),
            pw.Text('Tel: ${config.companyPhone}', style: pw.TextStyle(fontSize: 8)),
            pw.SizedBox(height: 2),
            pw.Text('RC: ${config.companyRC}', style: pw.TextStyle(fontSize: 8)),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text('Facture N°: FAC-2024-001', style: pw.TextStyle(fontSize: 10)),
            pw.SizedBox(height: 3),
            pw.Text('Date: 22/04/2026, heure: 14:30', style: pw.TextStyle(fontSize: 9)),
            pw.SizedBox(height: 3),
            pw.Text('Vendeur: Nom du vendeur', style: pw.TextStyle(fontSize: 9)),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildPdfTable(List<Map<String, dynamic>> items) {
    final columns = <int, pw.TableColumnWidth>{};
    final headers = <String>[];
    int colIndex = 0;

    if (config.showReference) {
      columns[colIndex++] = pw.FlexColumnWidth(2);
      headers.add('Reference');
    }

    columns[colIndex++] = pw.FlexColumnWidth(5);
    headers.add('Designation');

    if (config.showQuantity) {
      columns[colIndex++] = pw.FlexColumnWidth(1.2);
      headers.add('Qte');
    }

    if (config.showUnitPrice) {
      columns[colIndex++] = pw.FlexColumnWidth(1.8);
      headers.add('P.U');
    }

    if (config.showTotal) {
      columns[colIndex++] = pw.FlexColumnWidth(2.2);
      headers.add('Mt. TOTAL');
    }

    final headerColor = config.headerBackgroundColor == 'grey'
        ? PdfColors.grey200
        : config.headerBackgroundColor == 'blue'
            ? PdfColors.blue100
            : PdfColors.green100;

    return pw.Table(
      border: config.showBorders ? pw.TableBorder.all(color: PdfColors.black, width: 0.5) : null,
      columnWidths: columns,
      children: [
        // En-tête
        pw.TableRow(
          decoration: config.showHeaderBackground ? pw.BoxDecoration(color: headerColor) : null,
          children: headers
              .map((h) => pw.Container(
                    padding: pw.EdgeInsets.all(4),
                    child: pw.Text(
                      h,
                      style: pw.TextStyle(
                        fontSize: config.tableFontSize,
                        fontWeight: pw.FontWeight.bold,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                  ))
              .toList(),
        ),

        // Lignes
        ...items.map((item) {
          final cells = <pw.Widget>[];

          if (config.showReference) {
            cells.add(pw.Container(
              padding: pw.EdgeInsets.all(3),
              child: pw.Text(
                item['ref'] as String,
                style: pw.TextStyle(fontSize: config.tableFontSize),
                textAlign: pw.TextAlign.center,
              ),
            ));
          }

          cells.add(pw.Container(
            padding: pw.EdgeInsets.all(3),
            child: pw.Text(
              item['name'] as String,
              style: pw.TextStyle(fontSize: config.tableFontSize),
              textAlign: pw.TextAlign.left,
            ),
          ));

          if (config.showQuantity) {
            cells.add(pw.Container(
              padding: pw.EdgeInsets.all(3),
              child: pw.Text(
                (item['qty'] as double).toStringAsFixed(2),
                style: pw.TextStyle(fontSize: config.tableFontSize),
                textAlign: pw.TextAlign.center,
              ),
            ));
          }

          if (config.showUnitPrice) {
            cells.add(pw.Container(
              padding: pw.EdgeInsets.all(3),
              child: pw.Text(
                (item['price'] as double).toStringAsFixed(0),
                style: pw.TextStyle(fontSize: config.tableFontSize),
                textAlign: pw.TextAlign.center,
              ),
            ));
          }

          if (config.showTotal) {
            final total = (item['qty'] as double) * (item['price'] as double);
            cells.add(pw.Container(
              padding: pw.EdgeInsets.all(3),
              child: pw.Text(
                total.toStringAsFixed(0),
                style: pw.TextStyle(
                  fontSize: config.tableFontSize,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),
            ));
          }

          return pw.TableRow(children: cells);
        }),
      ],
    );
  }

  pw.Widget _buildPdfTotal(double total) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.SizedBox(
          width: 250,
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'NET A PAYER',
                style: pw.TextStyle(
                  fontSize: config.totalFontSize,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                total.toStringAsFixed(0),
                style: pw.TextStyle(
                  fontSize: config.totalFontSize,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue900,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _buildPdfSignatures() {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: config.signatureLabels
          .map((label) => pw.SizedBox(
                width: 150,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      label,
                      style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.SizedBox(height: 30),
                    pw.Container(
                      height: 0.5,
                      color: PdfColors.grey,
                    ),
                  ],
                ),
              ))
          .toList(),
    );
  }

  // Widgets helpers
  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 24),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary600),
              SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slate700,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String value,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.slate700,
          ),
        ),
        SizedBox(height: 6),
        ShadInput(
          initialValue: value,
          onChanged: onChanged,
          style: TextStyle(fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildSwitch({
    required String label,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.slate700,
            ),
          ),
          ShadSwitch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required Function(double) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.slate700,
              ),
            ),
            Text(
              value.toStringAsFixed(0),
              style: TextStyle(
                fontSize: 12,
                color: AppColors.slate500,
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: (max - min).toInt(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
