import 'package:flutter/material.dart';

/// Helper pour formater les dates de maniere relative
class DateFormatter {
  /// Formate une date de maniere intelligente
  /// Exemples:
  /// - Aujourd'hui 14h30
  /// - Hier 09h15
  /// - Avant-hier 18h00
  /// - Il y a 3 jours
  /// - La semaine passee
  /// - Le 15 nov.
  /// - Le 15 nov. 2023
  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    // Même jour
    if (_isSameDay(date, now)) {
      return "Aujourd'hui ${_formatTime(date)}";
    }

    // Hier
    if (_isSameDay(date, now.subtract(const Duration(days: 1)))) {
      return "Hier ${_formatTime(date)}";
    }

    // Avant-hier
    if (_isSameDay(date, now.subtract(const Duration(days: 2)))) {
      return "Avant-hier ${_formatTime(date)}";
    }

    // Il y a 3-6 jours
    if (difference.inDays >= 3 && difference.inDays <= 6) {
      return "Il y a ${difference.inDays} jours";
    }

    // La semaine passee (7-13 jours)
    if (difference.inDays >= 7 && difference.inDays <= 13) {
      return "La semaine passee";
    }

    // Il y a X semaines (14-27 jours)
    if (difference.inDays >= 14 && difference.inDays <= 27) {
      final weeks = (difference.inDays / 7).floor();
      return "Il y a $weeks semaines";
    }

    // Le mois passe (28 jours - 2 mois)
    if (difference.inDays >= 28 && difference.inDays < 60) {
      return "Le mois passe";
    }

    // Il y a X mois (2-11 mois)
    if (difference.inDays >= 60 && difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return "Il y a $months mois";
    }

    // Même annee : "Le 15 nov."
    if (date.year == now.year) {
      return "Le ${date.day} ${_getShortMonthName(date.month)}";
    }

    // Annee differente : "Le 15 nov. 2023"
    return "Le ${date.day} ${_getShortMonthName(date.month)} ${date.year}";
  }

  /// Version courte sans l'heure
  static String formatRelativeDateShort(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (_isSameDay(date, now)) {
      return "Aujourd'hui";
    }

    if (_isSameDay(date, now.subtract(const Duration(days: 1)))) {
      return "Hier";
    }

    if (_isSameDay(date, now.subtract(const Duration(days: 2)))) {
      return "Avant-hier";
    }

    if (difference.inDays >= 3 && difference.inDays <= 6) {
      return "${difference.inDays}j";
    }

    if (difference.inDays >= 7 && difference.inDays <= 13) {
      return "1 sem.";
    }

    if (difference.inDays >= 14 && difference.inDays <= 27) {
      final weeks = (difference.inDays / 7).floor();
      return "$weeks sem.";
    }

    if (difference.inDays >= 28 && difference.inDays < 60) {
      return "1 mois";
    }

    if (difference.inDays >= 60 && difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return "$months mois";
    }

    if (date.year == now.year) {
      return "${date.day} ${_getShortMonthName(date.month)}";
    }

    return "${date.day} ${_getShortMonthName(date.month)} ${date.year}";
  }

  /// Version avec icône et couleur pour Flutter
  static Widget formatRelativeDateWidget(DateTime date, {TextStyle? style}) {
    final now = DateTime.now();
    final difference = now.difference(date);

    IconData icon;
    Color color;
    String text = formatRelativeDate(date);

    // Determiner l'icône et la couleur
    if (difference.inHours < 24) {
      icon = Icons.access_time;
      color = Colors.green;
    } else if (difference.inDays <= 2) {
      icon = Icons.calendar_today;
      color = Colors.blue;
    } else if (difference.inDays <= 7) {
      icon = Icons.calendar_today;
      color = Colors.orange;
    } else {
      icon = Icons.calendar_month;
      color = Colors.grey;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: style?.copyWith(color: color) ?? TextStyle(fontSize: 12, color: color),
        ),
      ],
    );
  }

  /// Formate juste l'heure (14h30)
  static String _formatTime(DateTime date) {
    return "${date.hour.toString().padLeft(2, '0')}h${date.minute.toString().padLeft(2, '0')}";
  }

  /// Verifie si deux dates sont le même jour
  static bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
  }

  /// Retourne le nom abrege du mois en français
  static String _getShortMonthName(int month) {
    const months = [
      'jan.',
      'fev.',
      'mars',
      'avr.',
      'mai',
      'juin',
      'juil.',
      'août',
      'sept.',
      'oct.',
      'nov.',
      'dec.'
    ];
    return months[month - 1];
  }

  /// Retourne le nom complet du mois en français
  static String _getFullMonthName(int month) {
    const months = [
      'janvier',
      'fevrier',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'decembre'
    ];
    return months[month - 1];
  }

  /// Format detaille avec jour de la semaine
  /// Ex: "Lundi 18 decembre 2024 à 14h30"
  static String formatDetailed(DateTime date) {
    final dayName = _getDayName(date.weekday);
    final monthName = _getFullMonthName(date.month);
    final time = _formatTime(date);
    return "$dayName ${date.day} $monthName ${date.year} à $time";
  }

  /// Retourne le nom du jour en français
  static String _getDayName(int weekday) {
    const days = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
    return days[weekday - 1];
  }

  /// Format court pour tableaux (19/12/24 14h30)
  static String formatCompact(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.year.toString().substring(2)} "
        "${_formatTime(date)}";
  }

  /// Format pour export/logs (2024-12-19 14:30:00)
  static String formatISO(DateTime date) {
    return "${date.year}-"
        "${date.month.toString().padLeft(2, '0')}-"
        "${date.day.toString().padLeft(2, '0')} "
        "${date.hour.toString().padLeft(2, '0')}:"
        "${date.minute.toString().padLeft(2, '0')}:"
        "${date.second.toString().padLeft(2, '0')}";
  }

  /// Temps ecoule depuis (ex: "il y a 5 minutes")
  static String formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inSeconds < 60) {
      return "À l'instant";
    }

    if (difference.inMinutes < 60) {
      return "Il y a ${difference.inMinutes} min";
    }

    if (difference.inHours < 24) {
      return "Il y a ${difference.inHours}h";
    }

    if (difference.inDays < 7) {
      return "Il y a ${difference.inDays}j";
    }

    if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return "Il y a $weeks sem.";
    }

    if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return "Il y a $months mois";
    }

    final years = (difference.inDays / 365).floor();
    return "Il y a $years an${years > 1 ? 's' : ''}";
  }
}

/// Extension pour faciliter l'utilisation
extension DateTimeFormatting on DateTime {
  /// Formate la date de maniere relative
  String toRelativeString() => DateFormatter.formatRelativeDate(this);

  /// Formate la date de maniere courte
  String toRelativeStringShort() => DateFormatter.formatRelativeDateShort(this);

  /// Formate en temps ecoule
  String toTimeAgo() => DateFormatter.formatTimeAgo(this);

  /// Formate en format detaille
  String toDetailedString() => DateFormatter.formatDetailed(this);

  /// Formate en format compact
  String toCompactString() => DateFormatter.formatCompact(this);

  /// Formate en format ISO
  String toISOString() => DateFormatter.formatISO(this);
}
