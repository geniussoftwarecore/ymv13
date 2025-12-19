import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/app_constants.dart';

class SupervisorException implements Exception {
  final String message;
  SupervisorException(this.message);

  @override
  String toString() => message;
}

class ReadyForInspectionItem {
  final int workOrderId;
  final String workOrderNumber;
  final String vehicleInfo;
  final String customerName;
  final String assignedEngineer;
  final List<String> servicesCompleted;
  final String status;
  final DateTime createdAt;
  final List<String> beforeImages;
  final List<String> afterImages;

  ReadyForInspectionItem({
    required this.workOrderId,
    required this.workOrderNumber,
    required this.vehicleInfo,
    required this.customerName,
    required this.assignedEngineer,
    required this.servicesCompleted,
    required this.status,
    required this.createdAt,
    required this.beforeImages,
    required this.afterImages,
  });

  factory ReadyForInspectionItem.fromJson(Map<String, dynamic> json) {
    return ReadyForInspectionItem(
      workOrderId: json['id'] as int? ?? 0,
      workOrderNumber: json['work_order_number'] as String? ?? '',
      vehicleInfo: json['vehicle_info'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      assignedEngineer: json['engineer_name'] as String? ?? '',
      servicesCompleted: (json['services_completed'] as List<dynamic>?)?.cast<String>() ?? [],
      status: json['status'] as String? ?? 'ready',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
      beforeImages: (json['before_images'] as List<dynamic>?)?.cast<String>() ?? [],
      afterImages: (json['after_images'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }
}

class DelayedWorkOrder {
  final int workOrderId;
  final String workOrderNumber;
  final String vehicleInfo;
  final String engineerName;
  final String delayReason;
  final int delayHours;
  final String currentService;
  final DateTime expectedCompletion;

  DelayedWorkOrder({
    required this.workOrderId,
    required this.workOrderNumber,
    required this.vehicleInfo,
    required this.engineerName,
    required this.delayReason,
    required this.delayHours,
    required this.currentService,
    required this.expectedCompletion,
  });

  factory DelayedWorkOrder.fromJson(Map<String, dynamic> json) {
    return DelayedWorkOrder(
      workOrderId: json['id'] as int? ?? 0,
      workOrderNumber: json['work_order_number'] as String? ?? '',
      vehicleInfo: json['vehicle_info'] as String? ?? '',
      engineerName: json['engineer_name'] as String? ?? '',
      delayReason: json['delay_reason'] as String? ?? 'Unknown',
      delayHours: json['delay_hours'] as int? ?? 0,
      currentService: json['current_service'] as String? ?? '',
      expectedCompletion: json['expected_completion'] != null 
        ? DateTime.parse(json['expected_completion'] as String)
        : DateTime.now(),
    );
  }
}

class EngineerPerformanceStats {
  final int engineerId;
  final String engineerName;
  final int completedToday;
  final int delayedToday;
  final double averageCompletionTime;
  final List<int> weeklyCompletion;
  final double performanceScore;

  EngineerPerformanceStats({
    required this.engineerId,
    required this.engineerName,
    required this.completedToday,
    required this.delayedToday,
    required this.averageCompletionTime,
    required this.weeklyCompletion,
    required this.performanceScore,
  });

  factory EngineerPerformanceStats.fromJson(Map<String, dynamic> json) {
    return EngineerPerformanceStats(
      engineerId: json['id'] as int? ?? 0,
      engineerName: json['name'] as String? ?? '',
      completedToday: json['completed_today'] as int? ?? 0,
      delayedToday: json['delayed_today'] as int? ?? 0,
      averageCompletionTime: (json['avg_completion_hours'] as num?)?.toDouble() ?? 0.0,
      weeklyCompletion: (json['weekly_completion'] as List<dynamic>?)?.map((e) => e as int).toList() ?? [],
      performanceScore: (json['performance_score'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class RejectedService {
  final int workOrderId;
  final String workOrderNumber;
  final String serviceName;
  final String rejectionReason;
  final String engineerName;
  final DateTime rejectedAt;
  final int daysWaiting;

  RejectedService({
    required this.workOrderId,
    required this.workOrderNumber,
    required this.serviceName,
    required this.rejectionReason,
    required this.engineerName,
    required this.rejectedAt,
    required this.daysWaiting,
  });

  factory RejectedService.fromJson(Map<String, dynamic> json) {
    return RejectedService(
      workOrderId: json['id'] as int? ?? 0,
      workOrderNumber: json['work_order_number'] as String? ?? '',
      serviceName: json['service_name'] as String? ?? '',
      rejectionReason: json['rejection_reason'] as String? ?? '',
      engineerName: json['engineer_name'] as String? ?? '',
      rejectedAt: json['rejected_at'] != null ? DateTime.parse(json['rejected_at'] as String) : DateTime.now(),
      daysWaiting: json['days_waiting'] as int? ?? 0,
    );
  }
}

class WorkshopStatus {
  final int inInspection;
  final int inRepair;
  final int waitingApproval;
  final int completedNotInspected;

  WorkshopStatus({
    required this.inInspection,
    required this.inRepair,
    required this.waitingApproval,
    required this.completedNotInspected,
  });

  factory WorkshopStatus.fromJson(Map<String, dynamic> json) {
    return WorkshopStatus(
      inInspection: json['in_inspection'] as int? ?? 0,
      inRepair: json['in_repair'] as int? ?? 0,
      waitingApproval: json['waiting_approval'] as int? ?? 0,
      completedNotInspected: json['completed_not_inspected'] as int? ?? 0,
    );
  }
}

class SupervisorService {
  final Dio _dio;
  final String? _token;

  SupervisorService({Dio? dio, String? token})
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

  Future<List<ReadyForInspectionItem>> getReadyForFinalInspection() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/work-orders/ready-for-final-check',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((e) => ReadyForInspectionItem.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw SupervisorException('Error fetching ready items: $e');
    }
  }

  Future<List<DelayedWorkOrder>> getDelayedWorkOrders() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/work-orders/delayed',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((e) => DelayedWorkOrder.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw SupervisorException('Error fetching delayed orders: $e');
    }
  }

  Future<List<EngineerPerformanceStats>> getEngineerPerformance() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/engineers/performance',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((e) => EngineerPerformanceStats.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw SupervisorException('Error fetching performance data: $e');
    }
  }

  Future<List<RejectedService>> getRejectedServices() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/work-orders/rejected-services',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((e) => RejectedService.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw SupervisorException('Error fetching rejected services: $e');
    }
  }

  Future<WorkshopStatus> getWorkshopStatus() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/work-orders/workshop-status',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return WorkshopStatus.fromJson(response.data['data'] ?? response.data);
      }
      throw SupervisorException('Failed to fetch workshop status: ${response.statusCode}');
    } catch (e) {
      throw SupervisorException('Error fetching workshop status: $e');
    }
  }

  Future<Map<String, dynamic>> approveFinalInspection(int workOrderId) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/work-orders/$workOrderId/approve-final',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return response.data['data'] ?? response.data;
      }
      throw SupervisorException('Failed to approve inspection: ${response.statusCode}');
    } catch (e) {
      throw SupervisorException('Error approving inspection: $e');
    }
  }

  Future<Map<String, dynamic>> rejectFinalInspection(int workOrderId, String rejectionReason) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/work-orders/$workOrderId/reject-final',
        options: Options(headers: _buildHeaders()),
        data: {
          'rejection_reason': rejectionReason,
        },
      );

      if (response.statusCode == 200) {
        return response.data['data'] ?? response.data;
      }
      throw SupervisorException('Failed to reject inspection: ${response.statusCode}');
    } catch (e) {
      throw SupervisorException('Error rejecting inspection: $e');
    }
  }

  Future<void> sendToSales(int workOrderId) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/work-orders/$workOrderId/send-to-sales',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode != 200) {
        throw SupervisorException('Failed to send to sales: ${response.statusCode}');
      }
    } catch (e) {
      throw SupervisorException('Error sending to sales: $e');
    }
  }
}

final supervisorServiceProvider = FutureProvider<SupervisorService>((ref) async {
  const storage = FlutterSecureStorage();
  final token = await storage.read(key: 'auth_access_token');
  return SupervisorService(token: token);
});

final readyForInspectionProvider = FutureProvider<List<ReadyForInspectionItem>>((ref) async {
  final service = SupervisorService();
  return service.getReadyForFinalInspection();
});

final delayedWorkOrdersProvider = FutureProvider<List<DelayedWorkOrder>>((ref) async {
  final service = SupervisorService();
  return service.getDelayedWorkOrders();
});

final supervisorEngineerPerformanceProvider = FutureProvider<List<EngineerPerformanceStats>>((ref) async {
  final service = SupervisorService();
  return service.getEngineerPerformance();
});

final rejectedServicesProvider = FutureProvider<List<RejectedService>>((ref) async {
  final service = SupervisorService();
  return service.getRejectedServices();
});

final workshopStatusProvider = FutureProvider<WorkshopStatus>((ref) async {
  final service = SupervisorService();
  return service.getWorkshopStatus();
});

class SupervisorControllerState {
  final bool isLoading;
  final String? error;
  final List<ReadyForInspectionItem> readyItems;
  final List<DelayedWorkOrder> delayedOrders;
  final List<EngineerPerformanceStats> engineerStats;
  final List<RejectedService> rejectedServices;
  final WorkshopStatus? workshopStatus;

  SupervisorControllerState({
    this.isLoading = false,
    this.error,
    this.readyItems = const [],
    this.delayedOrders = const [],
    this.engineerStats = const [],
    this.rejectedServices = const [],
    this.workshopStatus,
  });

  SupervisorControllerState copyWith({
    bool? isLoading,
    String? error,
    List<ReadyForInspectionItem>? readyItems,
    List<DelayedWorkOrder>? delayedOrders,
    List<EngineerPerformanceStats>? engineerStats,
    List<RejectedService>? rejectedServices,
    WorkshopStatus? workshopStatus,
  }) {
    return SupervisorControllerState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      readyItems: readyItems ?? this.readyItems,
      delayedOrders: delayedOrders ?? this.delayedOrders,
      engineerStats: engineerStats ?? this.engineerStats,
      rejectedServices: rejectedServices ?? this.rejectedServices,
      workshopStatus: workshopStatus ?? this.workshopStatus,
    );
  }
}

class SupervisorController extends StateNotifier<SupervisorControllerState> {
  final SupervisorService _service;

  SupervisorController(this._service) : super(SupervisorControllerState());

  Future<void> loadAllData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final ready = await _service.getReadyForFinalInspection();
      final delayed = await _service.getDelayedWorkOrders();
      final performance = await _service.getEngineerPerformance();
      final rejected = await _service.getRejectedServices();
      final status = await _service.getWorkshopStatus();

      state = state.copyWith(
        readyItems: ready,
        delayedOrders: delayed,
        engineerStats: performance,
        rejectedServices: rejected,
        workshopStatus: status,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> approveFinalInspection(int workOrderId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.approveFinalInspection(workOrderId);
      await loadAllData();
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      rethrow;
    }
  }

  Future<void> rejectFinalInspection(int workOrderId, String reason) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.rejectFinalInspection(workOrderId, reason);
      await loadAllData();
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      rethrow;
    }
  }

  Future<void> sendToSales(int workOrderId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _service.sendToSales(workOrderId);
      await loadAllData();
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      rethrow;
    }
  }
}

final supervisorControllerProvider =
    StateNotifierProvider<SupervisorController, SupervisorControllerState>((ref) {
  final service = SupervisorService();
  return SupervisorController(service);
});
