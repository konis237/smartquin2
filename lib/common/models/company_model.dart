import 'package:isar/isar.dart';

part 'company_model.g.dart';

@collection
class CompanyModel {
  Id id = 0; // On utilise 0 pour avoir une instance unique (Singleton)

  String name = "QUINCAILLERIE ZM CONSTRUCTION";
  String subtitle = "Vente en Gros & Detail des materiaux de construction";
  String address = "Situe à LEBOUDI II (Depôt de bois)";
  String phone = "+237 6 58 856 347 / 676 678 193 / 694 895 890";
  String rc = "RC/DLA/2022/M/2767";

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subtitle': subtitle,
        'address': address,
        'phone': phone,
        'rc': rc,
      };

  static CompanyModel fromJson(Map<String, dynamic> json) {
    return CompanyModel()
      ..id = json['id'] ?? 0
      ..name = json['name']
      ..subtitle = json['subtitle']
      ..address = json['address']
      ..phone = json['phone']
      ..rc = json['rc'];
  }
}
