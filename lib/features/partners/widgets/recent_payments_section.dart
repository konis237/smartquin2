import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/repositories/company_provider.dart';
import 'package:flutter_application_1/common/repositories/partnerProvider.dart';
import 'package:flutter_application_1/services/isar/partnerPaymentProvider.dart';
import 'package:flutter_application_1/services/pdf/partner_payment_print_service.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class RecentPaymentsSection extends StatefulWidget {
  final int partnerId;

  const RecentPaymentsSection({
    super.key,
    required this.partnerId,
  });

  @override
  State<RecentPaymentsSection> createState() => _RecentPaymentsSectionState();
}

class _RecentPaymentsSectionState extends State<RecentPaymentsSection> {
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  // ⭐ AJOUTEZ CETTE MeTHODE
  @override
  void didUpdateWidget(RecentPaymentsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Recharger si le partnerId a change
    if (oldWidget.partnerId != widget.partnerId) {
      _loadPayments();
    }
  }

  Future<void> _loadPayments() async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PartnerPaymentProvider>().loadPartnerPayments(widget.partnerId);
        context.read<CompanyProvider>();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = context.watch<PartnerPaymentProvider>();
    final payments = paymentProvider.payments;
    final displayPayments = _showAll ? payments : payments.take(5).toList();

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Versements',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (payments.length > 5)
                  TextButton(
                    onPressed: () => setState(() => _showAll = !_showAll),
                    child: Text(_showAll ? 'Voir moins' : 'Voir tout (${payments.length})'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (paymentProvider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (payments.isEmpty)
              _buildEmptyState()
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: displayPayments.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final payment = displayPayments[index];
                  return _buildPaymentItem(payment);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentItem(PartnerPaymentModel payment) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Column(
        children: [
          IconButton(
            icon: const Icon(Icons.visibility, size: 20),
            onPressed: () => _showPaymentDetails(payment),
            tooltip: 'Voir details',
          ),
        ],
      ),
      title: Text(
        payment.numeroRecu,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(dateFormat.format(payment.date)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: _getPaymentModeColor(payment.modePaiement).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _getPaymentModeLabel(payment.modePaiement),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: _getPaymentModeColor(payment.modePaiement),
              ),
            ),
          ),
          // ========================================
// Dans RecentPaymentsSection (document 6)
// ========================================

// Remplacez le bouton de suppression par celui-ci :
          ShadButton.destructive(
            child: const Text('Supprimer'),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Confirmer la suppression'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Êtes-vous sûr de vouloir annuler ce versement ?'),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.orange[200]!),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.warning_amber, size: 16, color: Colors.orange),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Cette action va restaurer la dette du partenaire',
                                style: TextStyle(fontSize: 12, color: Colors.orange),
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
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Confirmer la suppression'),
                    ),
                  ],
                ),
              );

              if (confirm == true && mounted) {
                // ⭐ Afficher un loader pendant la suppression
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(
                    child: CircularProgressIndicator(),
                  ),
                );

                try {
                  final success =
                      await context.read<PartnerPaymentProvider>().deletePayment(payment.id);

                  // ⭐ Fermer le loader
                  if (mounted) Navigator.pop(context);

                  if (success && mounted) {
                    // ⭐ Recharger les donnees du partenaire
                    await context.read<PartnerProvider>().loadPartners();

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Versement annule avec succes'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } else if (mounted) {
                    final error = context.read<PartnerPaymentProvider>().errorMessage;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(error ?? 'Erreur lors de la suppression'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } catch (e) {
                  // ⭐ Fermer le loader en cas d'erreur
                  if (mounted) Navigator.pop(context);

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Erreur: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              }
            },
          )
        ],
      ),
      trailing: Text(
        currencyFormat.format(payment.montant),
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
          color: Colors.green,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.payment_outlined, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              'Aucun versement',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Color _getPaymentModeColor(PaymentMode mode) {
    switch (mode) {
      case PaymentMode.especes:
        return Colors.green;
      case PaymentMode.cheque:
        return Colors.blue;
      case PaymentMode.virement:
        return Colors.purple;
      case PaymentMode.mobileMoney:
        return Colors.orange;
    }
  }

  String _getPaymentModeLabel(PaymentMode mode) {
    switch (mode) {
      case PaymentMode.especes:
        return 'ESPeCES';
      case PaymentMode.cheque:
        return 'CHeQUE';
      case PaymentMode.virement:
        return 'VIREMENT';
      case PaymentMode.mobileMoney:
        return 'MOBILE MONEY';
    }
  }

  void _showPaymentDetails(PartnerPaymentModel payment) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reçu ${payment.numeroRecu}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Date', dateFormat.format(payment.date)),
            _buildDetailRow('Montant', currencyFormat.format(payment.montant)),
            _buildDetailRow('Mode de paiement', _getPaymentModeLabel(payment.modePaiement)),
            if (payment.reference != null) _buildDetailRow('Reference', payment.reference!),
            const Divider(),
            _buildDetailRow('Solde avant', currencyFormat.format(payment.soldeAvant)),
            _buildDetailRow('Solde apres', currencyFormat.format(payment.soldeApres)),
            const Divider(),
            _buildDetailRow('Encaisse par', payment.userName ?? 'N/A'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              try {
                final partenaire =
                    await context.read<PartnerProvider>().getPartnerById(payment.partnerId);
                final company = context.read<CompanyProvider>().company;
                final networkService = context.read<NetworkService>();

                await PartnerPaymentPrintService.saveAndOpenReceipt(
                  payment: payment,
                  partner: partenaire!,
                  company: company,
                  networkService: networkService,
                );

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Reçu prêt pour l\'impression'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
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
            label: const Text('Imprimer'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: const TextStyle(color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
