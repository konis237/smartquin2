// Fichier : lib/features/setup/initial_role_setup_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/home/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InitialRoleSetupPage extends StatefulWidget {
  const InitialRoleSetupPage({super.key});

  @override
  State<InitialRoleSetupPage> createState() => _InitialRoleSetupPageState();
}

class _InitialRoleSetupPageState extends State<InitialRoleSetupPage> {
  String? selectedRole; // 'server', 'client1', 'client2', ...
  final _serverIpController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: 500,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Configuration Initiale', style: Theme.of(context).textTheme.headlineMedium),
              SizedBox(height: 40),

              // Radio buttons pour le rôle
              RadioListTile<String>(
                title: Text('Serveur Principal (Imprimante connectee)'),
                value: 'server',
                groupValue: selectedRole,
                onChanged: (val) => setState(() => selectedRole = val),
              ),

              for (int i = 1; i <= 5; i++)
                RadioListTile<String>(
                  title: Text('Client $i'),
                  value: 'client$i',
                  groupValue: selectedRole,
                  onChanged: (val) => setState(() => selectedRole = val),
                ),

              // Champ IP serveur (visible uniquement si client)
              if (selectedRole != null && selectedRole != 'server') ...[
                SizedBox(height: 20),
                TextField(
                  controller: _serverIpController,
                  decoration: InputDecoration(
                    labelText: 'IP du Serveur',
                    hintText: '192.168.1.100',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],

              SizedBox(height: 40),
              ElevatedButton(
                onPressed: selectedRole == null ? null : _saveAndContinue,
                child: Text('Enregistrer et Continuer'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveAndContinue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('device_role', selectedRole!);

    if (selectedRole != 'server') {
      final serverIp = _serverIpController.text.trim();
      if (serverIp.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Veuillez entrer l\'IP du serveur')),
        );
        return;
      }
      await prefs.setString('server_ip', serverIp);
    }

    await prefs.setBool('initial_setup_done', true);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomePage()),
      );
    }
  }
}
