import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/supplier_model.dart';
import 'package:flutter_application_1/common/repositories/supplier_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:provider/provider.dart';

class SupplierFormPage extends StatefulWidget {
  final int? supplierId;

  const SupplierFormPage({super.key, this.supplierId});

  @override
  State<SupplierFormPage> createState() => _SupplierFormPageState();
}

class _SupplierFormPageState extends State<SupplierFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _paymentTermsController = TextEditingController();
  final _notesController = TextEditingController();

  SupplierType _type = SupplierType.company;
  bool _isActive = true;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.supplierId != null;

    if (_isEditMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await context.read<SupplierProvider>().loadSupplier(widget.supplierId!);
        final supplier = context.read<SupplierProvider>().selectedSupplier;

        if (supplier != null) {
          setState(() {
            _nameController.text = supplier.name;
            _phoneController.text = supplier.phone ?? '';
            _emailController.text = supplier.email ?? '';
            _addressController.text = supplier.address ?? '';
            _paymentTermsController.text = supplier.paymentTerms ?? '';
            _notesController.text = supplier.notes ?? '';
            _type = supplier.type;
            _isActive = supplier.isActive;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _paymentTermsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Modifier Fournisseur' : 'Nouveau Fournisseur'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            // Nom (requis)
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Nom *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nom requis';
                }
                return null;
              },
            ),
            SizedBox(height: 16),

            // Telephone
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'Telephone',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
            ),
            SizedBox(height: 16),

            // Email
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 16),

            // Adresse
            TextFormField(
              controller: _addressController,
              decoration: InputDecoration(
                labelText: 'Adresse',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.home),
              ),
            ),
            SizedBox(height: 16),

            // Type
            DropdownButtonFormField<SupplierType>(
              decoration: InputDecoration(
                labelText: 'Type',
                border: OutlineInputBorder(),
              ),
              initialValue: _type,
              items: [
                DropdownMenuItem(value: SupplierType.company, child: Text('Entreprise')),
                DropdownMenuItem(value: SupplierType.individual, child: Text('Independant')),
              ],
              onChanged: (value) {
                setState(() => _type = value!);
              },
            ),
            SizedBox(height: 16),

            // Conditions de paiement
            TextFormField(
              controller: _paymentTermsController,
              decoration: InputDecoration(
                labelText: 'Conditions de paiement',
                hintText: 'Ex: 30 jours fin de mois',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),

            // Statut actif
            SwitchListTile(
              title: Text('Fournisseur actif'),
              value: _isActive,
              onChanged: (value) {
                setState(() => _isActive = value);
              },
            ),
            SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: 'Notes',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            SizedBox(height: 24),

            // Boutons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Annuler'),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _submit,
                    child: Text(_isEditMode ? 'Modifier' : 'Creer'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final supplier = SupplierModel()
      ..name = StringSanitizer.sanitize(_nameController.text)!
      ..phone = StringSanitizer.sanitize(_phoneController.text)!
      ..email = StringSanitizer.sanitize(_emailController.text)!
      ..address = StringSanitizer.sanitize(_addressController.text)!
      ..type = _type
      ..paymentTerms = _paymentTermsController.text.isEmpty ? null : _paymentTermsController.text
      ..notes = _notesController.text.isEmpty ? null : _notesController.text
      ..isActive = _isActive
      ..createdAt = DateTime.now()
      ..totalPurchases = 0
      ..totalDebt = 0
      ..totalPaid = 0;

    bool success;
    if (_isEditMode) {
      supplier.id = widget.supplierId!;
      success = await context.read<SupplierProvider>().updateSupplier(supplier);
    } else {
      success = await context.read<SupplierProvider>().createSupplier(supplier);
    }

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              _isEditMode ? 'Fournisseur modifie avec succes' : 'Fournisseur cree avec succes'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'enregistrement'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
