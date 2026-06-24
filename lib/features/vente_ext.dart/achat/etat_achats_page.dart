import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/commande.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/common/repositories/vente_ext_providers.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

String _fmtM(double v) => '${NumberFormat('#,##0', 'fr_FR').format(v)} F';
String _fmtD(DateTime d) => DateFormat('d/M/yyyy').format(d);

// ─────────────────────────────────────────────────────────────────
// PAGE
// ─────────────────────────────────────────────────────────────────

class EtatAchatsPage extends StatefulWidget {
  const EtatAchatsPage({super.key});

  @override
  State<EtatAchatsPage> createState() => _EtatAchatsPageState();
}

class _EtatAchatsPageState extends State<EtatAchatsPage> {
  DateTime _debut = DateTime(2026, 2, 24);
  DateTime _fin = DateTime(2026, 3, 26);
  int? _selectedFournisseurId; // null = tous

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CommandeProvider>().loadCommandes();
      context.read<FournisseurProvider>().loadFournisseurs();
      context.read<ClientProvider2>().loadClients();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Column(
        children: [
          _buildTopBar(context),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: slateBorder),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 2)),
                  ],
                ),
                child: Column(
                  children: [
                    _buildToolbar(context),
                    _buildTableHeader(),
                    Expanded(child: _buildTable()),
                    _buildTotals(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      color: AppColors.backgroundColor,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Etat Des Achats Chez Les Fournisseurs',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: slateTitle)),
              const SizedBox(height: 2),
              Text('Vente en Gros & Detail des materiaux de construction',
                  style: TextStyle(fontSize: 12, color: slateTextSecondary)),
            ],
          ),
          const Spacer(),
          // Selecteur de periode
          GestureDetector(
            onTap: () => _pickPeriod(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: slateBorder),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_outlined, size: 15, color: slateTextSecondary),
                  const SizedBox(width: 6),
                  Text('${_fmtD(_debut)} - ${_fmtD(_fin)}',
                      style: TextStyle(fontSize: 13, color: slateTextBody)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Bouton refresh
          IconButton(
            onPressed: () => context.read<CommandeProvider>().loadCommandes(),
            icon: Icon(Icons.refresh, color: slateTextSecondary),
            tooltip: 'Actualiser',
          ),
          const SizedBox(width: 4),
          _PrimaryBtn(
            label: '+ Commande',
            onTap: () => _openNewCommande(context),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          // Export PDF
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 15, color: errorColor),
            label: const Text('Export PDF',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: errorColor)),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: errorColor.withOpacity(0.4)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
          const SizedBox(width: 12),
          // Filtre fournisseur
          Consumer<FournisseurProvider>(
            builder: (context, p, _) => Container(
              decoration: BoxDecoration(
                border: Border.all(color: slateBorder),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int?>(
                  value: _selectedFournisseurId,
                  hint: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('Tous les fournisseurs',
                        style: TextStyle(fontSize: 13, color: slateTextBody)),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  borderRadius: BorderRadius.circular(8),
                  items: [
                    DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Tous les fournisseurs',
                          style: TextStyle(fontSize: 13, color: slateTitle)),
                    ),
                    ...p.fournisseurs.map((f) => DropdownMenuItem<int?>(
                          value: f.id,
                          child: Text(f.nom, style: TextStyle(fontSize: 13, color: slateTitle)),
                        )),
                  ],
                  onChanged: (v) => setState(() => _selectedFournisseurId = v),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: slateBackground,
        border: Border(top: BorderSide(color: slateBorder), bottom: BorderSide(color: slateBorder)),
      ),
      child: Row(
        children: [
          _TH('Date', 2),
          _TH('Client', 2),
          _TH('Designation', 4),
          _TH('P.U', 2),
          _TH('Qte', 1),
          _TH('Montant', 2),
          _TH('Trapt', 2),
          _TH('Fournisseur', 3),
          _TH('Bord_liv', 2),
          _TH('Vendeur', 2),
          _TH('Act', 1),
        ],
      ),
    );
  }

  Widget _buildTable() {
    return Consumer3<CommandeProvider, ClientProvider2, FournisseurProvider>(
      builder: (context, commandes, clients, fournisseurs, _) {
        final nomClient = {for (var c in clients.clients) c.id: c.nom};
        final nomFrs = {for (var f in fournisseurs.fournisseurs) f.id: f.nom};

        var liste = commandes.commandes;

        if (liste.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Text('Aucune commande sur cette periode',
                  style: TextStyle(color: slateTextSecondary)),
            ),
          );
        }

        return ListView.builder(
          itemCount: liste.length,
          itemBuilder: (ctx, i) {
            final c = liste[i];
            final montant = c.prixClient * c.quantite;
            return _CommandeRow(
              commande: c,
              clientNom: nomClient[c.clientId] ?? '—',
              frsNom: nomFrs[c.fournisseurId] ?? '—',
              montant: montant,
              onEdit: () => _openEditCommande(context, c),
              onDelete: () => _confirmDelete(context, c),
            );
          },
        );
      },
    );
  }

  Widget _buildTotals() {
    return Consumer<CommandeProvider>(
      builder: (context, commandes, _) {
        var liste = commandes.commandes.where((c) {
          final inPeriod = !c.date.isBefore(_debut) && !c.date.isAfter(_fin);
          final inFrs = _selectedFournisseurId == null || c.fournisseurId == _selectedFournisseurId;
          return inPeriod && inFrs;
        }).toList();

        double totalMontant = 0;
        double totalTransport = 0;
        for (final c in liste) {
          totalMontant += c.prixClient * c.quantite;
          totalTransport += c.transport;
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: slateBackground,
            border: Border(top: BorderSide(color: slateBorder)),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(14),
              bottomRight: Radius.circular(14),
            ),
          ),
          child: Row(
            children: [
              const Spacer(flex: 11),
              Text('Total:',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: slateTitle)),
              const SizedBox(width: 12),
              Expanded(
                  flex: 2,
                  child: Text(_fmtM(totalMontant),
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: slateTitle))),
              Expanded(
                  flex: 2,
                  child: Text(_fmtM(totalTransport),
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: slateTitle))),
              const Spacer(flex: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickPeriod(BuildContext context) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: DateTimeRange(start: _debut, end: _fin),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(colorScheme: ColorScheme.light(primary: primaryColor)),
        child: child!,
      ),
    );
    if (range != null) {
      setState(() {
        _debut = range.start;
        _fin = range.end;
      });
    }
  }

  void _openNewCommande(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: context.read<CommandeProvider>()),
          ChangeNotifierProvider.value(value: context.read<FournisseurProvider>()),
          ChangeNotifierProvider.value(value: context.read<ClientProvider2>()),
        ],
        child: const _DialogNouvelleCommande(),
      ),
    );
  }

  void _openEditCommande(BuildContext context, Commande commande) {
    showDialog(
      context: context,
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: context.read<CommandeProvider>()),
          ChangeNotifierProvider.value(value: context.read<FournisseurProvider>()),
          ChangeNotifierProvider.value(value: context.read<ClientProvider2>()),
        ],
        child: _DialogEditCommande(commande: commande),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Commande commande) {
    showDialog(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<CommandeProvider>(),
        child: _DialogConfirm(
          title: 'Supprimer cette commande ?',
          message: 'La commande ${commande.reference} et ses transactions seront supprimees.',
          labelConfirm: 'Supprimer',
          onConfirm: () async {
            final p = context.read<CommandeProvider>();
            final ok = await p.deleteCommande(commande.id);
            if (ok && context.mounted) {
              Navigator.pop(context);
              _snack(context, 'Commande supprimee');
            }
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// ROW COMMANDE
// ─────────────────────────────────────────────────────────────────

class _CommandeRow extends StatelessWidget {
  final Commande commande;
  final String clientNom;
  final String frsNom;
  final double montant;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CommandeRow({
    required this.commande,
    required this.clientNom,
    required this.frsNom,
    required this.montant,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: slateBorderLight)),
      ),
      child: Row(
        children: [
          Expanded(flex: 2, child: _cell(_fmtD(commande.date))),
          Expanded(flex: 2, child: _cell(clientNom)),
          Expanded(flex: 4, child: _cell(commande.designation, bold: true)),
          Expanded(
              flex: 2,
              child: _cell('${NumberFormat('#,##0', 'fr_FR').format(commande.prixClient)} F')),
          Expanded(
              flex: 1,
              child: _cell(commande.quantite % 1 == 0
                  ? commande.quantite.toInt().toString()
                  : commande.quantite.toString())),
          Expanded(flex: 2, child: _cell(_fmtM(montant))),
          Expanded(flex: 2, child: _cell(commande.transport > 0 ? _fmtM(commande.transport) : '—')),
          Expanded(flex: 3, child: _cell(frsNom)),
          Expanded(flex: 2, child: _cell(commande.bonLivraison ?? '—')),
          Expanded(flex: 2, child: _cell(commande.vendeur ?? '—')),
          Expanded(
            flex: 1,
            child: Row(
              children: [
                GestureDetector(
                  onTap: onEdit,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.edit_outlined, size: 14, color: errorColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _cell(String t, {bool bold = false}) => Text(
      t,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 12,
        color: slateTitle,
        fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
      ),
    );

Widget _TH(String label, int flex) => Expanded(
      flex: flex,
      child: Text(label,
          style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: slateTextSecondary,
              letterSpacing: 0.3)),
    );

// ─────────────────────────────────────────────────────────────────
// DIALOG NOUVELLE COMMANDE
// ─────────────────────────────────────────────────────────────────

class _DialogNouvelleCommande extends StatefulWidget {
  const _DialogNouvelleCommande();

  @override
  State<_DialogNouvelleCommande> createState() => _DialogNouvelleCommandeState();
}

class _DialogNouvelleCommandeState extends State<_DialogNouvelleCommande> {
  final _formKey = GlobalKey<FormState>();
  final _designation = TextEditingController();
  final _qte = TextEditingController();
  final _prixClient = TextEditingController();
  final _prixFrs = TextEditingController();
  final _transport = TextEditingController();
  final _bon = TextEditingController();
  int? _clientId;
  int? _fournisseurId;

  double get _montantClient =>
      (double.tryParse(_prixClient.text) ?? 0) * (double.tryParse(_qte.text) ?? 0);
  double get _montantFrs =>
      (double.tryParse(_prixFrs.text) ?? 0) * (double.tryParse(_qte.text) ?? 0);

  @override
  void initState() {
    super.initState();
    for (final c in [_prixClient, _prixFrs, _qte, _transport]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [
      _designation,
      _qte,
      _prixClient,
      _prixFrs,
      _transport,
      _bon,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _BaseDialog(
      title: 'Nouvelle Commande',
      width: 600,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Field(
                label: 'Designation *',
                ctrl: _designation,
                hint: 'Ex: Ciment Colle Multiflex',
                validator: (v) => v!.trim().isEmpty ? 'Requis' : null),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: _Field(
                      label: 'Quantite *',
                      ctrl: _qte,
                      hint: '0',
                      type: TextInputType.number,
                      validator: (v) => v!.trim().isEmpty ? 'Requis' : null)),
              const SizedBox(width: 10),
              Expanded(
                  child: _Field(
                      label: 'Prix client *',
                      ctrl: _prixClient,
                      hint: '0',
                      type: TextInputType.number,
                      validator: (v) => v!.trim().isEmpty ? 'Requis' : null)),
              const SizedBox(width: 10),
              Expanded(
                  child: _Field(
                      label: 'Prix fournisseur *',
                      ctrl: _prixFrs,
                      hint: '0',
                      type: TextInputType.number,
                      validator: (v) => v!.trim().isEmpty ? 'Requis' : null)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: _Field(
                      label: 'Transport', ctrl: _transport, hint: '0', type: TextInputType.number)),
              const SizedBox(width: 10),
              Expanded(child: _Field(label: 'Bon livraison', ctrl: _bon, hint: 'BL-00123')),
              const SizedBox(width: 10),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: _DropdownPicker<int>(
                label: 'Client *',
                hint: 'Selectionner un client',
                value: _clientId,
                items: context
                    .watch<ClientProvider2>()
                    .clients
                    .map((c) => DropdownMenuItem(value: c.id, child: Text(c.nom)))
                    .toList(),
                onChanged: (v) => setState(() => _clientId = v),
              )),
              const SizedBox(width: 10),
              Expanded(
                  child: _DropdownPicker<int>(
                label: 'Fournisseur *',
                hint: 'Selectionner un fournisseur',
                value: _fournisseurId,
                items: context
                    .watch<FournisseurProvider>()
                    .fournisseurs
                    .map((f) => DropdownMenuItem(value: f.id, child: Text(f.nom)))
                    .toList(),
                onChanged: (v) => setState(() => _fournisseurId = v),
              )),
            ]),
            if (_montantClient > 0 || _montantFrs > 0) ...[
              const SizedBox(height: 12),
              _RecapBox(montantClient: _montantClient, montantFrs: _montantFrs),
            ],
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _OutlineBtn2(label: 'Annuler', onTap: () => Navigator.pop(context)),
                const SizedBox(width: 10),
                Consumer<CommandeProvider>(
                  builder: (ctx, p, _) => _PrimaryBtn(
                    label: 'Creer',
                    isLoading: p.isLoading,
                    onTap: () => _submit(ctx, p),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(BuildContext context, CommandeProvider p) async {
    if (!_formKey.currentState!.validate()) return;
    if (_clientId == null || _fournisseurId == null) {
      _snack(context, 'Selectionnez client et fournisseur', isError: true);
      return;
    }
    final ok = await p.createCommande(
        designation: _designation.text.trim(),
        quantite: double.parse(_qte.text),
        prixClient: double.parse(_prixClient.text),
        prixFournisseur: double.parse(_prixFrs.text),
        transport: double.tryParse(_transport.text) ?? 0,
        clientId: _clientId!,
        fournisseurId: _fournisseurId!,
        bonLivraison: _bon.text.trim().isEmpty ? null : _bon.text.trim(),
        vendeur: context.read<AuthProvider>().currentUser?.name ?? 'vendor');
    if (ok && context.mounted) {
      Navigator.pop(context);
      _snack(context, 'Commande creee ✓');
    }
  }
}

// ─────────────────────────────────────────────────────────────────
// DIALOG EDIT COMMANDE
// ─────────────────────────────────────────────────────────────────

class _DialogEditCommande extends StatefulWidget {
  final Commande commande;
  const _DialogEditCommande({required this.commande});

  @override
  State<_DialogEditCommande> createState() => _DialogEditCommandeState();
}

class _DialogEditCommandeState extends State<_DialogEditCommande> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _designation;
  late final TextEditingController _qte;
  late final TextEditingController _prixClient;
  late final TextEditingController _prixFrs;
  late final TextEditingController _transport;
  late final TextEditingController _bon;
  late int? _clientId;
  late int? _fournisseurId;

  @override
  void initState() {
    super.initState();
    final c = widget.commande;
    _designation = TextEditingController(text: c.designation);
    _qte = TextEditingController(text: c.quantite.toString());
    _prixClient = TextEditingController(text: c.prixClient.toString());
    _prixFrs = TextEditingController(text: c.prixFournisseur.toString());
    _transport = TextEditingController(text: c.transport.toString());
    _bon = TextEditingController(text: c.bonLivraison ?? '');
    _clientId = c.clientId;
    _fournisseurId = c.fournisseurId;
  }

  @override
  void dispose() {
    for (final c in [_designation, _qte, _prixClient, _prixFrs, _transport, _bon]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _BaseDialog(
      title: 'Modifier la commande ${widget.commande.reference}',
      width: 600,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Field(
                label: 'Designation *',
                ctrl: _designation,
                hint: '',
                validator: (v) => v!.trim().isEmpty ? 'Requis' : null),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: _Field(
                      label: 'Quantite *',
                      ctrl: _qte,
                      hint: '0',
                      type: TextInputType.number,
                      validator: (v) => v!.trim().isEmpty ? 'Requis' : null)),
              const SizedBox(width: 10),
              Expanded(
                  child: _Field(
                      label: 'Prix client *',
                      ctrl: _prixClient,
                      hint: '0',
                      type: TextInputType.number,
                      validator: (v) => v!.trim().isEmpty ? 'Requis' : null)),
              const SizedBox(width: 10),
              Expanded(
                  child: _Field(
                      label: 'Prix fournisseur *',
                      ctrl: _prixFrs,
                      hint: '0',
                      type: TextInputType.number,
                      validator: (v) => v!.trim().isEmpty ? 'Requis' : null)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: _Field(
                      label: 'Transport', ctrl: _transport, hint: '0', type: TextInputType.number)),
              const SizedBox(width: 10),
              Expanded(child: _Field(label: 'Bon livraison', ctrl: _bon, hint: '')),
            ]),
            const SizedBox(height: 20),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => _confirmDelete(context),
                  icon: const Icon(Icons.delete_outline, size: 16, color: errorColor),
                  label: const Text('Supprimer', style: TextStyle(color: errorColor, fontSize: 13)),
                ),
                const Spacer(),
                _OutlineBtn2(label: 'Annuler', onTap: () => Navigator.pop(context)),
                const SizedBox(width: 10),
                Consumer<CommandeProvider>(
                  builder: (ctx, p, _) => _PrimaryBtn(
                    label: 'Enregistrer',
                    isLoading: p.isLoading,
                    onTap: () => _submit(ctx, p),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(BuildContext context, CommandeProvider p) async {
    // 1. Validation du formulaire
    if (!_formKey.currentState!.validate()) return;

    try {
      // 2. Preparation des donnees (on modifie l'objet commande existant)
      final cmd = widget.commande;

      cmd.designation = _designation.text.trim();
      cmd.quantite = double.tryParse(_qte.text) ?? 0;
      cmd.prixClient = double.tryParse(_prixClient.text) ?? 0;
      cmd.prixFournisseur = double.tryParse(_prixFrs.text) ?? 0;
      cmd.transport = double.tryParse(_transport.text) ?? 0;
      cmd.bonLivraison = _bon.text.trim().isEmpty ? null : _bon.text.trim();
      cmd.vendeur = context.read<AuthProvider>().currentUser?.name ?? 'vendor';

      // Note: Si vous avez des selecteurs pour _clientId et _fournisseurId,
      // assurez-vous qu'ils mettent à jour les variables de la classe.
      cmd.clientId = _clientId ?? cmd.clientId;
      cmd.fournisseurId = _fournisseurId ?? cmd.fournisseurId;

      // 3. Appel au Provider pour la mise à jour (Service + Isar)
      final success = await p.updateCommande(cmd);

      if (success && mounted) {
        // 4. Feedback et fermeture
        Navigator.pop(context);
        _snack(context, 'Commande ${cmd.reference} mise à jour avec succes ✓');

        // Optionnel : Rafraîchir les stats des clients/fournisseurs si vous êtes sur leur fiche
        // context.read<ClientProvider2>().refreshSelected();
        // context.read<FournisseurProvider>().refreshSelected();
      }
    } catch (e) {
      _snack(context, 'Erreur lors de la modification : $e', isError: true);
    }
  }

// Helper pour le snackbar (si non defini)
  void _snack(BuildContext context, String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<CommandeProvider>(),
        child: _DialogConfirm(
          title: 'Supprimer cette commande ?',
          message: 'La commande ${widget.commande.reference} sera supprimee definitivement.',
          labelConfirm: 'Supprimer',
          onConfirm: () async {
            final p = context.read<CommandeProvider>();
            final ok = await p.deleteCommande(widget.commande.id);
            if (ok && context.mounted) {
              Navigator.pop(context);
              Navigator.pop(context);
              _snack(context, 'Commande supprimee');
            }
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// WIDGETS COMMUNS
// ─────────────────────────────────────────────────────────────────

class _RecapBox extends StatelessWidget {
  final double montantClient;
  final double montantFrs;
  const _RecapBox({required this.montantClient, required this.montantFrs});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: primary50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: primary100),
      ),
      child: Row(
        children: [
          Expanded(child: _recap('Montant client', _fmtM(montantClient), slateTitle)),
          Container(width: 1, height: 36, color: primary100),
          Expanded(
              child: _recap('Montant fournisseur', _fmtM(montantFrs), slateTitle,
                  padding: const EdgeInsets.only(left: 16))),
          Container(width: 1, height: 36, color: primary100),
          Expanded(
              child: _recap('Marge', _fmtM(montantClient - montantFrs), successColor,
                  padding: const EdgeInsets.only(left: 16))),
        ],
      ),
    );
  }
}

Widget _recap(String label, String value, Color valueColor,
    {EdgeInsets padding = EdgeInsets.zero}) {
  return Padding(
    padding: padding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: slateTextSecondary)),
        Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: valueColor)),
      ],
    ),
  );
}

class _DropdownPicker<T> extends StatelessWidget {
  final String label;
  final String hint;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _DropdownPicker({
    required this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: slateTextBody)),
        const SizedBox(height: 5),
        Container(
          decoration: BoxDecoration(
            color: slateBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: slateBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              hint: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(hint, style: TextStyle(fontSize: 13, color: slateTextSecondary)),
              ),
              isExpanded: true,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              borderRadius: BorderRadius.circular(8),
              items: items,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

class _BaseDialog extends StatelessWidget {
  final String title;
  final Widget child;
  final double width;
  const _BaseDialog({required this.title, required this.child, this.width = 460});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Container(
        width: width,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                child: Text(title,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: slateTitle)),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Icon(Icons.close, size: 20, color: slateTextSecondary),
              ),
            ]),
            const SizedBox(height: 4),
            Divider(color: slateBorder),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final String hint;
  final TextInputType type;
  final String? Function(String?)? validator;
  const _Field(
      {required this.label,
      required this.ctrl,
      required this.hint,
      this.type = TextInputType.text,
      this.validator});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: slateTextBody)),
        const SizedBox(height: 5),
        TextFormField(
          controller: ctrl,
          keyboardType: type,
          validator: validator,
          style: TextStyle(fontSize: 13, color: slateTitle),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontSize: 13, color: slateTextSecondary),
            filled: true,
            fillColor: slateBackground,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: slateBorder)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: slateBorder)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: primaryColor, width: 1.5)),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: errorColor)),
            focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: errorColor, width: 1.5)),
          ),
        ),
      ],
    );
  }
}

class _PrimaryBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isLoading;
  const _PrimaryBtn({required this.label, required this.onTap, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      ),
      child: isLoading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
          : Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
    );
  }
}

class _OutlineBtn2 extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _OutlineBtn2({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: slateTextBody,
        side: BorderSide(color: slateBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      ),
      child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
    );
  }
}

class _DialogConfirm extends StatelessWidget {
  final String title;
  final String message;
  final String labelConfirm;
  final VoidCallback onConfirm;
  const _DialogConfirm(
      {required this.title,
      required this.message,
      required this.labelConfirm,
      required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return _BaseDialog(
      title: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: TextStyle(fontSize: 13, color: slateTextBody, height: 1.5)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _OutlineBtn2(label: 'Annuler', onTap: () => Navigator.pop(context)),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: onConfirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: errorColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                child: Text(labelConfirm,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void _snack(BuildContext context, String msg, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
    backgroundColor: isError ? errorColor : successColor,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    margin: const EdgeInsets.all(16),
    duration: const Duration(seconds: 2),
  ));
}
