import 'package:isar/isar.dart';

part 'transport_model.g.dart';

@collection
class TransportModel {
  Id id = Isar.autoIncrement;

  // Reference
  @Index()
  late String transportNumber; // TRANS-001

  // Lie à quoi ?
  late int linkedToId;

  // Details transport
  late double cost; // Coût du transport

  // Dates
  @Index()
  late DateTime scheduledDate; // Date prevue

  late DateTime createdAt;

  // Notes
  String? notes;

  TransportModel();
  Map<String, dynamic> toJson() => {
        'id': id == Isar.autoIncrement ? null : id,
        'transportNumber': transportNumber,
        'linkedToId': linkedToId,
        'cost': cost,
        'scheduledDate': scheduledDate.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'notes': notes,
      };

  static TransportModel fromJson(Map<String, dynamic> json) {
    return TransportModel()
      ..id = json['id'] ?? Isar.autoIncrement
      ..transportNumber = json['transportNumber']
      ..linkedToId = json['linkedToId']
      ..cost = (json['cost'] as num).toDouble()
      ..scheduledDate = DateTime.parse(json['scheduledDate'])
      ..createdAt = DateTime.parse(json['createdAt'])
      ..notes = json['notes'];
  }
}
