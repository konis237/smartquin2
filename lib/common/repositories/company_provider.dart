import 'package:flutter/material.dart';
import 'package:flutter_application_1/common/models/company_model.dart';
import 'package:flutter_application_1/services/isar/company_service.dart';

class CompanyProvider extends ChangeNotifier {
  final CompanyService _service;
  CompanyModel? _company;

  CompanyProvider(this._service) {
    loadData();
  }

  CompanyModel get company => _company ?? CompanyModel();

  Future<void> loadData() async {
    _company = await _service.fetchCompany();
    notifyListeners();
  }

  Future<void> updateCompany(CompanyModel updated) async {
    await _service.saveCompany(updated);
    _company = updated;
    notifyListeners();
  }
}
