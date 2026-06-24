import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/delivery_note_model.dart';
import 'package:flutter_application_1/common/repositories/delivery_note_provider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/features/orders/pages/add_delivery_note_page.dart';
import 'package:flutter_application_1/features/orders/pages/edit_delivery_note_page.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class DeliveryNoteListPage extends StatelessWidget {
  const DeliveryNoteListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Gestion des Bons de Livraison",
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate700,
                  ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Gerez les bordereaux de livraison et suivez les livraisons.',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.slate400,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(child: DeliveryNoteListContent()),
          ],
        ),
      ),
    );
  }
}

class DeliveryNoteListContent extends StatefulWidget {
  const DeliveryNoteListContent({super.key});

  @override
  State<DeliveryNoteListContent> createState() => _DeliveryNoteListContentState();
}

class _DeliveryNoteListContentState extends State<DeliveryNoteListContent> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  DeliveryStatus? _filterStatus;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<DeliveryNoteProvider>().loadAllDeliveryNotes());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: AddDeliveryNotePage(),
      ),
    );
  }

  void _showEditDialog(DeliveryNoteModel deliveryNote) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: EditDeliveryNotePage(deliveryNote: deliveryNote),
      ),
    );
  }

  Future<void> _deleteDeliveryNote(DeliveryNoteModel deliveryNote) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ShadDialog(
        title: const Text('Supprimer le bon de livraison'),
        description:
            Text('Voulez-vous vraiment supprimer le bon "${deliveryNote.deliveryNumber}" ?'),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ShadButton(
            onPressed: () => Navigator.pop(context, true),
            backgroundColor: Colors.red,
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await context.read<DeliveryNoteProvider>().deleteDeliveryNote(deliveryNote.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Bon de livraison supprime'),
              backgroundColor: Colors.green,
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

  List<DeliveryNoteModel> _filterDeliveryNotes(List<DeliveryNoteModel> notes) {
    var filtered = notes;

    // Filtrer par recherche
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((note) {
        final query = _searchQuery.toLowerCase();
        return note.deliveryNumber.toLowerCase().contains(query) ||
            note.deliveredTo.toLowerCase().contains(query);
      }).toList();
    }

    // Filtrer par statut
    if (_filterStatus != null) {
      filtered = filtered.where((note) => note.status == _filterStatus).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return ShadCard(
      backgroundColor: Colors.white,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          // ═══════════════════════════════════════════════════════════
          // BARRE DE RECHERCHE ET FILTRES
          // ═══════════════════════════════════════════════════════════
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                // Recherche
                SizedBox(
                  width: 300,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Rechercher...',
                      prefixIcon: Icon(LucideIcons.search, color: AppColors.slate400),
                      filled: true,
                      fillColor: AppColors.slate50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                  ),
                ),
                const SizedBox(width: 12),

                // Filtre par statut
                SizedBox(
                  width: 200,
                  child: DropdownButtonFormField<DeliveryStatus?>(
                    initialValue: _filterStatus,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.slate50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    hint: Text('Tous les statuts'),
                    items: [
                      DropdownMenuItem(value: null, child: Text('Tous')),
                      DropdownMenuItem(
                        value: DeliveryStatus.pending,
                        child: Text('En attente'),
                      ),
                      DropdownMenuItem(
                        value: DeliveryStatus.delivered,
                        child: Text('Livre'),
                      ),
                      DropdownMenuItem(
                        value: DeliveryStatus.cancelled,
                        child: Text('Annule'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() => _filterStatus = value);
                    },
                  ),
                ),

                Spacer(),

                // Bouton d'ajout
                ShadButton(
                  onPressed: _showAddDialog,
                  backgroundColor: AppColors.primary600,
                  hoverBackgroundColor: AppColors.primary500,
                  child: Row(
                    children: [
                      Icon(LucideIcons.plus, color: Colors.white),
                      SizedBox(width: 8),
                      Text('Nouveau Bon', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: AppColors.slate200),

          // ═══════════════════════════════════════════════════════════
          // TABLEAU DES BONS DE LIVRAISON
          // ═══════════════════════════════════════════════════════════
          Expanded(
            child: Consumer<DeliveryNoteProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return Center(child: CircularProgressIndicator());
                }

                if (provider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(LucideIcons.circleAlert, size: 64, color: Colors.red),
                        SizedBox(height: 16),
                        Text('Erreur: ${provider.error}', style: TextStyle(color: Colors.red)),
                        SizedBox(height: 16),
                        ShadButton(
                          onPressed: () => provider.loadAllDeliveryNotes(),
                          child: Text('Reessayer'),
                        ),
                      ],
                    ),
                  );
                }

                final filteredNotes = _filterDeliveryNotes(provider.deliveryNotes);

                if (filteredNotes.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _searchQuery.isEmpty ? LucideIcons.fileText : LucideIcons.search,
                          size: 64,
                          color: AppColors.slate400,
                        ),
                        SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty ? 'Aucun bon de livraison' : 'Aucun resultat',
                          style: TextStyle(fontSize: 18, color: AppColors.slate600),
                        ),
                        SizedBox(height: 8),
                        Text(
                          _searchQuery.isEmpty
                              ? 'Creez votre premier bon de livraison'
                              : 'Essayez une autre recherche',
                          style: TextStyle(color: AppColors.slate500),
                        ),
                        if (_searchQuery.isEmpty) ...[
                          SizedBox(height: 24),
                          ShadButton(
                            onPressed: _showAddDialog,
                            leading: Icon(LucideIcons.plus, size: 18),
                            child: Text('Creer un bon'),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return SingleChildScrollView(
                  child: SizedBox(
                    height: 100,
                    width: double.infinity,
                    child: ShadTable.list(
                      header: [
                        ShadTableCell.header(child: Text('N° Bon')),
                        ShadTableCell.header(child: Text('Livre à')),
                        ShadTableCell.header(child: Text('Statut')),
                        ShadTableCell.header(child: Text('Date')),
                        ShadTableCell.header(
                          alignment: Alignment.centerRight,
                          child: Text('Actions'),
                        ),
                      ],
                      columnSpanExtent: (index) {
                        if (index == 0) return const FixedTableSpanExtent(150);
                        if (index == 1) return const FixedTableSpanExtent(200);
                        if (index == 2) return const FixedTableSpanExtent(180);
                        if (index == 3) return const FixedTableSpanExtent(250);
                        if (index == 4) return const FixedTableSpanExtent(120);
                        if (index == 5) return const FixedTableSpanExtent(150);
                        if (index == 6) return const FixedTableSpanExtent(150);
                        return null;
                      },
                      children: filteredNotes.map((note) {
                        return [
                          // N° Bon
                          ShadTableCell(
                            child: Text(
                              note.deliveryNumber,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary600,
                              ),
                            ),
                          ),

                          // Livre à
                          ShadTableCell(
                            child: Text(
                              note.deliveredTo,
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ),
                          // date à

                          // Livreur

                          // Statut
                          ShadTableCell(
                            child: _buildStatusBadge(note.status),
                          ),
                          ShadTableCell(
                            child: Text(
                              _formatDate(note.createdAt),
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ),
                          // Actions
                          ShadTableCell(
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                ShadButton.ghost(
                                  onPressed: () => _showEditDialog(note),
                                  size: ShadButtonSize.sm,
                                  leading: Icon(
                                    LucideIcons.squarePen,
                                    size: 16,
                                    color: AppColors.primary600,
                                  ),
                                ),
                                SizedBox(width: 8),
                                ShadButton.ghost(
                                  onPressed: () => _deleteDeliveryNote(note),
                                  size: ShadButtonSize.sm,
                                  leading: Icon(
                                    LucideIcons.trash2,
                                    size: 16,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ];
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  Widget _buildStatusBadge(DeliveryStatus status) {
    Color bgColor;
    Color textColor;
    String label;
    IconData icon;

    switch (status) {
      case DeliveryStatus.pending:
        bgColor = Colors.orange.shade50;
        textColor = Colors.orange.shade700;
        label = 'En attente';
        icon = LucideIcons.clock;
        break;
      case DeliveryStatus.delivered:
        bgColor = Colors.green.shade50;
        textColor = Colors.green.shade700;
        label = 'Livre';
        icon = LucideIcons.circleCheck;
        break;
      case DeliveryStatus.cancelled:
        bgColor = Colors.red.shade50;
        textColor = Colors.red.shade700;
        label = 'Annule';
        icon = LucideIcons.circleX;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
