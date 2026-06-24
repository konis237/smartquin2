import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/common/repositories/client_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:provider/provider.dart';

class ClientFormPage extends StatefulWidget {
  final int? clientId;

  const ClientFormPage({super.key, this.clientId});

  @override
  State<ClientFormPage> createState() => _ClientFormPageState();
}

class _ClientFormPageState extends State<ClientFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _creditLimitController = TextEditingController();
  final _notesController = TextEditingController();

  ClientType _type = ClientType.particulier;
  bool _isActive = true;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.clientId != null;

    if (_isEditMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await context.read<ClientProvider>().loadClient(widget.clientId!);
        final client = context.read<ClientProvider>().selectedClient;

        if (client != null) {
          setState(() {
            _nameController.text = StringSanitizer.sanitize(client.name)!;
            _phoneController.text = StringSanitizer.sanitize(client.phone)!;
            _emailController.text = StringSanitizer.sanitize(client.email)!;
            _addressController.text = StringSanitizer.sanitize(client.address)!;
            _cityController.text = StringSanitizer.sanitize(client.city)!;
            _creditLimitController.text = client.creditLimit?.toString() ?? '';
            _notesController.text = StringSanitizer.sanitize(client.notes)!;
            _type = client.type;
            _isActive = client.isActive;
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
    _cityController.dispose();
    _creditLimitController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Modifier Client' : 'Nouveau Client'),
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

            // Ville
            TextFormField(
              controller: _cityController,
              decoration: InputDecoration(
                labelText: 'Ville',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_city),
              ),
            ),
            SizedBox(height: 16),

            // Type
            DropdownButtonFormField<ClientType>(
              decoration: InputDecoration(
                labelText: 'Type',
                border: OutlineInputBorder(),
              ),
              initialValue: _type,
              items: [
                DropdownMenuItem(value: ClientType.particulier, child: Text('Particulier')),
                DropdownMenuItem(value: ClientType.entreprise, child: Text('Entreprise')),
              ],
              onChanged: (value) {
                setState(() => _type = value!);
              },
            ),
            SizedBox(height: 16),

            // Limite de credit
            TextFormField(
              controller: _creditLimitController,
              decoration: InputDecoration(
                labelText: 'Limite de credit',
                border: OutlineInputBorder(),
                suffixText: 'F',
              ),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 16),

            // Statut actif
            SwitchListTile(
              title: Text('Client actif'),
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

    final client = ClientModel()
      ..name = StringSanitizer.sanitize(_nameController.text)!
      ..phone =
          _phoneController.text.isEmpty ? null : StringSanitizer.sanitize(_phoneController.text)
      ..email =
          _emailController.text.isEmpty ? null : StringSanitizer.sanitize(_emailController.text)
      ..address =
          _addressController.text.isEmpty ? null : StringSanitizer.sanitize(_addressController.text)
      ..city = _cityController.text.isEmpty ? null : StringSanitizer.sanitize(_cityController.text)
      ..type = _type
      ..creditLimit =
          _creditLimitController.text.isEmpty ? null : double.tryParse(_creditLimitController.text)
      ..notes =
          _notesController.text.isEmpty ? null : StringSanitizer.sanitize(_notesController.text)
      ..isActive = _isActive
      ..createdAt = DateTime.now()
      ..totalPurchases = 0
      ..totalDebt = 0
      ..totalPaid = 0;

    bool success;
    if (_isEditMode) {
      client.id = widget.clientId!;
      success = await context.read<ClientProvider>().updateClient(client);
    } else {
      success = await context.read<ClientProvider>().createClient(client);
    }

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditMode ? 'Client modifie avec succes' : 'Client cree avec succes'),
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
