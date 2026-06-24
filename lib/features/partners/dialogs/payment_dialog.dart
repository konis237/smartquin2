import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/models/partner_payment_model.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/common/repositories/company_provider.dart';
import 'package:flutter_application_1/common/repositories/partnerProvider.dart';
import 'package:flutter_application_1/services/isar/partnerPaymentProvider.dart';
import 'package:flutter_application_1/services/pdf/partner_payment_print_service.dart';
import 'package:flutter_application_1/services/sync/network_service.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class PaymentDialog extends StatefulWidget {
  final PartnerModel partner;

  const PaymentDialog({super.key, required this.partner});

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _montantController = TextEditingController();
  final _referenceController = TextEditingController();

  PaymentMode _selectedMode = PaymentMode.especes;
  bool _isLoading = false;

  @override
  void dispose() {
    _montantController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);

    return AlertDialog(
      title: const Text('Enregistrer un versement'),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Informations du partenaire
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.blue,
                            child: Text(
                              widget.partner.nom[0].toUpperCase(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.partner.nom,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  widget.partner.telephone,
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Montant
                TextFormField(
                  controller: _montantController,
                  decoration: const InputDecoration(
                    labelText: 'Montant *',
                    prefixIcon: Icon(Icons.attach_money),
                    border: OutlineInputBorder(),
                    suffixText: 'FCFA',
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Le montant est obligatoire';
                    }
                    final montant = double.tryParse(value);
                    if (montant == null || montant <= 0) {
                      return 'Montant invalide';
                    }
                    // Supprimez la validation qui bloquait les depôts au-delà de la dette
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Mode de paiement
                DropdownButtonFormField<PaymentMode>(
                  initialValue: _selectedMode,
                  decoration: const InputDecoration(
                    labelText: 'Mode de paiement',
                    prefixIcon: Icon(Icons.payment),
                    border: OutlineInputBorder(),
                  ),
                  items: PaymentMode.values.map((mode) {
                    return DropdownMenuItem(
                      value: mode,
                      child: Row(
                        children: [
                          Icon(_getPaymentModeIcon(mode), size: 20),
                          const SizedBox(width: 8),
                          Text(_getPaymentModeLabel(mode)),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedMode = value);
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Reference (si necessaire)
                if (_selectedMode != PaymentMode.especes)
                  TextFormField(
                    controller: _referenceController,
                    decoration: InputDecoration(
                      labelText: 'Reference ${_getReferenceLabel(_selectedMode)}',
                      prefixIcon: const Icon(Icons.receipt_long),
                      border: const OutlineInputBorder(),
                      hintText: _getReferencePlaceholder(_selectedMode),
                    ),
                    validator: (value) {
                      if (_selectedMode != PaymentMode.especes) {
                        if (value == null || value.trim().isEmpty) {
                          return 'La reference est obligatoire';
                        }
                      }
                      return null;
                    },
                  ),

                // Calcul du nouveau solde
              ],
            ),
          ),
        ),
      ),
      actions: [
        ShadButton.outline(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ShadButton(
          onPressed: _isLoading ? null : _savePayment,
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Enregistrer'),
        ),
      ],
    );
  }

  IconData _getPaymentModeIcon(PaymentMode mode) {
    switch (mode) {
      case PaymentMode.especes:
        return Icons.money;
      case PaymentMode.cheque:
        return Icons.receipt;
      case PaymentMode.virement:
        return Icons.account_balance;
      case PaymentMode.mobileMoney:
        return Icons.phone_android;
    }
  }

  String _getPaymentModeLabel(PaymentMode mode) {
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

  String _getReferenceLabel(PaymentMode mode) {
    switch (mode) {
      case PaymentMode.especes:
        return '';
      case PaymentMode.cheque:
        return 'du cheque';
      case PaymentMode.virement:
        return 'du virement';
      case PaymentMode.mobileMoney:
        return 'de la transaction';
    }
  }

  String _getReferencePlaceholder(PaymentMode mode) {
    switch (mode) {
      case PaymentMode.especes:
        return '';
      case PaymentMode.cheque:
        return 'Ex: CHQ123456';
      case PaymentMode.virement:
        return 'Ex: VIR789012';
      case PaymentMode.mobileMoney:
        return 'Ex: MM-2024-001';
    }
  }

  Future<void> _savePayment() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final paymentProvider = context.read<PartnerPaymentProvider>();
    final partnerProvider = context.read<PartnerProvider>();
    final user = context.read<AuthProvider>().currentUser;

    final montant = double.parse(_montantController.text);
    final reference =
        _selectedMode == PaymentMode.especes ? null : _referenceController.text.trim();

    final payment = await paymentProvider.createPayment(
      partnerId: widget.partner.id,
      partnerName: widget.partner.nom,
      montant: montant,
      modePaiement: _selectedMode,
      reference: reference,
      userId: user!.id,
      userName: user.name,
    );

    if (!mounted) return;

    if (payment != null) {
      await partnerProvider.loadPartners();

      // Sauvegarder tout ce dont on a besoin AVANT de fermer
      final company = context.read<CompanyProvider>().company;
      final networkService = context.read<NetworkService>();
      final navigator = Navigator.of(context);
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      final partner = await partnerProvider.getPartnerById(widget.partner.id);

      // Mettre à jour le partenaire sélectionné
      if (partnerProvider.selectedPartner != null) {
        partnerProvider.selectPartner(partnerProvider.selectedPartner!);
      }

      // Fermer le dialog de paiement
      navigator.pop();

      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text('Versement enregistré avec succès'),
          backgroundColor: Colors.green,
        ),
      );

      // Afficher le dialog d'impression avec les références sauvegardées
      if (partner != null) {
        showDialog(
          context: navigator.context,
          builder: (ctx) => AlertDialog(
            title: const Text('Versement enregistré'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 64),
                const SizedBox(height: 16),
                Text(
                  'Reçu N° ${payment.numeroRecu}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                const Text('Voulez-vous imprimer le reçu ?'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Plus tard'),
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  try {
                    await PartnerPaymentPrintService.saveAndOpenReceipt(
                      payment: payment,
                      partner: partner,
                      company: company,
                      networkService: networkService,
                    );
                    scaffoldMessenger.showSnackBar(
                      const SnackBar(
                        content: Text('Reçu prêt pour l\'impression'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } catch (e) {
                    scaffoldMessenger.showSnackBar(
                      SnackBar(
                        content: Text('Erreur impression: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.print),
                label: const Text('Imprimer'),
              ),
            ],
          ),
        );
      }
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(paymentProvider.errorMessage ?? 'Erreur lors de l\'enregistrement'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showPrintDialog(PartnerPaymentModel payment) async {
    // Recuperer le partenaire
    final partner = await context.read<PartnerProvider>().getPartnerById(widget.partner.id);

    if (!mounted || partner == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Versement enregistre'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              'Reçu N° ${payment.numeroRecu}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            const Text('Voulez-vous imprimer le reçu ?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.read<PartnerProvider>().selectPartner(partner);
              Navigator.pop(context);
            },
            child: const Text('Plus tard'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              context.read<PartnerProvider>().selectPartner(partner);
              Navigator.pop(context);
              final company = context.read<CompanyProvider>().company;

              try {
                final networkService = context.read<NetworkService>();

                await PartnerPaymentPrintService.saveAndOpenReceipt(
                  payment: payment,
                  partner: partner,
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
}
