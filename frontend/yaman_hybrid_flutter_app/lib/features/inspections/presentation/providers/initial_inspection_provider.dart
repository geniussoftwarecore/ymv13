import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

final initialInspectionProvider =
    StateNotifierProvider<InspectionNotifier, InspectionModel>((ref) {
  return InspectionNotifier();
});

class InspectionNotifier extends StateNotifier<InspectionModel> {
  InspectionNotifier() : super(InspectionModel());

  void setCarMake(String make) {
    state = state.copyWith(carMake: make, carModel: null);
  }

  void setCarModel(String model) {
    state = state.copyWith(carModel: model);
  }

  void setColor(String color) {
    state = state.copyWith(color: color);
  }

  void setCategory(String category) {
    state = state.copyWith(category: category);
  }

  void setInspectionType(InspectionType type) {
    state = state.copyWith(
      inspectionType: type,
      attachments: [],
    );
  }

  void addAttachment(File file) {
    final updatedAttachments = [...state.attachments, file];
    state = state.copyWith(attachments: updatedAttachments);
  }

  void removeAttachment(int index) {
    if (index >= 0 && index < state.attachments.length) {
      final updatedAttachments = [...state.attachments];
      updatedAttachments.removeAt(index);
      state = state.copyWith(attachments: updatedAttachments);
    }
  }

  void setNotes(String notes) {
    state = state.copyWith(notes: notes);
  }

  void toggleService(String serviceId, bool selected) {
    final updatedServices = Set<String>.from(state.selectedServices);
    if (selected) {
      updatedServices.add(serviceId);
    } else {
      updatedServices.remove(serviceId);
      final updatedEngineers = Map<String, String>.from(state.serviceEngineers);
      updatedEngineers.remove(serviceId);
      state = state.copyWith(
        selectedServices: updatedServices,
        serviceEngineers: updatedEngineers,
      );
      return;
    }
    state = state.copyWith(selectedServices: updatedServices);
  }

  void assignEngineer(String serviceId, String engineerId) {
    final updatedEngineers = Map<String, String>.from(state.serviceEngineers);
    updatedEngineers[serviceId] = engineerId;
    state = state.copyWith(serviceEngineers: updatedEngineers);
  }

  void reset() {
    state = InspectionModel();
  }
}

final vehicleMakesProvider = Provider<Map<String, List<String>>>((ref) {
  return {
    'تويوتا': ['كورولا', 'كامري', 'يارس', 'لاند كروزر'],
    'هيونداي': ['الينترا', 'سوناتا', 'i10', 'توسان'],
    'نيسان': ['التيما', 'باترول', 'مايكرا', 'روج'],
    'كيا': ['سيراتو', 'أوبتيما', 'بيكانتو', 'سبورتاج'],
    'جنرال موتورز': ['سفارك', 'مليبو', 'ترافيرس'],
    'هوندا': ['أكورد', 'سيفيك', 'CR-V'],
  };
});

final vehicleColorsProvider = Provider<List<String>>((ref) {
  return [
    'أبيض',
    'أسود',
    'رمادي',
    'فضي',
    'أحمر',
    'أزرق',
    'أخضر',
    'ذهبي',
    'بيج',
  ];
});

final vehicleCategoriesProvider = Provider<List<String>>((ref) {
  return [
    'سيارة سيدان',
    'سيارة SUV',
    'سيارة بيك أب',
    'سيارة باص',
    'سيارة فان',
    'سيارة رياضية',
  ];
});

final servicesProvider = Provider<List<ServiceData>>((ref) {
  return [
    ServiceData(
      id: '1',
      arabicName: 'تشخيص المحرك',
      englishName: 'Engine Diagnosis',
      specialization: 'engine',
    ),
    ServiceData(
      id: '2',
      arabicName: 'تغيير الزيت',
      englishName: 'Oil Change',
      specialization: 'maintenance',
    ),
    ServiceData(
      id: '3',
      arabicName: 'فحص الفرامل',
      englishName: 'Brake Inspection',
      specialization: 'brakes',
    ),
    ServiceData(
      id: '4',
      arabicName: 'فحص الإطارات',
      englishName: 'Tire Inspection',
      specialization: 'tires',
    ),
    ServiceData(
      id: '5',
      arabicName: 'فحص البطارية',
      englishName: 'Battery Check',
      specialization: 'electrical',
    ),
    ServiceData(
      id: '6',
      arabicName: 'فحص التبريد',
      englishName: 'Cooling System Check',
      specialization: 'cooling',
    ),
    ServiceData(
      id: '7',
      arabicName: 'فحص الإضاءة',
      englishName: 'Lighting Check',
      specialization: 'electrical',
    ),
    ServiceData(
      id: '8',
      arabicName: 'فحص الهيكل',
      englishName: 'Body Check',
      specialization: 'body',
    ),
  ];
});

final engineersProvider = Provider<List<EngineerData>>((ref) {
  return [
    EngineerData(
      id: '1',
      name: 'علي محمد',
      specialization: 'engine',
      isAvailable: true,
    ),
    EngineerData(
      id: '2',
      name: 'خالد عمر',
      specialization: 'brakes',
      isAvailable: true,
    ),
    EngineerData(
      id: '3',
      name: 'سارة علي',
      specialization: 'electrical',
      isAvailable: true,
    ),
    EngineerData(
      id: '4',
      name: 'فاطمة حسن',
      specialization: 'maintenance',
      isAvailable: true,
    ),
    EngineerData(
      id: '5',
      name: 'محمود أحمد',
      specialization: 'tires',
      isAvailable: false,
    ),
    EngineerData(
      id: '6',
      name: 'زيد عبدالله',
      specialization: 'cooling',
      isAvailable: true,
    ),
    EngineerData(
      id: '7',
      name: 'ليلى فرح',
      specialization: 'body',
      isAvailable: true,
    ),
  ];
});
