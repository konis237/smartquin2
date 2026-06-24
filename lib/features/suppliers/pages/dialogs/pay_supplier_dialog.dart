import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_payment_model.dart';
import 'package:flutter_application_1/common/models/supplier_debt_model.dart';
import 'package:flutter_application_1/common/models/supplier_model.dart';
import 'package:flutter_application_1/common/models/supplier_payment_model.dart';
import 'package:flutter_application_1/common/repositories/supplier_debt_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_payment_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class PaySupplierDialog extends StatefulWidget {
  final SupplierModel supplier;
  final SupplierDebtModel? specificDebt;

  const PaySupplierDialog({
    super.key,
    required this.supplier,
    this.specificDebt,
  });

  @override
  State<PaySupplierDialog> createState() => _PaySupplierDialogState();
}

class _PaySupplierDialogState extends State<PaySupplierDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();
  final _notesController = TextEditingController();

  final PaymentMethod _method = PaymentMethod.bankTransfer;
  DateTime _paymentDate = DateTime.now();
  final String _paidBy = 'CLARENCE';
  int? _selectedDebtId;
  bool _autoDistribute = true;

  @override
  void initState() {
    super.initState();
    if (widget.specificDebt != null) {
      _selectedDebtId = widget.specificDebt!.id;
      _autoDistribute = false;
      _amountController.text = widget.specificDebt!.remainingAmount.toString();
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

              // Info fournisseur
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

  final bool _isSaving = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text);

    final payment = SupplierPaymentModel()
      ..supplierId = widget.supplier.id
      ..supplierName = widget.supplier.name
      ..debtId = _autoDistribute ? null : _selectedDebtId
      ..amount = amount
      ..method = _method
      ..referenceNumber = StringSanitizer.sanitize(
          _referenceController.text.isEmpty ? null : _referenceController.text)!
      ..paymentDate = _paymentDate
      ..paidBy = _paidBy
      ..notes =
          StringSanitizer.sanitize(_notesController.text.isEmpty ? null : _notesController.text)!;

    final success = await context.read<SupplierPaymentProvider>().recordPayment(payment);

    if (success) {
      context.read<SupplierProvider>().loadSupplier(widget.supplier.id);
      context.read<SupplierDebtProvider>().loadSupplierDebts(widget.supplier.id);

      // Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Paiement enregistre avec succes'), backgroundColor: Colors.green),
      );

      // Proposer d'imprimer le reçu
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de l\'enregistrement'), backgroundColor: Colors.red),
      );
    }
  }

  IconData _getPaymentMethodIcon(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return Icons.money;
      case PaymentMethod.mobileMoney:
        return Icons.phone_android;
      case PaymentMethod.check:
        return Icons.receipt;
      case PaymentMethod.bankTransfer:
        return Icons.account_balance;
      case PaymentMethod.other:
        return Icons.payment;
    }
  }

  String _getPaymentMethodLabel(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return 'Especes';
      case PaymentMethod.mobileMoney:
        return 'Mobile Money';
      case PaymentMethod.check:
        return 'Cheque';
      case PaymentMethod.bankTransfer:
        return 'Virement bancaire';
      case PaymentMethod.other:
        return 'Autre';
    }
  }

  String _formatMoney(double amount) => '${amount.toStringAsFixed(0)} F';
  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}
