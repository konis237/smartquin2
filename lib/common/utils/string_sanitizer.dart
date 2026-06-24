class StringSanitizer {
  static const Map<String, String> _accentMap = {
    'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a',
    'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
    'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
    'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
    'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u',
    'ý': 'y', 'ÿ': 'y',
    'ç': 'c', 'ñ': 'n', 'æ': 'ae', 'œ': 'oe',
    'À': 'A', 'Á': 'A', 'Â': 'A', 'Ã': 'A', 'Ä': 'A', 'Å': 'A',
    'È': 'E', 'É': 'E', 'Ê': 'E', 'Ë': 'E',
    'Ì': 'I', 'Í': 'I', 'Î': 'I', 'Ï': 'I',
    'Ò': 'O', 'Ó': 'O', 'Ô': 'O', 'Õ': 'O', 'Ö': 'O',
    'Ù': 'U', 'Ú': 'U', 'Û': 'U', 'Ü': 'U',
    'Ý': 'Y',
    'Ç': 'C', 'Ñ': 'N', 'Æ': 'AE', 'Œ': 'OE',
    // Caractères corrompus fréquents
    'Ã©': 'e', 'Ã¨': 'e', 'Ã ': 'a', 'Ãª': 'e',
    'Ã®': 'i', 'Ã´': 'o', 'Ã»': 'u', 'Ã§': 'c',
    'â€™': "'", 'â€œ': '"', 'â€': '"',
  };

  static String? sanitize2(String value) {
    if (value.isEmpty) return value;

    String result = value;

    // 1. Remplacer les séquences corrompues en premier
    _accentMap.forEach((key, replacement) {
      result = result.replaceAll(key, replacement);
    });

    // 2. Garder uniquement ASCII imprimable + espaces courants
    final buffer = StringBuffer();
    for (final rune in result.runes) {
      if (rune >= 32 && rune <= 126) {
        // ASCII standard imprimable
        buffer.writeCharCode(rune);
      } else if (rune == 9 || rune == 10 || rune == 13) {
        // Tab, LF, CR
        buffer.writeCharCode(rune);
      }
      // Tout le reste est ignoré
    }

    return buffer.toString();
  }

  static String? sanitize(String? value) {
    if (value == null) return null;
    if (value.isEmpty) return value;

    String result = value;

    // 1. Remplacer les séquences corrompues en premier
    _accentMap.forEach((key, replacement) {
      result = result.replaceAll(key, replacement);
    });

    // 2. Garder uniquement ASCII imprimable + espaces courants
    final buffer = StringBuffer();
    for (final rune in result.runes) {
      if (rune >= 32 && rune <= 126) {
        // ASCII standard imprimable
        buffer.writeCharCode(rune);
      } else if (rune == 9 || rune == 10 || rune == 13) {
        // Tab, LF, CR
        buffer.writeCharCode(rune);
      }
      // Tout le reste est ignoré
    }

    return buffer.toString();
  }

  static Map<String, dynamic> sanitizeMap(Map<String, dynamic> data) {
    return data.map((key, value) {
      if (value == null) return MapEntry(key, value);
      if (value is String) return MapEntry(key, sanitize(value));
      if (value is List) return MapEntry(key, _sanitizeList(value));
      if (value is Map<String, dynamic>) return MapEntry(key, sanitizeMap(value));
      return MapEntry(key, value);
    });
  }

  static List<dynamic> _sanitizeList(List<dynamic> list) {
    return list.map((e) {
      if (e == null) return e;
      if (e is String) return sanitize(e);
      if (e is Map<String, dynamic>) return sanitizeMap(e);
      return e;
    }).toList();
  }
}
