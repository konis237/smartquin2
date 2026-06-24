// lib/features/settings/proforma_layout_editor_page.dart
//
// Page d'edition de la disposition du PDF de la proforma.
// Elle s'appuie sur ProformaSettingsModel + ProformaSettingsProvider.
//
// Dependances supplementaires necessaires (dejà probablement presentes) :
//   flutter_colorpicker: ^1.0.3   (pour le selecteur de couleur d'accent)
//   provider: ^6.x
//
// Usage :
//   Navigator.push(context, MaterialPageRoute(
//     builder: (_) => const ProformaLayoutEditorPage(),
//   ));

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../common/models/proforma_settings_model.dart';
import '../../common/repositories/proforma_settings_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Entree principale
// ─────────────────────────────────────────────────────────────────────────────

class ProformaLayoutEditorPage extends StatefulWidget {
  const ProformaLayoutEditorPage({super.key});

  @override
  State<ProformaLayoutEditorPage> createState() => _ProformaLayoutEditorPageState();
}

class _ProformaLayoutEditorPageState extends State<ProformaLayoutEditorPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ProformaSettingsModel _draft; // copie de travail

  bool _dirty = false; // modifications non sauvegardees

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    // Cloner les settings courants
    final src = context.read<ProformaSettingsProvider>().settings;
    _draft = _cloneSettings(src);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Clone leger (ProformaSettingsModel est un objet Isar mutable) ──────────
  ProformaSettingsModel _cloneSettings(ProformaSettingsModel s) {
    final c = ProformaSettingsModel();
    c.id = s.id;
    // Marges
    c.marginTop = s.marginTop;
    c.marginBottom = s.marginBottom;
    c.marginLeft = s.marginLeft;
    c.marginRight = s.marginRight;
    // Titre
    c.documentTitle = s.documentTitle;
    // Entreprise
    c.showCompanySubtitle = s.showCompanySubtitle;
    c.showCompanyAddress = s.showCompanyAddress;
    c.showCompanyPhone = s.showCompanyPhone;
    c.showCompanyRC = s.showCompanyRC;
    // Tableau
    c.showQuantity = s.showQuantity;
    c.showReference = s.showReference;
    c.showUnitPrice = s.showUnitPrice;
    c.showTotal = s.showTotal;
    // Bordures
    c.showBorders = s.showBorders;
    c.showHorizontalLines = s.showHorizontalLines;
    c.showVerticalLines = s.showVerticalLines;
    c.borderWidth = s.borderWidth;
    // Typographie
    c.fontSizeTitle = s.fontSizeTitle;
    c.fontSizeBody = s.fontSizeBody;
    c.fontSizeSmall = s.fontSizeSmall;
    // Mentions legales
    c.mentionLegale1 = s.mentionLegale1;
    c.mentionLegale2 = s.mentionLegale2;
    // Signatures
    c.showSignatureVendeur = s.showSignatureVendeur;
    c.showSignatureClient = s.showSignatureClient;
    c.signatureVendeurLabel = s.signatureVendeurLabel;
    c.signatureClientLabel = s.signatureClientLabel;
    return c;
  }

  void _markDirty() => setState(() => _dirty = true);

  // ── Sauvegarde ──────────────────────────────────────────────────────────────
  Future<void> _save() async {
    await context.read<ProformaSettingsProvider>().saveSettings(_draft);
    setState(() => _dirty = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Disposition sauvegardee ✓'),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  // ── Pop avec confirmation si dirty ─────────────────────────────────────────
  Future<bool> _onWillPop() async {
    if (!_dirty) return true;
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Modifications non sauvegardees'),
        content: const Text('Voulez-vous sauvegarder avant de quitter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ignorer'),
          ),
          FilledButton(
            onPressed: () async {
              await _save();
              if (mounted) Navigator.pop(context, true);
            },
            child: const Text('Sauvegarder'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6FA),
        appBar: AppBar(
          backgroundColor: colors.surface,
          elevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Disposition du PDF',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
              if (_dirty)
                Text('Modifications en cours…',
                    style: TextStyle(
                        fontSize: 11, color: colors.primary, fontWeight: FontWeight.w500)),
            ],
          ),
          actions: [
            if (_dirty)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save_rounded, size: 18),
                  label: const Text('Sauvegarder'),
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
          ],
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorSize: TabBarIndicatorSize.label,
            tabs: const [
              Tab(icon: Icon(Icons.crop_free_rounded, size: 18), text: 'Marges'),
              Tab(icon: Icon(Icons.title_rounded, size: 18), text: 'Contenu'),
              Tab(icon: Icon(Icons.table_chart_outlined, size: 18), text: 'Tableau'),
              Tab(icon: Icon(Icons.text_fields_rounded, size: 18), text: 'Typographie'),
            ],
          ),
        ),
        body: Row(
          children: [
            // ── Panneau de configuration ─────────────────────────────
            Expanded(
              flex: 5,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _MarginsTab(draft: _draft, onChanged: _markDirty),
                  _ContentTab(draft: _draft, onChanged: _markDirty),
                  _TableTab(draft: _draft, onChanged: _markDirty),
                  _TypographyTab(draft: _draft, onChanged: _markDirty),
                ],
              ),
            ),

            // ── Separateur ───────────────────────────────────────────
            VerticalDivider(width: 1, color: colors.outlineVariant),

            // ── Previsualisation ─────────────────────────────────────
            Expanded(
              flex: 4,
              child: _PdfPreview(settings: _draft),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Onglet 1 – Marges
// ─────────────────────────────────────────────────────────────────────────────

class _MarginsTab extends StatefulWidget {
  final ProformaSettingsModel draft;
  final VoidCallback onChanged;
  const _MarginsTab({required this.draft, required this.onChanged});

  @override
  State<_MarginsTab> createState() => _MarginsTabState();
}

class _MarginsTabState extends State<_MarginsTab> {
  late final TextEditingController _topCtrl;
  late final TextEditingController _bottomCtrl;
  late final TextEditingController _leftCtrl;
  late final TextEditingController _rightCtrl;

  @override
  void initState() {
    super.initState();
    final s = widget.draft;
    _topCtrl = TextEditingController(text: s.marginTop.toString());
    _bottomCtrl = TextEditingController(text: s.marginBottom.toString());
    _leftCtrl = TextEditingController(text: s.marginLeft.toString());
    _rightCtrl = TextEditingController(text: s.marginRight.toString());
  }

  @override
  void dispose() {
    _topCtrl.dispose();
    _bottomCtrl.dispose();
    _leftCtrl.dispose();
    _rightCtrl.dispose();
    super.dispose();
  }

  void _parse() {
    widget.draft.marginTop = double.tryParse(_topCtrl.text) ?? widget.draft.marginTop;
    widget.draft.marginBottom = double.tryParse(_bottomCtrl.text) ?? widget.draft.marginBottom;
    widget.draft.marginLeft = double.tryParse(_leftCtrl.text) ?? widget.draft.marginLeft;
    widget.draft.marginRight = double.tryParse(_rightCtrl.text) ?? widget.draft.marginRight;
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return _ScrollableSection(
      children: [
        _SectionCard(
          title: 'Marges de la page (mm)',
          icon: Icons.crop_free_rounded,
          children: [
            // Visualisation schematique
            _MarginDiagram(draft: widget.draft),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _MmField(
                    label: 'Haut',
                    controller: _topCtrl,
                    onChanged: (_) => _parse(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MmField(
                    label: 'Bas',
                    controller: _bottomCtrl,
                    onChanged: (_) => _parse(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MmField(
                    label: 'Gauche',
                    controller: _leftCtrl,
                    onChanged: (_) => _parse(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MmField(
                    label: 'Droite',
                    controller: _rightCtrl,
                    onChanged: (_) => _parse(),
                  ),
                ),
              ],
            ),
          ],
        ),
        _SectionCard(
          title: 'Largeur des bordures',
          icon: Icons.border_all_rounded,
          children: [
            _LabeledSlider(
              label: 'epaisseur (pt)',
              value: widget.draft.borderWidth,
              min: 0.2,
              max: 2.0,
              divisions: 18,
              format: (v) => '${v.toStringAsFixed(1)} pt',
              onChanged: (v) {
                setState(() => widget.draft.borderWidth = v);
                widget.onChanged();
              },
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Onglet 2 – Contenu
// ─────────────────────────────────────────────────────────────────────────────

class _ContentTab extends StatefulWidget {
  final ProformaSettingsModel draft;
  final VoidCallback onChanged;
  const _ContentTab({required this.draft, required this.onChanged});

  @override
  State<_ContentTab> createState() => _ContentTabState();
}

class _ContentTabState extends State<_ContentTab> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _mention1Ctrl;
  late final TextEditingController _mention2Ctrl;
  late final TextEditingController _vendeurLabelCtrl;
  late final TextEditingController _clientLabelCtrl;

  @override
  void initState() {
    super.initState();
    final s = widget.draft;
    _titleCtrl = TextEditingController(text: s.documentTitle);
    _mention1Ctrl = TextEditingController(text: s.mentionLegale1);
    _mention2Ctrl = TextEditingController(text: s.mentionLegale2);
    _vendeurLabelCtrl = TextEditingController(text: s.signatureVendeurLabel);
    _clientLabelCtrl = TextEditingController(text: s.signatureClientLabel);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _mention1Ctrl.dispose();
    _mention2Ctrl.dispose();
    _vendeurLabelCtrl.dispose();
    _clientLabelCtrl.dispose();
    super.dispose();
  }

  void _sync() {
    widget.draft.documentTitle = _titleCtrl.text;
    widget.draft.mentionLegale1 = _mention1Ctrl.text;
    widget.draft.mentionLegale2 = _mention2Ctrl.text;
    widget.draft.signatureVendeurLabel = _vendeurLabelCtrl.text;
    widget.draft.signatureClientLabel = _clientLabelCtrl.text;
    widget.onChanged();
  }

  void _toggle(bool Function() getter, void Function(bool) setter) {
    setState(() => setter(!getter()));
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.draft;
    return _ScrollableSection(
      children: [
        // ── En-tête ───────────────────────────────────────────────────
        _SectionCard(
          title: 'En-tête du document',
          icon: Icons.description_outlined,
          children: [
            _LabeledTextField(
              label: 'Titre du document',
              controller: _titleCtrl,
              onChanged: (_) => _sync(),
              hint: 'FACTURE PROFORMA',
            ),
            const SizedBox(height: 16),
            const Text('Infos entreprise affichees',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            _ToggleTile(
              label: 'Sous-titre / activite',
              value: s.showCompanySubtitle,
              onChanged: (v) =>
                  _toggle(() => s.showCompanySubtitle, (b) => s.showCompanySubtitle = b),
            ),
            _ToggleTile(
              label: 'Adresse',
              value: s.showCompanyAddress,
              onChanged: (v) =>
                  _toggle(() => s.showCompanyAddress, (b) => s.showCompanyAddress = b),
            ),
            _ToggleTile(
              label: 'Telephone',
              value: s.showCompanyPhone,
              onChanged: (v) => _toggle(() => s.showCompanyPhone, (b) => s.showCompanyPhone = b),
            ),
            _ToggleTile(
              label: 'Numero RC',
              value: s.showCompanyRC,
              onChanged: (v) => _toggle(() => s.showCompanyRC, (b) => s.showCompanyRC = b),
            ),
          ],
        ),

        // ── Mentions legales ──────────────────────────────────────────
        _SectionCard(
          title: 'Mentions legales',
          icon: Icons.gavel_rounded,
          children: [
            _LabeledTextField(
              label: 'Mention 1',
              controller: _mention1Ctrl,
              onChanged: (_) => _sync(),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            _LabeledTextField(
              label: 'Mention 2',
              controller: _mention2Ctrl,
              onChanged: (_) => _sync(),
              maxLines: 2,
            ),
          ],
        ),

        // ── Signatures ────────────────────────────────────────────────
        _SectionCard(
          title: 'Signatures',
          icon: Icons.draw_outlined,
          children: [
            _ToggleTile(
              label: 'Afficher signature vendeur',
              value: s.showSignatureVendeur,
              onChanged: (v) =>
                  _toggle(() => s.showSignatureVendeur, (b) => s.showSignatureVendeur = b),
            ),
            if (s.showSignatureVendeur) ...[
              const SizedBox(height: 8),
              _LabeledTextField(
                label: 'Libelle vendeur',
                controller: _vendeurLabelCtrl,
                onChanged: (_) => _sync(),
              ),
            ],
            const SizedBox(height: 8),
            _ToggleTile(
              label: 'Afficher signature client',
              value: s.showSignatureClient,
              onChanged: (v) =>
                  _toggle(() => s.showSignatureClient, (b) => s.showSignatureClient = b),
            ),
            if (s.showSignatureClient) ...[
              const SizedBox(height: 8),
              _LabeledTextField(
                label: 'Libelle client',
                controller: _clientLabelCtrl,
                onChanged: (_) => _sync(),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Onglet 3 – Tableau
// ─────────────────────────────────────────────────────────────────────────────

class _TableTab extends StatelessWidget {
  final ProformaSettingsModel draft;
  final VoidCallback onChanged;
  const _TableTab({required this.draft, required this.onChanged});

  void _toggle(BuildContext context, bool Function() g, void Function(bool) s) {
    s(!g());
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return _ScrollableSection(
      children: [
        _SectionCard(
          title: 'Colonnes visibles',
          icon: Icons.view_column_outlined,
          children: [
            _ToggleTile(
              label: 'Quantite',
              subtitle: 'Colonne QTE',
              value: draft.showQuantity,
              onChanged: (_) =>
                  _toggle(context, () => draft.showQuantity, (b) => draft.showQuantity = b),
            ),
            _ToggleTile(
              label: 'Reference',
              subtitle: 'Colonne Ref.',
              value: draft.showReference,
              onChanged: (_) =>
                  _toggle(context, () => draft.showReference, (b) => draft.showReference = b),
            ),
            _ToggleTile(
              label: 'Prix unitaire',
              subtitle: 'Colonne P.U.',
              value: draft.showUnitPrice,
              onChanged: (_) =>
                  _toggle(context, () => draft.showUnitPrice, (b) => draft.showUnitPrice = b),
            ),
            _ToggleTile(
              label: 'Prix total',
              subtitle: 'Colonne P. TOTAL',
              value: draft.showTotal,
              onChanged: (_) => _toggle(context, () => draft.showTotal, (b) => draft.showTotal = b),
            ),
          ],
        ),
        _SectionCard(
          title: 'Bordures du tableau',
          icon: Icons.border_all_rounded,
          children: [
            _ToggleTile(
              label: 'Bordures exterieures',
              value: draft.showBorders,
              onChanged: (_) =>
                  _toggle(context, () => draft.showBorders, (b) => draft.showBorders = b),
            ),
            _ToggleTile(
              label: 'Lignes horizontales',
              value: draft.showHorizontalLines,
              onChanged: (_) => _toggle(
                  context, () => draft.showHorizontalLines, (b) => draft.showHorizontalLines = b),
            ),
            _ToggleTile(
              label: 'Lignes verticales',
              value: draft.showVerticalLines,
              onChanged: (_) => _toggle(
                  context, () => draft.showVerticalLines, (b) => draft.showVerticalLines = b),
            ),
          ],
        ),
        // Aperçu schematique du tableau
        _SectionCard(
          title: 'Aperçu des colonnes',
          icon: Icons.preview_rounded,
          children: [_TableColumnPreview(settings: draft)],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Onglet 4 – Typographie
// ─────────────────────────────────────────────────────────────────────────────

class _TypographyTab extends StatefulWidget {
  final ProformaSettingsModel draft;
  final VoidCallback onChanged;
  const _TypographyTab({required this.draft, required this.onChanged});

  @override
  State<_TypographyTab> createState() => _TypographyTabState();
}

class _TypographyTabState extends State<_TypographyTab> {
  @override
  Widget build(BuildContext context) {
    final s = widget.draft;

    return _ScrollableSection(
      children: [
        _SectionCard(
          title: 'Tailles de police',
          icon: Icons.text_fields_rounded,
          children: [
            _LabeledSlider(
              label: 'Titre principal (nom entreprise)',
              value: s.fontSizeTitle,
              min: 8,
              max: 20,
              divisions: 12,
              format: (v) => '${v.round()} pt',
              onChanged: (v) {
                setState(() => s.fontSizeTitle = v);
                widget.onChanged();
              },
              preview: Text(
                'ACME SARL',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: s.fontSizeTitle),
              ),
            ),
            const SizedBox(height: 16),
            _LabeledSlider(
              label: 'Corps du document',
              value: s.fontSizeBody,
              min: 6,
              max: 14,
              divisions: 8,
              format: (v) => '${v.round()} pt',
              onChanged: (v) {
                setState(() => s.fontSizeBody = v);
                widget.onChanged();
              },
              preview: Text(
                'Designation de l\'article',
                style: TextStyle(fontSize: s.fontSizeBody),
              ),
            ),
            const SizedBox(height: 16),
            _LabeledSlider(
              label: 'Petite taille (mentions, dates)',
              value: s.fontSizeSmall,
              min: 5,
              max: 11,
              divisions: 6,
              format: (v) => '${v.round()} pt',
              onChanged: (v) {
                setState(() => s.fontSizeSmall = v);
                widget.onChanged();
              },
              preview: Text(
                'Situe à Yaounde, Cameroun',
                style: TextStyle(fontSize: s.fontSizeSmall),
              ),
            ),
          ],
        ),
        _SectionCard(
          title: 'Aperçu des proportions',
          icon: Icons.format_size_rounded,
          children: [_TypoPreview(settings: s)],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Previsualisation A4
// ─────────────────────────────────────────────────────────────────────────────

class _PdfPreview extends StatelessWidget {
  final ProformaSettingsModel settings;
  const _PdfPreview({required this.settings});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8EAF0),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.visibility_outlined, size: 15, color: Colors.black45),
                const SizedBox(width: 6),
                Text('Previsualisation',
                    style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade600)),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Rapport A4 = 210 / 297
                  const ratio = 210.0 / 297.0;
                  final maxH = constraints.maxHeight - 24;
                  final maxW = constraints.maxWidth - 24;
                  double w = maxW;
                  double h = w / ratio;
                  if (h > maxH) {
                    h = maxH;
                    w = h * ratio;
                  }
                  return Container(
                    width: w,
                    height: h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: Colors.black26, blurRadius: 12, offset: const Offset(0, 4))
                      ],
                    ),
                    child: _A4Content(settings: settings, width: w, height: h),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Contenu A4 schematique
// ─────────────────────────────────────────────────────────────────────────────

class _A4Content extends StatelessWidget {
  final ProformaSettingsModel settings;
  final double width;
  final double height;
  const _A4Content({required this.settings, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    // Conversion mm → pixels dans l'espace de rendu
    final scale = width / 210.0;
    final pTop = settings.marginTop * scale;
    final pBottom = settings.marginBottom * scale;
    final pLeft = settings.marginLeft * scale;
    final pRight = settings.marginRight * scale;

    const s = TextStyle(fontSize: 6, color: Colors.black54);

    return Padding(
      padding: EdgeInsets.fromLTRB(pLeft, pTop, pRight, pBottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── En-tête ───────────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fakeText(width: 80, height: 10, color: Colors.blueGrey.shade800),
                    if (settings.showCompanySubtitle) ...[
                      const SizedBox(height: 3),
                      _fakeText(width: 60, height: 5, color: Colors.blueGrey.shade200),
                    ],
                    if (settings.showCompanyAddress) ...[
                      const SizedBox(height: 2),
                      _fakeText(width: 55, height: 5, color: Colors.blueGrey.shade200),
                    ],
                    if (settings.showCompanyPhone || settings.showCompanyRC) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (settings.showCompanyPhone)
                            _fakeText(width: 30, height: 5, color: Colors.blueGrey.shade400),
                          if (settings.showCompanyPhone && settings.showCompanyRC)
                            const SizedBox(width: 4),
                          if (settings.showCompanyRC)
                            _fakeText(width: 20, height: 5, color: Colors.blueGrey.shade400),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.blueGrey.shade800,
                    width: 0.8,
                  ),
                ),
                child: Text(
                  settings.documentTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: (settings.fontSizeTitle * scale * 0.7).clamp(6, 13),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6 * scale),

          // ── Client ────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade400, width: 0.5)),
            child: Row(
              children: [
                Text('Doit : ', style: s.copyWith(fontWeight: FontWeight.bold)),
                _fakeText(width: 50, height: 5, color: Colors.blueGrey.shade600),
                const SizedBox(width: 8),
                _fakeText(width: 30, height: 5, color: Colors.blueGrey.shade300),
              ],
            ),
          ),
          SizedBox(height: 6 * scale),

          // ── Tableau ───────────────────────────────────────────────
          Expanded(
            child: _TablePreviewWidget(settings: settings, scale: scale),
          ),

          SizedBox(height: 4 * scale),

          // ── Total ─────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                width: 80,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.blueGrey.shade800,
                    width: settings.borderWidth.clamp(0.3, 1.5),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('TOTAL', style: s.copyWith(fontWeight: FontWeight.bold)),
                    Text('XXX XXX F',
                        style:
                            s.copyWith(color: Colors.blue.shade800, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 4 * scale),
          _fakeText(width: double.infinity, height: 5, color: Colors.grey.shade300),

          const Spacer(),

          // ── Pied de page ──────────────────────────────────────────
          if (settings.mentionLegale1.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: _fakeText(width: double.infinity, height: 4, color: Colors.grey.shade300),
            ),
          if (settings.mentionLegale2.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: _fakeText(width: double.infinity, height: 4, color: Colors.grey.shade300),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (settings.showSignatureVendeur)
                Text(settings.signatureVendeurLabel,
                    style: s.copyWith(fontWeight: FontWeight.bold)),
              if (settings.showSignatureClient)
                Text(settings.signatureClientLabel, style: s.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fakeText({required double width, required double height, required Color color}) {
    return Container(
      width: width == double.infinity ? null : width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Mini tableau schematique dans la previsualisation
// ─────────────────────────────────────────────────────────────────────────────

class _TablePreviewWidget extends StatelessWidget {
  final ProformaSettingsModel settings;
  final double scale;
  const _TablePreviewWidget({required this.settings, required this.scale});

  @override
  Widget build(BuildContext context) {
    final cols = <String>[];
    if (settings.showQuantity) cols.add('QTE');
    if (settings.showReference) cols.add('Ref.');
    cols.add('DeSIGNATION');
    if (settings.showUnitPrice) cols.add('P.U.');
    if (settings.showTotal) cols.add('P.TOTAL');

    final bw = settings.showBorders ? settings.borderWidth.clamp(0.3, 1.5) : 0.0;
    final ibw = settings.showHorizontalLines ? settings.borderWidth.clamp(0.3, 1.5) : 0.0;
    final vbw = settings.showVerticalLines ? settings.borderWidth.clamp(0.3, 1.5) : 0.0;

    return Table(
      border: TableBorder(
        top: BorderSide(width: bw, color: Colors.blueGrey.shade800),
        bottom: BorderSide(width: bw, color: Colors.blueGrey.shade800),
        left: BorderSide(width: bw, color: Colors.blueGrey.shade800),
        right: BorderSide(width: bw, color: Colors.blueGrey.shade800),
        horizontalInside: BorderSide(width: ibw, color: Colors.blueGrey.shade300),
        verticalInside: BorderSide(width: vbw, color: Colors.blueGrey.shade300),
      ),
      children: [
        // En-tête
        TableRow(
          decoration: BoxDecoration(color: Colors.grey.shade200),
          children: cols
              .map((c) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
                    child: Text(c,
                        style: const TextStyle(fontSize: 5.5, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center),
                  ))
              .toList(),
        ),
        // Lignes fictives
        ...List.generate(
            5,
            (_) => TableRow(
                  children: List.generate(
                      cols.length,
                      (i) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
                            child: Container(
                              height: 5,
                              color: Colors.grey.shade300,
                            ),
                          )),
                )),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Aperçu colonnes (onglet tableau)
// ─────────────────────────────────────────────────────────────────────────────

class _TableColumnPreview extends StatelessWidget {
  final ProformaSettingsModel settings;
  const _TableColumnPreview({required this.settings});

  @override
  Widget build(BuildContext context) {
    final cols = <_ColDef>[];
    if (settings.showQuantity) cols.add(_ColDef('QTE', 1.2));
    if (settings.showReference) cols.add(_ColDef('Ref.', 1.8));
    cols.add(_ColDef('DeSIGNATION', 5.0));
    if (settings.showUnitPrice) cols.add(_ColDef('P.U.', 2.0));
    if (settings.showTotal) cols.add(_ColDef('P. TOTAL', 2.2));

    final total = cols.fold<double>(0, (s, c) => s + c.flex);

    return Column(
      children: [
        Row(
          children: cols
              .map((c) => Expanded(
                    flex: (c.flex * 10).round(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        border: Border.all(color: Colors.blue.shade200, width: 0.5),
                      ),
                      child: Column(
                        children: [
                          Text(c.label,
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                          Text('${((c.flex / total) * 100).round()}%',
                              style: TextStyle(fontSize: 9, color: Colors.blue.shade600)),
                        ],
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
        Text('${cols.length} colonne${cols.length > 1 ? 's' : ''} visibles',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
  }
}

class _ColDef {
  final String label;
  final double flex;
  _ColDef(this.label, this.flex);
}

// ─────────────────────────────────────────────────────────────────────────────
//  Aperçu typographie
// ─────────────────────────────────────────────────────────────────────────────

class _TypoPreview extends StatelessWidget {
  final ProformaSettingsModel settings;
  const _TypoPreview({required this.settings});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ENTREPRISE ACME SARL',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: settings.fontSizeTitle),
          ),
          const SizedBox(height: 6),
          Text(
            'Designation du produit ou du service',
            style: TextStyle(fontSize: settings.fontSizeBody),
          ),
          const SizedBox(height: 4),
          Text(
            'Situe à Yaounde • Tel: 690 000 000',
            style: TextStyle(fontSize: settings.fontSizeSmall, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Schema de marges
// ─────────────────────────────────────────────────────────────────────────────

class _MarginDiagram extends StatelessWidget {
  final ProformaSettingsModel draft;
  const _MarginDiagram({required this.draft});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: const Color(0xFFE8EAF0),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: LayoutBuilder(
          builder: (ctx, cst) {
            const ratio = 210.0 / 297.0;
            final w = cst.maxWidth * 0.6;
            final h = w / ratio;
            final scale = w / 210.0;

            return Stack(
              alignment: Alignment.center,
              children: [
                // Ombre page
                Container(
                  width: w + 4,
                  height: h + 4,
                  color: Colors.black12,
                ),
                // Page blanche
                Container(
                  width: w,
                  height: h,
                  color: Colors.white,
                ),
                // Zone de contenu
                Positioned(
                  left: (cst.maxWidth - w) / 2 + draft.marginLeft * scale,
                  top: (cst.maxHeight - h) / 2 + draft.marginTop * scale,
                  child: Container(
                    width: w - (draft.marginLeft + draft.marginRight) * scale,
                    height: h - (draft.marginTop + draft.marginBottom) * scale,
                    color: Colors.blue.shade50,
                    child: Center(
                      child: Text(
                        'Contenu',
                        style: TextStyle(fontSize: 9, color: Colors.blue.shade700),
                      ),
                    ),
                  ),
                ),
                // Labels marges
                Positioned(
                  top: (cst.maxHeight - h) / 2 + draft.marginTop * scale / 2 - 6,
                  child: Text('${draft.marginTop.round()} mm',
                      style: const TextStyle(fontSize: 8, color: Colors.blueGrey)),
                ),
                Positioned(
                  bottom: (cst.maxHeight - h) / 2 + draft.marginBottom * scale / 2 - 6,
                  child: Text('${draft.marginBottom.round()} mm',
                      style: const TextStyle(fontSize: 8, color: Colors.blueGrey)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Widgets reutilisables
// ─────────────────────────────────────────────────────────────────────────────

class _ScrollableSection extends StatelessWidget {
  final List<Widget> children;
  const _ScrollableSection({required this.children});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: children,
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Theme.of(context).colorScheme.surface,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleTile(
      {required this.label, this.subtitle, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      value: value,
      onChanged: onChanged,
      title: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle!, style: const TextStyle(fontSize: 11)) : null,
      dense: true,
      contentPadding: EdgeInsets.zero,
    );
  }
}

class _LabeledSlider extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String Function(double) format;
  final ValueChanged<double> onChanged;
  final Widget? preview;

  const _LabeledSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.format,
    required this.onChanged,
    this.preview,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(format(value),
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onPrimaryContainer)),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
        if (preview != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border.all(color: Colors.grey.shade200),
              borderRadius: BorderRadius.circular(6),
            ),
            child: preview,
          ),
      ],
    );
  }
}

class _LabeledTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? hint;
  final int maxLines;
  const _LabeledTextField({
    required this.label,
    required this.controller,
    required this.onChanged,
    this.hint,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }
}

class _MmField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _MmField({required this.label, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        suffixText: 'mm',
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }
}
