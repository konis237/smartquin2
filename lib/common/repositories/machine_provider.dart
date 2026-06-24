import 'package:flutter/material.dart';

enum MachineType { pos, compta }

class MachineProvider extends ChangeNotifier {
  MachineType? type;

  void setMachineType(MachineType t) {
    type = t;
    notifyListeners();
  }

  bool get isPOS => type == MachineType.pos;
  bool get isCompta => type == MachineType.compta;
}
