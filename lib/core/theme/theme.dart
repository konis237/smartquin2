import 'package:flutter/material.dart';

// --- Definition de la classe contenant toutes les couleurs ---
// (Copiee de votre prompt pour reference complete)
class AppColors {
  // Palette Primaire
  static const Color backgroundColor = Color(0xFFFEFFFE);
  static const Color secondary = Color(0xFFF8F8FA);
  static const Color textsecondary = Color(0xFF9DA2A3);
  static const Color textprimary = Color(0xFF747F7D);
  static const Color backgroundCard = Color(0xFF70B49E);
  static const Color textHeading = Color.fromARGB(255, 40, 102, 73);
  static const Color background = Color(0xFE1E1E1E);

  ////////////////////////
  static const Color primary50 = Color(0xFFF0F9FF);
  static const Color primary100 = Color(0xFFE0F2FE);
  static const Color primary500 = Color(0xFF0EA5E9);
  static const Color primary600 = Color(0xFF0284C7);
  static const Color primary900 = Color(0xFF0C4A6E);

  // Palette Neutre (Slate)
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);

  // Couleurs Semantiques
  static const Color green100 = Color(0xFFDCFCE7);
  static const Color green500 = Color(0xFF22C55E);
  static const Color green600 = Color(0xFF16A34A);

  static const Color red100 = Color(0xFFFEE2E2);
  static const Color red500 = Color(0xFFEF4444);
  static const Color red600 = Color(0xFFDC2626);

  static const Color orange100 = Color(0xFFFFEDD5);
  static const Color orange500 = Color(0xFFF97316);

  // Accents
  static const Color blue600 = Color(0xFF2563EB);
  static const Color purple600 = Color(0xFF9333EA);
}

// -----------------------------------------------------------------
// --- Variables de Couleur Simples pour un acces direct (ALIAS) ---
// -----------------------------------------------------------------

// --- Palette Primaire (Sky Blue) ---
const Color primary50 = AppColors.primary50;
const Color primary100 = AppColors.primary100;
const Color primaryColor = AppColors.primary500; // Alias pour primary-500
const Color primary600 = AppColors.primary600;
const Color primary900 = AppColors.primary900;

// --- Palette Neutre (Slate) ---
const Color slateBackground = AppColors.slate50; // Fond principal
const Color slateBorderLight = AppColors.slate100;
const Color slateBorder = AppColors.slate200;
const Color slateInactive = AppColors.slate300;
const Color slateTextSecondary = AppColors.slate400; // Texte secondaire
const Color slateTextBody = AppColors.slate500; // Texte de corps
const Color slate600 = AppColors.slate600;
const Color slate700 = AppColors.slate700;
const Color slateTitle = AppColors.slate800; // Titres principaux
const Color slateDark = AppColors.slate900; // Fond tres sombre

// --- Couleurs Semantiques (Succes, Erreur, Warning) ---
const Color successBackground = AppColors.green100;
const Color successColor = AppColors.green500;
const Color success600 = AppColors.green600;

const Color errorBackground = AppColors.red100;
const Color errorColor = AppColors.red500;
const Color error600 = AppColors.red600;

const Color warningBackground = AppColors.orange100;
const Color warningColor = AppColors.orange500;

// --- Couleurs d'Accent ---
const Color infoColor = AppColors.blue600; // Accent secondaire/Info
const Color salariesColor = AppColors.purple600; // Categorie Salaires

// -----------------------------------------------------------------
