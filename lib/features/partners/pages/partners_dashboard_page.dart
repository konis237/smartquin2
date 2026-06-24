import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_item_model.dart';
import 'package:flutter_application_1/common/models/partner_credit_sale_model.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/models/user_model.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/common/repositories/company_provider.dart';
import 'package:flutter_application_1/common/repositories/partnerCreditSaleProvider.dart';
import 'package:flutter_application_1/common/repositories/partnerProvider.dart';
import 'package:flutter_application_1/common/widgets/widgetProductPage.dart';
import 'package:flutter_application_1/core/theme/theme.dart' as AppColors;
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/features/partners/dialogs/account_statement_dialog.dart';
import 'package:flutter_application_1/features/partners/dialogs/add_edit_partner_dialog.dart';
import 'package:flutter_application_1/features/partners/dialogs/credit_sale_dialog.dart';
import 'package:flutter_application_1/features/partners/dialogs/payment_dialog.dart';
import 'package:flutter_application_1/services/isar/partnerPaymentProvider.dart';
import 'package:flutter_application_1/services/pdf/partner_credit_sale_print_service.dart';
import 'package:flutter_application_1/services/pdf/partner_payment_print_service.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class PartnersDashboardPage extends StatefulWidget {
  const PartnersDashboardPage({super.key});

  @override
  State<PartnersDashboardPage> createState() => _PartnersDashboardPageState();
}

class _PartnersDashboardPageState extends State<PartnersDashboardPage> {
  String _searchQuery = '';

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final partnerProvider = context.read<PartnerProvider>();
    final salesProvider = context.read<PartnerCreditSaleProvider>();
    final paymentProvider = context.read<PartnerPaymentProvider>();

    // Charger les partenaires
    await partnerProvider.loadPartners();

    // Selectionner le premier partenaire s'il y en a et qu'aucun n'est selectionne
    if (partnerProvider.partners.isNotEmpty) {
      if (partnerProvider.selectedPartner == null) {
        partnerProvider.selectPartner(partnerProvider.partners.first);
      } else {
        // Rafraîchir le partenaire selectionne avec les donnees à jour
        final currentId = partnerProvider.selectedPartner!.id;
        final updatedPartner = partnerProvider.partners.firstWhere(
          (p) => p.id == currentId,
          orElse: () => partnerProvider.partners.first,
        );
        partnerProvider.selectPartner(updatedPartner);
      }
    }

    await Future.wait([
      salesProvider.loadAllSales(),
      paymentProvider.loadAllPayments(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // ── En-tête identique à ClientListPage ──────────────────────────
          Container(
            padding: const EdgeInsets.all(10.0),
            margin: const EdgeInsets.all(1.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Gestion des Partenaires",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateTitle,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Gestion de tous les partenaires.',
                      style: TextStyle(fontSize: 12, color: AppColors.slateTextSecondary),
                    ),
                  ],
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    height: 70,
                    child: Input(
                      background: AppColors.AppColors.slate50,
                      icon: LucideIcons.search,
                      placeholder: "Rechercher...",
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() => _searchQuery = value);
                        if (value.isEmpty) {
                          context.read<PartnerProvider>().loadPartners();
                        } else {
                          // context.read<PartnerProvider>().searchPartners(value);
                        }
                      },
                    ),
                  ),
                ),
                ShadButton(
                  leading: const Icon(LucideIcons.refreshCcw),
                  onPressed: () => _loadData(),
                  backgroundColor: AppColors.AppColors.primary600,
                  pressedBackgroundColor: AppColors.AppColors.primary500,
                  hoverBackgroundColor: AppColors.AppColors.primary500,
                  child: const Text("Actualiser"),
                ),
                ShadButton(
                  leading: const Icon(LucideIcons.plus),
                  onPressed: () => _showAddPartnerDialog(),
                  backgroundColor: AppColors.AppColors.primary600,
                  pressedBackgroundColor: AppColors.AppColors.primary500,
                  hoverBackgroundColor: AppColors.AppColors.primary500,
                  child: const Text("Ajouter un Partenaire"),
                ),
              ],
            ),
          ),

          // ── Corps : liste + details ──────────────────────────────────────
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.AppColors.slate200, width: 1),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Consumer<PartnerProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final partners = _getFilteredPartners(provider.partners);

                  if (partners.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.building2,
                              size: 44, color: AppColors.AppColors.slate400),
                          const SizedBox(height: 16),
                          Text(
                            'Aucun partenaire trouve',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.AppColors.slate400,
                                ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Row(
                    children: [
                      // ── Liste gauche ──────────────────────────────────
                      SizedBox(
                        width: 210,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                            child: Text(
                              'Partenaires',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: slateTextSecondary,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Consumer<PartnerProvider>(
                              builder: (context, provider, _) {
                                if (provider.isLoading && provider.partners.isEmpty) {
                                  return const Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: primaryColor,
                                    ),
                                  );
                                }

                                final partners = _getFilteredPartners(provider.partners);

                                if (partners.isEmpty) {
                                  return Center(
                                    child: Text(
                                      'Aucun partenaire trouve',
                                      style: TextStyle(fontSize: 13, color: slateTextSecondary),
                                    ),
                                  );
                                }

                                return ListView.builder(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  itemCount: partners.length,
                                  itemBuilder: (ctx, i) {
                                    final partner = partners[i];
                                    final selected = provider.selectedPartner?.id == partner.id;
                                    return _PartnerTile(
                                      nom: partner.nom,
                                      isSelected: selected,
                                      onTap: () {
                                        debugPrint(
                                            '[_PartnerSidebar] select partner id=${partner.id}');
                                        provider.selectPartner(partner);
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ]),
                      ),
                      Container(width: 1, color: AppColors.slateBorder),

                      // ── Details droite ────────────────────────────────
                      Expanded(
                        flex: 4,
                        child: provider.selectedPartner == null
                            ? _buildEmptyState(context)
                            : _buildPartnerDetails(context, provider),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Details du partenaire (onglets comme ClientListPage) ──────────────────
  Widget _buildPartnerDetails(BuildContext context, PartnerProvider provider) {
    final partner = provider.selectedPartner!;

    return ShadTabs<String>(
      value: 'global',
      tabs: [
        ShadTab(
          value: 'global',
          content: _partnerGlobalView(context, partner, provider),
          child: const Text('Global'),
        ),
        ShadTab(
          value: 'credit',
          content: CreditTab(partner: partner),
          child: const Text('Credit'),
        ),
        // ShadTab(
        //   value: 'statement',
        //   onPressed: () {},
        //   content: AccountStatementDialog(partner: partner),
        //   child: const Text('etat de compte'),
        // ),
      ],
    );
  }

  // ── Vue globale du partenaire ─────────────────────────────────────────────
  Widget _partnerGlobalView(BuildContext context, PartnerModel partner, PartnerProvider provider) {
    return Center(
      child: SizedBox(
        width: 700,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, partner, provider),
              const SizedBox(height: 20),
              _buildSoldeCard(context, partner),
              const SizedBox(height: 16),
              _buildContactInfo(context, partner),
            ],
          ),
        ),
      ),
    );
  }

  // ── En-tête nom + boutons ─────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context, PartnerModel partner, PartnerProvider provider) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(partner.nom, style: ShadTheme.of(context).textTheme.h4),
                  const SizedBox(width: 12),
                  _buildStatusBadge(partner.status),
                ],
              ),
              Row(
                children: [
                  Icon(LucideIcons.mapPin,
                      size: 14, color: ShadTheme.of(context).colorScheme.mutedForeground),
                  const SizedBox(width: 4),
                  Text(
                    partner.adresse,
                    style: const TextStyle(color: AppColors.AppColors.slate400),
                  ),
                ],
              ),
            ],
          ),
        ),
        ShadButton.outline(
          child: const Text('Modifier'),
          onPressed: () => showDialog(
            context: context,
            builder: (_) => AddEditPartnerDialog(partner: partner),
          ),
        ),
        const SizedBox(width: 10),
        ShadButton.destructive(
          child: const Text('Supprimer'),
          onPressed: () => _showDeleteDialog(context, provider, partner),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(PartnerStatus status) {
    Color color;
    String label;
    switch (status) {
      case PartnerStatus.actif:
        color = Colors.green;
        label = 'Actif';
        break;
      case PartnerStatus.inactif:
        color = Colors.grey;
        label = 'Inactif';
        break;
      case PartnerStatus.suspendu:
        color = Colors.orange;
        label = 'Suspendu';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  // ── Carte solde / dette ───────────────────────────────────────────────────
// ── Carte solde / dette ───────────────────────────────────────────────────
  Widget _buildSoldeCard(BuildContext context, PartnerModel partner) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);
    final hasDette = partner.solde > 0;

    return ShadCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Expanded(
          //   child: Column(
          //     crossAxisAlignment: CrossAxisAlignment.start,
          //     children: [
          //       Row(
          //         children: [
          //           Icon(
          //             hasDette ? LucideIcons.circleAlert : LucideIcons.circleCheck,
          //             color: hasDette ? Colors.red : Colors.green,
          //             size: 20,
          //           ),
          //           const SizedBox(width: 8),
          //           Text(
          //             'Solde actuel',
          //             style: TextStyle(color: AppColors.AppColors.slate400),
          //           ),
          //         ],
          //       ),
          //       const SizedBox(height: 12),
          //       Text(
          //         currencyFormat.format(partner.solde),
          //         style: ShadTheme.of(context).textTheme.h2.copyWith(
          //               color: hasDette ? Colors.red : Colors.green,
          //             ),
          //       ),
          //       const SizedBox(height: 4),
          //       Text(
          //         hasDette ? 'Dette en cours' : 'Compte à jour',
          //         style: const TextStyle(color: AppColors.AppColors.slate400),
          //       ),
          //     ],
          //   ),
          // ),
          // Boutons d'action rapide
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShadButton(
                leading: const Icon(LucideIcons.shoppingCart, size: 16),
                backgroundColor: AppColors.AppColors.primary600,
                pressedBackgroundColor: AppColors.AppColors.primary500,
                hoverBackgroundColor: AppColors.AppColors.primary500,
                onPressed: () {
                  // Correction : utiliser addPostFrameCallback pour eviter l'erreur pendant le build
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    showDialog(
                      context: context,
                      builder: (_) => CreditSaleDialog(partner: partner),
                    );
                  });
                },
                child: const Text('Vente à credit'),
              ),
              const SizedBox(height: 8),
              ShadButton.outline(
                leading: const Icon(LucideIcons.banknote, size: 16),
                onPressed: () {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    showDialog(
                      context: context,
                      builder: (_) => PaymentDialog(partner: partner),
                    );
                  });
                },
                child: const Text('Enregistrer versement'),
              ),
              const SizedBox(height: 8),
              ShadButton.ghost(
                leading: const Icon(LucideIcons.fileText, size: 16),
                onPressed: () {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    showDialog(
                      context: context,
                      builder: (_) => AccountStatementDialog(partner: partner),
                    );
                  });
                },
                child: const Text('etat de compte'),
              ),
            ],
          ),
        ],
      ),
    );
  }
// Dans la classe _PartnersDashboardPageState

// Methode pour filtrer les partenaires
  List<PartnerModel> _getFilteredPartners(List<PartnerModel> partners) {
    if (_searchQuery.isEmpty) {
      return partners;
    }

    final query = _searchQuery.toLowerCase();
    return partners.where((partner) {
      return partner.nom.toLowerCase().contains(query) ||
          partner.telephone.toLowerCase().contains(query) ||
          partner.adresse.toLowerCase().contains(query) ||
          (partner.email?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  // ── Informations de contact ───────────────────────────────────────────────
  Widget _buildContactInfo(BuildContext context, PartnerModel partner) {
    return ShadCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.user),
              const SizedBox(width: 10),
              Text(
                'Informations de contact',
                style: TextStyle(color: AppColors.AppColors.slate800, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _contactRow(LucideIcons.phone, partner.telephone),
          if (partner.email != null && partner.email!.isNotEmpty)
            _contactRow(LucideIcons.mail, partner.email!),
          _contactRow(LucideIcons.mapPin, partner.adresse),
          _contactRow(
            LucideIcons.calendar,
            'Partenaire depuis ${partner.dateCreation.toString().split(' ')[0]}',
          ),
        ],
      ),
    );
  }

  Widget _contactRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Container(
            color: AppColors.AppColors.slate100,
            padding: const EdgeInsets.all(6),
            child: Icon(icon, size: 16, color: AppColors.AppColors.slate600),
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.AppColors.slate600,
            ),
          ),
        ],
      ),
    );
  }

  // ── etat vide ─────────────────────────────────────────────────────────────
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ShadTheme.of(context).colorScheme.muted.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              LucideIcons.building2,
              size: 48,
              color: ShadTheme.of(context).colorScheme.mutedForeground,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "Selectionnez un partenaire",
            style: ShadTheme.of(context).textTheme.large.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            "Choisissez un membre de la liste à gauche\npour visualiser ou modifier ses informations.",
            textAlign: TextAlign.center,
            style: ShadTheme.of(context).textTheme.muted,
          ),
        ],
      ),
    );
  }

  // ── Dialog suppression ────────────────────────────────────────────────────
  void _showDeleteDialog(
      BuildContext context, PartnerProvider provider, PartnerModel partner) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.delete_forever, color: Colors.red),
            SizedBox(width: 8),
            Text('Confirmer la suppression'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Voulez-vous vraiment supprimer le partenaire :'),
            const SizedBox(height: 8),
            Text(
              '"${partner.nom}"',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.red[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cette action est irreversible !',
                      style: TextStyle(
                          fontSize: 12, color: Colors.red[700], fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await provider.deletePartner(partner.id);
    provider.selectPartner(provider.selectedPartner!);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success
            ? '✅ Partenaire "${partner.nom}" supprime avec succes'
            : '❌ Erreur lors de la suppression'),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  // ── Dialog ajout partenaire ───────────────────────────────────────────────
  void _showAddPartnerDialog() {
    showDialog(
      context: context,
      builder: (_) => const AddEditPartnerDialog(),
    );
  }
}

class _PartnerTile extends StatelessWidget {
  final String nom;
  final bool isSelected;
  final VoidCallback onTap;

  const _PartnerTile({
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
// ═══════════════════════════════════════════════════════════════
// Fichier : credit_tab.dart
// À placer dans : lib/features/partners/tabs/credit_tab.dart
// ═══════════════════════════════════════════════════════════════

// ═══════════════════════════════════════════════════════════════
// Fichier : credit_tab.dart
// ═══════════════════════════════════════════════════════════════

class CreditTab extends StatefulWidget {
  final PartnerModel partner;
  const CreditTab({super.key, required this.partner});

  @override
  State<CreditTab> createState() => _CreditTabState();
}

class _CreditTabState extends State<CreditTab> {
// Dans partners_dashboard_page.dart, classe _CreditTabState

  @override
  void didUpdateWidget(covariant CreditTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.partner.id != widget.partner.id) {
      // ⭐ CORRECTION : Recharger immediatement sans addPostFrameCallback
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _loadData();
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
    // ⭐ Charger immediatement sans addPostFrameCallback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadData();
      }
    });
  }

  void _loadData() {
    // ⭐ CORRECTION : Utiliser le bon partnerId et forcer le rechargement
    final salesProvider = context.read<PartnerCreditSaleProvider>();
    final paymentProvider = context.read<PartnerPaymentProvider>();

    salesProvider.loadPartnerSales(widget.partner.id);
    paymentProvider.loadPartnerPayments(widget.partner.id);
  }

  final _currency = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);
  final _dateFormat = DateFormat('dd/MM/yyyy HH:mm');

  ({Color bg, Color text, Color border, String label}) _statusStyle(SaleStatus s) {
    switch (s) {
      case SaleStatus.soldee:
        return (
          bg: const Color(0xFFDCFCE7),
          text: const Color(0xFF16A34A),
          border: const Color(0xFF86EFAC),
          label: 'Soldee'
        );
      case SaleStatus.partiellementPayee:
        return (
          bg: const Color(0xFFFEF9C3),
          text: const Color(0xFFCA8A04),
          border: const Color(0xFFFDE047),
          label: 'Partielle'
        );
      case SaleStatus.impayee:
        return (
          bg: const Color(0xFFFEE2E2),
          text: const Color(0xFFDC2626),
          border: const Color(0xFFFCA5A5),
          label: 'Impayee'
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 500,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 4,
              child: _SalesColumn(
                partner: widget.partner,
                currency: _currency,
                dateFormat: _dateFormat,
                statusStyle: _statusStyle,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: _PaymentsColumn(
                partner: widget.partner,
                currency: _currency,
                dateFormat: _dateFormat,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// Section ventes
// ══════════════════════════════════════════════════════════════
class _SalesColumn extends StatelessWidget {
  final PartnerModel partner;
  final NumberFormat currency;
  final DateFormat dateFormat;
  final Function(SaleStatus) statusStyle;

  const _SalesColumn({
    required this.partner,
    required this.currency,
    required this.dateFormat,
    required this.statusStyle,
  });
// Dans partners_dashboard_page.dart, classe _SalesColumn

  @override
  Widget build(BuildContext context) {
    return Consumer<PartnerCreditSaleProvider>(
      builder: (context, provider, _) {
        // ⭐ CORRECTION : Filtrer les ventes par partnerId
        final partnerSales = provider.sales
            .where((sale) => sale.partnerId == partner.id && sale.partnerName == partner.nom)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête section
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.receipt_long, size: 18, color: Color(0xFF2563EB)),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Ventes à credit',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
                ),
                const Spacer(),
                if (partnerSales.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${partnerSales.length} facture${partnerSales.length > 1 ? 's' : ''}',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF2563EB), fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            if (provider.isLoading)
              const Center(
                  child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
            else if (partnerSales.isEmpty)
              _buildEmptySales()
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: partnerSales.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final sale = partnerSales[index];
                  return _SaleCard(
                    sale: sale,
                    currency: currency,
                    dateFormat: dateFormat,
                    statusStyle: statusStyle,
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildEmptySales() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: const Column(
        children: [
          Icon(Icons.receipt_long_outlined, size: 40, color: Color(0xFF94A3B8)),
          SizedBox(height: 10),
          Text('Aucune vente à credit',
              style: TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

// ── Carte d'une vente ─────────────────────────────────────────
class _SaleCard extends StatefulWidget {
  final PartnerCreditSaleModel sale;
  final NumberFormat currency;
  final DateFormat dateFormat;
  final Function(SaleStatus) statusStyle;

  const _SaleCard({
    required this.sale,
    required this.currency,
    required this.dateFormat,
    required this.statusStyle,
  });

  @override
  State<_SaleCard> createState() => _SaleCardState();
}

class _SaleCardState extends State<_SaleCard> with SingleTickerProviderStateMixin {
  bool _expanded = false;
  List<PartnerCreditSaleItemModel>? _items;
  bool _loadingItems = false;
  late AnimationController _rotationController;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _rotationController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _rotationAnimation = Tween<double>(begin: 0, end: 0.5).animate(
      CurvedAnimation(parent: _rotationController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  Future<void> _toggleExpand() async {
    setState(() => _expanded = !_expanded);
    if (_expanded) {
      _rotationController.forward();
      if (_items == null) {
        setState(() => _loadingItems = true);
        final items = await context.read<PartnerCreditSaleProvider>().getSaleItems(widget.sale.id);
        setState(() {
          _items = items;
          _loadingItems = false;
        });
      }
    } else {
      _rotationController.reverse();
    }
  }

  Future<void> _deleteSale(BuildContext context, int saleId) async {
    final user = context.read<AuthProvider>().currentUser;

    if (user == null || user.role != UserRole.admin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seul un administrateur peut supprimer une vente'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text(
            'Voulez-vous vraiment supprimer cette vente ? Cette action est irreversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      // Supprimer la vente
      await context.read<PartnerCreditSaleProvider>().deletePartnerSales(saleId);

      // ⭐ CORRECTION : Recharger les donnees du partenaire
      final partnerProvider = context.read<PartnerProvider>();
      final currentPartner = partnerProvider.selectedPartner;

      if (currentPartner != null) {
        // Recharger les partenaires pour avoir les soldes à jour
        await partnerProvider.loadPartners();

        // Reselectionner le partenaire mis à jour
        final updatedPartner = partnerProvider.partners.firstWhere(
          (p) => p.id == currentPartner.id,
          orElse: () => currentPartner,
        );
        partnerProvider.selectPartner(updatedPartner);

        // Recharger les ventes du partenaire
        await context.read<PartnerCreditSaleProvider>().loadPartnerSales(currentPartner.id);
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Vente supprimee avec succes'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.statusStyle(widget.sale.status);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: _expanded ? const Color(0xFF2563EB).withOpacity(0.3) : const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_expanded ? 0.06 : 0.03),
            blurRadius: _expanded ? 12 : 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header cliquable ──────────────────────────────────
          InkWell(
            onTap: _toggleExpand,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // Icone facture
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child:
                        const Icon(Icons.description_outlined, size: 20, color: Color(0xFF2563EB)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.sale.numeroFacture,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF1E293B)),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.dateFormat.format(widget.sale.date),
                          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ),
                  // Badge statut
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: style.bg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: style.border),
                        ),
                        child: Text(style.label,
                            style: TextStyle(
                                fontSize: 11, color: style.text, fontWeight: FontWeight.w700)),
                      ),
                      ElevatedButton.icon(
                        onPressed: () async {
                          try {
                            final company = context.read<CompanyProvider>().company;
                            final user = context.read<AuthProvider>().currentUser;
                            final PartnerModel? partener =
                                context.read<PartnerProvider>().selectedPartner;
                            final networkService = context.read<NetworkService>();
                            await PartnerCreditSalePrintService.saveAndOpenInvoice(
                              sale: widget.sale,
                              items: _items!,
                              partner: partener!,
                              company: company,
                              networkService: networkService,
                              vendorName: user?.name.toString() ?? '',
                            );

                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Facture prête pour l\'impression'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                            context.read<PartnerProvider>().selectPartner(partener);
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Erreur d\'impression: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.print),
                        label: const Text(''),
                      ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  // Montant
                  Text(
                    widget.currency.format(widget.sale.montantTotal),
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF1E293B)),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, size: 18, color: slateTextSecondary),
                    onSelected: (value) {
                      if (value == 'delete') {
                        _deleteSale(context, widget.sale.id);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: 16, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Supprimer', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  // Chevron anime
                  RotationTransition(
                    turns: _rotationAnimation,
                    child: const Icon(Icons.expand_more, size: 20, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
          ),

          // ── Detail articles expandable ────────────────────────
          if (_expanded) ...[
            Container(
                height: 1,
                color: const Color(0xFFE2E8F0),
                margin: const EdgeInsets.symmetric(horizontal: 14)),
            if (_loadingItems)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                    child: SizedBox(
                        width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
              )
            else if (_items == null || _items!.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child:
                    Text('Aucun article', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
              )
            else
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // En-tête tableau
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Expanded(
                              flex: 4,
                              child: Text('Article',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF475569)))),
                          Expanded(
                              flex: 2,
                              child: Text('Qte',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF475569)))),
                          Expanded(
                              flex: 3,
                              child: Text('P.U.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF475569)))),
                          Expanded(
                              flex: 3,
                              child: Text('Total',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF475569)))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Lignes articles
                    ...List.generate(_items!.length, (i) {
                      final item = _items![i];
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: i.isEven ? const Color(0xFFFAFAFA) : Colors.white,
                          border: Border(
                              bottom: BorderSide(color: const Color(0xFFE2E8F0).withOpacity(0.6))),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.productName,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF1E293B))),
                                  if (item.productReference != null &&
                                      item.productReference!.isNotEmpty)
                                    Text('Ref: ${item.productReference}',
                                        style: const TextStyle(
                                            fontSize: 10, color: Color(0xFF94A3B8))),
                                ],
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                    item.quantite.toStringAsFixed(item.quantite % 1 == 0 ? 0 : 1),
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF2563EB))),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                NumberFormat.currency(locale: 'fr_FR', symbol: '', decimalDigits: 0)
                                    .format(item.prixUnitaire),
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                NumberFormat.currency(locale: 'fr_FR', symbol: '', decimalDigits: 0)
                                    .format(item.total),
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B)),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    // Ligne total
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: const BoxDecoration(
                        color: Color(0xFF1E293B),
                        borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(8), bottomRight: Radius.circular(8)),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                              flex: 9,
                              child: Text('TOTAL',
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white))),
                          Expanded(
                            flex: 3,
                            child: Text(
                              widget.currency.format(widget.sale.montantTotal),
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF93C5FD)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// Section versements
// ══════════════════════════════════════════════════════════════
// ══════════════════════════════════════════════════════════════
// Section versements
// ══════════════════════════════════════════════════════════════
class _PaymentsColumn extends StatelessWidget {
  final PartnerModel partner;
  final NumberFormat currency;
  final DateFormat dateFormat;

  const _PaymentsColumn({
    required this.partner,
    required this.currency,
    required this.dateFormat,
  });

  IconData _modeIcon(PaymentMode mode) {
    switch (mode) {
      case PaymentMode.especes:
        return Icons.payments_outlined;
      case PaymentMode.cheque:
        return Icons.receipt_outlined;
      case PaymentMode.virement:
        return Icons.account_balance_outlined;
      case PaymentMode.mobileMoney:
        return Icons.phone_android_outlined;
    }
  }

  String _modeLabel(PaymentMode mode) {
    switch (mode) {
      case PaymentMode.especes:
        return 'Especes';
      case PaymentMode.cheque:
        return 'Cheque';
      case PaymentMode.virement:
        return 'Virement';
      case PaymentMode.mobileMoney:
        return 'Mobile Money';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PartnerPaymentProvider>(
      builder: (context, provider, _) {
        // ⭐ CORRECTION : Filtrer les paiements par partnerId
        final partnerPayments =
            provider.payments.where((payment) => payment.partnerId == partner.id).toList();

        final total = partnerPayments.fold<double>(0, (s, p) => s + p.montant);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête section
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 18,
                    color: Color(0xFF16A34A),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Versements',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const Spacer(),
                if (partnerPayments.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${partnerPayments.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF16A34A),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Carte total verse
            if (partnerPayments.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF166534), Color(0xFF16A34A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total verse',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF86EFAC),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currency.format(total),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Liste des versements
            if (provider.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (partnerPayments.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 40),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 40,
                      color: Color(0xFF94A3B8),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Aucun versement',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: partnerPayments.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final payment = partnerPayments[index];
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            _modeIcon(payment.modePaiement),
                            size: 20,
                            color: const Color(0xFF16A34A),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                payment.numeroRecu,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Text(
                                    _modeLabel(payment.modePaiement),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  if (payment.reference != null &&
                                      payment.reference!.isNotEmpty) ...[
                                    const Text(
                                      ' · ',
                                      style: TextStyle(color: Color(0xFF94A3B8)),
                                    ),
                                    Text(
                                      payment.reference!,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF94A3B8),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                dateFormat.format(payment.date),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFFB0BAC5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              currency.format(payment.montant),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: Color(0xFF16A34A),
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: Icon(
                                Icons.more_vert,
                                size: 18,
                                color: slateTextSecondary,
                              ),
                              onSelected: (value) {
                                if (value == 'delete') {
                                  _deletePayment(context, payment.id);
                                }
                                if (value == 'print') {
                                  _printPayment(context, payment);
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'print',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.print,
                                        size: 16,
                                        color: Colors.blue,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Imprimer',
                                        style: TextStyle(color: Colors.blue),
                                      ),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.delete_outline,
                                        size: 16,
                                        color: Colors.red,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Supprimer',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Future<void> _printPayment(BuildContext context, PartnerPaymentModel payment) async {
    final company = context.read<CompanyProvider>().company;

    try {
      final networkService = context.read<NetworkService>();

      await PartnerPaymentPrintService.saveAndOpenReceipt(
        payment: payment,
        partner: partner,
        company: company,
        networkService: networkService,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reçu prêt pour l\'impression'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur d\'impression: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deletePayment(BuildContext context, int paymentId) async {
    final user = context.read<AuthProvider>().currentUser;

    if (user == null || user.role != UserRole.admin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seul un administrateur peut supprimer un paiement'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text(
          'Voulez-vous vraiment supprimer ce paiement ? Cette action est irreversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      // Supprimer le paiement
      final success = await context.read<PartnerPaymentProvider>().deletePayment(paymentId);

      if (success && context.mounted) {
        // ⭐ CORRECTION : Recharger les donnees du partenaire
        final partnerProvider = context.read<PartnerProvider>();
        final currentPartner = partnerProvider.selectedPartner;

        if (currentPartner != null) {
          // Recharger les partenaires pour avoir les soldes à jour
          await partnerProvider.loadPartners();

          // Reselectionner le partenaire mis à jour
          final updatedPartner = partnerProvider.partners.firstWhere(
            (p) => p.id == currentPartner.id,
            orElse: () => currentPartner,
          );
          partnerProvider.selectPartner(updatedPartner);

          // Recharger les paiements du partenaire
          await context.read<PartnerPaymentProvider>().loadPartnerPayments(currentPartner.id);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Paiement supprime avec succes'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }
}
// class PartnersDashboardPage extends StatefulWidget {
//   const PartnersDashboardPage({super.key});

//   @override
//   State<PartnersDashboardPage> createState() => _PartnersDashboardPageState();
// }

// class _PartnersDashboardPageState extends State<PartnersDashboardPage> {
//   // ignore: unused_field
//   String _searchQuery = '';
//   final TextEditingController _searchController = TextEditingController();
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _loadData();
//     });
//   }

//   Future<void> _loadData() async {
//     final partnerProvider = context.read<PartnerProvider>();
//     final salesProvider = context.read<PartnerCreditSaleProvider>();
//     final paymentProvider = context.read<PartnerPaymentProvider>();

//     await Future.wait([
//       partnerProvider.loadPartners(),
//       salesProvider.loadAllSales(),
//       paymentProvider.loadAllPayments(),
//     ]);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final partnerProvider = context.watch<PartnerProvider>();
//     final selectedPartner = partnerProvider.selectedPartner;

//     return Scaffold(
//       body: partnerProvider.isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : Column(
//               children: [
//                 Container(
//                   margin: const EdgeInsets.all(10.0),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Column(
//                         mainAxisAlignment: MainAxisAlignment.start,
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             "Gestion des Partenaire",
//                             style: Theme.of(context).textTheme.headlineSmall?.copyWith(
//                                   fontWeight: FontWeight.w700,
//                                   color: AppColors.slate700,
//                                 ),
//                           ),
//                           const SizedBox(height: 4),
//                           const Text(
//                             'Gestion des tout les Partenaires.',
//                             style: TextStyle(
//                               fontSize: 16,
//                               color: AppColors.AppColors.slate400,
//                             ),
//                           ),
//                         ],
//                       ),
//                       Expanded(
//                         child: Container(
//                           padding: EdgeInsets.all(15),
//                           height: 70,
//                           child: Input(
//                             background: AppColors.AppColors.slate50,
//                             icon: LucideIcons.search,
//                             placeholder: "Rechercher...",
//                             controller: _searchController,
//                             onChanged: (value) {
//                               setState(() => _searchQuery = value);
//                               if (value.isEmpty) {
//                                 context.read<PartnerProvider>().loadPartners();
//                               }
//                             },
//                           ),
//                         ),
//                       ),
//                       ShadButton(
//                         leading: Icon(LucideIcons.plus),
//                         onPressed: () => _showAddPartnerDialog(),
//                         backgroundColor: AppColors.AppColors.primary600,
//                         pressedBackgroundColor: AppColors.AppColors.primary500,
//                         hoverBackgroundColor: AppColors.AppColors.primary500,
//                         child: Text("Ajouter un Partenaire"),
//                       )
//                     ],
//                   ),
//                 ),
//                 // Section gauche - Liste des partenaires
//                 Expanded(
//                   flex: 2,
//                   child: Column(
//                     children: [
//                       Expanded(
//                         child: PartnerListSection(
//                           onPartnerTap: (partner) {
//                             partnerProvider.selectPartner(partner);
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const VerticalDivider(width: 1),
//                 // Section droite - Details et transactions
//                 Expanded(
//                   flex: 3,
//                   child: selectedPartner == null
//                       ? _buildEmptyState()
//                       : SingleChildScrollView(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               PartnerDetailsCard(partner: selectedPartner),
//                               const SizedBox(height: 16),
//                               RecentSalesSection(partnerId: selectedPartner.id),
//                               const SizedBox(height: 16),
//                               RecentPaymentsSection(partnerId: selectedPartner.id),
//                             ],
//                           ),
//                         ),
//                 ),
//               ],
//             ),
//     );
//   }

//   Widget _buildEmptyState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(
//             Icons.business_outlined,
//             size: 80,
//             color: Colors.grey[400],
//           ),
//           const SizedBox(height: 16),
//           Text(
//             'Selectionnez un partenaire',
//             style: TextStyle(
//               fontSize: 18,
//               color: Colors.grey[600],
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'Choisissez un partenaire dans la liste\npour voir ses details et transactions',
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               color: Colors.grey[500],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showAddPartnerDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => const AddEditPartnerDialog(),
//     );
//   }
// }
