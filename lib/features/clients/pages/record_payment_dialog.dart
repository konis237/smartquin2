import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_debt_model.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/common/models/client_payment_model.dart';
import 'package:flutter_application_1/common/repositories/client_debt_provider.dart';
import 'package:flutter_application_1/common/repositories/client_payment_provider.dart';
import 'package:flutter_application_1/common/repositories/client_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class RecordPaymentDialog extends StatefulWidget {
  final ClientModel client;
  final ClientDebtModel? specificDebt;

  const RecordPaymentDialog({
    super.key,
    required this.client,
    this.specificDebt,
  });

  @override
  State<RecordPaymentDialog> createState() => _RecordPaymentDialogState();
}

class _RecordPaymentDialogState extends State<RecordPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();
  final _notesController = TextEditingController();
  void cleanInput() {
    _amountController.clear();
    _referenceController.clear();
    _notesController.clear();
  }

  final PaymentMethod _method = PaymentMethod.cash;
  DateTime _paymentDate = DateTime.now();
  final String _receivedBy = 'CLARENCE';
  int? _selectedDebtId;
  bool _autoDistribute = true;

  @override
  void initState() {
    super.initState();
    if (widget.specificDebt != null) {
      _selectedDebtId = widget.specificDebt!.id;
      _autoDistribute = false;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 200),
      height: 500,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête
              Text('Enregistrer Paiement',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate700)),
              SizedBox(height: 10),

              // Info client
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Montant", style: TextStyle(color: AppColors.slate700)),
                    SizedBox(
                      height: 4,
                    ),
                    ShadInput(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: ShadDecoration(
                          color: AppColors.slate50,
                          secondaryBorder: ShadBorder.none,
                          secondaryFocusedBorder: ShadBorder.all(
                            color: AppColors.primary500,
                            width: 2,
                          )),
                    ),
                  ],
                ),
              ),

              // Methode

              // Reference

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Reference", style: TextStyle(color: AppColors.slate700)),
                    SizedBox(
                      height: 4,
                    ),
                    ShadInput(
                      controller: _referenceController,
                      keyboardType: TextInputType.number,
                      decoration: ShadDecoration(
                          color: AppColors.slate50,
                          secondaryBorder: ShadBorder.none,
                          secondaryFocusedBorder: ShadBorder.all(
                            color: AppColors.primary500,
                            width: 2,
                          )),
                    ),
                  ],
                ),
              ),

              Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Date", style: TextStyle(color: AppColors.slate700)),
                        SizedBox(
                          height: 4,
                        ),
                        ShadDatePicker(
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _paymentDate = value);
                            }
                          },
                          closeOnSelection: true,
                        ),
                      ])),

              // Date

              // Notes
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Notes", style: TextStyle(color: AppColors.slate700)),
                    SizedBox(
                      height: 4,
                    ),
                    ShadTextarea(
                      controller: _notesController,
                      decoration: ShadDecoration(
                          color: AppColors.slate50,
                          secondaryBorder: ShadBorder.none,
                          secondaryFocusedBorder: ShadBorder.all(
                            color: AppColors.primary500,
                            width: 2,
                          )),
                    ),
                  ],
                ),
              ),

              // Boutons
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ShadButton(
                  width: double.infinity,
                  backgroundColor: AppColors.blue600,
                  onPressed: _submit,
                  child: Text('Enregistrer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

// 1. Ajoute cette variable en haut de ta classe _RecordPaymentDialogState
  bool _isSaving = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSaving) return; // Empêche les clics multiples (evite Isar nesting error)

    setState(() => _isSaving = true);

    try {
      final amount = double.parse(_amountController.text);

      final payment = ClientPaymentModel()
        ..clientId = widget.client.id
        ..clientName = StringSanitizer.sanitize(widget.client.name)!
        ..debtId = _autoDistribute ? null : _selectedDebtId
        ..amount = amount
        ..method = _method
        ..referenceNumber = StringSanitizer.sanitize(_referenceController.text)!
        ..paymentDate = _paymentDate
        ..receivedBy = _receivedBy
        ..notes = StringSanitizer.sanitize(_notesController.text)!;

      // Appel au provider
      final success = await context.read<ClientPaymentProvider>().recordPayment(payment);

      // Verification de securite indispensable apres un await
      if (!mounted) return;

      if (success) {
        // Rafraîchissement des donnees
        context.read<ClientProvider>().loadClient(widget.client.id);
        context.read<ClientDebtProvider>().loadClientDebts(widget.client.id);
        // Notifier les listeners pour rafraîchir les rapports
        context.read<ClientPaymentProvider>().notifyPaymentRecorded();
        // On affiche le succes
        // ✅ Notifier
        context.read<ClientPaymentProvider>().notifyPaymentRecorded();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Paiement enregistre avec succes'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        cleanInput();

        // On propose l'impression (dans un nouveau micro-task pour laisser le temps au Navigator de respirer)
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Erreur lors de l\'enregistrement'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint("Erreur critique: $e");
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}
