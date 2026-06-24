import 'package:isar/isar.dart';

part 'print_settings_model.g.dart';

@collection
class PrintSettingsModel {
  Id id = Isar.autoIncrement;

  /// Activer l'impression à distance via le serveur
  late bool printViaServer;

  /// ID de l'imprimante par defaut (optionnel)
  String? defaultPrinterId;

  /// Nom de l'imprimante par defaut (optionnel)
  String? defaultPrinterName;

  /// Date de derniere modification
  late DateTime updatedAt;

  PrintSettingsModel() {
    printViaServer = false;
    updatedAt = DateTime.now();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'printViaServer': printViaServer,
        'defaultPrinterId': defaultPrinterId,
        'defaultPrinterName': defaultPrinterName,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory PrintSettingsModel.fromJson(Map<String, dynamic> json) {
    return PrintSettingsModel()
      ..id = json['id'] as int? ?? Isar.autoIncrement
      ..printViaServer = json['printViaServer'] as bool? ?? false
      ..defaultPrinterId = json['defaultPrinterId'] as String?
      ..defaultPrinterName = json['defaultPrinterName'] as String?
      ..updatedAt = DateTime.parse(json['updatedAt'] as String);
  }
}
