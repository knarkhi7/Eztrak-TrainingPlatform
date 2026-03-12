import 'dart:io';

class Device {
  final String id;
  final String? supplier;
  final String? make;
  final String? model;
  final String? vinSerial;
  final String? licensePlate;
  final double? mileage;
  final String? responsibleParty;
  final String? condition;
  final File? photo;
  final String? notes;
  final String? gpsTag;
  final DateTime checkOutTimestamp;
  final List<CheckInRecord> checkInRecords;

  Device({
    required this.id,
    this.supplier,
    this.make,
    this.model,
    this.vinSerial,
    this.licensePlate,
    this.mileage,
    this.responsibleParty,
    this.condition,
    this.photo,
    this.notes,
    this.gpsTag,
    required this.checkOutTimestamp,
    List<CheckInRecord>? checkInRecords,
  }) : checkInRecords = checkInRecords ?? [];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'supplier': supplier,
      'make': make,
      'model': model,
      'vinSerial': vinSerial,
      'licensePlate': licensePlate,
      'mileage': mileage,
      'responsibleParty': responsibleParty,
      'condition': condition,
      'notes': notes,
      'gpsTag': gpsTag,
      'checkOutTimestamp': checkOutTimestamp.toIso8601String(),
      'checkInRecords': checkInRecords.map((record) => record.toJson()).toList(),
    };
  }

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      supplier: json['supplier'],
      make: json['make'],
      model: json['model'],
      vinSerial: json['vinSerial'],
      licensePlate: json['licensePlate'],
      mileage: json['mileage']?.toDouble(),
      responsibleParty: json['responsibleParty'],
      condition: json['condition'],
      notes: json['notes'],
      gpsTag: json['gpsTag'],
      checkOutTimestamp: DateTime.parse(json['checkOutTimestamp']),
      checkInRecords: (json['checkInRecords'] as List<dynamic>?)
              ?.map((record) => CheckInRecord.fromJson(record))
              .toList() ??
          [],
    );
  }

  Device copyWith({
    String? id,
    String? supplier,
    String? make,
    String? model,
    String? vinSerial,
    String? licensePlate,
    double? mileage,
    String? responsibleParty,
    String? condition,
    File? photo,
    String? notes,
    String? gpsTag,
    DateTime? checkOutTimestamp,
    List<CheckInRecord>? checkInRecords,
  }) {
    return Device(
      id: id ?? this.id,
      supplier: supplier ?? this.supplier,
      make: make ?? this.make,
      model: model ?? this.model,
      vinSerial: vinSerial ?? this.vinSerial,
      licensePlate: licensePlate ?? this.licensePlate,
      mileage: mileage ?? this.mileage,
      responsibleParty: responsibleParty ?? this.responsibleParty,
      condition: condition ?? this.condition,
      photo: photo ?? this.photo,
      notes: notes ?? this.notes,
      gpsTag: gpsTag ?? this.gpsTag,
      checkOutTimestamp: checkOutTimestamp ?? this.checkOutTimestamp,
      checkInRecords: checkInRecords ?? this.checkInRecords,
    );
  }
}

class CheckInRecord {
  final String id;
  final double? mileage;
  final String? condition;
  final File? photo;
  final String? notes;
  final DateTime checkInTimestamp;

  CheckInRecord({
    required this.id,
    this.mileage,
    this.condition,
    this.photo,
    this.notes,
    required this.checkInTimestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mileage': mileage,
      'condition': condition,
      'notes': notes,
      'checkInTimestamp': checkInTimestamp.toIso8601String(),
    };
  }

  factory CheckInRecord.fromJson(Map<String, dynamic> json) {
    return CheckInRecord(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      mileage: json['mileage']?.toDouble(),
      condition: json['condition'],
      notes: json['notes'],
      checkInTimestamp: DateTime.parse(json['checkInTimestamp']),
    );
  }

  CheckInRecord copyWith({
    String? id,
    double? mileage,
    String? condition,
    File? photo,
    String? notes,
    DateTime? checkInTimestamp,
  }) {
    return CheckInRecord(
      id: id ?? this.id,
      mileage: mileage ?? this.mileage,
      condition: condition ?? this.condition,
      photo: photo ?? this.photo,
      notes: notes ?? this.notes,
      checkInTimestamp: checkInTimestamp ?? this.checkInTimestamp,
    );
  }
}

