import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/client_model.dart';
import 'package:flutter_application_1/common/repositories/client_provider.dart';
import 'package:flutter_application_1/common/repositories/report_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/common/widgets/widgetProductPage.dart';
import 'package:flutter_application_1/core/theme/theme.dart' as AppColors;
import 'package:flutter_application_1/features/clients/pages/client_account_report_page.dart';
import 'package:flutter_application_1/features/clients/pages/record_payment_dialog.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ClientListPage extends StatefulWidget {
  const ClientListPage({super.key});

  @override
  State<ClientListPage> createState() => _ClientListPageState();
}

class _ClientListPageState extends State<ClientListPage> {
  // ignore: unused_field
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientProvider>().loadClients();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: AppColors.AppColors.slate50,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20.0),
            margin: const EdgeInsets.all(1.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Gestion des Clients",
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Gestion des tout les clients.',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.AppColors.slate400,
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(15),
                    height: 70,
                    child: Input(
                      background: AppColors.AppColors.slate50,
                      icon: LucideIcons.search,
                      placeholder: "Rechercher...",
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() => _searchQuery = value);
                        if (value.isEmpty) {
                          context.read<ClientProvider>().loadClients();
                        } else {
                          context.read<ClientProvider>().searchClients(value);
                        }
                      },
                    ),
                  ),
                ),
                ShadButton(
                  leading: Icon(LucideIcons.plus),
                  onPressed: () => _showCreateDialog(context),
                  backgroundColor: AppColors.AppColors.primary600,
                  pressedBackgroundColor: AppColors.AppColors.primary500,
                  hoverBackgroundColor: AppColors.AppColors.primary500,
                  child: Text("Ajouter un Client"),
                )
              ],
            ),
          ),

          // SizedBox(height: 16),

          // Liste des clients
          Expanded(
            child: Container(
              margin: EdgeInsets.all(20),
              decoration: BoxDecoration(
                  border: Border.all(color: AppColors.AppColors.slate200, width: 1),
                  // color: AppColors.AppColors.slate50,
                  borderRadius: BorderRadius.circular(10)),
              child: Consumer<ClientProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return Center(child: CircularProgressIndicator());
                  }

                  if (provider.error != null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error, size: 64, color: Colors.red),
                          SizedBox(height: 16),
                          Text(provider.error!),
                          ElevatedButton(
                            onPressed: () => provider.loadClients(),
                            child: Text('Reessayer'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (provider.clients.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.user, size: 44, color: AppColors.AppColors.slate400),
                          SizedBox(height: 16),
                          Text(
                            'Aucun client trouve',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.AppColors.slate400,
                                ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border(
                                right: BorderSide(color: ShadTheme.of(context).colorScheme.border)),
                          ),
                          child: ShadTable.list(
                            header: [
                              ShadTableCell.header(child: Text('Client')),
                            ],
                            columnSpanExtent: (index) => const FixedTableSpanExtent(200),
                            children: provider.clients.map((client) {
                              final isSelected = provider.selectedClient?.id == client.id;
                              return [
                                ShadTableCell(
                                  padding: EdgeInsets.all(0),
                                  child: ShadButton.ghost(
                                    width: double.infinity,
                                    padding: EdgeInsets.zero,
                                    onPressed: () => provider.loadClient(client.id),
                                    child: Text(
                                      client.name,
                                      style: TextStyle(
                                          fontWeight:
                                              isSelected ? FontWeight.w700 : FontWeight.normal,
                                          color: AppColors.AppColors.slate700),
                                    ),
                                  ),
                                ),
                              ];
                            }).toList(),
                          ),
                        ),
                      ),

                      // --- PARTIE DROITE : DeTAILS ET ACTIONS ---
                      Expanded(
                        flex: 4,
                        child: provider.selectedClient == null
                            ? _buildEmptyState(context)
                            : _buildClientDetails(context, provider),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClientDetails(BuildContext context, ClientProvider provider) {
    final client = provider.selectedClient!;

    return ShadTabs<String>(value: 'plan', tabs: [
      ShadTab(value: 'plan', content: clientView(context, client, provider), child: Text('Global')),
      ShadTab(
          onPressed: () {
            context.read<ReportProvider>().generateClientAccountReport(
                  client.id,
                  DateTime.now().subtract(Duration(days: 30)),
                  DateTime.now(),
                );
          },
          value: 'account3',
          content: ClientAccountReportPage(
            clientId: client.id,
          ),
          child: Text('Rapport')),
      ShadTab(
          value: 'account4',
          content: RecordPaymentDialog(
            client: client,
          ),
          child: Text('Paiement')),
    ]);
  }

  Center clientView(BuildContext context, ClientModel client, ClientProvider provider) {
    return Center(
      child: SizedBox(
        width: 700,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- ENTÊTE (NOM, BADGES, BOUTONS) ---
              _buildHeader(context, client, provider),
              const SizedBox(height: 20),

              _buildContactInfo(context, client),

              // --- SECTION BASSE (HISTORIQUE ET INFOS) ---
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ClientModel client, ClientProvider provider) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(client.name, style: ShadTheme.of(context).textTheme.h4),
                  const SizedBox(width: 12),
                ],
              ),
              Row(
                children: [
                  Icon(LucideIcons.mapPin,
                      size: 14, color: ShadTheme.of(context).colorScheme.mutedForeground),
                  const SizedBox(width: 4),
                  Text("${client.city}, ${client.address ?? ''}",
                      style: TextStyle(color: AppColors.AppColors.slate400)),
                ],
              ),
            ],
          ),
        ),
        ShadButton.outline(
          child: const Text('Modifier'),
          onPressed: () => _showEditDialog(context, provider, client),
        ),
        SizedBox(
          width: 10,
        ),
        ShadButton.destructive(
          child: const Text('Supprimer'),
          onPressed: () => _showDeleteClientDialog(context, provider, client),
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context,
      {required String label,
      required String value,
      required String subtext,
      required IconData icon,
      required Color iconColor}) {
    return ShadCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: iconColor, size: 20),
              Text(label, style: TextStyle(color: AppColors.AppColors.slate400)),
            ],
          ),
          const SizedBox(height: 16),
          Text(value, style: ShadTheme.of(context).textTheme.h2),
          const SizedBox(height: 4),
          Text(subtext, style: TextStyle(color: AppColors.AppColors.slate400)),
        ],
      ),
    );
  }

  Widget _buildDebtCard(BuildContext context, ClientModel client) {
    final limit = client.creditLimit ?? 200000000.0;
    final percent = (client.totalDebt / limit).clamp(0.0, 1.0);

    return ShadCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(LucideIcons.circleAlert, color: Colors.red, size: 20),
              Text('Dette Actuelle', style: TextStyle(color: AppColors.AppColors.slate400)),
            ],
          ),
          const SizedBox(height: 16),
          Text('${client.totalDebt - client.totalPaid}F',
              style: ShadTheme.of(context).textTheme.h2.copyWith(color: Colors.red)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: Colors.grey[200],
              color: Colors.red,
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 8),
          Text('LIMITE DE CReDIT: $limit€', style: TextStyle(color: AppColors.AppColors.slate400)),
        ],
      ),
    );
  }

  Widget _buildContactInfo(BuildContext context, ClientModel client) {
    return ShadCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.user),
              const SizedBox(width: 10),
              Text('Informations de contact',
                  style:
                      TextStyle(color: AppColors.AppColors.slate800, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 16),
          _contactRow(LucideIcons.phone, client.phone ?? 'N/A'),
          _contactRow(LucideIcons.mail, client.email ?? 'N/A'),
          _contactRow(
              LucideIcons.calendar, 'Client depuis ${client.createdAt.toString().split(' ')[0]}'),
        ],
      ),
    );
  }

  Widget _contactRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Container(
              color: AppColors.AppColors.slate100,
              padding: EdgeInsets.all(6),
              child: Icon(icon, size: 16, color: AppColors.AppColors.slate600)),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.AppColors.slate600,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteClientDialog(
      BuildContext context, ClientProvider provider, ClientModel client) async {
    // Verifier si le client a des dettes
    if (client.totalDebt > 0) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.orange),
              const SizedBox(width: 8),
              const Text('Impossible de supprimer'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Le client "${client.name}" a une dette de ${client.totalDebt} FCFA.'),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Vous devez d\'abord solder toutes les dettes avant de supprimer ce client.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    // Confirmation de suppression
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.delete_forever, color: Colors.red),
            const SizedBox(width: 8),
            const Text('Confirmer la suppression'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Voulez-vous vraiment supprimer le client :'),
            const SizedBox(height: 8),
            Text(
              '"${client.name}"',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.red[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cette action est irreversible !',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red[700],
                        fontWeight: FontWeight.bold,
                      ),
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
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    // Supprimer le client
    debugPrint('🗑️ [ClientList] Suppression du client: ${client.name}');
    final success = await provider.deleteClient(client.id);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Client "${client.name}" supprime avec succes'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Erreur: ${provider.error ?? "Suppression echouee"}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showEditDialog(BuildContext context, ClientProvider provider, ClientModel client) {
    final nameController = TextEditingController(text: client.name);
    final emailController = TextEditingController(text: client.email);
    final positionController = TextEditingController(text: client.city);
    final adresseController = TextEditingController(text: client.address);
    final phoneController = TextEditingController(text: client.phone);

    showShadDialog(
      context: context,
      builder: (context) => ShadDialog(
        title: const Text('Modifier le client'),
        description: const Text("Modifiez les informations essentielles du client ici."),
        actions: [
          ShadButton.outline(child: const Text('Annuler'), onPressed: () => Navigator.pop(context)),
          ShadButton(
            child: const Text('Enregistrer'),
            onPressed: () async {
              client.name = StringSanitizer.sanitize(nameController.text)!;
              client.phone = StringSanitizer.sanitize(phoneController.text)!;
              client.email = StringSanitizer.sanitize(emailController.text)!;
              client.city = StringSanitizer.sanitize(positionController.text)!;
              client.address = StringSanitizer.sanitize(adresseController.text)!;
              await provider.updateClient(client);
              Navigator.pop(context);
            },
          ),
        ],
        child: Container(
          width: 400,
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nom complet'),
              ShadInput(placeholder: const Text('Nom complet'), controller: nameController),
              const SizedBox(height: 16),
              Text('Telephone'),
              ShadInput(placeholder: const Text('Telephone'), controller: phoneController),
              const SizedBox(height: 16),
              Text('Email'),
              ShadInput(placeholder: const Text('mail'), controller: emailController),
              const SizedBox(height: 16),
              Text('Position'),
              ShadInput(placeholder: const Text('position'), controller: positionController),
              const SizedBox(height: 16),
              Text('Adresse'),
              ShadInput(placeholder: const Text('adresse'), controller: adresseController),
            ],
          ),
        ),
      ),
    );
  }

  void _showCreateDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    ClientType type = ClientType.particulier;
    bool isActive = true;
    final emailController = TextEditingController();
    final addressController = TextEditingController();
    final cityController = TextEditingController();
    final creditLimitController = TextEditingController();
    final notesController = TextEditingController();

    showShadDialog(
      context: context,
      builder: (context) => ShadDialog(
        title: const Text(
          'Creer le client',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.slate700,
          ),
        ),
        actions: [
          ShadButton.outline(child: const Text('Annuler'), onPressed: () => Navigator.pop(context)),
          ShadButton(
            child: const Text('Enregistrer'),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;

              final client = ClientModel()
                ..name = StringSanitizer.sanitize(nameController.text)!
                ..phone = StringSanitizer.sanitize(phoneController.text)!
                ..email = StringSanitizer.sanitize(emailController.text)!
                ..address = StringSanitizer.sanitize(addressController.text)!
                ..city = StringSanitizer.sanitize(cityController.text)!
                ..type = type
                ..creditLimit = creditLimitController.text.isEmpty
                    ? null
                    : double.tryParse(creditLimitController.text)
                ..notes = StringSanitizer.sanitize(notesController.text)!
                ..isActive = isActive
                ..createdAt = DateTime.now()
                ..totalPurchases = 0
                ..totalDebt = 0
                ..totalPaid = 0;

              bool success;

              success = await context.read<ClientProvider>().createClient(client);

              if (success) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Client cree avec succes'),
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
            },
          ),
        ],
        child: Material(
          child: SizedBox(
            width: 800,
            height: 600,
            child: Form(
              key: formKey,
              child: ListView(
                padding: EdgeInsets.all(16),
                children: [
                  // Nom (requis)
                  TextFormField(
                    controller: nameController,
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
                    controller: phoneController,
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
                    controller: emailController,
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
                    controller: addressController,
                    decoration: InputDecoration(
                      labelText: 'Adresse',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.home),
                    ),
                  ),
                  SizedBox(height: 16),

                  // Ville
                  TextFormField(
                    controller: cityController,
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
                    initialValue: type,
                    items: [
                      DropdownMenuItem(value: ClientType.particulier, child: Text('Particulier')),
                      DropdownMenuItem(value: ClientType.entreprise, child: Text('Entreprise')),
                    ],
                    onChanged: (value) {
                      setState(() => type = value!);
                    },
                  ),
                  SizedBox(height: 16),

                  // Limite de credit
                  TextFormField(
                    controller: creditLimitController,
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
                    value: isActive,
                    onChanged: (value) {
                      setState(() => isActive = value);
                    },
                  ),
                  SizedBox(height: 16),

                  // Notes
                  TextFormField(
                    controller: notesController,
                    decoration: InputDecoration(
                      labelText: 'Notes',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  SizedBox(height: 24),

                  // Boutons
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icône stylisee avec une opacite reduite
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: ShadTheme.of(context).colorScheme.muted.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              LucideIcons.users,
              size: 48,
              color: ShadTheme.of(context).colorScheme.mutedForeground,
            ),
          ),
          const SizedBox(height: 24),
          // Titre utilisant le systeme de texte Shadcn
          Text(
            "Selectionnez un client",
            style: ShadTheme.of(context).textTheme.large.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          // Sous-titre explicatif
          Text(
            "Choisissez un membre de la liste à gauche\npour visualiser ou modifier ses informations.",
            textAlign: TextAlign.center,
            style: ShadTheme.of(context).textTheme.muted,
          ),
        ],
      ),
    );
  }
}
