import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/user_model.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/common/repositories/company_provider.dart';
import 'package:flutter_application_1/common/repositories/invoice_item_provider.dart';
import 'package:flutter_application_1/common/repositories/invoice_provider.dart';
import 'package:flutter_application_1/common/widgets/invocesDate.dart';
import 'package:flutter_application_1/services/isar/invoice_item_service.dart';
import 'package:flutter_application_1/services/pdf/invoice_print_service.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../common/models/invoice_item_model.dart';
import '../../../common/models/invoice_model.dart';
import '../../../core/theme/theme.dart';

// ============================================================================
// PAGE PRINCIPALE - LISTE DES FACTURES
// ============================================================================
class InvoiceListPage extends StatefulWidget {
  const InvoiceListPage({super.key});

  @override
  State<InvoiceListPage> createState() => _InvoiceListPageState();
}

class _InvoiceListPageState extends State<InvoiceListPage> {
  // ========== VARIABLES D'eTAT ==========
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  DateTime? _selectedDate; // Date selectionnee dans le carrousel (null = toutes les dates)
  bool _showCancelledOnly = false; // filtre factures annulées
  String _searchField = 'numero';

  @override
  void initState() {
    super.initState();
    // Charger les factures au demarrage
    Future.microtask(() => context.read<InvoiceProvider>().loadInvoices());

    // ecouter les changements du champ de recherche
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ========== LOGIQUE DE FILTRAGE ==========

  /// Groupe les factures par jour (annee, mois, jour uniquement)
  Map<DateTime, List<InvoiceModel>> _groupInvoicesByDay(List<InvoiceModel> invoices) {
    final Map<DateTime, List<InvoiceModel>> groups = {};

    for (var invoice in invoices) {
      // Creer une date normalisee (00:00:00)
      final normalizedDate = DateTime(
        invoice.createdAt.year,
        invoice.createdAt.month,
        invoice.createdAt.day,
      );

      if (groups[normalizedDate] == null) {
        groups[normalizedDate] = [];
      }
      groups[normalizedDate]!.add(invoice);
    }

    return groups;
  }

  /// Filtre les factures selon la recherche et la date selectionnee
  List<InvoiceModel> _filterInvoices(List<InvoiceModel> invoices) {
    return invoices.where((invoice) {
      // Filtre annulées
      if (_showCancelledOnly && !invoice.isCancelled) return false;

      // Filtre par champ de recherche
      bool matchesSearch = true;
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        switch (_searchField) {
          case 'client':
            matchesSearch = (invoice.client ?? '').toLowerCase().contains(q);
            break;
          case 'vendeur':
            matchesSearch = (invoice.vendeur ?? '').toLowerCase().contains(q);
            break;
          default: // 'numero'
            matchesSearch = invoice.invoiceNumber.toLowerCase().contains(q);
        }
      }

      // Filtre par date
      bool matchesDate = true;
      if (_selectedDate != null) {
        final invoiceDate = DateTime(
          invoice.createdAt.year,
          invoice.createdAt.month,
          invoice.createdAt.day,
        );
        final filterDate = DateTime(
          _selectedDate!.year,
          _selectedDate!.month,
          _selectedDate!.day,
        );
        matchesDate = invoiceDate == filterDate;
      }

      return matchesSearch && matchesDate;
    }).toList();
  }

  // ========== ACTIONS ==========

  /// Affiche le dialog de details d'une facture

  /// Reinitialise le filtre de date (affiche toutes les factures)
  void _resetDateFilter() {
    setState(() {
      _selectedDate = null;
    });
  }

  // ========== INTERFACE UTILISATEUR ==========

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(50),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📌 En-tête avec titre et recherche
            _buildHeader(),

            const SizedBox(height: 24),

            // 📌 Carrousel de dates scrollable
            _buildDateCarousel(),

            // 📌 Tableau des factures
            Expanded(
              child: _buildInvoiceTable(),
            ),
          ],
        ),
      ),
    );
  }

  // ========== WIDGETS DE L'INTERFACE ==========

  /// Widget : En-tête avec titre et barre de recherche
  Widget _buildHeader() {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Finance & Comptabilité',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textHeading,
                  ),
            ),
            const SizedBox(height: 4),
            Consumer<InvoiceProvider>(
              builder: (context, provider, child) {
                final active = provider.invoices.where((i) => !i.isCancelled).length;
                final cancelled = provider.invoices.where((i) => i.isCancelled).length;
                return Text(
                  '$active factures actives • $cancelled annulées',
                  style: const TextStyle(fontSize: 14, color: AppColors.slate400),
                );
              },
            ),
          ],
        ),

        const SizedBox(width: 24),

        // ── NOUVEAU : toggle factures annulées ──────────────────
        GestureDetector(
          onTap: () => setState(() => _showCancelledOnly = !_showCancelledOnly),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _showCancelledOnly ? Colors.red.shade50 : AppColors.slate100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _showCancelledOnly ? Colors.red.shade300 : AppColors.slate200,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  LucideIcons.fileX,
                  size: 16,
                  color: _showCancelledOnly ? Colors.red.shade600 : AppColors.slate500,
                ),
                const SizedBox(width: 6),
                Text(
                  'Annulées',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: _showCancelledOnly ? Colors.red.shade700 : AppColors.slate600,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: 16),

        // ── NOUVEAU : sélecteur de champ de recherche ───────────
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.slate200),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SearchFieldChip(
                label: 'N°',
                value: 'numero',
                selected: _searchField == 'numero',
                onTap: () => setState(() => _searchField = 'numero'),
              ),
              _SearchFieldChip(
                label: 'Client',
                value: 'client',
                selected: _searchField == 'client',
                onTap: () => setState(() => _searchField = 'client'),
              ),
              _SearchFieldChip(
                label: 'Vendeur',
                value: 'vendeur',
                selected: _searchField == 'vendeur',
                onTap: () => setState(() => _searchField = 'vendeur'),
              ),
            ],
          ),
        ),

        const SizedBox(width: 16),

        // Barre de recherche
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.slate200),
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintStyle: const TextStyle(color: AppColors.slate400),
                hintText: _searchField == 'numero'
                    ? 'Rechercher par numéro...'
                    : _searchField == 'client'
                        ? 'Rechercher par client...'
                        : 'Rechercher par vendeur...',
                prefixIcon: const Icon(LucideIcons.search, color: AppColors.slate400),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Widget : Carrousel de dates horizontal scrollable (max 200px de hauteur)
  Widget _buildDateCarousel() {
    return Consumer<InvoiceProvider>(
      builder: (context, provider, child) {
        // Grouper les factures par jour
        final groupedData = _groupInvoicesByDay(provider.invoices);

        // Trier les dates par ordre decroissant (plus recentes en premier)
        final sortedDates = groupedData.keys.toList()..sort((a, b) => b.compareTo(a));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Label avec indicateur de filtre actif
            Row(
              children: [
                Text(
                  'Filtrer par date',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate700,
                  ),
                ),
                if (_selectedDate != null) ...[
                  const SizedBox(width: 12),
                  // Bouton pour reinitialiser le filtre
                  GestureDetector(
                    onTap: _resetDateFilter,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Filtre actif',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.primary600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            LucideIcons.x,
                            size: 14,
                            color: AppColors.primary600,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 12),

            // Carrousel scrollable de dates
            Container(
              height: 80, // Hauteur fixe du carrousel
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.slate200),
              ),
              child: Row(
                children: [
                  // Bouton "Toutes les dates"
                  _buildAllDatesButton(),

                  // Separateur vertical
                  Container(
                    width: 1,
                    height: 60,
                    color: AppColors.slate200,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                  ),

                  // Liste scrollable des dates
                  Expanded(
                    child: sortedDates.isEmpty
                        ? Center(
                            child: Text(
                              'Aucune facture disponible',
                              style: TextStyle(
                                color: AppColors.slate400,
                                fontSize: 14,
                              ),
                            ),
                          )
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                            itemCount: sortedDates.length,
                            itemBuilder: (context, index) {
                              final date = sortedDates[index];
                              final invoiceCount = groupedData[date]!.length;
                              final isSelected = _selectedDate != null &&
                                  date.year == _selectedDate!.year &&
                                  date.month == _selectedDate!.month &&
                                  date.day == _selectedDate!.day;

                              return _buildDateCard(
                                date: date,
                                invoiceCount: invoiceCount,
                                isSelected: isSelected,
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// Widget : Bouton "Toutes les dates"
  Widget _buildAllDatesButton() {
    final isSelected = _selectedDate == null;

    return GestureDetector(
      onTap: _resetDateFilter,
      child: Container(
        width: 100,
        height: double.infinity,
        margin: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.backgroundCard : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              LucideIcons.calendar,
              color: isSelected ? Colors.white : AppColors.slate400,
              size: 24,
            ),
            const SizedBox(height: 12),
            Text(
              'Toutes',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.slate600,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget : Carte d'une date dans le carrousel
  Widget _buildDateCard({
    required DateTime date,
    required int invoiceCount,
    required bool isSelected,
  }) {
    // Formater le jour de la semaine (ex: "Lun")
    // Numero du jour (ex: "15")
    final dayNum = date.day.toString();
    // Mois (ex: "Jan")
    final monthName = _getMonthName(date.month);

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDate = date;
        });
      },
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary600 : AppColors.slate50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary600 : AppColors.slate200,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Numero du jour
            Text(
              dayNum,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.slate900,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),

            // Mois
            Text(
              monthName,
              style: TextStyle(
                color: isSelected ? Colors.white.withOpacity(0.9) : AppColors.slate500,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 4),

            // Nombre de factures
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.2) : AppColors.primary100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$invoiceCount',
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.primary600,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget : Barre d'actions (titre de section + bouton export)
  Widget _buildActionsBar() {
    return Center(
      child: Container(
        width: 1000,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(width: 1, color: AppColors.slate200),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.slate100,
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, -4),
            ),
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Titre avec indicateur de filtre
            Row(
              children: [
                const Text(
                  "Historique des ventes",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                if (_selectedDate != null) ...[
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _formatSelectedDate(),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.primary600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),

            // Bouton Export
            ShadButton(
              child: Row(
                children: const [
                  Icon(LucideIcons.download),
                  SizedBox(width: 10),
                  Text("Export"),
                ],
              ),
              onPressed: () {
                // TODO: Implementer la fonctionnalite d'export
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Fonctionnalite d\'export à implementer'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Widget : Tableau des factures avec expansion pour afficher les produits
  Widget _buildInvoiceTable() {
    return Consumer<InvoiceProvider>(
      builder: (context, provider, child) {
        // etat de chargement
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        // Gestion des erreurs
        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.circleAlert, size: 64, color: Colors.red.shade400),
                const SizedBox(height: 16),
                Text('Erreur: ${provider.error}'),
                const SizedBox(height: 16),
                ShadButton(
                  onPressed: () => provider.loadInvoices(),
                  child: const Text('Reessayer'),
                ),
              ],
            ),
          );
        }

        // Filtrer et inverser l'ordre des factures (plus recentes en premier)
        final filteredInvoices = _filterInvoices(provider.invoices).reversed.toList();

        // Aucune facture trouvee
        if (filteredInvoices.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.fileText, size: 64, color: AppColors.slate300),
                const SizedBox(height: 16),
                Text(
                  _searchQuery.isNotEmpty
                      ? 'Aucune facture trouvee'
                      : _selectedDate != null
                          ? 'Aucune facture pour cette date'
                          : 'Aucune facture',
                  style: const TextStyle(
                    fontSize: 18,
                    color: AppColors.slate600,
                  ),
                ),
              ],
            ),
          );
        }

        // Affichage de la liste avec expansion
        return SizedBox(
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: filteredInvoices.length,
            separatorBuilder: (context, index) => const Divider(
              height: 1,
              color: AppColors.slate100,
            ),
            itemBuilder: (context, index) {
              final invoice = filteredInvoices[index];
              return _InvoiceExpansionTile(invoice: invoice);
            },
          ),
        );
      },
    );
  }

  // ========== FONCTIONS UTILITAIRES ==========

  /// Retourne le nom abrege du jour de la semaine
  String _getDayName(int weekday) {
    const days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    return days[weekday - 1];
  }

  /// Retourne le nom abrege du mois
  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Fev',
      'Mar',
      'Avr',
      'Mai',
      'Juin',
      'Juil',
      'Août',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  /// Formate la date selectionnee pour l'affichage
  String _formatSelectedDate() {
    if (_selectedDate == null) return '';
    final day = _selectedDate!.day;
    final month = _getMonthName(_selectedDate!.month);
    final year = _selectedDate!.year;
    return '$day $month $year';
  }
}

// ============================================================================
// WIDGET - EXPANSION TILE POUR AFFICHER LES PRODUITS D'UNE FACTURE
// ============================================================================
class _InvoiceExpansionTile extends StatefulWidget {
  final InvoiceModel invoice;

  const _InvoiceExpansionTile({required this.invoice});

  @override
  State<_InvoiceExpansionTile> createState() => _InvoiceExpansionTileState();
}

class _InvoiceExpansionTileState extends State<_InvoiceExpansionTile> {
  // Map pour stocker l'etat des checkboxes (ID de l'item -> bool)
  final Map<int, bool> _checkedItems = {};

  void _showInvoiceDetails(InvoiceModel invoice) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: InvoiceDetailsDialog(invoice: invoice),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      shape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
      childrenPadding: EdgeInsets.zero,

      // ========== LIGNE PRINCIPALE (resume de la facture) ==========
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: widget.invoice.isCancelled
              ? Colors.red.withOpacity(0.1)
              : AppColors.primary600.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          widget.invoice.isCancelled ? LucideIcons.fileX : LucideIcons.fileCheck,
          color: widget.invoice.isCancelled ? Colors.red : AppColors.primary600,
          size: 20,
        ),
      ),

      title: Row(
        children: [
          Text(
            "Facture #${widget.invoice.invoiceNumber}",
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          if (widget.invoice.isCancelled) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'ANNULeE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                ),
              ),
            ),
          ],
        ],
      ),

      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormatter.formatTimeAgo(widget.invoice.createdAt),
            style: const TextStyle(color: AppColors.slate500, fontSize: 12),
          ),
          // ── NOUVEAU : client et vendeur ──────────────────────
          Row(
            children: [
              if (widget.invoice.client != null && widget.invoice.client!.isNotEmpty) ...[
                Icon(LucideIcons.user, size: 11, color: AppColors.slate400),
                const SizedBox(width: 3),
                Text(
                  widget.invoice.client!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.slate500,
                  ),
                ),
                const SizedBox(width: 10),
              ],
              if (widget.invoice.vendeur != null && widget.invoice.vendeur!.isNotEmpty) ...[
                Icon(LucideIcons.briefcase, size: 11, color: AppColors.slate400),
                const SizedBox(width: 3),
                Text(
                  widget.invoice.vendeur!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.slate500,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),

      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ShadButton.link(
            onPressed: () => _showInvoiceDetails(widget.invoice),
            hoverBackgroundColor: AppColors.primary100.withOpacity(0.5),
            foregroundColor: AppColors.primary600,
            hoverForegroundColor: AppColors.primary600,
            child: Row(
              children: [
                Icon(LucideIcons.eye),
                SizedBox(
                  width: 10,
                ),
                Text(
                  "Voir",
                  style: const TextStyle(fontWeight: FontWeight.w300),
                ),
              ],
            ),
          ),
          Text(
            "${widget.invoice.total.toInt()} F",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(LucideIcons.chevronDown, size: 20),
        ],
      ),

      // ========== CONTENU eTENDU (liste des produits avec checkboxes) ==========
      children: [
        FutureBuilder<List<InvoiceItemModel>>(
          future: InvoiceItemService().getItems(widget.invoice.id),
          builder: (context, snapshot) {
            // etat de chargement
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Container(
                padding: const EdgeInsets.all(20),
                child: const Center(child: CircularProgressIndicator()),
              );
            }

            // Erreur de chargement
            if (snapshot.hasError) {
              return Container(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    'Erreur de chargement',
                    style: TextStyle(color: Colors.red.shade600),
                  ),
                ),
              );
            }

            final items = snapshot.data ?? [];

            // Aucun produit
            if (items.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                color: AppColors.slate50.withOpacity(0.5),
                child: const Center(
                  child: Text(
                    'Aucun article',
                    style: TextStyle(color: AppColors.slate500),
                  ),
                ),
              );
            }

            // Liste des produits avec checkboxes
            return Container(
              padding: const EdgeInsets.all(20),
              color: AppColors.slate50.withOpacity(0.5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Titre de la section

                  // Liste des articles avec checkboxes
                  ...items.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    final itemKey = item.hashCode; // Utiliser hashCode comme cle unique

                    // Initialiser la checkbox si elle n'existe pas
                    _checkedItems.putIfAbsent(itemKey, () => false);

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          // Quantite
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              "${item.quantity.toInt()}x",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary600,
                                fontSize: 13,
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Nom du produit
                          Expanded(
                            child: Text(
                              item.productName,
                              style: TextStyle(
                                fontSize: 14,
                                color: _checkedItems[itemKey]!
                                    ? AppColors.slate400
                                    : AppColors.slate900,
                                decoration:
                                    _checkedItems[itemKey]! ? TextDecoration.lineThrough : null,
                              ),
                            ),
                          ),

                          // Prix unitaire
                          Text(
                            "${item.price.toInt()} F",
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.slate500,
                              decoration:
                                  _checkedItems[itemKey]! ? TextDecoration.lineThrough : null,
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Total
                          Text(
                            "${item.total.toInt()} F",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: AppColors.primary500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  /// Widget : Indicateur de progression des checkboxes
  Widget _buildProgressIndicator(int totalItems) {
    final checkedCount = _checkedItems.values.where((v) => v).length;
    final isComplete = checkedCount == totalItems && totalItems > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isComplete ? Colors.green.shade100 : AppColors.slate100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isComplete ? LucideIcons.circleCheck : LucideIcons.circle,
            size: 14,
            color: isComplete ? Colors.green.shade600 : AppColors.slate500,
          ),
          const SizedBox(width: 4),
          Text(
            '$checkedCount/$totalItems',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isComplete ? Colors.green.shade700 : AppColors.slate600,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// DIALOG - DeTAILS DE LA FACTURE
// ============================================================================
class InvoiceDetailsDialog extends StatefulWidget {
  final InvoiceModel invoice;

  const InvoiceDetailsDialog({
    super.key,
    required this.invoice,
  });

  @override
  State<InvoiceDetailsDialog> createState() => _InvoiceDetailsDialogState();
}

class _InvoiceDetailsDialogState extends State<InvoiceDetailsDialog> {
  List<InvoiceItemModel> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadItems());
  }

  /// Charge les articles de la facture
  Future<void> _loadItems() async {
    try {
      await context.read<InvoiceItemProvider>().loadItems(widget.invoice.id);
      if (mounted) {
        final items = context.read<InvoiceItemProvider>().items;
        setState(() {
          _items = items;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Annule la facture apres confirmation
  Future<void> _cancelInvoice() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ShadDialog(
        title: const Text('Annuler la facture'),
        description: const Text(
          'Cette action est irreversible. Le stock ne sera pas remis à jour.',
        ),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Non'),
          ),
          ShadButton(
            onPressed: () => Navigator.pop(context, true),
            backgroundColor: Colors.red,
            child: const Text('Oui, annuler'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await context.read<InvoiceProvider>().cancelInvoice(widget.invoice.id);

        if (mounted) {
          Navigator.pop(context); // Fermer le dialog des details
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Facture annulee'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Erreur: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 700,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          _buildHeader(),
          // ── NOUVEAU : client et vendeur ──────────────────────────────
          if (widget.invoice.client != null && widget.invoice.client!.isNotEmpty ||
              widget.invoice.vendeur != null && widget.invoice.vendeur!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                if (widget.invoice.client != null && widget.invoice.client!.isNotEmpty)
                  _InfoChip(
                    icon: LucideIcons.user,
                    label: widget.invoice.client!,
                    color: AppColors.primary600,
                  ),
                if (widget.invoice.vendeur != null && widget.invoice.vendeur!.isNotEmpty)
                  _InfoChip(
                    icon: LucideIcons.briefcase,
                    label: widget.invoice.vendeur!,
                    color: AppColors.slate600,
                  ),
              ],
            ),
          ],

          // Content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Statut annule
                  if (widget.invoice.isCancelled) _buildCancelledBanner(),

                  // Liste des articles
                  _buildItemsList(),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // Footer
          _buildFooter(),
        ],
      ),
    );
  }

  /// Widget : En-tête du dialog
  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        border: BoxBorder.fromSTEB(
          bottom: BorderSide(width: 1, color: AppColors.slate100),
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        color: AppColors.slate50,
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Detail de la vente',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slate700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "#${widget.invoice.invoiceNumber} ${DateFormatter.formatRelativeDate(widget.invoice.createdAt)}",
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.slate500,
                ),
              ),
            ],
          ),
          Row(
            children: [
              if (context.read<AuthProvider>().currentUser?.role == UserRole.admin)
                if (!widget.invoice.isCancelled)
                  IconButton(
                    onPressed: _cancelInvoice,
                    icon: Icon(LucideIcons.circleX, color: Colors.red.shade600),
                    tooltip: 'Annuler',
                  ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(LucideIcons.x, color: AppColors.slate400),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Widget : Banniere "Facture annulee"
  Widget _buildCancelledBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.circleAlert, color: Colors.red.shade600),
          const SizedBox(width: 12),
          Text(
            'Cette facture a ete annulee',
            style: TextStyle(
              color: Colors.red.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Widget : Liste des articles
  Widget _buildItemsList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'Aucun article',
            style: TextStyle(color: AppColors.slate500),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.slate200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: _items.map((item) => _ItemRow(item: item)).toList(),
      ),
    );
  }

  /// Widget : Footer avec actions
  Widget _buildFooter() {
    return Container(
      decoration: BoxDecoration(
        border: BoxBorder.fromSTEB(
          top: BorderSide(width: 1, color: AppColors.slate100),
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        color: AppColors.slate50,
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Bouton Imprimer
          ShadButton.outline(
            onPressed: () async {
              debugPrint('🖨️ Ouverture du PDF...');
              await context.read<CompanyProvider>().loadData();
              final company = context.read<CompanyProvider>().company;
              final networkService = context.read<NetworkService>();
              await InvoicePrintService.saveAndOpenInvoice(
                invoice: widget.invoice,
                items: _items,
                company: company,
                networkService: networkService,
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Colors.blueAccent,
                    content: Text('Facture imprimee !!'),
                  ),
                );
              }
            },
            leading: const Icon(LucideIcons.printer, size: 16),
            child: const Text('Imprimer'),
          ),

          const SizedBox(width: 12),

          // Total
          const Text(
            "Total Paye ",
            style: TextStyle(color: AppColors.slate400),
          ),
          Text(
            "${widget.invoice.total}",
            style: const TextStyle(
              color: AppColors.primary500,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// WIDGET - LIGNE D'ARTICLE
// ============================================================================
class _ItemRow extends StatelessWidget {
  final InvoiceItemModel item;

  const _ItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.slate100),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Nom du produit
          Text(
            item.productName,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.slate600,
            ),
          ),

          // Quantite
          Text(
            '${item.quantity.toInt()} ',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.slate500,
            ),
          ),

          // Prix unitaire
          Text(
            ' ${item.price.toStringAsFixed(0)} FCFA',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.slate500,
            ),
          ),

          // Total
          Text(
            '${item.total.toStringAsFixed(0)} FCFA',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchFieldChip extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  const _SearchFieldChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary600 : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            color: selected ? Colors.white : AppColors.slate500,
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
