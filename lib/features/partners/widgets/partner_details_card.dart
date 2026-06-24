import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/repositories/partnerCreditSaleProvider.dart';
import 'package:flutter_application_1/common/repositories/partnerProvider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/features/partners/dialogs/account_statement_dialog.dart';
import 'package:flutter_application_1/features/partners/dialogs/add_edit_partner_dialog.dart';
import 'package:flutter_application_1/features/partners/dialogs/credit_sale_dialog.dart';
import 'package:flutter_application_1/features/partners/dialogs/payment_dialog.dart';
import 'package:flutter_application_1/services/isar/partnerPaymentProvider.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class PartnerDetailsCard extends StatefulWidget {
  final PartnerModel partner;

  const PartnerDetailsCard({
    super.key,
    required this.partner,
  });

  @override
  State<PartnerDetailsCard> createState() => _PartnerDetailsCardState();
}

class _PartnerDetailsCardState extends State<PartnerDetailsCard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final partnerProvider = context.read<PartnerProvider>();
    final salesProvider = context.read<PartnerCreditSaleProvider>();
    final paymentProvider = context.read<PartnerPaymentProvider>();

    await Future.wait([
      partnerProvider.loadPartners(),
      salesProvider.loadAllSales(),
      paymentProvider.loadAllPayments(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);
    final dateFormat = DateFormat('dd/MM/yyyy');
    final partnerProvider = context.read<PartnerProvider>();

    return ShadCard(
      border: ShadBorder.none,
      child: Padding(
        padding: const EdgeInsets.all(0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec actions
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: _getStatusColor(widget.partner.status),
                  child: Text(
                    widget.partner.nom.isNotEmpty ? widget.partner.nom[0].toUpperCase() : 'P',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.partner.nom,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(widget.partner.status).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getStatusLabel(widget.partner.status),
                          style: TextStyle(
                            color: _getStatusColor(widget.partner.status),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        _showEditDialog(context);
                        break;
                      case 'delete':
                        _showDeleteConfirmation(context, partnerProvider);
                        break;
                      case 'suspend':
                        _toggleStatus(context, partnerProvider);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20),
                          SizedBox(width: 8),
                          Text('Modifier'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'suspend',
                      child: Row(
                        children: [
                          Icon(
                            widget.partner.status == PartnerStatus.actif
                                ? Icons.block
                                : Icons.check_circle,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            widget.partner.status == PartnerStatus.actif ? 'Suspendre' : 'Activer',
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Supprimer', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const Divider(height: 32),

            // Informations de contact
            _buildInfoRow(Icons.phone, 'Telephone', widget.partner.telephone),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.location_on, 'Adresse', widget.partner.adresse),
            if (widget.partner.email != null && widget.partner.email!.isNotEmpty) ...[
              const SizedBox(height: 8),
              _buildInfoRow(Icons.email, 'Email', widget.partner.email!),
            ],
            const SizedBox(height: 8),
            _buildInfoRow(Icons.calendar_today, 'Membre depuis',
                dateFormat.format(widget.partner.dateCreation)),

            const Divider(height: 32),

            // Solde
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: widget.partner.solde > 0 ? Colors.red[50] : Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: widget.partner.solde > 0 ? Colors.red : Colors.green,
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.partner.solde.toString()),
                      Text(
                        widget.partner.solde > 0 ? 'DETTE ACTUELLE' : 'SITUATION',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: widget.partner.solde > 0 ? Colors.red : Colors.green,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.partner.solde > 0
                            ? currencyFormat.format(widget.partner.solde)
                            : 'À jour',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: widget.partner.solde > 0 ? Colors.red : Colors.green,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    widget.partner.solde > 0 ? Icons.warning : Icons.check_circle,
                    size: 48,
                    color: widget.partner.solde > 0 ? Colors.red : Colors.green,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Statistiques
            FutureBuilder<Map<String, dynamic>?>(
              future: partnerProvider.getPartnerStats(widget.partner.id),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final stats = snapshot.data!;
                return Row(
                  children: [
                    Expanded(
                      child: _buildStatBox(
                        'Achats',
                        '${stats['nombreAchats']}',
                        currencyFormat.format(stats['totalAchats']),
                        Icons.shopping_cart,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStatBox(
                        'Versements',
                        '${stats['nombreVersements']}',
                        currencyFormat.format(stats['totalVersements']),
                        Icons.payment,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildStatBox(
                        'Impayees',
                        '${stats['facturesImpayees']}',
                        'factures',
                        Icons.warning,
                        Colors.orange,
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 16),

            // Boutons d'action
            Row(
              children: [
                Expanded(
                  child: ShadButton(
                    onPressed: () => _showCreditSaleDialog(context),
                    leading: const Icon(Icons.shopping_bag),
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: const Text('Vente à credit'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ShadButton(
                    onPressed: () => _showPaymentDialog(context),
                    leading: const Icon(Icons.payment),
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: const Text('Versement'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showAccountStatementDialog(context),
                icon: const Icon(Icons.description),
                label: const Text('etat de compte'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            color: AppColors.slate400,
            fontSize: 14,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatBox(
    String title,
    String count,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                count,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(PartnerStatus status) {
    switch (status) {
      case PartnerStatus.actif:
        return Colors.green;
      case PartnerStatus.inactif:
        return Colors.grey;
      case PartnerStatus.suspendu:
        return Colors.red;
    }
  }

  String _getStatusLabel(PartnerStatus status) {
    switch (status) {
      case PartnerStatus.actif:
        return 'ACTIF';
      case PartnerStatus.inactif:
        return 'INACTIF';
      case PartnerStatus.suspendu:
        return 'SUSPENDU';
    }
  }

  void _showEditDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AddEditPartnerDialog(partner: widget.partner),
    );
  }

  void _showCreditSaleDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => CreditSaleDialog(partner: widget.partner),
    );
  }

  void _showPaymentDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => PaymentDialog(partner: widget.partner),
    );
  }

  void _showAccountStatementDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AccountStatementDialog(partner: widget.partner),
    );
  }

  void _showDeleteConfirmation(BuildContext context, PartnerProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Voulez-vous vraiment supprimer le partenaire "${widget.partner.nom}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await provider.deletePartner(widget.partner.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success ? 'Partenaire supprime avec succes' : 'Erreur lors de la suppression',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _toggleStatus(BuildContext context, PartnerProvider provider) async {
    final newStatus =
        widget.partner.status == PartnerStatus.actif ? PartnerStatus.suspendu : PartnerStatus.actif;

    widget.partner.status = newStatus;
    final success = await provider.updatePartner(widget.partner);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success ? 'Statut mis à jour' : 'Erreur lors de la mise à jour',
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }
}
