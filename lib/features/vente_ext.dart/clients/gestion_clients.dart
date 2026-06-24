import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client.dart';
import 'package:flutter_application_1/common/models/commande.dart';
import 'package:flutter_application_1/common/models/transaction.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/common/repositories/vente_ext_providers.dart';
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

class GestionClientsPage extends StatefulWidget {
  const GestionClientsPage({super.key});

  @override
  State<GestionClientsPage> createState() => _GestionClientsPageState();
}

class _GestionClientsPageState extends State<GestionClientsPage> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    debugPrint('[GestionClientsPage] initState → start');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientProvider2>().loadClients();
      context.read<FournisseurProvider>().loadFournisseurs();
    });
    debugPrint('[GestionClientsPage] initState → end');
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
                      _ClientSidebar(searchCtrl: _searchCtrl),
                      Container(width: 1, color: slateBorder),
                      // ── Detail ──
                      const Expanded(child: _ClientDetailPanel()),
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
                'Gestion des Clients',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: slateTitle,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Suivi des commandes, paiements et soldes des clients.',
                style: TextStyle(fontSize: 12, color: slateTextSecondary),
              ),
            ],
          ),
          const SizedBox(width: 24),
          // Barre de recherche
          Expanded(
            child: Consumer<ClientProvider2>(
              builder: (context, provider, _) => _SearchBar(
                controller: _searchCtrl,
                onChanged: (q) {
                  debugPrint('[GestionClientsPage] search → query=$q');
                  provider.search(q);
                },
              ),
            ),
          ),
          const SizedBox(width: 16),
          _BtnPrimary(
            label: '+ Client',
            onTap: () => _openAddClient(context),
          ),
        ],
      ),
    );
  }

  void _openAddClient(BuildContext context) {
    debugPrint('[GestionClientsPage] _openAddClient → open dialog');
    showDialog(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<ClientProvider2>(),
        child: const _DialogClient(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// SIDEBAR
// ─────────────────────────────────────────────────────────────────

class _ClientSidebar extends StatelessWidget {
  final TextEditingController searchCtrl;
  const _ClientSidebar({required this.searchCtrl});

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
              'Client',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: slateTextSecondary,
                letterSpacing: 0.8,
              ),
            ),
          ),
          Expanded(
            child: Consumer<ClientProvider2>(
              builder: (context, provider, _) {
                if (provider.isLoading && provider.clients.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: primaryColor,
                    ),
                  );
                }

                final clients = provider.clients;

                if (clients.isEmpty) {
                  return Center(
                    child: Text(
                      'Aucun client',
                      style: TextStyle(fontSize: 13, color: slateTextSecondary),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: clients.length,
                  itemBuilder: (ctx, i) {
                    final client = clients[i];
                    final selected = provider.selectedClientId == client.id;
                    return _ClientTile(
                      nom: client.nom,
                      isSelected: selected,
                      onTap: () {
                        debugPrint('[_ClientSidebar] select client id=${client.id}');
                        provider.selectClient(client.id);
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

class _ClientTile extends StatelessWidget {
  final String nom;
  final bool isSelected;
  final VoidCallback onTap;

  const _ClientTile({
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

class _ClientDetailPanel extends StatefulWidget {
  const _ClientDetailPanel();

  @override
  State<_ClientDetailPanel> createState() => _ClientDetailPanelState();
}

class _ClientDetailPanelState extends State<_ClientDetailPanel>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  DateTime _debut = DateTime(2026, 2, 24);
  DateTime _fin = DateTime(2026, 3, 26);

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this, initialIndex: 0);
    _tab.addListener(() => setState(() {}));
    debugPrint('[_ClientDetailPanel] initState → end');
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ClientProvider2>(
      builder: (context, provider, _) {
        if (provider.selectedClientId == null) {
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
          Icon(Icons.people_alt_outlined, size: 52, color: slateInactive),
          const SizedBox(height: 12),
          Text(
            'Selectionnez un client',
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

  Widget _buildPeriodBar(BuildContext context, ClientProvider2 provider) {
    // bouton selon l'onglet actif
    final isPaymentTab = _tab.index == 2;
    final isTransportTab = _tab.index == 3;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          Icon(Icons.calendar_today_outlined, size: 15, color: slateTextSecondary),
          const SizedBox(width: 4),
          // fleche retour periode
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

  // **************************************************************************************************

  // ─────────────────────────────────────────────────────────────────────────────
// Extrait à integrer dans gestion_clients_page.dart
//
// 1. Ajouter ClientPdfProvider dans votre MultiProvider (main.dart / app.dart) :
//
//    ChangeNotifierProvider(
//      create: (_) => ClientPdfProvider(ClientPdfService()),
//    ),
//
// 2. Remplacer le bouton "Exporter PDF" existant dans _buildPeriodBar()
//    par le widget _BtnExportPdf defini ci-dessous.
//
// 3. Ajouter l'import :
//    import 'client_pdf_provider.dart';
// ─────────────────────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────────────────────
// BOUTON EXPORT PDF
// Remplace le _BtnOutline('Exporter PDF') dans _buildPeriodBar()
// ─────────────────────────────────────────────────────────────────────────────

  // **************************************************************************************************

  void _shiftPeriod(int direction) {
    setState(() {
      _debut = DateTime(_debut.year, _debut.month + direction, _debut.day);
      _fin = DateTime(_fin.year, _fin.month + direction, _fin.day);
    });
    debugPrint('[_ClientDetailPanel] _shiftPeriod → debut=$_debut fin=$_fin');
  }

  Future<void> _pickPeriod(BuildContext context) async {
    debugPrint('[_ClientDetailPanel] _pickPeriod → open');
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
      debugPrint('[_ClientDetailPanel] _pickPeriod → ok debut=$_debut fin=$_fin');
    }
  }

  void _openCommande(BuildContext context, ClientProvider2 provider) {
    debugPrint('[_ClientDetailPanel] _openCommande → clientId=${provider.selectedClientId}');
    showDialog(
      context: context,
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider.value(value: context.read<CommandeProvider>()),
        ],
        child: _DialogCommande(clientId: provider.selectedClientId!),
      ),
    );
  }

  void _openPaiement(BuildContext context, ClientProvider2 provider) {
    debugPrint('[_ClientDetailPanel] _openPaiement → clientId=${provider.selectedClientId}');
    showDialog(
      context: context,
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider.value(value: context.read<TransactionProvider>()),
        ],
        child: _DialogPaiement(clientId: provider.selectedClientId!),
      ),
    );
  }

  void _openPaiementTransport(BuildContext context, ClientProvider2 provider) {
    debugPrint('[_ClientDetailPanel] _openPaiement → clientId=${provider.selectedClientId}');
    showDialog(
      context: context,
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
          ChangeNotifierProvider.value(value: context.read<TransactionProvider>()),
        ],
        child: _DialogPaiement(clientId: provider.selectedClientId!, isTransport: true),
      ),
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
    return Consumer2<ClientPdfProvider, ClientProvider2>(
      builder: (context, pdfProvider, clientProvider, _) {
        final isGenerating = pdfProvider.isGenerating;

        return OutlinedButton(
          onPressed: isGenerating ? null : () => exporter(context, pdfProvider, clientProvider),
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
                  children: [
                    const Icon(LucideIcons.pictureInPicture, size: 15),
                    const SizedBox(width: 6),
                    Text(
                      isTransport ? "PDF Transport" : 'Exporter PDF',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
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
    ClientProvider2 clientProvider,
  ) async {
    debugPrint('[BtnExportPdf] _exporter → start debut=$debut fin=$fin');

    final chemin = isTransport
        ? await pdfProvider.genererPdfTransport(
            clientProvider: clientProvider, debut: debut, fin: fin, isTransport: isTransport)
        : await pdfProvider.genererPdfClientSelectionne(
            clientProvider: clientProvider,
            debut: debut,
            fin: fin,
          );

    if (!context.mounted) return;

    _showSuccessDialog(context, chemin!);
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
            'Le releve de compte client a ete exporte avec succes.',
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
// ─────────────────────────────────────────────────────────────────
// ONGLET GLOBAL
// ─────────────────────────────────────────────────────────────────

class _OngletGlobal extends StatelessWidget {
  final ClientProvider2 provider;
  const _OngletGlobal({required this.provider});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ligne 1 stats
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
                label: 'Solde client',
                value: fmtMontant(provider.solde),
                valueColor: warningColor,
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Ligne 2 stats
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
          // Tableau
          _TableHead(cols: const [
            _Col('Date', 2),
            _Col('Reference', 2),
            _Col('Type', 2),
            _Col('Libelle', 4),
            _Col('Montant', 2),
            _Col('etat', 1),
            _Col('Action', 1),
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
      _Col('', 2, child: _txt(fmtDate(ligne.date))),
      _Col('', 2, child: _txt(ligne.reference, bold: true)),
      _Col('', 2, child: _TypeBadge(type: ligne.type)),
      _Col('', 4, child: _txt(ligne.libelle)),
      _Col('', 2,
          child: _txt(
            fmtMontant(ligne.montant),
            color: ligne.type == TypeTransaction.commande ? slateTitle : successColor,
          )),
      _Col('', 1, child: _EtatBadge(etat: ligne.etat)),
      // TODO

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
                height: 400,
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
                      _Col('', 2, child: _txt(commande.prixClient.toString())),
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
  final ClientProvider2 provider;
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
                label: 'Total Commandes',
                value: fmtMontant(provider.totalCommandes),
                valueColor: slateTitle,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'Total Paiements',
                value: fmtMontant(provider.totalPaiements),
                valueColor: slateTitle,
              ),
              const SizedBox(width: 12),
              _StatCard(
                label: 'Solde Client',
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
              ? _txt(fmtMontant(ligne.debit!), color: errorColor)
              : _txt('–', color: slateTextSecondary)),
      _Col('', 2,
          child: ligne.credit != null
              ? _txt(fmtMontant(ligne.credit!), bold: true)
              : _txt('–', color: slateTextSecondary)),
      _Col('', 2, child: _txt(fmtMontant(ligne.solde), color: errorColor, bold: true)),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────
// ONGLET PAIEMENT
// ─────────────────────────────────────────────────────────────────

class _OngletPaiement extends StatelessWidget {
  final ClientProvider2 provider;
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
  final ClientProvider2 provider;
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
            _Col('Actions', 1),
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
          child: ShadButton.destructive(
            child: Icon(LucideIcons.pen),
          )),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────
// DIALOG AJOUT/EDIT CLIENT
// ─────────────────────────────────────────────────────────────────

class _DialogClient extends StatefulWidget {
  final Client? client;
  const _DialogClient({this.client});

  @override
  State<_DialogClient> createState() => _DialogClientState();
}

class _DialogClientState extends State<_DialogClient> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late final TextEditingController _tel;
  late final TextEditingController _adresse;

  bool get isEdit => widget.client != null;

  @override
  void initState() {
    super.initState();
    _nom = TextEditingController(text: widget.client?.nom ?? '');
    _tel = TextEditingController(text: widget.client?.telephone ?? '');
    _adresse = TextEditingController(text: widget.client?.adresse ?? '');
    debugPrint('[_DialogClient] initState → isEdit=$isEdit');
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
      title: isEdit ? 'Modifier le client' : 'Nouveau client',
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Field(
                label: 'Nom *',
                ctrl: _nom,
                hint: 'Ex: Safex Trading',
                validator: (v) => v!.trim().isEmpty ? 'Champ requis' : null),
            const SizedBox(height: 14),
            _Field(
                label: 'Telephone', ctrl: _tel, hint: 'Ex: 77 000 0001', type: TextInputType.phone),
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
                      debugPrint('[_DialogClient] annuler → close');
                      Navigator.pop(context);
                    }),
                const SizedBox(width: 10),
                Consumer<ClientProvider2>(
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

  Future<void> _submit(BuildContext context, ClientProvider2 p) async {
    debugPrint('[_DialogClient] _submit → start isEdit=$isEdit');
    if (!_formKey.currentState!.validate()) return;

    bool ok;
    if (isEdit) {
      final updated = widget.client!
        ..nom = _nom.text.trim()
        ..telephone = _tel.text.trim().isEmpty ? null : _tel.text.trim()
        ..adresse = _adresse.text.trim().isEmpty ? null : _adresse.text.trim();
      ok = await p.updateClient(updated);
    } else {
      ok = await p.createClient(
        nom: _nom.text.trim(),
        telephone: _tel.text.trim().isEmpty ? null : _tel.text.trim(),
        adresse: _adresse.text.trim().isEmpty ? null : _adresse.text.trim(),
      );
    }

    if (ok && context.mounted) {
      Navigator.pop(context);
      _snack(context, isEdit ? 'Client modifie ✓' : 'Client cree ✓');
      debugPrint('[_DialogClient] _submit → success');
    }
  }

  void _confirmDelete(BuildContext context) {
    debugPrint('[_DialogClient] _confirmDelete → open');
    showDialog(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<ClientProvider2>(),
        child: _DialogConfirm(
          title: 'Supprimer ce client ?',
          message:
              'Toutes les transactions liees seront supprimees. Cette action est irreversible.',
          labelConfirm: 'Supprimer',
          onConfirm: () async {
            final p = context.read<ClientProvider2>();
            final ok = await p.deleteClient(widget.client!.id);
            if (ok && context.mounted) {
              Navigator.pop(context); // ferme confirm
              Navigator.pop(context); // ferme form
              _snack(context, 'Client supprime');
              debugPrint('[_DialogClient] _confirmDelete → deleted');
            }
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// DIALOG NOUVELLE COMMANDE
// ─────────────────────────────────────────────────────────────────

class _DialogCommande extends StatefulWidget {
  final int clientId;
  const _DialogCommande({required this.clientId});

  @override
  State<_DialogCommande> createState() => _DialogCommandeState();
}

class _DialogCommandeState extends State<_DialogCommande> {
  final _formKey = GlobalKey<FormState>();
  final _designation = TextEditingController();
  final _qte = TextEditingController();
  final _prixClient = TextEditingController();
  final _prixFrs = TextEditingController();
  final _transport = TextEditingController();
  final _bon = TextEditingController();
  final _vendeur = TextEditingController();
  int? _fournisseurId;

  double get _montantClient =>
      (double.tryParse(_prixClient.text) ?? 0) * (double.tryParse(_qte.text) ?? 0) +
      (double.tryParse(_transport.text) ?? 0);

  double get _montantFrs =>
      (double.tryParse(_prixFrs.text) ?? 0) * (double.tryParse(_qte.text) ?? 0);

  @override
  void initState() {
    super.initState();
    debugPrint('[_DialogCommande] initState → clientId=${widget.clientId}');
    // ecouter les changements pour recalcul
    for (final c in [_prixClient, _prixFrs, _qte, _transport]) {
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
      title: 'Nouvelle Commande',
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
                  label: 'Prix client *',
                  ctrl: _prixClient,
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
            // Selection fournisseur
            _FournisseurPicker(
              selectedId: _fournisseurId,
              onSelected: (id) => setState(() => _fournisseurId = id),
            ),
            const SizedBox(height: 16),
            // Recapitulatif montants
            if (_montantClient > 0 || _montantFrs > 0)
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
                          Text('Montant client',
                              style: TextStyle(fontSize: 11, color: slateTextSecondary)),
                          Text(fmtMontant(_montantClient),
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
                            Text('Montant fournisseur',
                                style: TextStyle(fontSize: 11, color: slateTextSecondary)),
                            Text(fmtMontant(_montantFrs),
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
                    }),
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
    debugPrint('[_DialogCommande] _submit → start clientId=${widget.clientId}');
    if (!_formKey.currentState!.validate()) return;
    if (_fournisseurId == null) {
      _snack(context, 'Selectionnez un fournisseur', isError: true);
      return;
    }

    final ok = await p.createCommande(
      designation: _designation.text.trim(),
      quantite: double.parse(_qte.text),
      prixClient: double.parse(_prixClient.text),
      prixFournisseur: double.parse(_prixFrs.text),
      transport: double.tryParse(_transport.text) ?? 0,
      clientId: widget.clientId,
      fournisseurId: _fournisseurId!,
      bonLivraison: _bon.text.trim().isEmpty ? null : _bon.text.trim(),
      vendeur: context.read<AuthProvider>().currentUser?.name ?? 'vendor',
    );

    if (ok && context.mounted) {
      // Recharger le client selectionne pour mettre à jour les stats
      context.read<ClientProvider2>().selectClient(widget.clientId);
      Navigator.pop(context);
      _snack(context, 'Commande creee ✓');
      debugPrint('[_DialogCommande] _submit → success');
    }
  }
}

// ─────────────────────────────────────────────────────────────────
// DIALOG NOUVEAU PAIEMENT
// ─────────────────────────────────────────────────────────────────

class _DialogPaiement extends StatefulWidget {
  final bool? isTransport;
  final int clientId;
  const _DialogPaiement({required this.clientId, this.isTransport = false});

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
    debugPrint('[_DialogPaiement] initState → clientId=${widget.clientId}');
  }

  @override
  void dispose() {
    _montant.dispose();
    _libelle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Afficher le solde actuel du client
    final solde = context.read<ClientProvider2>().solde;

    return _BaseDialog(
      title: 'Nouveau Paiement',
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
                    }),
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
    debugPrint('[_DialogPaiement] _submit → start clientId=${widget.clientId}');
    if (!_formKey.currentState!.validate()) return;
    final bool ok;
    if (widget.isTransport == true) {
      // C'est un paiement de transport, on enregistre une transaction de transport
      ok = await p.payerClient(
        istransport: true,
        clientId: widget.clientId,
        montant: double.parse(_montant.text.trim()),
        libelle: _libelle.text.trim().isEmpty ? 'Paiement transport' : _libelle.text.trim(),
      );
    } else {
      ok = await p.payerClient(
        clientId: widget.clientId,
        montant: double.parse(_montant.text.trim()),
        libelle: _libelle.text.trim().isEmpty ? 'Paiement client' : _libelle.text.trim(),
      );
    }

    if (ok && context.mounted) {
      context.read<ClientProvider2>().selectClient(widget.clientId);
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
// PICKER FOURNISSEUR (dans le dialog commande)
// ─────────────────────────────────────────────────────────────────

class _FournisseurPicker extends StatelessWidget {
  final int? selectedId;
  final ValueChanged<int> onSelected;

  const _FournisseurPicker({
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<FournisseurProvider>(
      builder: (context, p, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Fournisseur *',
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
                    child: Text('Selectionner un fournisseur',
                        style: TextStyle(fontSize: 14, color: slateTextSecondary)),
                  ),
                  isExpanded: true,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  borderRadius: BorderRadius.circular(8),
                  items: p.fournisseurs
                      .map((f) => DropdownMenuItem(
                            value: f.id,
                            child: Text(f.nom, style: TextStyle(fontSize: 14, color: slateTitle)),
                          ))
                      .toList(),
                  onChanged: (id) {
                    if (id != null) {
                      debugPrint('[_FournisseurPicker] selected id=$id');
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

// Systeme de colonnes pour les tableaux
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

class _EtatBadge extends StatelessWidget {
  final StatutCommande etat;
  const _EtatBadge({required this.etat});

  @override
  Widget build(BuildContext context) {
    switch (etat) {
      case StatutCommande.nonPaye:
        return _Badge(label: 'Non paye', bg: errorBackground, fg: error600);
      case StatutCommande.partielPaye:
        return _Badge(label: 'Partiel', bg: warningBackground, fg: warningColor);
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
