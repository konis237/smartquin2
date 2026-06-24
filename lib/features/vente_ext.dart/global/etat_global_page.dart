import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/commande.dart';
import 'package:flutter_application_1/common/repositories/vente_ext_providers.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

String fmtM(double v) => '${NumberFormat('#,##0', 'fr_FR').format(v)} F';
String fmtD(DateTime d) => DateFormat('d/M/yyyy').format(d);

// ─────────────────────────────────────────────────────────────────
// PAGE
// ─────────────────────────────────────────────────────────────────

class EtatGlobalPage extends StatefulWidget {
  const EtatGlobalPage({super.key});

  @override
  State<EtatGlobalPage> createState() => _EtatGlobalPageState();
}

class _EtatGlobalPageState extends State<EtatGlobalPage> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAll();
    });
  }

  void _loadAll() {
    context.read<ClientProvider2>().loadClients();
    context.read<FournisseurProvider>().loadFournisseurs();
    context.read<CommandeProvider>().loadCommandes();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: slateBackground,
      body: Column(
        children: [
          _buildTopBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  _FluxRecents(searchQuery: _searchQuery),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      color: slateBackground,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('etat Global',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: slateTitle)),
              const SizedBox(height: 2),
              Text("Vue d'ensemble de la tresorerie, des creances et des dettes.",
                  style: TextStyle(fontSize: 12, color: slateTextSecondary)),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: SizedBox(
              height: 40,
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _searchQuery = v),
                style: TextStyle(fontSize: 14, color: slateTitle),
                decoration: InputDecoration(
                  hintText: 'Rechercher une transaction, client ou fournisseur...',
                  hintStyle: TextStyle(fontSize: 13, color: slateTextSecondary),
                  prefixIcon: Icon(Icons.search, size: 18, color: slateTextSecondary),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: slateBorder)),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: slateBorder)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: primaryColor, width: 1.5)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          _OutlineBtn(label: 'Ce Mois', icon: Icons.calendar_today_outlined, onTap: () {}),
          const SizedBox(width: 10),
          _OutlineBtn(label: 'Rapport', icon: Icons.download_outlined, onTap: () {}),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// KPI ROW
// ─────────────────────────────────────────────────────────────────

class _KpiRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer3<ClientProvider2, FournisseurProvider, CommandeProvider>(
      builder: (context, clients, fournisseurs, commandes, _) {
        // Chiffre d'affaires = total commandes côte client
        double ca = 0;
        double totalAchats = 0;
        double creances = 0;
        double dettes = 0;

        for (final c in commandes.commandes) {
          final montantClient = (c.prixClient * c.quantite) + c.transport;
          final montantFrs = c.prixFournisseur * c.quantite;
          ca += montantClient;
          totalAchats += montantFrs;
        }

        // Creances = somme des soldes clients > 0
        for (final cl in clients.clients) {
          // On ne peut pas recuperer le solde individuel ici sans appel async
          // On utilise une approximation depuis les commandes
        }

        // Pour les creances/dettes on affiche depuis les providers si dispo
        creances = 0; // placeholder
        dettes = 0; // placeholder

        return Row(
          children: [
            _KpiCard(
              label: "Chiffre d'Affaires",
              value: fmtM(ca),
              valueColor: primaryColor,
              icon: Icons.trending_up,
              iconColor: primaryColor,
            ),
            const SizedBox(width: 12),
            _KpiCard(
              label: 'Total Achats',
              value: fmtM(totalAchats),
              valueColor: slateTitle,
              icon: Icons.shopping_cart_outlined,
              iconColor: slateTextSecondary,
            ),
            const SizedBox(width: 12),
            _KpiCard(
              label: 'Creances Clients (À percevoir)',
              value: fmtM(creances),
              valueColor: warningColor,
              icon: Icons.arrow_upward,
              iconColor: warningColor,
            ),
            const SizedBox(width: 12),
            _KpiCard(
              label: 'Dettes Fournisseurs (À payer)',
              value: fmtM(dettes),
              valueColor: errorColor,
              icon: Icons.arrow_downward,
              iconColor: errorColor,
            ),
          ],
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final IconData icon;
  final Color iconColor;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: slateBorder),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(label, style: TextStyle(fontSize: 11, color: slateTextSecondary)),
                ),
                Icon(icon, size: 16, color: iconColor),
              ],
            ),
            const SizedBox(height: 10),
            Text(value,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: valueColor)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// TOP ROW : Top Clients + Top Fournisseurs
// ─────────────────────────────────────────────────────────────────

class _TopCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _TopCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: slateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: slateTitle)),
          const SizedBox(height: 14),
          if (children.isEmpty)
            Text('Aucune donnee', style: TextStyle(fontSize: 13, color: slateTextSecondary))
          else
            ...children,
        ],
      ),
    );
  }
}

class _TopRow2 extends StatelessWidget {
  final String nom;
  final String subtitle;
  final String montant;
  final Color montantColor;

  const _TopRow2(
      {required this.nom,
      required this.subtitle,
      required this.montant,
      required this.montantColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nom,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: slateTitle)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 11, color: slateTextSecondary)),
              ],
            ),
          ),
          Text(montant,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: montantColor)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// FLUX RECENTS
// ─────────────────────────────────────────────────────────────────

class _FluxRecents extends StatelessWidget {
  final String searchQuery;

  const _FluxRecents({required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    return Consumer2<CommandeProvider, ClientProvider2>(
      builder: (context, commandes, clients, _) {
        final Map<int, String> nomClient = {for (var c in clients.clients) c.id: c.nom};

        var lignes = commandes.commandes.take(20).toList();

        if (searchQuery.trim().isNotEmpty) {
          final q = searchQuery.toLowerCase();
          lignes = lignes.where((c) {
            final clientNom = nomClient[c.clientId]?.toLowerCase() ?? '';
            return c.designation.toLowerCase().contains(q) ||
                c.reference.toLowerCase().contains(q) ||
                clientNom.contains(q);
          }).toList();
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: slateBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Text('Flux Recents',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: slateTitle)),
              ),
              // En-tête
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: slateBackground,
                  border: Border(
                      top: BorderSide(color: slateBorder), bottom: BorderSide(color: slateBorder)),
                ),
                child: Row(
                  children: [
                    _H('Date', 2),
                    _H('Type', 2),
                    _H('Reference', 3),
                    _H('Tiers Client / Fournisseur', 4),
                    _H('Montant', 2),
                    _H('Statut Tresorerie', 3),
                  ],
                ),
              ),
              if (lignes.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text('Aucune donnee', style: TextStyle(color: slateTextSecondary)),
                  ),
                )
              else
                ...lignes.map((c) => _FluxRow(
                      commande: c,
                      clientNom: nomClient[c.clientId] ?? '—',
                    )),
            ],
          ),
        );
      },
    );
  }
}

Widget _H(String label, int flex) => Expanded(
      flex: flex,
      child: Text(label,
          style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: slateTextSecondary,
              letterSpacing: 0.3)),
    );

class _FluxRow extends StatelessWidget {
  final Commande commande;
  final String clientNom;

  const _FluxRow({required this.commande, required this.clientNom});

  @override
  Widget build(BuildContext context) {
    final isVente = true; // toutes les commandes sont des ventes côte client
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: slateBorderLight)),
      ),
      child: Row(
        children: [
          Expanded(flex: 2, child: _t(fmtD(commande.date))),
          Expanded(
              flex: 2,
              child: Row(children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isVente ? primaryColor : successColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                _t(isVente ? 'Vente' : 'Achat'),
              ])),
          Expanded(flex: 3, child: _t(commande.reference, bold: true)),
          Expanded(flex: 4, child: _t(clientNom)),
          Expanded(
              flex: 2,
              child: _t(fmtM((commande.prixClient * commande.quantite) + commande.transport))),
          Expanded(flex: 3, child: _StatutBadge(statut: commande.statut)),
        ],
      ),
    );
  }
}

class _StatutBadge extends StatelessWidget {
  final StatutCommande statut;
  const _StatutBadge({required this.statut});

  @override
  Widget build(BuildContext context) {
    switch (statut) {
      case StatutCommande.nonPaye:
        return _Badge('Non Paye', errorBackground, error600);
      case StatutCommande.partielPaye:
        return _Badge('Partiel', warningBackground, warningColor);
      case StatutCommande.paye:
        return _Badge('Paye', successBackground, success600);
    }
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  const _Badge(this.label, this.bg, this.fg);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}

Widget _t(String s, {bool bold = false, Color? color}) => Text(
      s,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 13,
        color: color ?? slateTitle,
        fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
      ),
    );

// ─── Bouton outline simple ────────────────────────────────────────

class _OutlineBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _OutlineBtn({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 15),
      label: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      style: OutlinedButton.styleFrom(
        foregroundColor: slateTextBody,
        side: BorderSide(color: slateBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
    );
  }
}
