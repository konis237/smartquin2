import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:flutter_application_1/features/machine_setup/provider/machine_setup_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

const Color primaryColor = Color(0xFF1E3A8A); // Bleu fonce
const Color secondaryColor = Color(0xFF1D4ED8); // Bleu moyen
const Color accentColor = Color(0xFF3B82F6); // Bleu clair pour le degrade

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  @override
  void initState() {
    super.initState();
    // 💡 Solution : Utiliser addPostFrameCallback pour reporter l'appel apres le build initial
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkConfiguration(); // ✅ L'appel est reporte
    });
  }

  Future<void> _checkConfiguration() async {
    final provider = context.read<MachineSetupProvider>();
    await provider.loadConfig();

    if (!mounted) return;

    // Si dejà configure, aller directement à l'app
    if (provider.isConfigured) {
      //TODO: Navigator.pushReplacement vers HomePage
      debugPrint('Machine dejà configuree, redirection vers HomePage...');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
          // Utilisation d'un LinearGradient pour l'effet de fond

          children: [
            // background
            Positioned.fill(
              child: Column(children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                          child: Container(
                        color: AppColors.backgroundCard,
                      )),
                      Expanded(
                          child: Container(
                        color: AppColors.orange500,
                      )),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                          child: Container(
                        color: AppColors.red500,
                      )),
                      Expanded(
                          child: Container(
                        color: AppColors.blue600,
                      )),
                    ],
                  ),
                ),
              ]),
            ),
            Positioned.fill(
                child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20000, sigmaY: 20000),
                    child: Container(color: Colors.transparent))),

            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    // --- 1. Icône ---
                    _buildAppIcon(),
                    const SizedBox(height: 32),

                    // --- 2. Titres ---
                    const Text(
                      "Bienvenue à la",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 32,
                        fontWeight: FontWeight.w400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      "Quincaillerie",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        // Une legere ombre pourrait être ajoutee si necessaire
                        shadows: [
                          Shadow(
                            offset: Offset(0, 2),
                            blurRadius: 10.0,
                            color: accentColor.withOpacity(0.5),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),

                    // --- 3. Slogan / Description ---
                    const Text(
                      "La solution professionnelle pour gerer votre stock, vos ventes et votre comptabilite en toute simplicite.",
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),

                    // --- 4. Bouton ---
                    _buildShadcnButton(context),
                  ],
                ),
              ),
            ),
          ]),
    );
  }
}

Widget _buildAppIcon() {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.backgroundCard,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [],
    ),
    child: const Icon(
      // Utilisation de l'icône `Store` de Lucide Icons
      LucideIcons.store,
      color: Colors.white,
      size: 40,
    ),
  );
}

// Widget pour le bouton (style 'shadcn' blanc/clair)
Widget _buildShadcnButton(BuildContext context) {
  return SizedBox(
    height: 56,
    child: ElevatedButton(
      onPressed: () {
        context.push('/home');
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white, // Fond blanc/clair
        foregroundColor: primaryColor, // Texte de couleur sombre
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8), // Bords legerement arrondis
        ),
        elevation: 5,
      ),
      child: const Text(
        "Commencer la journee",
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
