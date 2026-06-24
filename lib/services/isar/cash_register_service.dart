import 'package:flutter_application_1/common/models/cash_register_model.dart';
import 'package:flutter_application_1/common/models/sync_log_model.dart';
import 'package:flutter_application_1/services/sync/sync_tracking_service.dart';
import 'package:isar/isar.dart';

import 'isar_service.dart';

class CashRegisterService {
  final _isar = IsarService.instance;
  final SyncTrackingService _syncTracking = SyncTrackingService();

  /// OUVRIR LA CAISSE
  Future<int> openRegister(double openingBalance) async {
    final register = CashRegisterModel()
      ..openingBalance = openingBalance
      ..status = CashRegisterStatus.open
      ..openTime = DateTime.now();

    // 1️⃣ Transaction fermee proprement — on recupere l'ID genere
    final registerId = await _isar.writeTxn(() async {
      return await _isar.cashRegisterModels.put(register);
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    // Future.delayed(Duration.zero) garantit que le writeTxn est entierement termine
    Future.delayed(Duration.zero, () {
      _syncTracking.logChange(
        table: SyncTable.CashRegisterModel,
        action: SyncAction.insert,
        recordId: registerId,
        data: register,
      );
    });

    return registerId;
  }

  /// FERMER LA CAISSE
  Future<void> closeRegister(int id, double closingBalance) async {
    // 1️⃣ Transaction : mise à jour + recuperation de l'objet modifie
    final CashRegisterModel? updatedReg = await _isar.writeTxn(() async {
      final reg = await _isar.cashRegisterModels.get(id);
      if (reg == null) return null;

      reg.status = CashRegisterStatus.closed;
      reg.closingBalance = closingBalance;
      reg.closeTime = DateTime.now();

      await _isar.cashRegisterModels.put(reg);

      // On retourne l'objet pour pouvoir le logger apres
      return reg;
    });

    // 2️⃣ Logger APReS la fermeture de la transaction
    if (updatedReg != null) {
      Future.delayed(Duration.zero, () {
        _syncTracking.logChange(
          table: SyncTable.CashRegisterModel,
          action: SyncAction.update,
          recordId: id,
          data: updatedReg,
        );
      });
    }
  }

  /// GET CURRENT OPEN REGISTER
  Future<CashRegisterModel?> getOpenRegister() async {
    return await _isar.cashRegisterModels
        .filter()
        .statusEqualTo(CashRegisterStatus.open)
        .findFirst();
  }
}
