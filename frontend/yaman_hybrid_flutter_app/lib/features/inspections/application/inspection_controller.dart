import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/inspection_entity.dart';
import 'inspection_state.dart';

class InspectionListController extends StateNotifier<InspectionState> {
  InspectionListController() : super(const InspectionInitial()) {
    loadInspections();
  }

  Future<void> loadInspections() async {
    state = const InspectionLoading();
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      final inspections = _getMockInspections();
      state = InspectionListLoaded(inspections);
    } catch (e) {
      state = InspectionError('فشل تحميل الفحوصات: $e');
    }
  }

  Future<void> refresh() async {
    await loadInspections();
  }

  void retry() {
    loadInspections();
  }

  List<InspectionEntity> _getMockInspections() {
    return [
      InspectionEntity(
        id: 1,
        uuid: 'uuid-1',
        inspectionNumber: 'INS-001',
        customerId: 101,
        vehicleMake: 'Toyota',
        vehicleModel: 'Camry',
        vehicleYear: 2022,
        vehicleLicensePlate: 'ABC123',
        vehicleMileage: 45000,
        vehicleColor: 'أسود',
        inspectionType: InspectionType.standard,
        status: InspectionStatus.draft,
        customerComplaint: 'صوت غريب من المحرك',
        observations: 'بطارية بحاجة للاستبدال',
        createdBy: 1,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now(),
      ),
      InspectionEntity(
        id: 2,
        uuid: 'uuid-2',
        inspectionNumber: 'INS-002',
        customerId: 102,
        vehicleMake: 'Honda',
        vehicleModel: 'Civic',
        vehicleYear: 2021,
        vehicleLicensePlate: 'XYZ789',
        vehicleMileage: 62000,
        vehicleColor: 'أبيض',
        inspectionType: InspectionType.custom,
        status: InspectionStatus.completed,
        customerComplaint: 'تسرب زيت من أسفل المحرك',
        observations: 'الوشيعة بحاجة صيانة',
        createdBy: 2,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      InspectionEntity(
        id: 3,
        uuid: 'uuid-3',
        inspectionNumber: 'INS-003',
        customerId: 103,
        vehicleMake: 'BMW',
        vehicleModel: 'X5',
        vehicleYear: 2023,
        vehicleLicensePlate: 'BMW001',
        vehicleMileage: 20000,
        vehicleColor: 'رمادي',
        inspectionType: InspectionType.standard,
        status: InspectionStatus.inProgress,
        customerComplaint: 'المكيف لا يبرد',
        observations: 'نظام التبريد يحتاج فحص شامل',
        createdBy: 1,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now(),
      ),
    ];
  }
}

class InspectionDetailController extends StateNotifier<InspectionState> {
  final int inspectionId;

  InspectionDetailController(this.inspectionId) : super(const InspectionInitial()) {
    loadInspectionDetail();
  }

  Future<void> loadInspectionDetail() async {
    state = const InspectionLoading();
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      final inspections = _getMockInspections();
      final inspection = inspections.firstWhere(
        (i) => i.id == inspectionId,
        orElse: () => inspections.first,
      );
      state = InspectionDetailLoaded(inspection);
    } catch (e) {
      state = InspectionError('فشل تحميل تفاصيل الفحص: $e');
    }
  }

  void retry() {
    loadInspectionDetail();
  }

  List<InspectionEntity> _getMockInspections() {
    return [
      InspectionEntity(
        id: 1,
        uuid: 'uuid-1',
        inspectionNumber: 'INS-001',
        customerId: 101,
        vehicleMake: 'Toyota',
        vehicleModel: 'Camry',
        vehicleYear: 2022,
        vehicleLicensePlate: 'ABC123',
        vehicleMileage: 45000,
        vehicleColor: 'أسود',
        inspectionType: InspectionType.standard,
        status: InspectionStatus.draft,
        customerComplaint: 'صوت غريب من المحرك',
        observations: 'بطارية بحاجة للاستبدال',
        createdBy: 1,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now(),
      ),
      InspectionEntity(
        id: 2,
        uuid: 'uuid-2',
        inspectionNumber: 'INS-002',
        customerId: 102,
        vehicleMake: 'Honda',
        vehicleModel: 'Civic',
        vehicleYear: 2021,
        vehicleLicensePlate: 'XYZ789',
        vehicleMileage: 62000,
        vehicleColor: 'أبيض',
        inspectionType: InspectionType.custom,
        status: InspectionStatus.completed,
        customerComplaint: 'تسرب زيت من أسفل المحرك',
        observations: 'الوشيعة بحاجة صيانة',
        createdBy: 2,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      InspectionEntity(
        id: 3,
        uuid: 'uuid-3',
        inspectionNumber: 'INS-003',
        customerId: 103,
        vehicleMake: 'BMW',
        vehicleModel: 'X5',
        vehicleYear: 2023,
        vehicleLicensePlate: 'BMW001',
        vehicleMileage: 20000,
        vehicleColor: 'رمادي',
        inspectionType: InspectionType.standard,
        status: InspectionStatus.inProgress,
        customerComplaint: 'المكيف لا يبرد',
        observations: 'نظام التبريد يحتاج فحص شامل',
        createdBy: 1,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now(),
      ),
    ];
  }
}

class InspectionCreateController extends StateNotifier<InspectionState> {
  InspectionCreateController() : super(const InspectionInitial());

  Future<InspectionEntity> createInspection({
    required String customerName,
    required String vehicleMake,
    required String vehicleModel,
    required int vehicleYear,
    required String vehicleLicensePlate,
    required String inspectionType,
  }) async {
    state = const InspectionCreating();
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      final newInspection = InspectionEntity(
        id: DateTime.now().millisecondsSinceEpoch,
        uuid: 'uuid-${DateTime.now().millisecondsSinceEpoch}',
        inspectionNumber: 'INS-${DateTime.now().millisecondsSinceEpoch.toString().substring(0, 6)}',
        customerId: 999,
        vehicleMake: vehicleMake,
        vehicleModel: vehicleModel,
        vehicleYear: vehicleYear,
        vehicleLicensePlate: vehicleLicensePlate,
        vehicleMileage: 0,
        vehicleColor: 'غير محدد',
        inspectionType: inspectionType == 'comprehensive' 
            ? InspectionType.custom 
            : InspectionType.standard,
        status: InspectionStatus.draft,
        customerComplaint: '',
        observations: 'فحص جديد',
        createdBy: 1,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      state = InspectionCreated(newInspection);
      return newInspection;
    } catch (e) {
      state = InspectionError('فشل إنشاء الفحص: $e');
      rethrow;
    }
  }
}

final inspectionListProvider =
    StateNotifierProvider<InspectionListController, InspectionState>((ref) {
  return InspectionListController();
});

final inspectionDetailProvider = StateNotifierProvider.family<
    InspectionDetailController,
    InspectionState,
    int>((ref, inspectionId) {
  return InspectionDetailController(inspectionId);
});

final inspectionCreateProvider =
    StateNotifierProvider<InspectionCreateController, InspectionState>((ref) {
  return InspectionCreateController();
});
