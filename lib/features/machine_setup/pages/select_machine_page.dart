import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/features/machine_setup/model/machine_config_model.dart';
import 'package:flutter_application_1/features/machine_setup/provider/machine_setup_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class SelectMachinePage extends StatefulWidget {
  const SelectMachinePage({super.key});

  @override
  State<SelectMachinePage> createState() => _SelectMachinePageState();
}

class _SelectMachinePageState extends State<SelectMachinePage> {
  MachineType? _selectedType;
  bool _isLoading = false;

  Future<void> _confirmSelection() async {
    if (_selectedType == null) {
      ShadToaster.of(context).show(
        ShadToast.destructive(
          title: const Text('Selctionnez un type de machine'),
          description:
              const Text('Aucun type selectionner. Veuillez en choisir un pour continuer.'),
        ),
      );

      return;
    }

    setState(() => _isLoading = true);

    final provider = context.read<MachineSetupProvider>();
    final success = await provider.setMachineType(_selectedType!);

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      context.goNamed('home');
    } else {
      ShadToaster.of(context).show(
        ShadToast(
          backgroundColor: AppColors.red500,
          title: const Text('Erreur lors de la configuration'),
          description: Text('Erreur: $_selectedType ${provider.error}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB), // Fond tres clair
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // --- En-tête ---
              const Text(
                'Configuration du Poste',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937), // Gris tres fonce
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Veuillez selectionner le type de machine pour configurer votre interface.',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF6B7280), // Gris moyen
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),

              // --- Options de type de machine (Utilisation de Row pour l'alignement horizontal) ---
              // J'utilise une Row pour l'alignement de bureau, car un ListView horizontal
              // n'est pas necessaire pour seulement trois cartes.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Carte 1: Machine Vente (POS)
                  Flexible(
                    child: _MachineTypeCard(
                      type: MachineType.pos,
                      title: 'Machine Vente (POS)',
                      description:
                          'Point de vente uniquement. Permet d\'effectuer des ventes, encaisser et imprimer des factures.',
                      icon: LucideIcons.store, // Lucide icon pour boutique
                      color: const Color(0xFF10B981), // Vert
                      features: const [
                        'Vente de produits',
                        'Encaissement',
                        'Impression de factures',
                        'Historique des ventes',
                        'Mode offline',
                      ],
                      isSelected: _selectedType == MachineType.pos,
                      onTap: () {
                        setState(() => _selectedType = MachineType.pos);
                      },
                    ),
                  ),
                  const SizedBox(width: 24),

                  // Carte 2: Machine Comptabilite & Gestion
                  Flexible(
                    child: _MachineTypeCard(
                      type: MachineType.comptabilite,
                      title: 'Machine Comptabilite',
                      description:
                          'Gestion complete du stock, de la caisse et de la comptabilite. Acces aux rapports et parametres.',
                      icon: LucideIcons.briefcase, // Lucide icon pour mallette/gestion
                      color: const Color(0xFF3B82F6), // Bleu
                      features: const [
                        'Gestion du stock',
                        'Gestion de la caisse',
                        'Rapports comptables',
                        'Parametres systeme',
                        'Facturation avancee',
                      ],
                      isSelected: _selectedType == MachineType.comptabilite,
                      onTap: () {
                        setState(() => _selectedType = MachineType.comptabilite);
                      },
                    ),
                  ),
                  const SizedBox(width: 24),

                  // Carte 3: Machine Unique (Tout-en-un)
                  Flexible(
                    child: _MachineTypeCard(
                      type: MachineType.unique,
                      title: 'Machine Unique (Tout-en-un)',
                      description:
                          'Tous les modules disponibles. Ideal pour une petite boutique avec une seule machine.',
                      icon: LucideIcons.laptop, // Lucide icon pour ordinateur portable
                      color: const Color(0xFF9333EA), // Violet
                      features: const [
                        'Toutes les fonctionnalites',
                        'Vente + Gestion',
                        'Comptabilite complete',
                        'Aucune limitation',
                        'Configuration simplifiee',
                      ],
                      isSelected: _selectedType == MachineType.unique,
                      onTap: () {
                        setState(() => _selectedType = MachineType.unique);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 48),

              // --- Bouton Continuer ---

              SizedBox(
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _selectedType != null
                      ? () {
                          _confirmSelection();
                          // Logique de continuation
                          ShadToaster.of(context).show(
                            ShadToast(
                              title: const Text('Machine selectionnee'),
                              description: const Text('Bonne journee a vous !!'),
                            ),
                          );
                        }
                      : null, // Desactiver si aucune selection
                  icon: const Icon(LucideIcons.arrowRight, size: 20),
                  label: const Text(
                    'Continuer',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1F2937), // Fond sombre (shadcn primary-dark)
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 3. Widget de Carte de Type de Machine (Reutilisable) ---
class _MachineTypeCard extends StatelessWidget {
  final MachineType type;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final List<String> features;
  final bool isSelected;
  final VoidCallback onTap;

  const _MachineTypeCard({
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.features,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Definition de la bordure et du fond en fonction de l'etat selectionne
    final Color borderColor = isSelected ? color : Colors.white;
    final Color backgroundColor = isSelected ? color.withOpacity(0.05) : Colors.white;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 2 : 1, // Bordure plus epaisse si selectionne
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Icone et pastille de selection
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 28,
                  ),
                ),
                if (isSelected)
                  Icon(
                    LucideIcons.check400,
                    color: color,
                    size: 24,
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Titre
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 8),

            // Description
            Text(
              description,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),

            // Liste des fonctionnalites
            ...features.map((feature) => _buildFeatureItem(feature, color)),
          ],
        ),
      ),
    );
  }

  // Petit widget pour un element de la liste
  Widget _buildFeatureItem(String text, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            LucideIcons.circle, // Petit cercle comme puce
            size: 8,
            color: iconColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF374151),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
