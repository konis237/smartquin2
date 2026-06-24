import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/repositories/auth_provider.dart';
import 'package:flutter_application_1/common/repositories/company_provider.dart';
import 'package:flutter_application_1/common/utils/string_sanitizer.dart';
import 'package:flutter_application_1/common/widgets/widgetProductPage.dart';
import 'package:flutter_application_1/core/theme/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  String error = "";
  final bool _obscurePassword = true;

  Color primaryColor = Color.fromARGB(255, 108, 137, 216); // Bleu fonce
  Color secondaryColor = Color.fromARGB(255, 72, 103, 190); // Bleu moyen
  Color accentColor = Color(0xFF3B82F6); // Bleu clair pour le degrade

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();

    final success = await authProvider.login(
      StringSanitizer.sanitize(StringSanitizer.sanitize(_nameController.text)!)!,
      StringSanitizer.sanitize(StringSanitizer.sanitize(_passwordController.text)!)!,
    );

    if (!mounted) return;

    if (success) {
      await context.read<CompanyProvider>().loadData();

      // Rediriger vers la page de configuration initiale si aucun utilisateur n'existe
      final prefs = await SharedPreferences.getInstance();
      final setupDone = prefs.getBool('initial_setup_done') ?? false;
      if (!setupDone) {
        context.go('/initial-setup');
        return;
      }
      context.go('/');
    } else {
      setState(() {
        error = authProvider.error.toString();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.error ?? 'Erreur de connexion'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(children: [
        // riveAnimation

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

        //
        Center(
          child: ShadCard(
            backgroundColor: Colors.white38,
            child: Container(
              width: 400,
              padding: EdgeInsets.all(32),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo / Titre

                    SizedBox(height: 16),
                    Text(
                      'Page de Connexion ',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textHeading,
                      ),
                    ),

                    SizedBox(height: 32),

                    // Nom d'utilisateur
                    InputWithText(
                      controller: _nameController,
                      placeholder: "Nom d'utilisateur",
                      background: Colors.white54,
                      text: 'Nom',
                    ),

                    SizedBox(height: 16),
                    InputWithText(
                      controller: _passwordController,
                      placeholder: "**********",
                      background: Colors.white54,
                      text: 'Mot De Passe',
                    ),

                    // Mot de passe

                    SizedBox(height: 34),

                    // Bouton connexion
                    Consumer<AuthProvider>(
                      builder: (context, authProvider, _) {
                        if (authProvider.isLoading) {
                          return CircularProgressIndicator();
                        }
                        if (authProvider.getAllCountUsers() == 0) {
                          return ShadButton(
                            child: Text('inscription'),
                            onPressed: () => context.go('/signup'),
                          );
                        }
                        return SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _login,
                            onLongPress: () => context.go('/signup'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.textprimary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              'SE CONNECTER',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 26),
                  ],
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
