import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/supplier_model.dart';
import 'package:flutter_application_1/common/repositories/report_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_order_provider.dart';
import 'package:flutter_application_1/common/repositories/supplier_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/common/widgets/widgetProductPage.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/features/suppliers/pages/dialogs/pay_supplier_dialog.dart';
import 'package:flutter_application_1/features/suppliers/pages/supplier_account_report_page.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class SupplierListPage extends StatefulWidget {
  const SupplierListPage({super.key});

  @override
  State<SupplierListPage> createState() => _SupplierListPageState();
}

class _SupplierListPageState extends State<SupplierListPage> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  SupplierType? _filterType;
  bool? _filterHasDebt;
  bool? _filterIsActive;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SupplierProvider>().loadSuppliers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                      "Gestion des Fournisseurs",
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Gestion des tout les fournisseurs.',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.slate400,
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(15),
                    height: 70,
                    child: Input(
                      background: AppColors.slate50,
                      icon: LucideIcons.search,
                      placeholder: "Rechercher...",
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() => _searchQuery = value);
                        if (value.isEmpty) {
                          context.read<SupplierProvider>().loadSuppliers();
                        } else {
                          context.read<SupplierProvider>().searchSuppliers(value);
                        }
                      },
                    ),
                  ),
                ),
                ShadButton(
                  leading: Icon(LucideIcons.plus),
                  onPressed: () => _showCreateDialog(context),
                  backgroundColor: AppColors.primary600,
                  pressedBackgroundColor: AppColors.primary500,
                  hoverBackgroundColor: AppColors.primary500,
                  child: Text("Fournisseur"),
                )
              ],
            ),
          ),

          // Liste des fournisseurs
          Expanded(
            child: Container(
              margin: EdgeInsets.all(20),
              decoration: BoxDecoration(
                  border: Border.all(color: AppColors.slate200, width: 1),
                  // color: AppColors.AppColors.slate50,
                  borderRadius: BorderRadius.circular(10)),
              child: Consumer<SupplierProvider>(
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
                            onPressed: () => provider.loadSuppliers(),
                            child: Text('Reessayer'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (provider.suppliers.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.user, size: 44, color: AppColors.slate400),
                          SizedBox(height: 16),
                          Text(
                            'Aucun Fournissuer trouve',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.slate400,
                                ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- PARTIE GAUCHE : LISTE DES PERSONNES ---
                      Expanded(
                        flex: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border(
                                right: BorderSide(color: ShadTheme.of(context).colorScheme.border)),
                          ),
                          child: ShadTable.list(
                            header: [
                              ShadTableCell.header(child: Text('Fournisseur')),
                            ],
                            columnSpanExtent: (index) => const FixedTableSpanExtent(200),
                            children: provider.suppliers.map((supplier) {
                              final isSelected = provider.selectedSupplier?.id == supplier.id;
                              return [
                                ShadTableCell(
                                  padding: EdgeInsets.all(0),
                                  child: ShadButton.ghost(
                                    width: double.infinity,
                                    padding: EdgeInsets.zero,
                                    onPressed: () => provider.loadSupplier(supplier.id),
                                    child: Text(
                                      supplier.name,
                                      style: TextStyle(
                                          fontWeight:
                                              isSelected ? FontWeight.w700 : FontWeight.normal,
                                          color: AppColors.slate700),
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
                        // child: Text('data'),
                        child: provider.selectedSupplier == null
                            ? _buildEmptyState(context)
                            : _buildClientDetails(context, provider),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          // Liste des fournisseurs
        ],
      ),
    );
  }

  Widget _buildClientDetails(BuildContext context, SupplierProvider provider) {
    final supplier = provider.selectedSupplier!;

    return ShadTabs<String>(value: 'plan', tabs: [
      ShadTab(
          value: 'plan', content: supplierView(context, supplier, provider), child: Text('Global')),
      ShadTab(
          onPressed: () {
            context.read<ReportProvider>().generateSupplierAccountReport(
                  supplier.id,
                  DateTime.now().subtract(Duration(days: 30)),
                  DateTime.now(),
                );
          },
          value: 'account3',
          content: SupplierAccountReportPage(
            supplierId: supplier.id,
          ),
          child: Text('Rapport')),
      ShadTab(
          value: 'account4',
          content: PaySupplierDialog(
            supplier: supplier,
          ),
          child: Text('Paiement')),
    ]);
  }
// 888888888888899999999999999999999999999999999999999999999999999999999
// 888888888888899999999999999999999999999999999999999999999999999999999
// 888888888888899999999999999999999999999999999999999999999999999999999

  Center supplierView(BuildContext context, SupplierModel supplier, SupplierProvider provider) {
    return Center(
      child: SizedBox(
        width: 700,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- ENTÊTE (NOM, BADGES, BOUTONS) ---
              _buildHeader(context, supplier, provider),
              const SizedBox(height: 20),

              // --- CARTES DE STATISTIQUES ---

              _buildContactInfo(context, supplier),

              // --- SECTION BASSE (HISTORIQUE ET INFOS) ---
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, SupplierModel supplier, SupplierProvider provider) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(supplier.name, style: ShadTheme.of(context).textTheme.h4),
                  const SizedBox(width: 12),
                ],
              ),
              Row(
                children: [
                  Icon(LucideIcons.mapPin,
                      size: 14, color: ShadTheme.of(context).colorScheme.mutedForeground),
                  const SizedBox(width: 4),
                  Text(" ${supplier.address ?? ''}", style: TextStyle(color: AppColors.slate400)),
                ],
              ),
            ],
          ),
        ),
        ShadButton.outline(
          child: const Text('Modifier'),
          onPressed: () => _showEditDialog(context, provider, supplier),
        ),
        SizedBox(
          width: 10,
        ),
        ShadButton.destructive(
          child: const Text('Supprimer'),
          onPressed: () => _showDeleteSupplierDialog(context, provider, supplier),
        ),
      ],
    );
  }

  Widget _buildContactInfo(BuildContext context, SupplierModel supplier) {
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
                  style: TextStyle(color: AppColors.slate800, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 16),
          _contactRow(LucideIcons.phone, supplier.phone ?? 'N/A'),
          _contactRow(LucideIcons.mail, supplier.email ?? 'N/A'),
          _contactRow(LucideIcons.calendar,
              'Fournisseur  depuis ${supplier.createdAt.toString().split(' ')[0]}'),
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
              color: AppColors.slate100,
              padding: EdgeInsets.all(6),
              child: Icon(icon, size: 16, color: AppColors.slate600)),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.slate600,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteSupplierDialog(
      BuildContext context, SupplierProvider provider, SupplierModel supplier) async {
    // Verifier si le fournisseur a des dettes
    final detteRestante = supplier.totalDebt - supplier.totalPaid;
    if (detteRestante > 0) {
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
              Text('Le fournisseur "${supplier.name}" a une dette de $detteRestante FCFA.'),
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
                        'Vous devez d\'abord solder toutes les dettes avant de supprimer ce fournisseur.',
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
    // ✅ AJOUT : Verifier les commandes liees
    final orderProvider = context.read<SupplierOrderProvider>();
    await orderProvider.loadSupplierOrders(supplier.id);
    final linkedOrders = orderProvider.orders;

    if (linkedOrders.isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.orange),
              const SizedBox(width: 8),
              const Text('Commandes liees'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  'Le fournisseur "${supplier.name}" a ${linkedOrders.length} commande(s) liee(s).'),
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
                        'Vous devez d\'abord supprimer toutes les commandes avant de supprimer ce fournisseur.',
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
            Text('Voulez-vous vraiment supprimer le fournisseur :'),
            const SizedBox(height: 8),
            Text(
              '"${supplier.name}"',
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

    // Supprimer le fournisseur
    debugPrint('🗑️ [SupplierList] Suppression du fournisseur: ${supplier.name}');
    final success = await provider.deleteSupplier(supplier.id);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Fournisseur "${supplier.name}" supprime avec succes'),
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

  void _showEditDialog(BuildContext context, SupplierProvider provider, SupplierModel supplier) {
    final nameController = TextEditingController(text: supplier.name);
    final emailController = TextEditingController(text: supplier.email);
    final adresseController = TextEditingController(text: supplier.address);
    final phoneController = TextEditingController(text: supplier.phone);

    showShadDialog(
      context: context,
      builder: (context) => ShadDialog(
        title: const Text('Modifier le Fournisseur'),
        description: const Text("Modifiez les informations essentielles du Fournisseur ici."),
        actions: [
          ShadButton.outline(child: const Text('Annuler'), onPressed: () => Navigator.pop(context)),
          ShadButton(
            child: const Text('Enregistrer'),
            onPressed: () async {
              supplier.name = StringSanitizer.sanitize(nameController.text)!;
              supplier.phone = StringSanitizer.sanitize(phoneController.text)!;
              supplier.email = StringSanitizer.sanitize(emailController.text)!;
              supplier.address = StringSanitizer.sanitize(adresseController.text)!;
              await provider.updateSupplier(supplier);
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
              Text('Adresse'),
              ShadInput(placeholder: const Text('adresse'), controller: adresseController),
            ],
          ),
        ),
      ),
    );
  }

// 888888888888899999999999999999999999999999999999999999999999999999999
// 888888888888899999999999999999999999999999999999999999999999999999999
// 888888888888899999999999999999999999999999999999999999999999999999999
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
            "Selectionnez un Fournisseur",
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

  void _showCreateDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final addressController = TextEditingController();
    final paymentTermsController = TextEditingController();
    final notesController = TextEditingController();

    SupplierType type = SupplierType.company;
    bool isActive = true;

    showShadDialog(
      context: context,
      builder: (context) => ShadDialog(
        title: const Text(
          'Creer le fournisseur',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.slate700,
          ),
        ),
        child: Material(
          child: SizedBox(
            width: 800,
            height: 600,
            child: Form(
              key: formKey,
              child: ListView(
                padding: EdgeInsets.all(6),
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
                  SizedBox(height: 14),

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
                  SizedBox(height: 14),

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
                  SizedBox(height: 14),

                  // Adresse
                  TextFormField(
                    controller: addressController,
                    decoration: InputDecoration(
                      labelText: 'Adresse',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.home),
                    ),
                  ),
                  SizedBox(height: 14),

                  // Type
                  DropdownButtonFormField<SupplierType>(
                    decoration: InputDecoration(
                      labelText: 'Type',
                      border: OutlineInputBorder(),
                    ),
                    initialValue: type,
                    items: [
                      DropdownMenuItem(value: SupplierType.company, child: Text('Entreprise')),
                      DropdownMenuItem(value: SupplierType.individual, child: Text('Independant')),
                    ],
                    onChanged: (value) {
                      setState(() => type = value!);
                    },
                  ),
                  SizedBox(height: 14),

                  // Conditions de paiement
                  TextFormField(
                    controller: paymentTermsController,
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
                    value: isActive,
                    onChanged: (value) {
                      setState(() => isActive = value);
                    },
                  ),
                  SizedBox(height: 14),

                  // Notes
                  TextFormField(
                    controller: notesController,
                    decoration: InputDecoration(
                      labelText: 'Notes',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  SizedBox(height: 14),

                  // Boutons
                  Row(
                    children: [
                      Expanded(
                        child: ShadButton.outline(
                          onPressed: () => Navigator.pop(context),
                          child: Text('Annuler'),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: ShadButton(
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;

                            final supplier = SupplierModel()
                              ..name = StringSanitizer.sanitize(nameController.text)!
                              ..phone = StringSanitizer.sanitize(
                                  phoneController.text.isEmpty ? null : phoneController.text)!
                              ..email = StringSanitizer.sanitize(
                                  emailController.text.isEmpty ? null : emailController.text)!
                              ..address = StringSanitizer.sanitize(
                                  addressController.text.isEmpty ? null : addressController.text)!
                              ..type = type
                              ..paymentTerms = StringSanitizer.sanitize(
                                  paymentTermsController.text.isEmpty
                                      ? null
                                      : paymentTermsController.text)!
                              ..notes = StringSanitizer.sanitize(
                                  notesController.text.isEmpty ? null : notesController.text)!
                              ..isActive = isActive
                              ..createdAt = DateTime.now()
                              ..totalPurchases = 0
                              ..totalDebt = 0
                              ..totalPaid = 0;

                            bool success;

                            success =
                                await context.read<SupplierProvider>().createSupplier(supplier);

                            if (success) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Fournisseur cree avec succes'),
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
                          child: Text('Creer'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
