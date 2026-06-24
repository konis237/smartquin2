import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/common/repositories/company_provider.dart';
import 'package:flutter_application_1/common/repositories/settings_provider.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/services/sync/RemotePrintService.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class CompanySettingsScreen extends StatefulWidget {
  const CompanySettingsScreen({super.key});

  @override
  State<CompanySettingsScreen> createState() => _CompanySettingsScreenState();
}

class _CompanySettingsScreenState extends State<CompanySettingsScreen> {
  final formKey = GlobalKey<ShadFormState>();

  @override
  Widget build(BuildContext context) {
    final companyProvider = context.watch<CompanyProvider>();
    final company = companyProvider.company;

    return Scaffold(
      backgroundColor: ShadTheme.of(context).colorScheme.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(40),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ShadForm(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _invoiceSettings(),
                  PrintSettingsPage(),

                  // Section Identite
                  _buildSectionTitle(LucideIcons.building, "Identite de l'entreprise"),
                  ShadCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        ShadInputFormField(
                          id: 'name',
                          label: const Text("Nom commercial"),
                          placeholder: const Text("Ex: QUINCAILLERIE ZM..."),
                          initialValue: company.name,
                          leading: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(LucideIcons.house, size: 16),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ShadInputFormField(
                          id: 'subtitle',
                          label: const Text("Slogan ou Activite"),
                          placeholder: const Text("Ex: Vente de materiaux..."),
                          initialValue: company.subtitle,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Section Contact & Legal
                  _buildSectionTitle(LucideIcons.fileText, "Contact et Informations Legales"),
                  ShadCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        ShadInputFormField(
                          id: 'address',
                          label: const Text("Adresse physique"),
                          initialValue: company.address,
                          leading: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(LucideIcons.mapPin, size: 16),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ShadInputFormField(
                          id: 'phone',
                          label: const Text("Numeros de telephone"),
                          initialValue: company.phone,
                          leading: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(LucideIcons.phone, size: 16),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ShadInputFormField(
                          id: 'rc',
                          label: const Text("Registre du Commerce (RC)"),
                          initialValue: company.rc,
                          leading: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(LucideIcons.fingerprintPattern, size: 16),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Bouton de sauvegarde
                  Align(
                    alignment: Alignment.centerRight,
                    child: ShadButton(
                      size: ShadButtonSize.lg,
                      leading: const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: Icon(LucideIcons.save, size: 18),
                      ),
                      onPressed: _saveSettings,
                      child: const Text("Enregistrer les modifications"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _invoiceSettings() {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.slate200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.fileText, color: AppColors.primary600, size: 20),
                  const SizedBox(width: 12),
                  const Text(
                    'Parametres de Facturation',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Option nom du client
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nom du client sur facture',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Demander le nom du client avant l\'impression',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.slate500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ShadSwitch(
                      value: settings.showClientNameOnInvoice,
                      onChanged: (value) {
                        settings.setShowClientNameOnInvoice(value);
                      },
                    ),
                  ],
                ),
              ),

              // Option Orange Money
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Paiement Orange Money',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'OM',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Activer les paiements par Orange Money',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.slate500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ShadSwitch(
                      value: settings.enableOrangeMoneyPayment,
                      onChanged: (value) {
                        settings.setEnableOrangeMoneyPayment(value);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Parametres de l'entreprise",
          style: ShadTheme.of(context).textTheme.h4,
        ),
        Text(
          "Gerez les informations qui apparaîtront sur vos factures et documents officiels.",
          style: ShadTheme.of(context).textTheme.muted,
        ),
      ],
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: ShadTheme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Text(title, style: ShadTheme.of(context).textTheme.large),
        ],
      ),
    );
  }

  void _saveSettings() {
    if (formKey.currentState!.saveAndValidate()) {
      final values = formKey.currentState!.value;

      final updatedCompany = CompanyModel()
        ..id = 0
        ..name = values['name']
        ..subtitle = values['subtitle']
        ..address = values['address']
        ..phone = values['phone']
        ..rc = values['rc'];

      context.read<CompanyProvider>().updateCompany(updatedCompany);

      ShadToaster.of(context).show(
        ShadToast(
          title: const Text("Succes"),
          description: const Text("Les informations ont ete mises à jour."),
          closeIcon: const Icon(LucideIcons.circleCheck, color: Colors.green),
        ),
      );
    }
  }
}

class PrintSettingsPage extends StatefulWidget {
  const PrintSettingsPage({super.key});

  @override
  State<PrintSettingsPage> createState() => _PrintSettingsPageState();
}

class _PrintSettingsPageState extends State<PrintSettingsPage> {
  final RemotePrintService _printService = RemotePrintService();
  bool _printViaServer = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final enabled = await _printService.isPrintViaServerEnabled();
    setState(() {
      _printViaServer = enabled;
      _isLoading = false;
    });
  }

  Future<void> _togglePrintViaServer(bool value) async {
    setState(() => _isLoading = true);

    await _printService.setPrintViaServer(value);

    setState(() {
      _printViaServer = value;
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            value ? '✅ Impression via serveur activee' : '❌ Impression via serveur desactivee'),
        backgroundColor: value ? Colors.green : Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Configuration de l\'impression',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SwitchListTile(
          title: const Text('Imprimer via le serveur'),
          subtitle: const Text('Lorsque active, toutes les impressions seront '
              'effectuees par la machine serveur'),
          value: _printViaServer,
          onChanged: _togglePrintViaServer,
          secondary: const Icon(Icons.print),
        ),
        if (_printViaServer)
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Row(
              children: const [
                Icon(Icons.info_outline, color: Colors.blue),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Vous devez être connecte au serveur pour que '
                    'cette fonction fonctionne.',
                    style: TextStyle(color: Colors.blue),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
