import 'dart:io';

enum InspectionType { normal, custom }

class InspectionModel {
  final String? carMake;
  final String? carModel;
  final String? color;
  final String? category;
  final InspectionType inspectionType;
  final List<File> attachments;
  final String notes;
  final Set<String> selectedServices;
  final Map<String, String> serviceEngineers;

  InspectionModel({
    this.carMake,
    this.carModel,
    this.color,
    this.category,
    this.inspectionType = InspectionType.normal,
    this.attachments = const [],
    this.notes = '',
    this.selectedServices = const {},
    this.serviceEngineers = const {},
  });

  InspectionModel copyWith({
    String? carMake,
    String? carModel,
    String? color,
    String? category,
    InspectionType? inspectionType,
    List<File>? attachments,
    String? notes,
    Set<String>? selectedServices,
    Map<String, String>? serviceEngineers,
  }) {
    return InspectionModel(
      carMake: carMake ?? this.carMake,
      carModel: carModel ?? this.carModel,
      color: color ?? this.color,
      category: category ?? this.category,
      inspectionType: inspectionType ?? this.inspectionType,
      attachments: attachments ?? this.attachments,
      notes: notes ?? this.notes,
      selectedServices: selectedServices ?? this.selectedServices,
      serviceEngineers: serviceEngineers ?? this.serviceEngineers,
    );
  }

  bool get isValid => carMake != null && carModel != null && color != null && category != null;
}

class ServiceData {
  final String id;
  final String arabicName;
  final String englishName;
  final String? specialization;

  ServiceData({
    required this.id,
    required this.arabicName,
    required this.englishName,
    this.specialization,
  });

  String get displayName => arabicName;
}

class EngineerData {
  final String id;
  final String name;
  final String? specialization;
  final bool isAvailable;

  EngineerData({
    required this.id,
    required this.name,
    this.specialization,
    this.isAvailable = true,
  });
}

class VehicleMake {
  final String name;
  final List<String> models;

  VehicleMake({required this.name, required this.models});
}
