import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/models/inspection_models_extended.dart';
import '../../data/models/service_model.dart';

class ServicesEditorException implements Exception {
  final String message;
  ServicesEditorException(this.message);

  @override
  String toString() => message;
}

class ServicesEditorControllerState {
  final bool isLoading;
  final String? error;
  final List<InspectionProblem> problems;
  final List<Service> services;
  final List<Map<String, dynamic>> availableEngineers;
  final List<ServiceCategory> serviceCategories;
  final String? selectedProblemId;

  ServicesEditorControllerState({
    this.isLoading = false,
    this.error,
    this.problems = const [],
    this.services = const [],
    this.availableEngineers = const [],
    this.serviceCategories = const [],
    this.selectedProblemId,
  });

  ServicesEditorControllerState copyWith({
    bool? isLoading,
    String? error,
    List<InspectionProblem>? problems,
    List<Service>? services,
    List<Map<String, dynamic>>? availableEngineers,
    List<ServiceCategory>? serviceCategories,
    String? selectedProblemId,
  }) {
    return ServicesEditorControllerState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      problems: problems ?? this.problems,
      services: services ?? this.services,
      availableEngineers: availableEngineers ?? this.availableEngineers,
      serviceCategories: serviceCategories ?? this.serviceCategories,
      selectedProblemId: selectedProblemId ?? this.selectedProblemId,
    );
  }

  int getServicesCountForProblem(String problemId) {
    return services.where((s) => s.id == problemId).length;
  }

  bool allProblemsHaveServices() {
    return problems.every((problem) => getServicesCountForProblem(problem.id) > 0);
  }
}

class ServicesEditorService {
  final Dio _dio;
  final String? _token;

  ServicesEditorService({Dio? dio, String? token})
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

  Future<List<Map<String, dynamic>>> getAvailableEngineers() async {
    try {
      final response = await _dio.get(
        '${AppConstants.userManagementServiceUrl}/engineers',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final engineers = (data['data'] as List<dynamic>?)
                ?.map((e) => e as Map<String, dynamic>)
                .toList() ??
            [];
        return engineers;
      }
      throw ServicesEditorException('فشل في تحميل المهندسين');
    } catch (e) {
      throw ServicesEditorException('خطأ في تحميل المهندسين: $e');
    }
  }

  Future<List<ServiceCategory>> getServiceCategories() async {
    try {
      final response = await _dio.get(
        '${AppConstants.serviceCatalogServiceUrl}/categories',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final categories = (data['data'] as List<dynamic>?)
                ?.map((e) => ServiceCategory.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];
        return categories;
      }
      throw ServicesEditorException('فشل في تحميل الفئات');
    } catch (e) {
      throw ServicesEditorException('خطأ في تحميل الفئات: $e');
    }
  }

  Future<void> createService({
    required String inspectionId,
    required String problemId,
    required String name,
    required String description,
    required int estimatedTimeMinutes,
    required double estimatedPrice,
    required String priority,
    required int assignedEngineerId,
    int? serviceCategoryId,
    List<String>? attachmentUrls,
    required String notes,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/inspections/$inspectionId/services',
        options: Options(headers: _buildHeaders()),
        data: {
          'id': const Uuid().v4(),
          'problem_id': problemId,
          'name': name,
          'description': description,
          'estimated_time_minutes': estimatedTimeMinutes,
          'estimated_price': estimatedPrice,
          'priority': priority,
          'assigned_engineer_id': assignedEngineerId,
          'service_category_id': serviceCategoryId,
          'attachment_urls': attachmentUrls ?? [],
          'notes': notes,
          'display_order': 0,
        },
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServicesEditorException('فشل في إنشاء الخدمة');
      }
    } catch (e) {
      throw ServicesEditorException('خطأ في إنشاء الخدمة: $e');
    }
  }

  Future<void> updateService({
    required String inspectionId,
    required String serviceId,
    required String name,
    required String description,
    required int estimatedTimeMinutes,
    required double estimatedPrice,
    required String priority,
    required int assignedEngineerId,
    int? serviceCategoryId,
    List<String>? attachmentUrls,
    required String notes,
  }) async {
    try {
      final response = await _dio.put(
        '${AppConstants.workOrderManagementServiceUrl}/inspections/$inspectionId/services/$serviceId',
        options: Options(headers: _buildHeaders()),
        data: {
          'name': name,
          'description': description,
          'estimated_time_minutes': estimatedTimeMinutes,
          'estimated_price': estimatedPrice,
          'priority': priority,
          'assigned_engineer_id': assignedEngineerId,
          'service_category_id': serviceCategoryId,
          'attachment_urls': attachmentUrls ?? [],
          'notes': notes,
        },
      );

      if (response.statusCode != 200) {
        throw ServicesEditorException('فشل في تحديث الخدمة');
      }
    } catch (e) {
      throw ServicesEditorException('خطأ في تحديث الخدمة: $e');
    }
  }

  Future<void> deleteService({
    required String inspectionId,
    required String serviceId,
  }) async {
    try {
      final response = await _dio.delete(
        '${AppConstants.workOrderManagementServiceUrl}/inspections/$inspectionId/services/$serviceId',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode != 200) {
        throw ServicesEditorException('فشل في حذف الخدمة');
      }
    } catch (e) {
      throw ServicesEditorException('خطأ في حذف الخدمة: $e');
    }
  }

  Future<void> reorderServices({
    required String inspectionId,
    required List<Map<String, dynamic>> serviceOrders,
  }) async {
    try {
      await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/inspections/$inspectionId/services/reorder',
        options: Options(headers: _buildHeaders()),
        data: {'services': serviceOrders},
      );
    } catch (e) {
      throw ServicesEditorException('خطأ في إعادة ترتيب الخدمات: $e');
    }
  }
}

class ServicesEditorController extends StateNotifier<ServicesEditorControllerState> {
  final ServicesEditorService _service;

  ServicesEditorController(this._service) : super(ServicesEditorControllerState());

  Future<void> initialize({
    required List<InspectionProblem> problems,
    required List<Service> services,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final engineers = await _service.getAvailableEngineers();
      final categories = await _service.getServiceCategories();

      state = state.copyWith(
        isLoading: false,
        problems: problems,
        services: services,
        availableEngineers: engineers,
        serviceCategories: categories,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> createService({
    required String inspectionId,
    required String problemId,
    required String name,
    required String description,
    required int estimatedTimeMinutes,
    required double estimatedPrice,
    required String priority,
    required int assignedEngineerId,
    int? serviceCategoryId,
    List<String>? attachmentUrls,
    required String notes,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.createService(
        inspectionId: inspectionId,
        problemId: problemId,
        name: name,
        description: description,
        estimatedTimeMinutes: estimatedTimeMinutes,
        estimatedPrice: estimatedPrice,
        priority: priority,
        assignedEngineerId: assignedEngineerId,
        serviceCategoryId: serviceCategoryId,
        attachmentUrls: attachmentUrls,
        notes: notes,
      );

      final newService = Service(
        id: problemId,
        name: name,
        description: description,
        estimatedTimeMinutes: estimatedTimeMinutes,
        estimatedPrice: estimatedPrice,
        priority: ServicePriority.fromString(priority),
        serviceCategoryId: serviceCategoryId,
        assignedEngineerId: assignedEngineerId,
        notes: notes,
        attachmentUrls: attachmentUrls ?? [],
        createdAt: DateTime.now(),
      );

      state = state.copyWith(
        isLoading: false,
        services: [...state.services, newService],
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> updateService({
    required String inspectionId,
    required String serviceId,
    required String name,
    required String description,
    required int estimatedTimeMinutes,
    required double estimatedPrice,
    required String priority,
    required int assignedEngineerId,
    int? serviceCategoryId,
    List<String>? attachmentUrls,
    required String notes,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.updateService(
        inspectionId: inspectionId,
        serviceId: serviceId,
        name: name,
        description: description,
        estimatedTimeMinutes: estimatedTimeMinutes,
        estimatedPrice: estimatedPrice,
        priority: priority,
        assignedEngineerId: assignedEngineerId,
        serviceCategoryId: serviceCategoryId,
        attachmentUrls: attachmentUrls,
        notes: notes,
      );

      final updatedServices = state.services.map((s) {
        if (s.id == serviceId) {
          return s.copyWith(
            name: name,
            description: description,
            estimatedTimeMinutes: estimatedTimeMinutes,
            estimatedPrice: estimatedPrice,
            priority: ServicePriority.fromString(priority),
            serviceCategoryId: serviceCategoryId,
            assignedEngineerId: assignedEngineerId,
            notes: notes,
            attachmentUrls: attachmentUrls,
            updatedAt: DateTime.now(),
          );
        }
        return s;
      }).toList();

      state = state.copyWith(
        isLoading: false,
        services: updatedServices,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> deleteService({
    required String inspectionId,
    required String serviceId,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.deleteService(
        inspectionId: inspectionId,
        serviceId: serviceId,
      );

      final updatedServices =
          state.services.where((s) => s.id != serviceId).toList();

      state = state.copyWith(
        isLoading: false,
        services: updatedServices,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  void setSelectedProblem(String? problemId) {
    state = state.copyWith(selectedProblemId: problemId);
  }

  List<Service> getServicesForProblem(String problemId) {
    return state.services.where((s) => s.id == problemId).toList();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}
