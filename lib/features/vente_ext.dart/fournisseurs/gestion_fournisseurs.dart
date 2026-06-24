import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/commande.dart';
import 'package:flutter_application_1/common/models/fournisseur.dart';
import 'package:flutter_application_1/common/models/transaction.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/common/repositories/vente_ext_providers.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/services/isar/vente_ext_services.dart';
import 'package:flutter_application_1/services/pdf/client_pdf.dart';
import 'package:open_filex/open_filex.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

// ─────────────────────────────────────────────────────────────────
// HELPERS
// ─────────────────────────────────────────────────────────────────

String fmtMontant(double v) {
  final f = NumberFormat('#,##0', 'fr_FR');
  return '${f.format(v)} F';
}

String fmtDate(DateTime d) => DateFormat('d/M/yyyy').format(d);

// ─────────────────────────────────────────────────────────────────
// PAGE PRINCIPALE
// ─────────────────────────────────────────────────────────────────

class GestionFournisseursPage extends StatefulWidget {
  const GestionFournisseursPage({super.key});

  @override
  State<GestionFournisseursPage> createState() => _GestionFournisseursPageState();
}

class _GestionFournisseursPageState extends State<GestionFournisseursPage> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    debugPrint('[GestionFournisseursPage] initState → start');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FournisseurProvider>().loadFournisseurs();
      context.read<ClientProvider2>().loadClients();
    });
    debugPrint('[GestionFournisseursPage] initState → end');
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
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
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Row(
                    children: [
                      // ── Sidebar ──
                      _FournisseurSidebar(searchCtrl: _searchCtrl),
                      Container(width: 1, color: slateBorder),
                      // ── Detail ──
                      const Expanded(child: _FournisseurDetailPanel()),
                    ],
                  ),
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
              Text(
                'Gestion des Fournisseurs',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: slateTitle,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Suivi des commandes, paiements et soldes des fournisseurs.',
                style: TextStyle(fontSize: 12, color: slateTextSecondary),
              ),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Consumer<FournisseurProvider>(
              builder: (context, provider, _) => _SearchBar(
                controller: _searchCtrl,
                onChanged: (q) {
                  debugPrint('[GestionFournisseursPage] search → query=$q');
                  provider.search(q);
                },
              ),
            ),
          ),
          const SizedBox(width: 16),
          _BtnPrimary(
            label: '+ Fournisseur',
            onTap: () => _openAddFournisseur(context),
          ),
        ],
      ),
    );
  }

  void _openAddFournisseur(BuildContext context) {
    debugPrint('[GestionFournisseursPage] _openAddFournisseur → open dialog');
    showDialog(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<FournisseurProvider>(),
        child: const _DialogFournisseur(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// SIDEBAR
// ─────────────────────────────────────────────────────────────────

class _FournisseurSidebar extends StatelessWidget {
  final TextEditingController searchCtrl;
  const _FournisseurSidebar({required this.searchCtrl});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
            child: Text(
              'Fournisseur',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: slateTextSecondary,
                letterSpacing: 0.8,
              ),
            ),
          ),
          Expanded(
            child: Consumer<FournisseurProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading && provider.fournisseurs.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: primaryColor,
                    ),
                  );
                }

                final fournisseurs = provider.fournisseurs;

                if (fournisseurs.isEmpty) {
                  return Center(
                    child: Text(
                      'Aucun fournisseur',
                      style: TextStyle(fontSize: 13, color: slateTextSecondary),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: fournisseurs.length,
                  itemBuilder: (ctx, i) {
                    final fournisseur = fournisseurs[i];
                    final selected = provider.selectedFournisseurId == fournisseur.id;
                    return _FournisseurTile(
                      nom: fournisseur.nom,
                      isSelected: selected,
                      onTap: () {
                        debugPrint('[_FournisseurSidebar] select fournisseur id=${fournisseur.id}');
                        provider.selectFournisseur(fournisseur.id);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FournisseurTile extends StatelessWidget {
  final String nom;
  final bool isSelected;
  final VoidCallback onTap;

  const _FournisseurTile({
    required this.nom,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected ? primary100 : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? primary600 : Colors.transparent,
            width: 0.8,
          ),
        ),
        child: Text(
          nom,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? primary600 : slateTitle,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// PANEL DETAIL (onglets)
// ─────────────────────────────────────────────────────────────────

class _FournisseurDetailPanel extends StatefulWidget {
  const _FournisseurDetailPanel();

  @override
  State<_FournisseurDetailPanel> createState() => _FournisseurDetailPanelState();
}

class _FournisseurDetailPanelState extends State<_FournisseurDetailPanel>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  DateTime _debut = DateTime(2026, 2, 24);
  DateTime _fin = DateTime(2026, 3, 26);

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this, initialIndex: 0);
    _tab.addListener(() => setState(() {}));
    debugPrint('[_FournisseurDetailPanel] initState → end');
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FournisseurProvider>(
      builder: (context, provider, _) {
        if (provider.selectedFournisseurId == null) {
          return _buildEmpty();
        }
        return Column(
          children: [
            _buildTabBar(),
            Divider(height: 1, color: slateBorder),
            _buildPeriodBar(context, provider),
            Expanded(
              child: TabBarView(
                controller: _tab,
                children: [
                  _OngletGlobal(provider: provider),
                  _OngletRapport(provider: provider),
                  _OngletPaiement(provider: provider),
                  _OngletTransport(provider: provider),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.store_outlined, size: 52, color: slateInactive),
          const SizedBox(height: 12),
          Text(
            'Selectionnez un fournisseur',
            style: TextStyle(fontSize: 15, color: slateTextSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: TabBar(
        controller: _tab,
        labelColor: primaryColor,
        unselectedLabelColor: slateTextSecondary,
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 14),
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
        tabs: const [
          Tab(text: 'Global'),
          Tab(text: 'Rapport'),
          Tab(text: 'Paiement'),
          Tab(text: 'Transport'),
        ],
      ),
    );
  }

  Widget _buildPeriodBar(BuildContext context, FournisseurProvider provider) {
    final isPaymentTab = _tab.index == 2;
    final isTransportTab = _tab.index == 3;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          Icon(Icons.calendar_today_outlined, size: 15, color: slateTextSecondary),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => _shiftPeriod(-1),
            child: Icon(Icons.chevron_left, size: 18, color: slateTextSecondary),
          ),
          GestureDetector(
            onTap: () => _pickPeriod(context),
            child: Text(
              'Periode: ${fmtDate(_debut)} - ${fmtDate(_fin)}',
              style: TextStyle(fontSize: 12, color: slateTextBody),
            ),
          ),
          GestureDetector(
            onTap: () => _shiftPeriod(1),
            child: Icon(Icons.chevron_right, size: 18, color: slateTextSecondary),
          ),
          const Spacer(),
          BtnExportPdf(
            debut: _debut,
            fin: _fin,
            isTransport: isTransportTab,
          ),
          const SizedBox(width: 10),
          isPaymentTab
              ? _BtnPrimary(
                  label: '+ Nouveau Paiement',
                  onTap: () => _openPaiement(context, provider),
                )
              : isTransportTab
                  ? _BtnPrimary(
                      label: '+ Paiement Transport',
                      onTap: () => _openPaiementTransport(context, provider),
                    )
                  : _BtnPrimary(
                      label: '+ Nouvelle Commande',
                      onTap: () => _openCommande(context, provider),
                    ),
        ],
      ),
    );
  }

  void _shiftPeriod(int direction) {
    setState(() {
      _debut = DateTime(_debut.year, _debut.month + direction, _debut.day);
      _fin = DateTime(_fin.year, _fin.month + direction, _fin.day);
    });
    debugPrint('[_FournisseurDetailPanel] _shiftPeriod → debut=$_debut fin=$_fin');
  }

  Future<void> _pickPeriod(BuildContext context) async {
    debugPrint('[_FournisseurDetailPanel] _pickPeriod → open');
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: DateTimeRange(start: _debut, end: _fin),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(primary: primaryColor),
        ),
        child: child!,
      ),
    );
    if (range != null) {
      setState(() {
        _debut = range.start;
        _fin = range.end;
      });
      debugPrint('[_FournisseurDetailPanel] _pickPeriod → ok debut=$_debut fin=$_fin');
    }
  }

  void _openCommande(BuildContext context, FournisseurProvider provider) {
    debugPrint(
        '[_FournisseurDetailPanel] _openCommande → fournisseurId=${provider.selectedFournisseurId}');
    showDialog(
      context: context,
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider.value(value: context.read<CommandeProvider>()),
        ],
        child: _DialogCommande(fournisseurId: provider.selectedFournisseurId!),
      ),
    );
  }

  void _openPaiementTransport(BuildContext context, FournisseurProvider provider) {
    debugPrint(
        '[_FournisseurDetailPanel] _openPaiement → fournisseurId=${provider.selectedFournisseurId}');
    showDialog(
      context: context,
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider.value(value: context.read<TransactionProvider>()),
        ],
        child: _DialogPaiement(fournisseurId: provider.selectedFournisseurId!, isTransport: true),
      ),
    );
  }

  void _openPaiement(BuildContext context, FournisseurProvider provider) {
    debugPrint(
        '[_FournisseurDetailPanel] _openPaiement → fournisseurId=${provider.selectedFournisseurId}');
    showDialog(
      context: context,
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider.value(value: context.read<TransactionProvider>()),
        ],
        child: _DialogPaiement(fournisseurId: provider.selectedFournisseurId!),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// ONGLET GLOBAL
// ─────────────────────────────────────────────────────────────────

class _OngletGlobal extends StatelessWidget {
  final FournisseurProvider provider;
  const _OngletGlobal({required this.provider});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _StatCard(
                label: 'Montant commandes',
                value: fmtMontant(provider.totalCommandes),
                valueColor: slateTitle,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'Total paye',
                value: fmtMontant(provider.totalPaiements),
                valueColor: successColor,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'Solde fournisseur',
                value: fmtMontant(provider.solde),
                valueColor: warningColor,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _StatCard(
                label: 'Nombre de commandes',
                value: provider.nombreCommandes.toString(),
                valueColor: slateTitle,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'Derniere commande',
                value: fmtMontant(provider.derniereCommande),
                valueColor: slateTitle,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'Statut',
                value: provider.solde > 0 ? 'Solde ouvert' : 'Solde',
                valueColor: provider.solde > 0 ? warningColor : successColor,
              ),
            ],
          ),
          const SizedBox(height: 20),
          _TableHead(cols: const [
            _Col('Date', 1),
            _Col('Reference', 2),
            _Col('Type', 2),
            _Col('Libelle', 3),
            _Col('Montant', 2),
            _Col('etat', 1),
            _Col('action', 1),
          ]),
          ...provider.lignesGlobal.map((l) => _RowGlobal(ligne: l)),
        ],
      ),
    );
  }
}

class _RowGlobal extends StatelessWidget {
  final LigneGlobal ligne;
  const _RowGlobal({required this.ligne});

  @override
  Widget build(BuildContext context) {
    return _TableRow(children: [
      _Col('', 1, child: _txt(fmtDate(ligne.date))),
      _Col('', 2, child: _txt(ligne.reference, bold: true)),
      _Col('', 2, child: _TypeBadge(type: ligne.type)),
      _Col('', 3, child: _txt(ligne.libelle)),
      _Col('', 2,
          child: _txt(
            fmtMontant(ligne.montant),
            color: ligne.type == TypeTransaction.commande ? slateTitle : successColor,
          )),
      _Col('', 1, child: _EtatBadgeFournisseur(type: ligne.type, etat: ligne.etat)),
      _Col('', 1,
          child: ShadButton.link(
              onPressed: () => _openDetailCommande(context, ligne.reference),
              child: Icon(LucideIcons.pen))),
    ]);
  }

  void _openDetailCommande(BuildContext context, String reference) async {
    debugPrint('[_DetailCommandePanel] _openDetailCommande → referenceCommande=$reference');
    Commande? commande = await context.read<CommandeProvider>().loadReferenceCommandes(reference);
    showDialog(
      context: context,
      builder: (_) => ShadDialog(
        title: const Text('Detail Commande'),
        description: const Text('Detail de la commande'),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
        child: commande != null
            ? SizedBox(
                width: 600,
                child: Column(
                  children: [
                    _TableHead(cols: const [
                      _Col('Reference', 2),
                      _Col('designation', 2),
                      _Col('Quantite', 2),
                      _Col('Montant', 2),
                    ]),
                    _TableRow(children: [
                      _Col('', 2, child: _txt(commande.reference)),
                      _Col('', 2, child: _txt(commande.designation)),
                      _Col('', 2, child: _txt(commande.quantite.toString())),
                      _Col('', 2, child: _txt(commande.prixFournisseur.toString())),
                    ])
                  ],
                ),
              )
            : Center(
                child: CircularProgressIndicator(),
              ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// ONGLET RAPPORT
// ─────────────────────────────────────────────────────────────────

class _OngletRapport extends StatelessWidget {
  final FournisseurProvider provider;
  const _OngletRapport({required this.provider});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        children: [
          Row(
            children: [
              _StatCard(
                label: 'Total Debit (Paiements)',
                value: fmtMontant(provider.totalPaiements),
                valueColor: slateTitle,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'Total Credit (Achats)',
                value: fmtMontant(provider.totalCommandes),
                valueColor: slateTitle,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'Solde Actuel',
                value: fmtMontant(provider.solde),
                valueColor: errorColor,
              ),
            ],
          ),
          const SizedBox(height: 20),
          _TableHead(cols: const [
            _Col('Date', 2),
            _Col('Reference', 3),
            _Col('Libelle', 4),
            _Col('Debit', 2),
            _Col('Credit', 2),
            _Col('Solde', 2),
          ]),
          ...provider.rapport.map((l) => _RowRapport(ligne: l)),
        ],
      ),
    );
  }
}

class _RowRapport extends StatelessWidget {
  final LigneRapport ligne;
  const _RowRapport({required this.ligne});

  @override
  Widget build(BuildContext context) {
    return _TableRow(children: [
      _Col('', 2, child: _txt(fmtDate(ligne.date))),
      _Col('', 3, child: _txt(ligne.reference, bold: true)),
      _Col('', 4, child: _txt(ligne.libelle)),
      _Col('', 2,
          child: ligne.debit != null
              ? _txt(fmtMontant(ligne.debit!), color: slateTitle)
              : _txt('–', color: slateTextSecondary)),
      _Col('', 2,
          child: ligne.credit != null
              ? _txt(fmtMontant(ligne.credit!), color: errorColor, bold: true)
              : _txt('–', color: slateTextSecondary)),
      _Col('', 2, child: _txt(fmtMontant(ligne.solde), color: errorColor, bold: true)),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────
// ONGLET PAIEMENT
// ─────────────────────────────────────────────────────────────────

class _OngletPaiement extends StatelessWidget {
  final FournisseurProvider provider;
  const _OngletPaiement({required this.provider});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        children: [
          Row(
            children: [
              _StatCard(
                label: 'Total paye',
                value: fmtMontant(provider.totalPaiements),
                valueColor: successColor,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'Solde restant',
                value: fmtMontant(provider.solde),
                valueColor: warningColor,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'Dernier paiement',
                value: fmtMontant(provider.dernierPaiement),
                valueColor: slateTitle,
              ),
            ],
          ),
          const SizedBox(height: 20),
          _TableHead(cols: const [
            _Col('Date', 2),
            _Col('Reference', 3),
            _Col('Mode', 2),
            _Col('Libelle', 4),
            _Col('Montant', 2),
            _Col('Solde apres paiement', 3),
          ]),
          ...provider.paiements.map((l) => _RowPaiement(ligne: l)),
        ],
      ),
    );
  }
}

class _RowPaiement extends StatelessWidget {
  final LignePaiement ligne;
  const _RowPaiement({required this.ligne});

  @override
  Widget build(BuildContext context) {
    return _TableRow(children: [
      _Col('', 2, child: _txt(fmtDate(ligne.date))),
      _Col('', 3, child: _txt(ligne.reference, bold: true)),
      _Col('', 2, child: _txt('–', color: slateTextSecondary)), // Mode: non stocke
      _Col('', 4, child: _txt(ligne.libelle)),
      _Col('', 2, child: _txt(fmtMontant(ligne.montant), bold: true)),
      _Col('', 3, child: _txt(fmtMontant(ligne.soldeApres), color: slateTextBody)),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────
// ONGLET TRANSPORT
// ─────────────────────────────────────────────────────────────────

class _OngletTransport extends StatelessWidget {
  final FournisseurProvider provider;
  const _OngletTransport({required this.provider});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        children: [
          const SizedBox(height: 5),
          _TableHead(cols: const [
            _Col('Date', 1),
            _Col('Reference', 2),
            _Col('Libelle', 2),
            _Col('Debit', 1),
            _Col('Credit', 1),
            _Col('Solde', 1),
            _Col('Action', 1),
          ]),
          ...provider.transports.map((l) => _RowTransport(ligne: l)),
        ],
      ),
    );
  }
}

class _RowTransport extends StatelessWidget {
  final LigneTransport ligne;

  const _RowTransport({required this.ligne});

  @override
  Widget build(BuildContext context) {
    return _TableRow(children: [
      _Col('', 1, child: _txt(fmtDate(ligne.date))),
      _Col('', 2, child: _txt(ligne.reference, bold: true)),
      _Col('', 2, child: _txt(ligne.libelle)),
      _Col('', 1,
          child: ligne.debit != null
              ? _txt(fmtMontant(ligne.debit!), color: errorColor)
              : _txt('–', color: slateTextSecondary)),
      _Col('', 1,
          child: ligne.credit != null
              ? _txt(fmtMontant(ligne.credit!), bold: true)
              : _txt('–', color: slateTextSecondary)),
      _Col('', 1, child: _txt(fmtMontant(ligne.solde), color: errorColor, bold: true)),
      _Col('', 1,
          child: ShadButton.ghost(
            onPressed: () async => _showEditDialog(context,
                await context.read<TransactionProvider>().getTransactionReference(ligne.reference)),
            child: Icon(LucideIcons.pen),
          )),
    ]);
  }

  void _showEditDialog(BuildContext context, Transaction t) {
    showDialog(
      context: context,
      builder: (ctx) => _DialogTransactionForm(
        transaction: t,
        onSaved: () {
          context.read<TransactionProvider>().getAllTransactions();
        },
      ),
    );
  }
}

// ============= DIALOGUE DE FORMULAIRE =============
class _DialogTransactionForm extends StatefulWidget {
  final Transaction? transaction;
  final VoidCallback onSaved;

  const _DialogTransactionForm({
    this.transaction,
    required this.onSaved,
  });

  @override
  State<_DialogTransactionForm> createState() => _DialogTransactionFormState();
}

class _DialogTransactionFormState extends State<_DialogTransactionForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _montantController;
  late TextEditingController _libelleController;
  late bool _isDebit;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.transaction != null;
    _montantController = TextEditingController(
      text: _isEditing ? widget.transaction!.montant.toString() : '',
    );
    _libelleController = TextEditingController(
      text: _isEditing ? widget.transaction!.libelle : '',
    );
    _isDebit = _isEditing ? widget.transaction!.isDebit : false;
  }

  @override
  void dispose() {
    _montantController.dispose();
    _libelleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<TransactionProvider>();
    final montant = double.parse(_montantController.text.trim());
    final libelle = StringSanitizer.sanitize(_libelleController.text.trim())!;

    try {
      bool success = false;

      if (_isEditing) {
        success = await provider.updateTransaction(
          widget.transaction!.id,
          montant,
          libelle,
          widget.transaction!.date,
          _isDebit,
        );
      } else {
        _snack(
          context,
          'Methode creation simple non implementee',
        );
        return;
      }

      if (context.mounted && success) {
        int fournisseurId = context.read<FournisseurProvider>().selectedFournisseurId ?? 0;
        context.read<FournisseurProvider>().selectFournisseur(fournisseurId);

        Navigator.pop(context);
        _snack(
          context,
          _isEditing ? 'Transaction modifiee ✓' : 'Transaction creee ✓',
        );
        widget.onSaved();
      }
    } catch (e) {
      _snack(
        context,
        'Erreur: $e',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        _isEditing ? 'Modifier la transaction' : 'Nouvelle transaction',
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 500,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_isEditing) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Text(
                      'Reference: ${widget.transaction!.reference}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue[900],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                // Champ Montant
                Text(
                  'Montant *',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[900],
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _montantController,
                  decoration: InputDecoration(
                    hintText: '0,00',
                    suffixText: 'FG',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Montant requis';
                    final val = double.tryParse(v);
                    if (val == null || val <= 0) return 'Montant invalide';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Champ Libelle
                Text(
                  'Libelle / Description *',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[900],
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _libelleController,
                  decoration: InputDecoration(
                    hintText: 'Ex: Achat de fournitures',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                  maxLines: 2,
                  validator: (v) => (v == null || v.isEmpty) ? 'Libelle requis' : null,
                ),
                const SizedBox(height: 16),

                // Selecteur Type
                Text(
                  'Type de mouvement *',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[900],
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<bool>(
                  isExpanded: true,
                  initialValue: _isDebit,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: false,
                      child: Row(
                        children: [
                          Icon(Icons.arrow_downward, color: Colors.green[700], size: 18),
                          const SizedBox(width: 8),
                          const Text('Entree d\'argent (Encaissement)'),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: true,
                      child: Row(
                        children: [
                          Icon(Icons.arrow_upward, color: Colors.red[700], size: 18),
                          const SizedBox(width: 8),
                          const Text('Sortie d\'argent (Decaissement)'),
                        ],
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _isDebit = v!),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ShadButton(
          onPressed: _submit,
          backgroundColor: AppColors.primary500,
          foregroundColor: Colors.white,
          child: Text(_isEditing ? 'Enregistrer' : 'Creer'),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// DIALOG AJOUT/EDIT FOURNISSEUR
// ─────────────────────────────────────────────────────────────────

class _DialogFournisseur extends StatefulWidget {
  final Fournisseur? fournisseur;
  const _DialogFournisseur({this.fournisseur});

  @override
  State<_DialogFournisseur> createState() => _DialogFournisseurState();
}

class _DialogFournisseurState extends State<_DialogFournisseur> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late final TextEditingController _tel;
  late final TextEditingController _adresse;

  bool get isEdit => widget.fournisseur != null;

  @override
  void initState() {
    super.initState();
    _nom = TextEditingController(text: widget.fournisseur?.nom ?? '');
    _tel = TextEditingController(text: widget.fournisseur?.telephone ?? '');
    _adresse = TextEditingController(text: widget.fournisseur?.adresse ?? '');
    debugPrint('[_DialogFournisseur] initState → isEdit=$isEdit');
  }

  @override
  void dispose() {
    _nom.dispose();
    _tel.dispose();
    _adresse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _BaseDialog(
      title: isEdit ? 'Modifier le fournisseur' : 'Nouveau fournisseur',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Field(
              label: 'Nom *',
              ctrl: _nom,
              hint: 'Ex: Baticom SA',
              validator: (v) => v!.trim().isEmpty ? 'Champ requis' : null,
            ),
            const SizedBox(height: 14),
            _Field(
              label: 'Telephone',
              ctrl: _tel,
              hint: 'Ex: 77 000 0001',
              type: TextInputType.phone,
            ),
            const SizedBox(height: 14),
            _Field(label: 'Adresse', ctrl: _adresse, hint: 'Ex: Dakar, Plateau'),
            const SizedBox(height: 26),
            Row(
              children: [
                if (isEdit)
                  TextButton.icon(
                    onPressed: () => _confirmDelete(context),
                    icon: const Icon(Icons.delete_outline, size: 16, color: errorColor),
                    label:
                        const Text('Supprimer', style: TextStyle(color: errorColor, fontSize: 13)),
                  ),
                const Spacer(),
                _BtnOutline(
                  label: 'Annuler',
                  onTap: () {
                    debugPrint('[_DialogFournisseur] annuler → close');
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(width: 10),
                Consumer<FournisseurProvider>(
                  builder: (ctx, p, _) => _BtnPrimary(
                    label: isEdit ? 'Enregistrer' : 'Creer',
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

  Future<void> _submit(BuildContext context, FournisseurProvider p) async {
    debugPrint('[_DialogFournisseur] _submit → start isEdit=$isEdit');
    if (!_formKey.currentState!.validate()) return;

    bool ok;
    if (isEdit) {
      final updated = widget.fournisseur!
        ..nom = _nom.text.trim()
        ..telephone = _tel.text.trim().isEmpty ? null : _tel.text.trim()
        ..adresse = _adresse.text.trim().isEmpty ? null : _adresse.text.trim();
      ok = await p.updateFournisseur(updated);
    } else {
      ok = await p.createFournisseur(
        nom: _nom.text.trim(),
        telephone: _tel.text.trim().isEmpty ? null : _tel.text.trim(),
        adresse: _adresse.text.trim().isEmpty ? null : _adresse.text.trim(),
      );
    }

    if (ok && context.mounted) {
      Navigator.pop(context);
      _snack(context, isEdit ? 'Fournisseur modifie ✓' : 'Fournisseur cree ✓');
      debugPrint('[_DialogFournisseur] _submit → success');
    }
  }

  void _confirmDelete(BuildContext context) {
    debugPrint('[_DialogFournisseur] _confirmDelete → open');
    showDialog(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<FournisseurProvider>(),
        child: _DialogConfirm(
          title: 'Supprimer ce fournisseur ?',
          message:
              'Toutes les transactions liees seront supprimees. Cette action est irreversible.',
          labelConfirm: 'Supprimer',
          onConfirm: () async {
            final p = context.read<FournisseurProvider>();
            final ok = await p.deleteFournisseur(widget.fournisseur!.id);
            if (ok && context.mounted) {
              Navigator.pop(context); // ferme confirm
              Navigator.pop(context); // ferme form
              _snack(context, 'Fournisseur supprime');
              debugPrint('[_DialogFournisseur] _confirmDelete → deleted');
            }
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// DIALOG NOUVELLE COMMANDE FOURNISSEUR
// ─────────────────────────────────────────────────────────────────

class _DialogCommande extends StatefulWidget {
  final int fournisseurId;
  const _DialogCommande({required this.fournisseurId});

  @override
  State<_DialogCommande> createState() => _DialogCommandeState();
}

class _DialogCommandeState extends State<_DialogCommande> {
  final _formKey = GlobalKey<FormState>();
  final _designation = TextEditingController();
  final _qte = TextEditingController();
  final _prixFrs = TextEditingController();
  final _prixClient = TextEditingController();
  final _transport = TextEditingController();
  final _bon = TextEditingController();
  final _vendeur = TextEditingController();
  int? _clientId;

  double get _montantFrs =>
      (double.tryParse(_prixFrs.text) ?? 0) * (double.tryParse(_qte.text) ?? 0);

  double get _montantClient =>
      (double.tryParse(_prixClient.text) ?? 0) * (double.tryParse(_qte.text) ?? 0);

  @override
  void initState() {
    super.initState();
    debugPrint('[_DialogCommande] initState → fournisseurId=${widget.fournisseurId}');
    for (final c in [_prixFrs, _prixClient, _qte, _transport]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_designation, _qte, _prixClient, _prixFrs, _transport, _bon, _vendeur]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _BaseDialog(
      title: 'Nouvelle Commande Fournisseur',
      width: 580,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Field(
              label: 'Designation *',
              ctrl: _designation,
              hint: 'Ex: Ciment Colle Multiflex',
              validator: (v) => v!.trim().isEmpty ? 'Champ requis' : null,
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: _Field(
                  label: 'Quantite *',
                  ctrl: _qte,
                  hint: '0',
                  type: TextInputType.number,
                  validator: (v) => v!.trim().isEmpty ? 'Requis' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Field(
                  label: 'Prix fournisseur *',
                  ctrl: _prixFrs,
                  hint: '0',
                  type: TextInputType.number,
                  validator: (v) => v!.trim().isEmpty ? 'Requis' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Field(
                  label: 'Prix client *',
                  ctrl: _prixClient,
                  hint: '0',
                  type: TextInputType.number,
                  validator: (v) => v!.trim().isEmpty ? 'Requis' : null,
                ),
              ),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: _Field(
                  label: 'Transport',
                  ctrl: _transport,
                  hint: '0',
                  type: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Field(
                  label: 'Bon de livraison',
                  ctrl: _bon,
                  hint: 'Ex: BL-00123',
                ),
              ),
            ]),
            const SizedBox(height: 14),
            // Selection client
            _ClientPicker(
              selectedId: _clientId,
              onSelected: (id) => setState(() => _clientId = id),
            ),
            const SizedBox(height: 16),
            if (_montantFrs > 0 || _montantClient > 0)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primary50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: primary100),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Montant fournisseur',
                              style: TextStyle(fontSize: 11, color: slateTextSecondary)),
                          Text(fmtMontant(_montantFrs),
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w700, color: slateTitle)),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 36, color: primary100),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Montant client',
                                style: TextStyle(fontSize: 11, color: slateTextSecondary)),
                            Text(fmtMontant(_montantClient),
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700, color: slateTitle)),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Marge',
                                style: TextStyle(fontSize: 11, color: slateTextSecondary)),
                            Text(fmtMontant(_montantClient - _montantFrs),
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: successColor)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _BtnOutline(
                  label: 'Annuler',
                  onTap: () {
                    debugPrint('[_DialogCommande] annuler → close');
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(width: 10),
                Consumer<CommandeProvider>(
                  builder: (ctx, p, _) => _BtnPrimary(
                    label: 'Creer la commande',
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
    debugPrint('[_DialogCommande] _submit → start fournisseurId=${widget.fournisseurId}');
    if (!_formKey.currentState!.validate()) return;
    if (_clientId == null) {
      _snack(context, 'Selectionnez un client', isError: true);
      return;
    }

    final ok = await p.createCommande(
      designation: _designation.text.trim(),
      quantite: double.parse(_qte.text),
      prixClient: double.parse(_prixClient.text),
      prixFournisseur: double.parse(_prixFrs.text),
      transport: double.tryParse(_transport.text) ?? 0,
      clientId: _clientId!,
      fournisseurId: widget.fournisseurId,
      bonLivraison: _bon.text.trim().isEmpty ? null : _bon.text.trim(),
      vendeur: context.read<AuthProvider>().currentUser?.name ?? 'vendor',
    );

    if (ok && context.mounted) {
      context.read<FournisseurProvider>().selectFournisseur(widget.fournisseurId);
      Navigator.pop(context);
      _snack(context, 'Commande creee ✓');
      debugPrint('[_DialogCommande] _submit → success');
    }
  }
}

// ─────────────────────────────────────────────────────────────────
// DIALOG NOUVEAU PAIEMENT FOURNISSEUR
// ─────────────────────────────────────────────────────────────────

class _DialogPaiement extends StatefulWidget {
  final int fournisseurId;
  final bool? isTransport;

  const _DialogPaiement({required this.fournisseurId, this.isTransport = false});

  @override
  State<_DialogPaiement> createState() => _DialogPaiementState();
}

class _DialogPaiementState extends State<_DialogPaiement> {
  final _formKey = GlobalKey<FormState>();
  final _montant = TextEditingController();
  final _libelle = TextEditingController();

  @override
  void initState() {
    super.initState();
    debugPrint('[_DialogPaiement] initState → fournisseurId=${widget.fournisseurId}');
  }

  @override
  void dispose() {
    _montant.dispose();
    _libelle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final solde = context.read<FournisseurProvider>().solde;

    return _BaseDialog(
      title: 'Nouveau Paiement Fournisseur',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Solde restant info
            widget.isTransport == false
                ? Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: warningBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, size: 16, color: warningColor),
                        const SizedBox(width: 8),
                        Text(
                          'Solde restant : ${fmtMontant(solde)}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: warningColor,
                          ),
                        ),
                      ],
                    ),
                  )
                : Container(),
            const SizedBox(height: 16),
            _Field(
              label: 'Montant *',
              ctrl: _montant,
              hint: 'Ex: 500 000',
              type: TextInputType.number,
              validator: (v) {
                if (v!.trim().isEmpty) return 'Champ requis';
                final d = double.tryParse(v.trim());
                if (d == null || d <= 0) return 'Montant invalide';
                return null;
              },
            ),
            const SizedBox(height: 14),
            _Field(
              label: 'Libelle',
              ctrl: _libelle,
              hint: 'Ex: Reglement facture CMD-000034',
            ),
            const SizedBox(height: 26),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _BtnOutline(
                  label: 'Annuler',
                  onTap: () {
                    debugPrint('[_DialogPaiement] annuler → close');
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(width: 10),
                Consumer<TransactionProvider>(
                  builder: (ctx, p, _) => _BtnPrimary(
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

  Future<void> _submit(BuildContext context, TransactionProvider p) async {
    debugPrint('[_DialogPaiement] _submit → start fournisseurId=${widget.fournisseurId}');
    if (!_formKey.currentState!.validate()) return;
    final bool ok;
    if (widget.isTransport == true) {
      // C'est un paiement de transport, on enregistre une transaction de transport
      ok = await p.payerFournisseur(
        istransport: true,
        fournisseurId: widget.fournisseurId,
        montant: double.parse(_montant.text.trim()),
        libelle: _libelle.text.trim().isEmpty ? 'Paiement transport' : _libelle.text.trim(),
      );
    } else {
      ok = await p.payerFournisseur(
        fournisseurId: widget.fournisseurId,
        montant: double.parse(_montant.text.trim()),
        libelle: _libelle.text.trim().isEmpty ? 'Paiement fournisseur' : _libelle.text.trim(),
      );
    }

    if (ok && context.mounted) {
      context.read<FournisseurProvider>().selectFournisseur(widget.fournisseurId);
      Navigator.pop(context);
      _snack(context, 'Paiement enregistre ✓');
      debugPrint('[_DialogPaiement] _submit → success');
    }
  }
}

// ─────────────────────────────────────────────────────────────────
// DIALOG CONFIRMATION
// ─────────────────────────────────────────────────────────────────

class _DialogConfirm extends StatelessWidget {
  final String title;
  final String message;
  final String labelConfirm;
  final VoidCallback onConfirm;

  const _DialogConfirm({
    required this.title,
    required this.message,
    required this.labelConfirm,
    required this.onConfirm,
  });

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
              _BtnOutline(label: 'Annuler', onTap: () => Navigator.pop(context)),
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

// ─────────────────────────────────────────────────────────────────
// PICKER CLIENT (dans le dialog commande fournisseur)
// ─────────────────────────────────────────────────────────────────

class _ClientPicker extends StatelessWidget {
  final int? selectedId;
  final ValueChanged<int> onSelected;

  const _ClientPicker({
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ClientProvider2>(
      builder: (context, p, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Client *',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: slateTitle)),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: slateBackground,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: slateBorder),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: selectedId,
                  hint: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text('Selectionner un client',
                        style: TextStyle(fontSize: 14, color: slateTextSecondary)),
                  ),
                  isExpanded: true,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  borderRadius: BorderRadius.circular(8),
                  items: p.clients
                      .map((c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.nom, style: TextStyle(fontSize: 14, color: slateTitle)),
                          ))
                      .toList(),
                  onChanged: (id) {
                    if (id != null) {
                      debugPrint('[_ClientPicker] selected id=$id');
                      onSelected(id);
                    }
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// WIDGETS ReUTILISABLES
// ─────────────────────────────────────────────────────────────────

class _BaseDialog extends StatelessWidget {
  final String title;
  final Widget child;
  final double width;

  const _BaseDialog({
    required this.title,
    required this.child,
    this.width = 460,
  });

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
            Row(
              children: [
                Text(title,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: slateTitle)),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close, size: 20, color: slateTextSecondary),
                ),
              ],
            ),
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

  const _Field({
    required this.label,
    required this.ctrl,
    required this.hint,
    this.type = TextInputType.text,
    this.validator,
  });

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
          style: TextStyle(fontSize: 14, color: slateTitle),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(fontSize: 14, color: slateTextSecondary),
            filled: true,
            fillColor: slateBackground,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: slateBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: slateBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: primaryColor, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: errorColor),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: errorColor, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: slateBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 11, color: slateTextSecondary)),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: valueColor)),
          ],
        ),
      ),
    );
  }
}

class _Col {
  final String label;
  final int flex;
  final Widget? child;
  const _Col(this.label, this.flex, {this.child});
}

class _TableHead extends StatelessWidget {
  final List<_Col> cols;
  const _TableHead({required this.cols});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: slateBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: cols
            .map((c) => Expanded(
                  flex: c.flex,
                  child: Text(c.label,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: slateTextSecondary,
                          letterSpacing: 0.3)),
                ))
            .toList(),
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  final List<_Col> children;
  const _TableRow({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: slateBorderLight, width: 1),
        ),
      ),
      child: Row(
        children: children
            .map((c) => Expanded(
                  flex: c.flex,
                  child: c.child ?? const SizedBox.shrink(),
                ))
            .toList(),
      ),
    );
  }
}

Widget _txt(String t, {Color? color, bool bold = false}) => Text(
      t,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 13,
        color: color ?? slateTitle,
        fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
      ),
    );

class _TypeBadge extends StatelessWidget {
  final TypeTransaction type;
  const _TypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    final isCmd = type == TypeTransaction.commande;
    return _Badge(
      label: isCmd ? 'Commande' : 'Paiement',
      bg: isCmd ? primary100 : successBackground,
      fg: isCmd ? primary600 : success600,
    );
  }
}

/// Badge etat adapte fournisseur :
/// - Pour les lignes paiement → "Enregistre" (vert)
/// - Pour les lignes commande → Non paye / Partiellement paye / Paye
class _EtatBadgeFournisseur extends StatelessWidget {
  final TypeTransaction type;
  final StatutCommande etat;
  const _EtatBadgeFournisseur({required this.type, required this.etat});

  @override
  Widget build(BuildContext context) {
    if (type == TypeTransaction.paiement) {
      return _Badge(label: 'Enregistre', bg: successBackground, fg: success600);
    }
    switch (etat) {
      case StatutCommande.nonPaye:
        return _Badge(label: 'Non paye', bg: errorBackground, fg: error600);
      case StatutCommande.partielPaye:
        return _Badge(label: 'Partiellement paye', bg: warningBackground, fg: warningColor);
      case StatutCommande.paye:
        return _Badge(label: 'Paye', bg: successBackground, fg: success600);
    }
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _Badge({required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchBar({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: TextStyle(fontSize: 14, color: slateTitle),
        decoration: InputDecoration(
          hintText: 'Rechercher...',
          hintStyle: TextStyle(fontSize: 14, color: slateTextSecondary),
          prefixIcon: Icon(Icons.search, size: 18, color: slateTextSecondary),
          filled: true,
          fillColor: slateBackground,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: slateBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: slateBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: primaryColor, width: 1.5),
          ),
        ),
      ),
    );
  }
}

class _BtnPrimary extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isLoading;

  const _BtnPrimary({
    required this.label,
    required this.onTap,
    this.isLoading = false,
  });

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
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
    );
  }
}

class BtnExportPdf extends StatelessWidget {
  final DateTime debut;
  final DateTime fin;
  bool isTransport;

  BtnExportPdf({
    super.key,
    this.isTransport = false,
    required this.debut,
    required this.fin,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer2<ClientPdfProvider, FournisseurProvider>(
      builder: (context, pdfProvider, fournisseurProvider, _) {
        final isGenerating = pdfProvider.isGenerating;

        return OutlinedButton(
          onPressed:
              isGenerating ? null : () => exporter(context, pdfProvider, fournisseurProvider),
          style: OutlinedButton.styleFrom(
            foregroundColor: slateTextBody,
            side: BorderSide(color: slateBorder),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          ),
          child: isGenerating
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.picture_as_pdf_outlined, size: 15),
                    const SizedBox(width: 6),
                    Text(
                      isTransport ? "PDF Transport" : 'Exporter PDF',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Future<void> exporter(
    BuildContext context,
    ClientPdfProvider pdfProvider,
    FournisseurProvider fournisseurProvider,
  ) async {
    debugPrint('[BtnExportPdf] _exporter → start debut=$debut fin=$fin');

    final chemin = isTransport
        ? await pdfProvider.genererPdfTransportFournisseur(
            fournisseurProvider: fournisseurProvider,
            debut: debut,
            fin: fin,
            isTransport: isTransport)
        : await pdfProvider.genererPdfFournisseurSelectionne(
            fournisseurProvider: fournisseurProvider,
            debut: debut,
            fin: fin,
          );

    if (!context.mounted) return;

    if (chemin != null) {
      _showSuccessDialog(context, chemin);
    } else {
      _showErrorSnack(context, pdfProvider.error ?? 'Erreur inconnue');
    }
  }
}
// ─────────────────────────────────────────────────────────────────────────────
// DIALOG SUCCeS (affiche le chemin du fichier genere)
// ─────────────────────────────────────────────────────────────────────────────

void _showSuccessDialog(BuildContext context, String chemin) {
  final nomFichier = chemin.split(Platform.pathSeparator).last;

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      backgroundColor: Colors.white,
      contentPadding: const EdgeInsets.all(24),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.check_circle_outline, color: Color(0xFF16A34A), size: 22),
          ),
          const SizedBox(width: 12),
          const Text(
            'PDF genere',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Le releve de compte Fournisseur a ete exporte avec succes.',
            style: TextStyle(fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const Icon(Icons.insert_drive_file_outlined, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    nomFichier,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            chemin,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF94A3B8),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fermer'),
        ),
        ElevatedButton.icon(
          onPressed: () async {
            final result = await OpenFilex.open(chemin);

            Navigator.pop(context);
            // Optionnel : ouvrir avec open_filex ou share_plus
            // OpenFilex.open(chemin);
          },
          icon: const Icon(Icons.open_in_new, size: 14),
          label: const Text('Ouvrir'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF3B82F6),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    ),
  );
}

void _showErrorSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Erreur PDF : $message',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      backgroundColor: const Color(0xFFEF4444),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    ),
  );
}

class _BtnOutline extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  const _BtnOutline({required this.label, required this.onTap, this.icon});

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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15),
            const SizedBox(width: 6),
          ],
          Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

void _snack(BuildContext context, String msg, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      backgroundColor: isError ? errorColor : successColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    ),
  );
}
