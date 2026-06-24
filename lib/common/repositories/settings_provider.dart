import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider with ChangeNotifier {
  static const String _keyShowClientName = 'show_client_name_on_invoice';
  static const String _keyEnableOrangeMoney = 'enable_orange_money_payment';

  bool _showClientNameOnInvoice = false;
  bool _enableOrangeMoneyPayment = false;

  bool get showClientNameOnInvoice => _showClientNameOnInvoice;
  bool get enableOrangeMoneyPayment => _enableOrangeMoneyPayment;

  SettingsProvider() {
    loadSettings();
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _showClientNameOnInvoice = prefs.getBool(_keyShowClientName) ?? false;
    _enableOrangeMoneyPayment = prefs.getBool(_keyEnableOrangeMoney) ?? false;
    notifyListeners();
  }

  Future<void> setShowClientNameOnInvoice(bool value) async {
    _showClientNameOnInvoice = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyShowClientName, value);
  }

  Future<void> setEnableOrangeMoneyPayment(bool value) async {
    _enableOrangeMoneyPayment = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnableOrangeMoney, value);
  }
}
