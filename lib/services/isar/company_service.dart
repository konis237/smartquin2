import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart'; // ✅ Import du log
import 'package:flutter_application_1/services/isar/isar_service.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart'; // ✅ Import du tracker
import 'package:isar/isar.dart';

class CompanyService {
  Isar get isar => IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService(); // ✅ Instance du tracker

  Future<CompanyModel> fetchCompany() async {
    // On utilise souvent l'ID 1 ou 0 pour un singleton
    final company = await isar.companyModels.get(0);
    return company ?? CompanyModel();
  }

  /// SAUVEGARDER / METTRE À JOUR
  Future<void> saveCompany(CompanyModel company) async {
    await isar.writeTxn(() async {
      company.id = 0; // On force l'ID pour maintenir le singleton

      // On verifie si elle existe dejà pour definir l'action (Insert ou Update)
      final existing = await isar.companyModels.get(0);
      final action = (existing == null) ? SyncAction.insert : SyncAction.update;

      await isar.companyModels.put(company);

      // ✅ Log de l'action
      _syncTracking.logChange(
        table: SyncTable.CompanyModel,
        action: action,
        recordId: 0,
        data: company,
      );
    });
  }

  /// SUPPRIMER (Si necessaire)
  Future<void> deleteCompany() async {
    await isar.writeTxn(() async {
      final success = await isar.companyModels.delete(0);

      if (success) {
        // ✅ Log de la suppression
        _syncTracking.logChange(
          table: SyncTable.CompanyModel,
          action: SyncAction.delete,
          recordId: 0,
          data: null, // Pas besoin de data pour un delete
        );
      }
    });
  }
}
