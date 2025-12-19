import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/models/final_inspection_model.dart';

class FinalInspectionException implements Exception {
  final String message;
  FinalInspectionException(this.message);

  @override
  String toString() => message;
}

class FinalInspectionControllerState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final WorkOrderReview? workOrder;
  final String supervisorNotes;

  FinalInspectionControllerState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.workOrder,
    this.supervisorNotes = '',
  });

  FinalInspectionControllerState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    WorkOrderReview? workOrder,
    String? supervisorNotes,
  }) {
    return FinalInspectionControllerState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: error,
      workOrder: workOrder ?? this.workOrder,
      supervisorNotes: supervisorNotes ?? this.supervisorNotes,
    );
  }

  bool get canMarkReady => workOrder?.allServicesApproved ?? false;
  int get approvedCount => workOrder?.approvedServices ?? 0;
  int get totalServices => workOrder?.totalServices ?? 0;
}

class FinalInspectionService {
  final Dio _dio;
  final String? _token;

  FinalInspectionService({Dio? dio, String? token})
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

  Future<WorkOrderReview> getWorkOrderReview(String workOrderId) async {
    try {
      final response = await _dio.get(
        '${AppConstants.baseUrl}/supervisor/work-orders/$workOrderId/review',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return WorkOrderReview.fromJson(response.data as Map<String, dynamic>);
      }
      throw FinalInspectionException('فشل في تحميل بيانات المراجعة');
    } on DioException catch (e) {
      throw FinalInspectionException(e.message ?? 'خطأ في الاتصال');
    }
  }

  Future<void> approveService(String serviceId, String notes) async {
    try {
      final response = await _dio.post(
        '${AppConstants.baseUrl}/supervisor/service/$serviceId/approve',
        data: {'supervisor_notes': notes},
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw FinalInspectionException('فشل في الموافقة على الخدمة');
      }
    } on DioException catch (e) {
      throw FinalInspectionException(e.message ?? 'خطأ في الاتصال');
    }
  }

  Future<void> rejectService(String serviceId, String reason) async {
    try {
      final response = await _dio.post(
        '${AppConstants.baseUrl}/supervisor/service/$serviceId/reject',
        data: {'rejection_reason': reason},
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw FinalInspectionException('فشل في رفض الخدمة');
      }
    } on DioException catch (e) {
      throw FinalInspectionException(e.message ?? 'خطأ في الاتصال');
    }
  }

  Future<void> markReadyForDelivery(
    String workOrderId,
    String supervisorNotes,
  ) async {
    try {
      final response = await _dio.post(
        '${AppConstants.baseUrl}/supervisor/work-orders/$workOrderId/ready-for-delivery',
        data: {'supervisor_notes': supervisorNotes},
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw FinalInspectionException('فشل في تجهيز المركبة للتسليم');
      }
    } on DioException catch (e) {
      throw FinalInspectionException(e.message ?? 'خطأ في الاتصال');
    }
  }
}

class FinalInspectionController
    extends StateNotifier<FinalInspectionControllerState> {
  final FinalInspectionService _service;

  FinalInspectionController(this._service)
      : super(FinalInspectionControllerState());

  Future<void> loadWorkOrder(String workOrderId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final workOrder = await _service.getWorkOrderReview(workOrderId);
      state = state.copyWith(
        isLoading: false,
        workOrder: workOrder,
      );
    } on FinalInspectionException catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> approveService(String serviceId, String notes) async {
    if (state.workOrder == null) return;
    state = state.copyWith(isSaving: true, error: null);
    try {
      await _service.approveService(serviceId, notes);

      final updatedServices = state.workOrder!.services
          .map((s) => s.serviceId == serviceId
              ? s.copyWith(
                  reviewStatus: ServiceReviewStatus.approved,
                  supervisorNotes: notes,
                  reviewedAt: DateTime.now(),
                )
              : s)
          .toList();

      state = state.copyWith(
        isSaving: false,
        workOrder: state.workOrder!.copyWith(services: updatedServices),
      );
    } on FinalInspectionException catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
    }
  }

  Future<void> rejectService(String serviceId, String reason) async {
    if (state.workOrder == null) return;
    state = state.copyWith(isSaving: true, error: null);
    try {
      await _service.rejectService(serviceId, reason);

      final updatedServices = state.workOrder!.services
          .map((s) => s.serviceId == serviceId
              ? s.copyWith(
                  reviewStatus: ServiceReviewStatus.rejected,
                  rejectionReason: reason,
                  reviewedAt: DateTime.now(),
                )
              : s)
          .toList();

      state = state.copyWith(
        isSaving: false,
        workOrder: state.workOrder!.copyWith(services: updatedServices),
      );
    } on FinalInspectionException catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
    }
  }

  void setSupervisorNotes(String notes) {
    state = state.copyWith(supervisorNotes: notes);
  }

  Future<void> markReadyForDelivery() async {
    if (state.workOrder == null || !state.canMarkReady) return;
    state = state.copyWith(isSaving: true, error: null);
    try {
      await _service.markReadyForDelivery(
        state.workOrder!.workOrderId,
        state.supervisorNotes,
      );
      state = state.copyWith(
        isSaving: false,
        workOrder: state.workOrder!.copyWith(isReadyForDelivery: true),
      );
    } on FinalInspectionException catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}
