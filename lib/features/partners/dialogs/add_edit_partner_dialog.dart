import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/partner_model.dart';
import 'package:flutter_application_1/common/repositories/partnerProvider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class AddEditPartnerDialog extends StatefulWidget {
  final PartnerModel? partner;

  const AddEditPartnerDialog({super.key, this.partner});

  @override
  State<AddEditPartnerDialog> createState() => _AddEditPartnerDialogState();
}

class _AddEditPartnerDialogState extends State<AddEditPartnerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _adresseController = TextEditingController();
  final _emailController = TextEditingController();

  bool _isLoading = false;
  PartnerStatus _selectedStatus = PartnerStatus.actif;

  @override
  void initState() {
    super.initState();
    if (widget.partner != null) {
      _nomController.text = widget.partner!.nom;
      _telephoneController.text = widget.partner!.telephone;
      _adresseController.text = widget.partner!.adresse;
      _emailController.text = widget.partner!.email ?? '';
      _selectedStatus = widget.partner!.status;
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _telephoneController.dispose();
    _adresseController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.partner != null;

    return AlertDialog(
      title: Text(isEdit ? 'Modifier le partenaire' : 'Nouveau partenaire'),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nomController,
                  decoration: const InputDecoration(
                    labelText: 'Nom / Raison sociale *',
                    labelStyle: TextStyle(color: AppColors.slate500),
                    prefixIcon: Icon(
                      Icons.person,
                      color: AppColors.slate500,
                    ),
                    fillColor: AppColors.slate500,
                    border: OutlineInputBorder(borderSide: BorderSide(color: AppColors.slate200)),
                    enabledBorder:
                        OutlineInputBorder(borderSide: BorderSide(color: AppColors.slate200)),
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.slate200, width: 2)),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Le nom est obligatoire';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _telephoneController,
                  decoration: const InputDecoration(
                    fillColor: AppColors.slate500,
                    border: OutlineInputBorder(borderSide: BorderSide(color: AppColors.slate200)),
                    enabledBorder:
                        OutlineInputBorder(borderSide: BorderSide(color: AppColors.slate200)),
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.slate200, width: 2)),
                    labelStyle: TextStyle(color: AppColors.slate500),
                    labelText: 'Telephone *',
                    prefixIcon: Icon(Icons.phone, color: AppColors.slate500),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Le telephone est obligatoire';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _adresseController,
                  decoration: const InputDecoration(
                    fillColor: AppColors.slate500,
                    border: OutlineInputBorder(borderSide: BorderSide(color: AppColors.slate200)),
                    enabledBorder:
                        OutlineInputBorder(borderSide: BorderSide(color: AppColors.slate200)),
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.slate200, width: 2)),
                    labelStyle: TextStyle(color: AppColors.slate500),
                    labelText: 'Adresse *',
                    prefixIcon: Icon(Icons.location_on, color: AppColors.slate500),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'L\'adresse est obligatoire';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<PartnerStatus>(
                  initialValue: _selectedStatus,
                  decoration: const InputDecoration(
                    fillColor: AppColors.slate500,
                    border: OutlineInputBorder(borderSide: BorderSide(color: AppColors.slate200)),
                    enabledBorder:
                        OutlineInputBorder(borderSide: BorderSide(color: AppColors.slate200)),
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: AppColors.slate200, width: 2)),
                    labelStyle: TextStyle(color: AppColors.slate500),
                    labelText: 'Statut',
                    prefixIcon: Icon(Icons.info),
                  ),
                  items: PartnerStatus.values.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(_getStatusLabel(status)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedStatus = value);
                    }
                  },
                ),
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
          onPressed: _isLoading ? null : _savePartner,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(isEdit ? 'Modifier' : 'Creer'),
        ),
      ],
    );
  }

  String _getStatusLabel(PartnerStatus status) {
    switch (status) {
      case PartnerStatus.actif:
        return 'Actif';
      case PartnerStatus.inactif:
        return 'Inactif';
      case PartnerStatus.suspendu:
        return 'Suspendu';
    }
  }

  Future<void> _savePartner() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final partnerProvider = context.read<PartnerProvider>();

    final partner = widget.partner ?? PartnerModel();
    partner.nom = StringSanitizer.sanitize(_nomController.text.trim())!;
    partner.telephone = StringSanitizer.sanitize(_telephoneController.text.trim())!;
    partner.adresse = StringSanitizer.sanitize(_adresseController.text.trim())!;
    partner.email = _emailController.text.trim().isEmpty
        ? null
        : StringSanitizer.sanitize(_emailController.text.trim())!;
    partner.status = _selectedStatus;

    if (widget.partner == null) {
      partner.solde = 0.0;
      partner.dateCreation = DateTime.now();
    }

    final success = widget.partner == null
        ? await partnerProvider.createPartner(partner)
        : await partnerProvider.updatePartner(partner);

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.partner == null
                  ? 'Partenaire cree avec succes'
                  : 'Partenaire modifie avec succes',
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(partnerProvider.errorMessage ?? 'Une erreur est survenue'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
