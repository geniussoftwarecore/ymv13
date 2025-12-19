import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/inspection_entity.dart';

class InspectionException implements Exception {
  final String message;
  InspectionException(this.message);

  @override
  String toString() => message;
}

class InspectionControllerState {
  final bool isLoading;
  final String? error;
  final InspectionEntity? inspection;
  final List<Map<String, dynamic>> availableEngineers;
  final List<Map<String, dynamic>> availableServices;

  InspectionControllerState({
    this.isLoading = false,
    this.error,
    this.inspection,
    this.availableEngineers = const [],
    this.availableServices = const [],
  });

  InspectionControllerState copyWith({
    bool? isLoading,
    String? error,
    InspectionEntity? inspection,
    List<Map<String, dynamic>>? availableEngineers,
    List<Map<String, dynamic>>? availableServices,
  }) {
    return InspectionControllerState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      inspection: inspection ?? this.inspection,
      availableEngineers: availableEngineers ?? this.availableEngineers,
      availableServices: availableServices ?? this.availableServices,
    );
  }
}

class InspectionService {
  final Dio _dio;
  final String? _token;

  InspectionService({Dio? dio, String? token})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
              ),
            ),
        _token = token;

  Map<String, dynamic> _buildHeaders() {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Future<InspectionEntity> createInspection({
    required int customerId,
    required String vehicleMake,
    required String vehicleModel,
    required int vehicleYear,
    required String vehicleLicensePlate,
    required int vehicleMileage,
    required String vehicleColor,
    required String inspectionType,
    required String customerComplaint,
    required String notes,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/inspections',
        options: Options(headers: _buildHeaders()),
        data: {
          'customer_id': customerId,
          'vehicle_make': vehicleMake,
          'vehicle_model': vehicleModel,
          'vehicle_year': vehicleYear,
          'vehicle_license_plate': vehicleLicensePlate,
          'vehicle_mileage': vehicleMileage,
          'vehicle_color': vehicleColor,
          'inspection_type': inspectionType,
          'customer_complaint': customerComplaint,
          'observations': notes,
          'status': 'draft',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return _parseInspection(response.data['data'] ?? response.data);
      }
      throw InspectionException('Failed to create inspection: ${response.statusCode}');
    } catch (e) {
      throw InspectionException('Error creating inspection: $e');
    }
  }

  Future<void> addInspectionService({
    required int inspectionId,
    required int serviceId,
    required String serviceName,
    required double estimatedCost,
    required int assignedEngineerId,
    required String notes,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/inspections/$inspectionId/services',
        options: Options(headers: _buildHeaders()),
        data: {
          'service_id': serviceId,
          'service_name': serviceName,
          'estimated_cost': estimatedCost,
          'assigned_engineer_id': assignedEngineerId,
          'notes': notes,
        },
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw InspectionException('Failed to add service: ${response.statusCode}');
      }
    } catch (e) {
      throw InspectionException('Error adding service: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getAvailableEngineers() async {
    try {
      final response = await _dio.get(
        '${AppConstants.userManagementServiceUrl}/engineers/available',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((e) => e as Map<String, dynamic>).toList();
      }
      return [];
    } catch (e) {
      throw InspectionException('Error fetching engineers: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getAvailableServices() async {
    try {
      final response = await _dio.get(
        '${AppConstants.serviceCatalogServiceUrl}/services/available',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((e) => e as Map<String, dynamic>).toList();
      }
      return [];
    } catch (e) {
      throw InspectionException('Error fetching services: $e');
    }
  }

  Future<InspectionEntity> getInspection(int inspectionId) async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/inspections/$inspectionId',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return _parseInspection(response.data['data'] ?? response.data);
      }
      throw InspectionException('Failed to fetch inspection: ${response.statusCode}');
    } catch (e) {
      throw InspectionException('Error fetching inspection: $e');
    }
  }

  Future<Map<String, dynamic>> submitInspectionToSales(int inspectionId) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/inspections/$inspectionId/submit-to-sales',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return response.data['data'] ?? response.data;
      }
      throw InspectionException('Failed to submit inspection: ${response.statusCode}');
    } catch (e) {
      throw InspectionException('Error submitting inspection: $e');
    }
  }

  InspectionEntity _parseInspection(dynamic data) {
    final json = data as Map<String, dynamic>;
    return InspectionEntity(
      id: json['id'] as int? ?? 0,
      uuid: json['uuid'] as String? ?? '',
      inspectionNumber: json['inspection_number'] as String? ?? '',
      customerId: json['customer_id'] as int? ?? 0,
      vehicleTypeId: json['vehicle_type_id'] as int?,
      vehicleMake: json['vehicle_make'] as String? ?? '',
      vehicleModel: json['vehicle_model'] as String? ?? '',
      vehicleYear: json['vehicle_year'] as int? ?? 0,
      vehicleVin: json['vehicle_vin'] as String?,
      vehicleLicensePlate: json['vehicle_license_plate'] as String? ?? '',
      vehicleMileage: json['vehicle_mileage'] as int? ?? 0,
      vehicleColor: json['vehicle_color'] as String? ?? '',
      vehicleTrim: json['vehicle_trim'] as String?,
      inspectionType: _parseInspectionType(json['inspection_type'] as String? ?? 'standard'),
      status: _parseInspectionStatus(json['status'] as String? ?? 'draft'),
      inspectorId: json['inspector_id'] as int?,
      customerComplaint: json['customer_complaint'] as String? ?? '',
      observations: json['observations'] as String? ?? '',
      recommendations: json['recommendations'] as String?,
      attachments: (json['attachments'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [],
      scheduledDate: json['scheduled_date'] != null ? DateTime.parse(json['scheduled_date'] as String) : null,
      startedAt: json['started_at'] != null ? DateTime.parse(json['started_at'] as String) : null,
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at'] as String) : null,
      convertedToWorkOrderId: json['converted_to_work_order_id'] as int?,
      convertedBy: json['converted_by'] as int?,
      convertedAt: json['converted_at'] != null ? DateTime.parse(json['converted_at'] as String) : null,
      createdBy: json['created_by'] as int? ?? 0,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : DateTime.now(),
    );
  }

  InspectionType _parseInspectionType(String type) {
    return switch (type.toLowerCase()) {
      'standard' => InspectionType.standard,
      'comprehensive' || 'pre_purchase' => InspectionType.custom,
      _ => InspectionType.standard,
    };
  }

  InspectionStatus _parseInspectionStatus(String status) {
    return switch (status.toLowerCase()) {
      'draft' => InspectionStatus.draft,
      'in_progress' => InspectionStatus.inProgress,
      'completed' => InspectionStatus.completed,
      'submitted' => InspectionStatus.convertedToWorkOrder,
      _ => InspectionStatus.draft,
    };
  }
}

class InspectionController extends StateNotifier<InspectionControllerState> {
  final InspectionService _service;

  InspectionController(this._service) : super(InspectionControllerState());

  Future<void> createInspection({
    required int customerId,
    required String vehicleMake,
    required String vehicleModel,
    required int vehicleYear,
    required String vehicleLicensePlate,
    required int vehicleMileage,
    required String vehicleColor,
    required String inspectionType,
    required String customerComplaint,
    required String notes,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final inspection = await _service.createInspection(
        customerId: customerId,
        vehicleMake: vehicleMake,
        vehicleModel: vehicleModel,
        vehicleYear: vehicleYear,
        vehicleLicensePlate: vehicleLicensePlate,
        vehicleMileage: vehicleMileage,
        vehicleColor: vehicleColor,
        inspectionType: inspectionType,
        customerComplaint: customerComplaint,
        notes: notes,
      );
      state = state.copyWith(inspection: inspection, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      rethrow;
    }
  }

  Future<void> addService({
    required int inspectionId,
    required int serviceId,
    required String serviceName,
    required double estimatedCost,
    required int assignedEngineerId,
    required String notes,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.addInspectionService(
        inspectionId: inspectionId,
        serviceId: serviceId,
        serviceName: serviceName,
        estimatedCost: estimatedCost,
        assignedEngineerId: assignedEngineerId,
        notes: notes,
      );
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      rethrow;
    }
  }

  Future<void> loadEngineers() async {
    try {
      final engineers = await _service.getAvailableEngineers();
      state = state.copyWith(availableEngineers: engineers);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> loadServices() async {
    try {
      final services = await _service.getAvailableServices();
      state = state.copyWith(availableServices: services);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> submitToSales(int inspectionId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.submitInspectionToSales(inspectionId);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      rethrow;
    }
  }
}

final inspectionServiceProvider = FutureProvider<InspectionService>((ref) async {
  const storage = FlutterSecureStorage();
  final token = await storage.read(key: 'auth_access_token');
  return InspectionService(token: token);
});

final inspectionControllerProvider =
    StateNotifierProvider<InspectionController, InspectionControllerState>((ref) {
  final service = InspectionService();
  return InspectionController(service);
});
