import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/features/machine_setup/provider/machine_setup_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ServerConnectionPage extends StatefulWidget {
  const ServerConnectionPage({super.key});

  @override
  State<ServerConnectionPage> createState() => _ServerConnectionPageState();
}

class _ServerConnectionPageState extends State<ServerConnectionPage> {
  final _formKey = GlobalKey<FormState>();
  final _shopNameController = TextEditingController();
  final _shopAddressController = TextEditingController();
  final _shopPhoneController = TextEditingController();
  final _supabaseUrlController = TextEditingController();
  final _supabaseKeyController = TextEditingController();

  bool _isLoading = false;
  bool _skipSupabase = false;

  @override
  void dispose() {
    _shopNameController.dispose();
    _shopAddressController.dispose();
    _shopPhoneController.dispose();
    _supabaseUrlController.dispose();
    _supabaseKeyController.dispose();
    super.dispose();
  }

  Future<void> _saveConfiguration() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final provider = context.read<MachineSetupProvider>();

    // Sauvegarder les infos boutique
    final shopSuccess = await provider.setShopInfo(
      name: StringSanitizer.sanitize(_shopNameController.text.trim())!,
      address: _shopAddressController.text.trim(),
      phone: _shopPhoneController.text.trim(),
    );

    if (!shopSuccess) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${provider.error}'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Sauvegarder Supabase si configure
    if (!_skipSupabase && _supabaseUrlController.text.isNotEmpty) {
      final supabaseSuccess = await provider.setSupabaseConfig(
        url: _supabaseUrlController.text.trim(),
        anonKey: _supabaseKeyController.text.trim(),
      );

      if (!supabaseSuccess) {
        setState(() => _isLoading = false);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur Supabase: ${provider.error}'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    setState(() => _isLoading = false);

    if (!mounted) return;

    // Configuration terminee, aller à l'app principale
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Configuration terminee avec succes !'),
        backgroundColor: Colors.green,
      ),
    );
//!1
    //TODO: Navigator.pushReplacement vers HomePage
    context.goNamed('home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuration Serveur'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            // Section Informations Boutique
            const Text(
              'Informations de la Boutique',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            TextFormField(
              controller: _shopNameController,
              decoration: const InputDecoration(
                labelText: 'Nom de la boutique *',
                prefixIcon: Icon(Icons.store),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Veuillez entrer le nom de la boutique';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _shopAddressController,
              decoration: const InputDecoration(
                labelText: 'Adresse *',
                prefixIcon: Icon(Icons.location_on),
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Veuillez entrer l\'adresse';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _shopPhoneController,
              decoration: const InputDecoration(
                labelText: 'Telephone *',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Veuillez entrer le numero de telephone';
                }
                return null;
              },
            ),

            const SizedBox(height: 32),

            const Divider(),

            const SizedBox(height: 16),

            // Section Supabase
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Synchronisation Cloud (Supabase)',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Switch(
                  value: !_skipSupabase,
                  onChanged: (value) {
                    setState(() => _skipSupabase = !value);
                  },
                ),
              ],
            ),

            const SizedBox(height: 8),

            const Text(
              'Optionnel : Permet de synchroniser les donnees entre plusieurs machines',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),

            if (!_skipSupabase) ...[
              const SizedBox(height: 20),
              TextFormField(
                controller: _supabaseUrlController,
                decoration: const InputDecoration(
                  labelText: 'URL Supabase',
                  prefixIcon: Icon(Icons.cloud),
                  border: OutlineInputBorder(),
                  hintText: 'https://xxxxx.supabase.co',
                ),
                validator: _skipSupabase
                    ? null
                    : (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Veuillez entrer l\'URL Supabase';
                        }
                        if (!value.startsWith('https://')) {
                          return 'L\'URL doit commencer par https://';
                        }
                        return null;
                      },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _supabaseKeyController,
                decoration: const InputDecoration(
                  labelText: 'Cle Anon Supabase',
                  prefixIcon: Icon(Icons.key),
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: _skipSupabase
                    ? null
                    : (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Veuillez entrer la cle Supabase';
                        }
                        return null;
                      },
              ),
            ],

            const SizedBox(height: 40),

            // Boutons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            Navigator.pop(context);
                          },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Retour'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveConfiguration,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Terminer',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
