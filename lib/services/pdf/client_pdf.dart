// // ─────────────────────────────────────────────────────────────────────────────
// // client_pdf_service.dart
// //
// // Dependances pubspec.yaml :
// //   pdf: ^3.11.0
// //   path_provider: ^2.1.2
// //   intl: ^0.19.0
// // ─────────────────────────────────────────────────────────────────────────────

// import 'dart:io';

// import 'package:flutter/foundation.dart';
// import 'package:flutter_application_1/common/repositories/vente_ext_providers.dart';
// import 'package:intl/intl.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;

// // ── Modeles legers (detaches d'Isar pour l'isolat) ───────────────────────────

// class PdfClientInfo {
//   final String nom;
//   final String? telephone;
//   final String? ville;

//   const PdfClientInfo({
//     required this.nom,
//     this.telephone,
//     this.ville,
//   });

//   Map<String, dynamic> toMap() => {
//         'nom': nom,
//         'telephone': telephone,
//         'ville': ville,
//       };

//   factory PdfClientInfo.fromMap(Map<String, dynamic> m) => PdfClientInfo(
//         nom: m['nom'] as String,
//         telephone: m['telephone'] as String?,
//         ville: m['ville'] as String?,
//       );
// }

// class PdfLigneTransaction {
//   final DateTime date;
//   final String reference;
//   final String libelle;
//   final double? debit;
//   final double? credit;
//   final double solde;

//   const PdfLigneTransaction({
//     required this.date,
//     required this.reference,
//     required this.libelle,
//     required this.solde,
//     this.debit,
//     this.credit,
//   });

//   Map<String, dynamic> toMap() => {
//         'date': date.millisecondsSinceEpoch,
//         'reference': reference,
//         'libelle': libelle,
//         'debit': debit,
//         'credit': credit,
//         'solde': solde,
//       };

//   factory PdfLigneTransaction.fromMap(Map<String, dynamic> m) => PdfLigneTransaction(
//         date: DateTime.fromMillisecondsSinceEpoch(m['date'] as int),
//         reference: m['reference'] as String,
//         libelle: m['libelle'] as String,
//         debit: m['debit'] as double?,
//         credit: m['credit'] as double?,
//         solde: m['solde'] as double,
//       );
// }

// // ── Service principal ─────────────────────────────────────────────────────────

// class ClientPdfService {
//   // ── API publique ────────────────────────────────────────

//   /// Genere le PDF de solde client et retourne son chemin sur le disque.
//   Future<String> genererSoldeClient({
//     required PdfClientInfo client,
//     required DateTime dateDebut,
//     required DateTime dateFin,
//     required List<PdfLigneTransaction> transactions,
//     required double totalDebits,
//     required double totalCredits,
//     required double soldeFinal,
//     bool isTransport = false,
//     bool isfournisseur = false,
//   }) async {
//     debugPrint('[ClientPdfService] genererSoldeClient → start client=${client.nom}');

//     // Toutes les donnees sont serialisables → safe pour compute()
//     final pdfBytes = await compute(_buildPdfIsolat, {
//       'client': client.toMap(),
//       'debut': dateDebut.millisecondsSinceEpoch,
//       'fin': dateFin.millisecondsSinceEpoch,
//       'transactions': transactions.map((t) => t.toMap()).toList(),
//       'totalDebits': totalDebits,
//       'totalCredits': totalCredits,
//       'soldeFinal': soldeFinal,
//       'isTransport': isTransport,
//       'isfournisseur': isfournisseur,
//     });

//     final chemin =
//         await _getCheminSortie(client.nom, isTransport: isTransport, isfournisseur: isfournisseur);
//     await File(chemin).writeAsBytes(pdfBytes);

//     debugPrint('[ClientPdfService] genererSoldeClient → success chemin=$chemin');
//     return chemin;
//   }

//   // ── Construction PDF (isolat) ───────────────────────────

//   static Future<Uint8List> _buildPdfIsolat(Map<String, dynamic> data) async {
//     final client = PdfClientInfo.fromMap(data['client'] as Map<String, dynamic>);
//     final debut = DateTime.fromMillisecondsSinceEpoch(data['debut'] as int);
//     final fin = DateTime.fromMillisecondsSinceEpoch(data['fin'] as int);
//     final rawTxns = data['transactions'] as List<dynamic>;
//     final transactions =
//         rawTxns.map((e) => PdfLigneTransaction.fromMap(e as Map<String, dynamic>)).toList();
//     final totalDebits = data['totalDebits'] as double;
//     final totalCredits = data['totalCredits'] as double;
//     final soldeFinal = data['soldeFinal'] as double;
//     final isTransport = data['isTransport'] as bool;
//     final isfournisseur = data['isfournisseur'] as bool;

//     final pdf = pw.Document();

//     pdf.addPage(
//       pw.MultiPage(
//         pageFormat: PdfPageFormat.a4,
//         margin: const pw.EdgeInsets.all(5 * PdfPageFormat.mm),
//         build: (ctx) => [
//           _buildEnTete(client, debut, fin, isTransport, isfournisseur),
//           pw.SizedBox(height: 5 * PdfPageFormat.mm),
//           _buildTableauTransactions(transactions),
//           pw.SizedBox(height: 7 * PdfPageFormat.mm),
//           !isTransport
//               ? _buildBlocTotaux(
//                   totalDebits: totalDebits,
//                   totalCredits: totalCredits,
//                   soldeFinal: soldeFinal,
//                 )
//               : pw.SizedBox(),
//         ],
//       ),
//     );

//     return pdf.save();
//   }

//   // ── En-tête ─────────────────────────────────────────────

//   static pw.Widget _buildEnTete(
//     PdfClientInfo client,
//     DateTime debut,
//     DateTime fin,
//     bool isTransport,
//     bool isfournisseur,
//   ) {
//     return pw.Column(
//       crossAxisAlignment: pw.CrossAxisAlignment.start,
//       children: [
//         // Titre principal
//         pw.Text(
//           isTransport
//               ? "Etat des transports"
//               : isfournisseur
//                   ? "SOLDE FOURNISSEUR"
//                   : 'SOLDE CLIENT',
//           style: pw.TextStyle(
//             fontSize: 24,
//             fontWeight: pw.FontWeight.bold,
//           ),
//         ),
//         pw.SizedBox(height: 8 * PdfPageFormat.mm),

//         // Infos client + periode
//         pw.Row(
//           crossAxisAlignment: pw.CrossAxisAlignment.start,
//           mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//           children: [
//             // Colonne gauche : client
//             pw.Column(
//               crossAxisAlignment: pw.CrossAxisAlignment.start,
//               children: [
//                 pw.Text(
//                   'Client: ${client.nom.toUpperCase()}',
//                   style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
//                 ),
//                 if (client.telephone != null)
//                   pw.Text('Tel: ${client.telephone}', style: const pw.TextStyle(fontSize: 10)),
//                 if (client.ville != null)
//                   pw.Text('Ville: ${client.ville}', style: const pw.TextStyle(fontSize: 10)),
//               ],
//             ),

//             // Colonne droite : periode
//             pw.Column(
//               crossAxisAlignment: pw.CrossAxisAlignment.end,
//               children: [
//                 pw.Text(
//                   'Periode',
//                   style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
//                 ),
//                 pw.Text('Du: ${_fmtDate(debut)}', style: const pw.TextStyle(fontSize: 10)),
//                 pw.Text('Au: ${_fmtDate(fin)}', style: const pw.TextStyle(fontSize: 10)),
//                 pw.SizedBox(height: 4),
//                 pw.Text(
//                   'edite le: ${_fmtDate(DateTime.now())}',
//                   style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
//                 ),
//               ],
//             ),
//           ],
//         ),

//         pw.SizedBox(height: 4 * PdfPageFormat.mm),
//         pw.Divider(thickness: 2),
//       ],
//     );
//   }

//   // ── Tableau des transactions ────────────────────────────

//   static pw.Widget _buildTableauTransactions(List<PdfLigneTransaction> transactions) {
//     const headerStyle = pw.TextStyle(fontSize: 9);

//     // Largeurs fixes (mm), la colonne Libelle prend le reste
//     const colDate = 20.0 * PdfPageFormat.mm;
//     const colRef = 40.0 * PdfPageFormat.mm;
//     const colDebit = 30.0 * PdfPageFormat.mm;
//     const colCredit = 30.0 * PdfPageFormat.mm;
//     const colSolde = 30.0 * PdfPageFormat.mm;
//     // Libelle = flexible → on laisse pdf calculer via FlexColumnWidth

//     final rows = <pw.TableRow>[
//       // En-tête
//       pw.TableRow(
//         decoration: const pw.BoxDecoration(color: PdfColors.grey300),
//         children: [
//           _cellH('Date'),
//           _cellH('Reference'),
//           _cellH('Libelle ecriture'),
//           _cellH('Debit'),
//           _cellH('Credit'),
//           _cellH('Solde'),
//         ],
//       ),

//       // Lignes de donnees
//       ...transactions.map(
//         (t) => pw.TableRow(
//           children: [
//             _cell(_fmtDate(t.date)),
//             _cell(t.reference),
//             _cell(t.libelle),
//             _cell(t.debit != null ? _fmtMontant(t.debit!) : '', align: pw.TextAlign.right),
//             _cell(t.credit != null ? _fmtMontant(t.credit!) : '', align: pw.TextAlign.right),
//             _cell(_fmtMontant(t.solde), bold: true, align: pw.TextAlign.right),
//           ],
//         ),
//       ),
//     ];

//     return pw.Table(
//       border: pw.TableBorder.all(color: PdfColors.grey300),
//       columnWidths: {
//         0: const pw.FixedColumnWidth(colDate),
//         1: const pw.FixedColumnWidth(colRef),
//         2: const pw.FlexColumnWidth(3),
//         3: const pw.FixedColumnWidth(colDebit),
//         4: const pw.FixedColumnWidth(colCredit),
//         5: const pw.FixedColumnWidth(colSolde),
//       },
//       children: rows,
//     );
//   }

//   // ── Bloc totaux ─────────────────────────────────────────

//   static pw.Widget _buildBlocTotaux({
//     required double totalDebits,
//     required double totalCredits,
//     required double soldeFinal,
//   }) {
//     final soldePositif = soldeFinal > 0;
//     final couleurSolde = soldePositif ? PdfColors.red900 : PdfColors.green900;

//     // Montant en lettres
//     final montantLettres = _nombreEnFrancais(soldeFinal.round().abs()).toUpperCase();

//     return pw.Container(
//       decoration: pw.BoxDecoration(
//         border: pw.Border.all(color: PdfColors.grey300, width: 1.5),
//         color: PdfColors.grey100,
//       ),
//       padding: const pw.EdgeInsets.all(12),
//       child: pw.Column(
//         children: [
//           // Total debits
//           pw.Row(
//             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//             children: [
//               pw.Text('Total Debits (Achats):',
//                   style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
//               pw.Text(
//                 _fmtMontant(totalDebits),
//                 style: pw.TextStyle(
//                     fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.red700),
//               ),
//             ],
//           ),
//           pw.SizedBox(height: 6),

//           // Total credits
//           pw.Row(
//             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//             children: [
//               pw.Text('Total Credits (Paiements):',
//                   style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
//               pw.Text(
//                 _fmtMontant(totalCredits),
//                 style: pw.TextStyle(
//                     fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.green700),
//               ),
//             ],
//           ),

//           pw.Divider(thickness: 1),

//           // Solde final
//           pw.Row(
//             mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//             children: [
//               pw.Text('SOLDE FINAL:',
//                   style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
//               pw.Text(
//                 _fmtMontant(soldeFinal),
//                 style:
//                     pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: couleurSolde),
//               ),
//             ],
//           ),

//           pw.SizedBox(height: 10),

//           // Montant en lettres
//           pw.Align(
//             alignment: pw.Alignment.centerRight,
//             child: pw.Text(
//               'NB: La somme est de : $montantLettres FRANCS CFA',
//               style: pw.TextStyle(
//                   fontSize: 9, fontStyle: pw.FontStyle.italic, fontWeight: pw.FontWeight.bold),
//               textAlign: pw.TextAlign.right,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Helpers cellules ────────────────────────────────────

//   static pw.Widget _cellH(String text) => pw.Padding(
//         padding: const pw.EdgeInsets.all(5),
//         child: pw.Text(
//           text,
//           style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
//           textAlign: pw.TextAlign.center,
//         ),
//       );

//   static pw.Widget _cell(
//     String text, {
//     pw.TextAlign align = pw.TextAlign.left,
//     bool bold = false,
//   }) =>
//       pw.Padding(
//         padding: const pw.EdgeInsets.all(5),
//         child: pw.Text(
//           text,
//           style: pw.TextStyle(
//             fontSize: 9,
//             fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
//           ),
//           textAlign: align,
//         ),
//       );

//   // ── Chemin de sortie ────────────────────────────────────

//   static Future<String> _getCheminSortie(String nomClient,
//       {bool isTransport = false, bool isfournisseur = false}) async {
//     final dir = await getApplicationDocumentsDirectory();
//     final nomNettoye = nomClient.replaceAll(RegExp(r'[^\w\s-]'), '').trim();
//     final dossier = isfournisseur
//         ? '${dir.path}/Comptes Fournisseurs/$nomNettoye'
//         : '${dir.path}/Comptes Clients/$nomNettoye';
//     await Directory(dossier).create(recursive: true);
//     final ts = DateFormat('ddMMyyyy_HHmmss').format(DateTime.now());
//     return isTransport
//         ? '$dossier/transport_${nomNettoye}_$ts.pdf'
//         : isfournisseur
//             ? '$dossier/fournisseur_${nomNettoye}_$ts.pdf'
//             : '$dossier/solde_${nomNettoye}_$ts.pdf';
//   }

//   // ── Formateurs ──────────────────────────────────────────

//   static String _fmtDate(DateTime d) => DateFormat('dd/MM/yyyy').format(d);

//   static String _fmtMontant(double v) {
//     final f = NumberFormat('#,###', 'fr_FR');
//     return f.format(v.round()).replaceAll(',', ' ');
//   }

//   // ── Convertisseur nombre → français ────────────────────

//   static const _units = [
//     '',
//     'un',
//     'deux',
//     'trois',
//     'quatre',
//     'cinq',
//     'six',
//     'sept',
//     'huit',
//     'neuf'
//   ];
//   static const _dizaines = [
//     '',
//     'dix',
//     'vingt',
//     'trente',
//     'quarante',
//     'cinquante',
//     'soixante',
//     'soixante-dix',
//     'quatre-vingt',
//     'quatre-vingt-dix'
//   ];
//   static const _teens = ['dix', 'onze', 'douze', 'treize', 'quatorze', 'quinze', 'seize'];

//   static String _nombreEnFrancais(int n) {
//     if (n == 0) return 'zero';
//     if (n < 0) return 'moins ${_nombreEnFrancais(n.abs())}';
//     return _convertir(n).trim().replaceAll(RegExp(r'\s+'), ' ');
//   }

//   static String _convertir(int n) {
//     if (n < 10) return _units[n];
//     if (n < 17) return _teens[n - 10];
//     if (n < 20) return 'dix-${_units[n - 10]}';
//     if (n < 70) {
//       final u = n % 10;
//       final lien = u == 1 ? ' et ' : '-';
//       return _dizaines[n ~/ 10] + (u > 0 ? lien + _units[u] : '');
//     }
//     if (n < 80) {
//       final u = n % 20;
//       final lien = u == 11 ? ' et ' : '-';
//       return 'soixante$lien${u < 10 ? _units[u] : _convertir(u)}';
//     }
//     if (n < 100) {
//       final u = n % 20;
//       if (n < 90) return 'quatre-vingt${u > 0 ? "-${_units[u]}" : "s"}';
//       return 'quatre-vingt-${_convertir(u + 10)}';
//     }
//     if (n < 1000) {
//       final c = n ~/ 100;
//       final r = n % 100;
//       var p = c == 1 ? 'cent' : '${_units[c]} cent';
//       if (r == 0 && c > 1) p += 's';
//       return '$p ${r > 0 ? _convertir(r) : ""}'.trim();
//     }
//     if (n < 1000000) {
//       final m = n ~/ 1000;
//       final r = n % 1000;
//       final p = m == 1 ? 'mille' : '${_convertir(m)} mille';
//       return '$p ${r > 0 ? _convertir(r) : ""}'.trim();
//     }
//     if (n < 1000000000) {
//       final m = n ~/ 1000000;
//       final r = n % 1000000;
//       final p = '${_convertir(m)} million${m > 1 ? "s" : ""}';
//       return '$p ${r > 0 ? _convertir(r) : ""}'.trim();
//     }
//     return n.toString();
//   }
// }

// // ─────────────────────────────────────────────────────────────────────────────
// // client_pdf_provider.dart
// // ─────────────────────────────────────────────────────────────────────────────

// class ClientPdfProvider extends ChangeNotifier {
//   final ClientPdfService _service;

//   ClientPdfProvider(this._service);

//   // ── State ──────────────────────────────────────────────
//   bool _isGenerating = false;
//   String? _error;
//   String? _dernierChemin; // chemin du dernier PDF genere

//   // ── Getters ────────────────────────────────────────────
//   bool get isGenerating => _isGenerating;
//   String? get error => _error;
//   String? get dernierChemin => _dernierChemin;

//   // ── Prives ─────────────────────────────────────────────
//   void _setGenerating(bool val) {
//     _isGenerating = val;
//     notifyListeners();
//   }

//   void _setError(String? val) {
//     _error = val;
//     notifyListeners();
//   }

//   // ── API publique ────────────────────────────────────────

//   /// Genere le PDF de solde pour le client actuellement selectionne
//   /// dans [clientProvider], sur la periode [debut] – [fin].
//   ///
//   /// Retourne le chemin du fichier cree, ou null en cas d'erreur.
//   Future<String?> genererPdfClientSelectionne({
//     required ClientProvider2 clientProvider,
//     required DateTime debut,
//     required DateTime fin,
//   }) async {
//     final client = clientProvider.selectedClient;
//     if (client == null) {
//       _setError('Aucun client selectionne');
//       return null;
//     }

//     debugPrint('[ClientPdfProvider] genererPdfClientSelectionne → client=${client.nom}');
//     _setGenerating(true);
//     _setError(null);

//     try {
//       // ── Construction des lignes rapport (grand livre) ─
//       final lignes = clientProvider.rapport;

//       final transactions = lignes
//           .map((l) => PdfLigneTransaction(
//                 date: l.date,
//                 reference: l.reference,
//                 libelle: l.libelle,
//                 debit: l.debit,
//                 credit: l.credit,
//                 solde: l.solde,
//               ))
//           .toList();

//       // ── Info client ───────────────────────────────────
//       final clientInfo = PdfClientInfo(
//         nom: client.nom,
//         telephone: client.telephone,
//         ville: client.adresse, // adresse utilisee comme ville
//       );

//       // ── Generation ────────────────────────────────────
//       final chemin = await _service.genererSoldeClient(
//         client: clientInfo,
//         dateDebut: debut,
//         dateFin: fin,
//         transactions: transactions,
//         totalDebits: clientProvider.totalCommandes,
//         totalCredits: clientProvider.totalPaiements,
//         soldeFinal: clientProvider.solde,
//       );

//       _dernierChemin = chemin;
//       notifyListeners();

//       debugPrint('[ClientPdfProvider] genererPdfClientSelectionne → success chemin=$chemin');
//       return chemin;
//     } catch (e) {
//       _setError(e.toString());
//       debugPrint('[ClientPdfProvider] genererPdfClientSelectionne → error: $e');
//       return null;
//     } finally {
//       _setGenerating(false);
//     }
//   }
//   // ── API publique ────────────────────────────────────────

//   /// Genere le PDF de solde pour le client actuellement selectionne
//   /// dans [clientProvider], sur la periode [debut] – [fin].
//   ///
//   /// Retourne le chemin du fichier cree, ou null en cas d'erreur.
//   Future<String?> genererPdfTransport({
//     required ClientProvider2 clientProvider,
//     required DateTime debut,
//     required DateTime fin,
//     bool isTransport = false,
//   }) async {
//     final client = clientProvider.selectedClient;
//     if (client == null) {
//       _setError('Aucun client selectionne');
//       return null;
//     }

//     debugPrint('[ClientPdfProvider] genererPdfClientSelectionne → client=${client.nom}');
//     _setGenerating(true);
//     _setError(null);

//     try {
//       // ── Construction des lignes rapport (grand livre) ─
//       final lignes = clientProvider.transports;

//       final transactions = lignes
//           .map((l) => PdfLigneTransaction(
//                 date: l.date,
//                 reference: l.reference,
//                 libelle: l.libelle,
//                 debit: l.debit,
//                 credit: l.credit,
//                 solde: l.solde,
//               ))
//           .toList();

//       // ── Info client ───────────────────────────────────
//       final clientInfo = PdfClientInfo(
//         nom: client.nom,
//         telephone: client.telephone,
//         ville: client.adresse, // adresse utilisee comme ville
//       );

//       // ── Generation ────────────────────────────────────

//       final chemin = await _service.genererSoldeClient(
//         isTransport: isTransport,
//         client: clientInfo,
//         dateDebut: debut,
//         dateFin: fin,
//         transactions: transactions,
//         totalDebits: clientProvider.totalCommandes,
//         totalCredits: clientProvider.totalPaiements,
//         soldeFinal: clientProvider.solde,
//       );

//       _dernierChemin = chemin;
//       notifyListeners();

//       debugPrint('[ClientPdfProvider] genererPdfClientSelectionne → success chemin=$chemin');
//       return chemin;
//     } catch (e) {
//       _setError(e.toString());
//       debugPrint('[ClientPdfProvider] genererPdfClientSelectionne → error: $e');
//       return null;
//     } finally {
//       _setGenerating(false);
//     }
//   }

//   Future<String?> genererPdfTransportFournisseur({
//     required FournisseurProvider fournisseurProvider,
//     required DateTime debut,
//     required DateTime fin,
//     bool isTransport = false,
//   }) async {
//     final fournisseur = fournisseurProvider.selectedFournisseur;
//     if (fournisseur == null) {
//       _setError('Aucun fournisseur selectionne');
//       return null;
//     }

//     debugPrint('[ClientPdfProvider] genererPdfTransportFournisseur → fournisseur=${fournisseur.nom}');
//     _setGenerating(true);
//     _setError(null);

//     try {
//       // ── Construction des lignes rapport (grand livre) ─
//       final lignes = fournisseurProvider.transports;

//       final transactions = lignes
//           .map((l) => PdfLigneTransaction(
//                 date: l.date,
//                 reference: l.reference,
//                 libelle: l.libelle,
//                 debit: l.debit,
//                 credit: l.credit,
//                 solde: l.solde,
//               ))
//           .toList();

//       // ── Info client ───────────────────────────────────
//       final fournisseurInfo = PdfClientInfo(
//         nom: fournisseur.nom,
//         telephone: fournisseur.telephone,
//         ville: fournisseur.adresse, // adresse utilisee comme ville
//       );

//       // ── Generation ────────────────────────────────────

//       final chemin = await _service.genererSoldeClient(
//         isTransport: isTransport,
//         isfournisseur: true,
//         client: fournisseurInfo,
//         dateDebut: debut,
//         dateFin: fin,
//         transactions: transactions,
//         totalDebits: fournisseurProvider.totalCommandes,
//         totalCredits: fournisseurProvider.totalPaiements,
//         soldeFinal: fournisseurProvider.solde,
//       );

//       _dernierChemin = chemin;
//       notifyListeners();

//       debugPrint('[ClientPdfProvider] genererPdfTransportFournisseur → success chemin=$chemin');
//       return chemin;
//     } catch (e) {
//       _setError(e.toString());
//       debugPrint('[ClientPdfProvider] genererPdfTransportFournisseur → error: $e');
//       return null;
//     } finally {
//       _setGenerating(false);
//     }
//   }
//   // ── API publique ────────────────────────────────────────

//   /// Genere le PDF de solde pour le fournisseur actuellement selectionne
//   /// dans [fournisseurProvider], sur la periode [debut] – [fin].
//   ///
//   /// Retourne le chemin du fichier cree, ou null en cas d'erreur.
//   Future<String?> genererPdfFournisseurSelectionne({
//     required FournisseurProvider fournisseurProvider,
//     required DateTime debut,
//     required DateTime fin,
//   }) async {
//     final fournisseur = fournisseurProvider.selectedFournisseur;
//     if (fournisseur == null) {
//       _setError('Aucun fournisseur selectionne');
//       return null;
//     }

//     debugPrint('[ClientPdfProvider] genererPdfFournisseurSelectionne → fournisseur=${fournisseur.nom}');
//     _setGenerating(true);
//     _setError(null);

//     try {
//       // ── Construction des lignes rapport (grand livre) ─
//       final lignes = fournisseurProvider.rapport;

//       final transactions = lignes
//           .map((l) => PdfLigneTransaction(
//                 date: l.date,
//                 reference: l.reference,
//                 libelle: l.libelle,
//                 debit: l.debit,
//                 credit: l.credit,
//                 solde: l.solde,
//               ))
//           .toList();

//       // ── Info client ───────────────────────────────────
//       final fournisseurInfo = PdfClientInfo(
//         nom: fournisseur.nom,
//         telephone: fournisseur.telephone,
//         ville: fournisseur.adresse, // adresse utilisee comme ville
//       );

//       // ── Generation ────────────────────────────────────
//       final chemin = await _service.genererSoldeClient(
//         isfournisseur: true,
//         client: fournisseurInfo,
//         dateDebut: debut,
//         dateFin: fin,
//         transactions: transactions,
//         totalDebits: fournisseurProvider.totalCommandes,
//         totalCredits: fournisseurProvider.totalPaiements,
//         soldeFinal: fournisseurProvider.solde,
//       );

//       _dernierChemin = chemin;
//       notifyListeners();

//       debugPrint('[ClientPdfProvider] genererPdfFournisseurSelectionne → success chemin=$chemin');
//       return chemin;
//     } catch (e) {
//       _setError(e.toString());
//       debugPrint('[ClientPdfProvider] genererPdfFournisseurSelectionne → error: $e');
//       return null;
//     } finally {
//       _setGenerating(false);
//     }
//   }

//   /// Reinitialise l'etat (erreur + chemin)
//   void reset() {
//     _error = null;
//     _dernierChemin = null;
//     notifyListeners();
//   }
// }
// ─────────────────────────────────────────────────────────────────────────────
// client_pdf_service.dart - VERSION CORRIGeE
//
// Corrections appliquees :
// 1. Suppression du filtrage par date (generation de tout l'historique)
// 2. Correction du formatage des montants pour eviter les debordements
// 3. Amelioration de la gestion des grands nombres
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/common/repositories/vente_ext_providers.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

// ── Modeles legers (detaches d'Isar pour l'isolat) ───────────────────────────

class PdfClientInfo {
  final String nom;
  final String? telephone;
  final String? ville;

  const PdfClientInfo({
    required this.nom,
    this.telephone,
    this.ville,
  });

  Map<String, dynamic> toMap() => {
        'nom': nom,
        'telephone': telephone,
        'ville': ville,
      };

  factory PdfClientInfo.fromMap(Map<String, dynamic> m) => PdfClientInfo(
        nom: m['nom'] as String,
        telephone: m['telephone'] as String?,
        ville: m['ville'] as String?,
      );
}

class PdfLigneTransaction {
  final DateTime date;
  final String reference;
  final String libelle;
  final double? debit;
  final double? credit;
  final double solde;

  const PdfLigneTransaction({
    required this.date,
    required this.reference,
    required this.libelle,
    required this.solde,
    this.debit,
    this.credit,
  });

  Map<String, dynamic> toMap() => {
        'date': date.millisecondsSinceEpoch,
        'reference': reference,
        'libelle': libelle,
        'debit': debit,
        'credit': credit,
        'solde': solde,
      };

  factory PdfLigneTransaction.fromMap(Map<String, dynamic> m) => PdfLigneTransaction(
        date: DateTime.fromMillisecondsSinceEpoch(m['date'] as int),
        reference: m['reference'] as String,
        libelle: m['libelle'] as String,
        debit: m['debit'] as double?,
        credit: m['credit'] as double?,
        solde: m['solde'] as double,
      );
}

// ── Service principal ─────────────────────────────────────────────────────────

class ClientPdfService {
  // ── API publique ────────────────────────────────────────

  /// Genere le PDF de solde client et retourne son chemin sur le disque.
  /// CORRECTION: Ne filtre plus par date, genere tout l'historique
  Future<String> genererSoldeClient({
    required PdfClientInfo client,
    required DateTime dateDebut,
    required DateTime dateFin,
    required List<PdfLigneTransaction> transactions,
    required double totalDebits,
    required double totalCredits,
    required double soldeFinal,
    bool isTransport = false,
    bool isfournisseur = false,
  }) async {
    debugPrint('[ClientPdfService] genererSoldeClient → start client=${client.nom}');
    debugPrint('[ClientPdfService] Transactions count: ${transactions.length}');
    debugPrint('[ClientPdfService] Solde final: $soldeFinal');

    // Toutes les donnees sont serialisables → safe pour compute()
    final pdfBytes = await compute(_buildPdfIsolat, {
      'client': client.toMap(),
      'debut': dateDebut.millisecondsSinceEpoch,
      'fin': dateFin.millisecondsSinceEpoch,
      'transactions': transactions.map((t) => t.toMap()).toList(),
      'totalDebits': totalDebits,
      'totalCredits': totalCredits,
      'soldeFinal': soldeFinal,
      'isTransport': isTransport,
      'isfournisseur': isfournisseur,
    });

    final chemin =
        await _getCheminSortie(client.nom, isTransport: isTransport, isfournisseur: isfournisseur);
    await File(chemin).writeAsBytes(pdfBytes);

    debugPrint('[ClientPdfService] genererSoldeClient → success chemin=$chemin');
    return chemin;
  }

  // ── Construction PDF (isolat) ───────────────────────────

  static Future<Uint8List> _buildPdfIsolat(Map<String, dynamic> data) async {
    final client = PdfClientInfo.fromMap(data['client'] as Map<String, dynamic>);
    final debut = DateTime.fromMillisecondsSinceEpoch(data['debut'] as int);
    final fin = DateTime.fromMillisecondsSinceEpoch(data['fin'] as int);
    final rawTxns = data['transactions'] as List<dynamic>;
    final transactionsOriginales =
        rawTxns.map((e) => PdfLigneTransaction.fromMap(e as Map<String, dynamic>)).toList();
    final isTransport = data['isTransport'] as bool;
    final isfournisseur = data['isfournisseur'] as bool;

    // ✅ CORRECTION: Recalculer les totaux et soldes à partir des transactions
    double totalDebits = 0;
    double totalCredits = 0;
    double soldeRunning = 0;

    // Recalculer ligne par ligne
    final transactions = <PdfLigneTransaction>[];
    for (final tx in transactionsOriginales) {
      if (tx.debit != null) {
        totalDebits += tx.debit!;
        soldeRunning += tx.debit!;
      }
      if (tx.credit != null) {
        totalCredits += tx.credit!;
        soldeRunning -= tx.credit!;
      }

      // Creer une nouvelle transaction avec le solde recalcule
      transactions.add(PdfLigneTransaction(
        date: tx.date,
        reference: tx.reference,
        libelle: tx.libelle,
        debit: tx.debit,
        credit: tx.credit,
        solde: soldeRunning, // ✅ Solde recalcule
      ));
    }

    final soldeFinal = soldeRunning;

    debugPrint(
        '[_buildPdfIsolat] Recalcul: Debits=$totalDebits, Credits=$totalCredits, Solde=$soldeFinal');

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(5 * PdfPageFormat.mm),
        build: (ctx) => [
          _buildEnTete(client, debut, fin, isTransport, isfournisseur),
          pw.SizedBox(height: 5 * PdfPageFormat.mm),
          _buildTableauTransactions(transactions),
          pw.SizedBox(height: 7 * PdfPageFormat.mm),
          !isTransport
              ? _buildBlocTotaux(
                  totalDebits: totalDebits,
                  totalCredits: totalCredits,
                  soldeFinal: soldeFinal,
                )
              : pw.SizedBox(),
        ],
      ),
    );

    return pdf.save();
  }

  // ── En-tête ─────────────────────────────────────────────

  static pw.Widget _buildEnTete(
    PdfClientInfo client,
    DateTime debut,
    DateTime fin,
    bool isTransport,
    bool isfournisseur,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Titre principal
        pw.Text(
          isTransport
              ? "eTAT DES TRANSPORTS"
              : isfournisseur
                  ? "SOLDE FOURNISSEUR"
                  : 'SOLDE CLIENT',
          style: pw.TextStyle(
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8 * PdfPageFormat.mm),

        // Infos client + periode
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            // Colonne gauche : client
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  isfournisseur
                      ? 'Fournisseur: ${client.nom.toUpperCase()}'
                      : 'Client: ${client.nom.toUpperCase()}',
                  style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
                ),
                if (client.telephone != null)
                  pw.Text('Tel: ${client.telephone}', style: const pw.TextStyle(fontSize: 10)),
                if (client.ville != null)
                  pw.Text('Ville: ${client.ville}', style: const pw.TextStyle(fontSize: 10)),
              ],
            ),

            // Colonne droite : info generation
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Historique Complet',
                  style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'edite le: ${_fmtDate(DateTime.now())}',
                  style: pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
                ),
                pw.Text(
                  'à ${DateFormat('HH:mm').format(DateTime.now())}',
                  style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
                ),
              ],
            ),
          ],
        ),

        pw.SizedBox(height: 4 * PdfPageFormat.mm),
        pw.Divider(thickness: 2),
      ],
    );
  }

  // ── Tableau des transactions ────────────────────────────

  static pw.Widget _buildTableauTransactions(List<PdfLigneTransaction> transactions) {
    // CORRECTION: Largeurs optimisees pour eviter les debordements
    const colDate = 22.0 * PdfPageFormat.mm;
    const colRef = 35.0 * PdfPageFormat.mm;
    const colDebit = 28.0 * PdfPageFormat.mm;
    const colCredit = 28.0 * PdfPageFormat.mm;
    const colSolde = 32.0 * PdfPageFormat.mm;

    final rows = <pw.TableRow>[
      // En-tête
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColors.grey300),
        children: [
          _cellH('Date'),
          _cellH('Reference'),
          _cellH('Libelle ecriture'),
          _cellH('Debit'),
          _cellH('Credit'),
          _cellH('Solde'),
        ],
      ),

      // Lignes de donnees
      ...transactions.map(
        (t) => pw.TableRow(
          children: [
            _cell(_fmtDate(t.date)),
            _cell(t.reference),
            _cell(t.libelle),
            _cell(t.debit != null ? _fmtMontant(t.debit!) : '', align: pw.TextAlign.right),
            _cell(t.credit != null ? _fmtMontant(t.credit!) : '', align: pw.TextAlign.right),
            _cell(_fmtMontant(t.solde), bold: true, align: pw.TextAlign.right),
          ],
        ),
      ),
    ];

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: {
        0: const pw.FixedColumnWidth(colDate),
        1: const pw.FixedColumnWidth(colRef),
        2: const pw.FlexColumnWidth(3),
        3: const pw.FixedColumnWidth(colDebit),
        4: const pw.FixedColumnWidth(colCredit),
        5: const pw.FixedColumnWidth(colSolde),
      },
      children: rows,
    );
  }

  // ── Bloc totaux ─────────────────────────────────────────

  static pw.Widget _buildBlocTotaux({
    required double totalDebits,
    required double totalCredits,
    required double soldeFinal,
  }) {
    final soldePositif = soldeFinal > 0;
    final couleurSolde = soldePositif ? PdfColors.red900 : PdfColors.green900;

    // CORRECTION: Securisation de la conversion en lettres
    final montantLettres = _nombreEnFrancaisSafe(soldeFinal.abs());

    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300, width: 1.5),
        color: PdfColors.grey100,
      ),
      padding: const pw.EdgeInsets.all(12),
      child: pw.Column(
        children: [
          // Total debits
          // pw.Row(
          //   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          //   children: [
          //     pw.Text('Total Debits (Achats):',
          //         style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
          //     pw.Text(
          //       _fmtMontant(totalDebits),
          //       style: pw.TextStyle(
          //           fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.red700),
          //     ),
          //   ],
          // ),
          // pw.SizedBox(height: 6),

          // Total credits
          // pw.Row(
          //   mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          //   children: [
          //     pw.Text('Total Credits (Paiements):',
          //         style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
          //     pw.Text(
          //       _fmtMontant(totalCredits),
          //       style: pw.TextStyle(
          //           fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.green700),
          //     ),
          //   ],
          // ),

          // pw.Divider(thickness: 1),

          // Solde final
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('SOLDE FINAL:',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.Text(
                _fmtMontant(soldeFinal),
                style:
                    pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: couleurSolde),
              ),
            ],
          ),

          pw.SizedBox(height: 10),

          // Montant en lettres
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              'NB: La somme est de : $montantLettres',
              style: pw.TextStyle(
                  fontSize: 9, fontStyle: pw.FontStyle.italic, fontWeight: pw.FontWeight.bold),
              textAlign: pw.TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers cellules ────────────────────────────────────

  static pw.Widget _cellH(String text) => pw.Padding(
        padding: const pw.EdgeInsets.all(5),
        child: pw.Text(
          text,
          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
          textAlign: pw.TextAlign.center,
        ),
      );

  static pw.Widget _cell(
    String text, {
    pw.TextAlign align = pw.TextAlign.left,
    bool bold = false,
  }) =>
      pw.Padding(
        padding: const pw.EdgeInsets.all(5),
        child: pw.Text(
          text,
          style: pw.TextStyle(
            fontSize: 8.5, // CORRECTION: Taille legerement reduite pour eviter debordement
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
          textAlign: align,
          overflow: pw.TextOverflow.clip,
        ),
      );

  // ── Chemin de sortie ────────────────────────────────────

  static Future<String> _getCheminSortie(String nomClient,
      {bool isTransport = false, bool isfournisseur = false}) async {
    final dir = await getApplicationDocumentsDirectory();
    final nomNettoye = nomClient.replaceAll(RegExp(r'[^\w\s-]'), '').trim();
    final dossier = isfournisseur
        ? '${dir.path}/Comptes Fournisseurs/$nomNettoye'
        : '${dir.path}/Comptes Clients/$nomNettoye';
    await Directory(dossier).create(recursive: true);
    final ts = DateFormat('ddMMyyyy_HHmmss').format(DateTime.now());
    return isTransport
        ? '$dossier/transport_${nomNettoye}_$ts.pdf'
        : isfournisseur
            ? '$dossier/fournisseur_${nomNettoye}_$ts.pdf'
            : '$dossier/solde_${nomNettoye}_$ts.pdf';
  }

  // ── Formateurs ──────────────────────────────────────────

  static String _fmtDate(DateTime d) => DateFormat('dd/MM/yyyy').format(d);

  // CORRECTION: Formatage robuste des montants
  static String _fmtMontant(double v) {
    try {
      // Arrondir pour eviter les problemes de precision
      final rounded = v.round();
      final f = NumberFormat('#,###', 'fr_FR');
      return '${f.format(rounded)} F';
    } catch (e) {
      debugPrint('[_fmtMontant] Error formatting $v: $e');
      return '${v.round()} F';
    }
  }

  // ── Convertisseur nombre → français (VERSION SeCURISeE) ────────────────────

  static const _units = [
    '',
    'un',
    'deux',
    'trois',
    'quatre',
    'cinq',
    'six',
    'sept',
    'huit',
    'neuf'
  ];
  static const _dizaines = [
    '',
    'dix',
    'vingt',
    'trente',
    'quarante',
    'cinquante',
    'soixante',
    'soixante-dix',
    'quatre-vingt',
    'quatre-vingt-dix'
  ];
  static const _teens = ['dix', 'onze', 'douze', 'treize', 'quatorze', 'quinze', 'seize'];

  // CORRECTION: Version securisee avec gestion des grands nombres
  static String _nombreEnFrancaisSafe(double montant) {
    try {
      final n = montant.round().abs();
      if (n > 999999999) {
        // Pour les tres grands nombres, simplifier
        return '${_fmtMontant(montant)} FRANCS CFA';
      }
      return '${_nombreEnFrancais(n).toUpperCase()} FRANCS CFA';
    } catch (e) {
      debugPrint('[_nombreEnFrancaisSafe] Error: $e');
      return '${_fmtMontant(montant)} FRANCS CFA';
    }
  }

  static String _nombreEnFrancais(int n) {
    if (n == 0) return 'zero';
    if (n < 0) return 'moins ${_nombreEnFrancais(n.abs())}';
    return _convertir(n).trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  static String _convertir(int n) {
    if (n < 10) return _units[n];
    if (n < 17) return _teens[n - 10];
    if (n < 20) return 'dix-${_units[n - 10]}';
    if (n < 70) {
      final u = n % 10;
      final lien = u == 1 ? ' et ' : '-';
      return _dizaines[n ~/ 10] + (u > 0 ? lien + _units[u] : '');
    }
    if (n < 80) {
      final u = n % 20;
      final lien = u == 11 ? ' et ' : '-';
      return 'soixante$lien${u < 10 ? _units[u] : _convertir(u)}';
    }
    if (n < 100) {
      final u = n % 20;
      if (n < 90) return 'quatre-vingt${u > 0 ? "-${_units[u]}" : "s"}';
      return 'quatre-vingt-${_convertir(u + 10)}';
    }
    if (n < 1000) {
      final c = n ~/ 100;
      final r = n % 100;
      var p = c == 1 ? 'cent' : '${_units[c]} cent';
      if (r == 0 && c > 1) p += 's';
      return '$p ${r > 0 ? _convertir(r) : ""}'.trim();
    }
    if (n < 1000000) {
      final m = n ~/ 1000;
      final r = n % 1000;
      final p = m == 1 ? 'mille' : '${_convertir(m)} mille';
      return '$p ${r > 0 ? _convertir(r) : ""}'.trim();
    }
    if (n < 1000000000) {
      final m = n ~/ 1000000;
      final r = n % 1000000;
      final p = '${_convertir(m)} million${m > 1 ? "s" : ""}';
      return '$p ${r > 0 ? _convertir(r) : ""}'.trim();
    }
    return n.toString();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// client_pdf_provider.dart - VERSION CORRIGeE
// ─────────────────────────────────────────────────────────────────────────────

class ClientPdfProvider extends ChangeNotifier {
  final ClientPdfService _service;

  ClientPdfProvider(this._service);

  // ── State ──────────────────────────────────────────────
  bool _isGenerating = false;
  String? _error;
  String? _dernierChemin;

  // ── Getters ────────────────────────────────────────────
  bool get isGenerating => _isGenerating;
  String? get error => _error;
  String? get dernierChemin => _dernierChemin;

  // ── Prives ─────────────────────────────────────────────
  void _setGenerating(bool val) {
    _isGenerating = val;
    notifyListeners();
  }

  void _setError(String? val) {
    _error = val;
    notifyListeners();
  }

  // ── API publique ────────────────────────────────────────

  /// Genere le PDF de solde pour le client actuellement selectionne
  /// CORRECTION: Utilise TOUTES les transactions, pas de filtrage par date
  Future<String?> genererPdfClientSelectionne({
    required ClientProvider2 clientProvider,
    required DateTime debut,
    required DateTime fin,
  }) async {
    final client = clientProvider.selectedClient;
    if (client == null) {
      _setError('Aucun client selectionne');
      return null;
    }

    debugPrint('[ClientPdfProvider] genererPdfClientSelectionne → client=${client.nom}');
    _setGenerating(true);
    _setError(null);

    try {
      // CORRECTION: On prend TOUTES les lignes du rapport sans filtrage
      final lignes = clientProvider.rapport;

      if (lignes.isEmpty) {
        _setError('Aucune transaction à exporter');
        return null;
      }

      final transactions = lignes
          .map((l) => PdfLigneTransaction(
                date: l.date,
                reference: l.reference,
                libelle: l.libelle,
                debit: l.debit,
                credit: l.credit,
                solde: l.solde,
              ))
          .toList();

      final clientInfo = PdfClientInfo(
        nom: client.nom,
        telephone: client.telephone,
        ville: client.adresse,
      );

      final chemin = await _service.genererSoldeClient(
        client: clientInfo,
        dateDebut: debut,
        dateFin: fin,
        transactions: transactions,
        totalDebits: clientProvider.totalCommandes,
        totalCredits: clientProvider.totalPaiements,
        soldeFinal: clientProvider.solde,
      );

      _dernierChemin = chemin;
      notifyListeners();

      debugPrint('[ClientPdfProvider] genererPdfClientSelectionne → success chemin=$chemin');
      return chemin;
    } catch (e, stackTrace) {
      _setError(e.toString());
      debugPrint('[ClientPdfProvider] genererPdfClientSelectionne → error: $e');
      debugPrint('[ClientPdfProvider] StackTrace: $stackTrace');
      return null;
    } finally {
      _setGenerating(false);
    }
  }

  /// Genere le PDF de transport pour le client actuellement selectionne
  /// CORRECTION: Utilise TOUTES les transactions transport
  Future<String?> genererPdfTransport({
    required ClientProvider2 clientProvider,
    required DateTime debut,
    required DateTime fin,
    bool isTransport = false,
  }) async {
    final client = clientProvider.selectedClient;
    if (client == null) {
      _setError('Aucun client selectionne');
      return null;
    }

    debugPrint('[ClientPdfProvider] genererPdfTransport → client=${client.nom}');
    _setGenerating(true);
    _setError(null);

    try {
      // CORRECTION: On prend TOUTES les lignes transport
      final lignes = clientProvider.transports;

      if (lignes.isEmpty) {
        _setError('Aucune transaction transport à exporter');
        return null;
      }

      final transactions = lignes
          .map((l) => PdfLigneTransaction(
                date: l.date,
                reference: l.reference,
                libelle: l.libelle,
                debit: l.debit,
                credit: l.credit,
                solde: l.solde,
              ))
          .toList();

      final clientInfo = PdfClientInfo(
        nom: client.nom,
        telephone: client.telephone,
        ville: client.adresse,
      );

      final chemin = await _service.genererSoldeClient(
        isTransport: isTransport,
        client: clientInfo,
        dateDebut: debut,
        dateFin: fin,
        transactions: transactions,
        totalDebits: clientProvider.totalCommandes,
        totalCredits: clientProvider.totalPaiements,
        soldeFinal: clientProvider.solde,
      );

      _dernierChemin = chemin;
      notifyListeners();

      debugPrint('[ClientPdfProvider] genererPdfTransport → success chemin=$chemin');
      return chemin;
    } catch (e, stackTrace) {
      _setError(e.toString());
      debugPrint('[ClientPdfProvider] genererPdfTransport → error: $e');
      debugPrint('[ClientPdfProvider] StackTrace: $stackTrace');
      return null;
    } finally {
      _setGenerating(false);
    }
  }

  /// Genere le PDF de transport fournisseur
  Future<String?> genererPdfTransportFournisseur({
    required FournisseurProvider fournisseurProvider,
    required DateTime debut,
    required DateTime fin,
    bool isTransport = false,
  }) async {
    final fournisseur = fournisseurProvider.selectedFournisseur;
    if (fournisseur == null) {
      _setError('Aucun fournisseur selectionne');
      return null;
    }

    debugPrint(
        '[ClientPdfProvider] genererPdfTransportFournisseur → fournisseur=${fournisseur.nom}');
    _setGenerating(true);
    _setError(null);

    try {
      final lignes = fournisseurProvider.transports;

      if (lignes.isEmpty) {
        _setError('Aucune transaction transport à exporter');
        return null;
      }

      final transactions = lignes
          .map((l) => PdfLigneTransaction(
                date: l.date,
                reference: l.reference,
                libelle: l.libelle,
                debit: l.debit,
                credit: l.credit,
                solde: l.solde,
              ))
          .toList();

      final fournisseurInfo = PdfClientInfo(
        nom: fournisseur.nom,
        telephone: fournisseur.telephone,
        ville: fournisseur.adresse,
      );

      final chemin = await _service.genererSoldeClient(
        isTransport: isTransport,
        isfournisseur: true,
        client: fournisseurInfo,
        dateDebut: debut,
        dateFin: fin,
        transactions: transactions,
        totalDebits: fournisseurProvider.totalCommandes,
        totalCredits: fournisseurProvider.totalPaiements,
        soldeFinal: fournisseurProvider.solde,
      );

      _dernierChemin = chemin;
      notifyListeners();

      debugPrint('[ClientPdfProvider] genererPdfTransportFournisseur → success chemin=$chemin');
      return chemin;
    } catch (e, stackTrace) {
      _setError(e.toString());
      debugPrint('[ClientPdfProvider] genererPdfTransportFournisseur → error: $e');
      debugPrint('[ClientPdfProvider] StackTrace: $stackTrace');
      return null;
    } finally {
      _setGenerating(false);
    }
  }

  /// Genere le PDF de solde fournisseur
  Future<String?> genererPdfFournisseurSelectionne({
    required FournisseurProvider fournisseurProvider,
    required DateTime debut,
    required DateTime fin,
  }) async {
    final fournisseur = fournisseurProvider.selectedFournisseur;
    if (fournisseur == null) {
      _setError('Aucun fournisseur selectionne');
      return null;
    }

    debugPrint(
        '[ClientPdfProvider] genererPdfFournisseurSelectionne → fournisseur=${fournisseur.nom}');
    _setGenerating(true);
    _setError(null);

    try {
      final lignes = fournisseurProvider.rapport;

      if (lignes.isEmpty) {
        _setError('Aucune transaction à exporter');
        return null;
      }

      final transactions = lignes
          .map((l) => PdfLigneTransaction(
                date: l.date,
                reference: l.reference,
                libelle: l.libelle,
                debit: l.debit,
                credit: l.credit,
                solde: l.solde,
              ))
          .toList();

      final fournisseurInfo = PdfClientInfo(
        nom: fournisseur.nom,
        telephone: fournisseur.telephone,
        ville: fournisseur.adresse,
      );

      final chemin = await _service.genererSoldeClient(
        isfournisseur: true,
        client: fournisseurInfo,
        dateDebut: debut,
        dateFin: fin,
        transactions: transactions,
        totalDebits: fournisseurProvider.totalCommandes,
        totalCredits: fournisseurProvider.totalPaiements,
        soldeFinal: fournisseurProvider.solde,
      );

      _dernierChemin = chemin;
      notifyListeners();

      debugPrint('[ClientPdfProvider] genererPdfFournisseurSelectionne → success chemin=$chemin');
      return chemin;
    } catch (e, stackTrace) {
      _setError(e.toString());
      debugPrint('[ClientPdfProvider] genererPdfFournisseurSelectionne → error: $e');
      debugPrint('[ClientPdfProvider] StackTrace: $stackTrace');
      return null;
    } finally {
      _setGenerating(false);
    }
  }

  /// Reinitialise l'etat (erreur + chemin)
  void reset() {
    _error = null;
    _dernierChemin = null;
    notifyListeners();
  }
}
