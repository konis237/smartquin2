// lib/common/models/proforma_settings_model.dart
import 'package:isar/isar.dart';

part 'proforma_settings_model.g.dart';

@collection
class ProformaSettingsModel {
  Id id = Isar.autoIncrement;

  // ── Marges (mm) ───────────────────────────────────────────────────────────
  double marginTop = 15;
  double marginBottom = 15;
  double marginLeft = 15;
  double marginRight = 15;

  // ── Titre du document ─────────────────────────────────────────────────────
  String documentTitle = 'FACTURE PROFORMA';

  // ── En-tête entreprise ────────────────────────────────────────────────────
  bool showCompanySubtitle = true;
  bool showCompanyAddress = true;
  bool showCompanyPhone = true;
  bool showCompanyRC = true;

  // ── Colonnes du tableau ───────────────────────────────────────────────────
  bool showQuantity = true;
  bool showReference = false;
  bool showUnitPrice = true;
  bool showTotal = true;

  // ── Bordures ──────────────────────────────────────────────────────────────
  bool showBorders = true;
  bool showHorizontalLines = true;
  bool showVerticalLines = true;
  double borderWidth = 0.5;

  // ── Typographie (pt) ──────────────────────────────────────────────────────
  double fontSizeTitle = 14;
  double fontSizeBody = 9;
  double fontSizeSmall = 7;

  // ── Mentions legales ──────────────────────────────────────────────────────
  String mentionLegale1 = '';
  String mentionLegale2 = '';

  // ── Signatures ────────────────────────────────────────────────────────────
  bool showSignatureVendeur = true;
  bool showSignatureClient = true;
  String signatureVendeurLabel = 'Signature du vendeur';
  String signatureClientLabel = 'Signature du client';

  // ──────────────────────────────────────────────
  ProformaSettingsModel();

  factory ProformaSettingsModel.fromJson(Map<String, dynamic> json) {
    return ProformaSettingsModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..marginTop = (json['marginTop'] ?? 15).toDouble()
      ..marginBottom = (json['marginBottom'] ?? 15).toDouble()
      ..marginLeft = (json['marginLeft'] ?? 15).toDouble()
      ..marginRight = (json['marginRight'] ?? 15).toDouble()
      ..documentTitle = json['documentTitle'] ?? 'FACTURE PROFORMA'
      ..showCompanySubtitle = json['showCompanySubtitle'] ?? true
      ..showCompanyAddress = json['showCompanyAddress'] ?? true
      ..showCompanyPhone = json['showCompanyPhone'] ?? true
      ..showCompanyRC = json['showCompanyRC'] ?? true
      ..showQuantity = json['showQuantity'] ?? true
      ..showReference = json['showReference'] ?? false
      ..showUnitPrice = json['showUnitPrice'] ?? true
      ..showTotal = json['showTotal'] ?? true
      ..showBorders = json['showBorders'] ?? true
      ..showHorizontalLines = json['showHorizontalLines'] ?? true
      ..showVerticalLines = json['showVerticalLines'] ?? true
      ..borderWidth = (json['borderWidth'] ?? 0.5).toDouble()
      ..fontSizeTitle = (json['fontSizeTitle'] ?? 14).toDouble()
      ..fontSizeBody = (json['fontSizeBody'] ?? 9).toDouble()
      ..fontSizeSmall = (json['fontSizeSmall'] ?? 7).toDouble()
      ..mentionLegale1 = json['mentionLegale1'] ?? ''
      ..mentionLegale2 = json['mentionLegale2'] ?? ''
      ..showSignatureVendeur = json['showSignatureVendeur'] ?? true
      ..showSignatureClient = json['showSignatureClient'] ?? true
      ..signatureVendeurLabel = json['signatureVendeurLabel'] ?? 'Signature du vendeur'
      ..signatureClientLabel = json['signatureClientLabel'] ?? 'Signature du client';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'marginTop': marginTop,
        'marginBottom': marginBottom,
        'marginLeft': marginLeft,
        'marginRight': marginRight,
        'documentTitle': documentTitle,
        'showCompanySubtitle': showCompanySubtitle,
        'showCompanyAddress': showCompanyAddress,
        'showCompanyPhone': showCompanyPhone,
        'showCompanyRC': showCompanyRC,
        'showQuantity': showQuantity,
        'showReference': showReference,
        'showUnitPrice': showUnitPrice,
        'showTotal': showTotal,
        'showBorders': showBorders,
        'showHorizontalLines': showHorizontalLines,
        'showVerticalLines': showVerticalLines,
        'borderWidth': borderWidth,
        'fontSizeTitle': fontSizeTitle,
        'fontSizeBody': fontSizeBody,
        'fontSizeSmall': fontSizeSmall,
        'mentionLegale1': mentionLegale1,
        'mentionLegale2': mentionLegale2,
        'showSignatureVendeur': showSignatureVendeur,
        'showSignatureClient': showSignatureClient,
        'signatureVendeurLabel': signatureVendeurLabel,
        'signatureClientLabel': signatureClientLabel,
      };
}
