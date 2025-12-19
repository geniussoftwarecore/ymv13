import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/app_constants.dart';

class SalesException implements Exception {
  final String message;
  SalesException(this.message);

  @override
  String toString() => message;
}

class PendingInspectionItem {
  final int workOrderId;
  final String workOrderNumber;
  final String vehicleInfo;
  final String customerName;
  final String customerPhone;
  final String engineerName;
  final List<String> problems;
  final List<String> services;
  final String status;
  final DateTime createdAt;

  PendingInspectionItem({
    required this.workOrderId,
    required this.workOrderNumber,
    required this.vehicleInfo,
    required this.customerName,
    required this.customerPhone,
    required this.engineerName,
    required this.problems,
    required this.services,
    required this.status,
    required this.createdAt,
  });

  factory PendingInspectionItem.fromJson(Map<String, dynamic> json) {
    return PendingInspectionItem(
      workOrderId: json['id'] as int? ?? 0,
      workOrderNumber: json['work_order_number'] as String? ?? '',
      vehicleInfo: json['vehicle_info'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      customerPhone: json['customer_phone'] as String? ?? '',
      engineerName: json['engineer_name'] as String? ?? '',
      problems: (json['problems'] as List<dynamic>?)?.cast<String>() ?? [],
      services: (json['services'] as List<dynamic>?)?.cast<String>() ?? [],
      status: json['status'] as String? ?? 'ready_for_quotation',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
    );
  }
}

class PendingQuotation {
  final int quotationId;
  final String quotationNumber;
  final String customerName;
  final String vehicleModel;
  final double totalAmount;
  final DateTime sentDate;
  final String status;
  final int daysWaiting;

  PendingQuotation({
    required this.quotationId,
    required this.quotationNumber,
    required this.customerName,
    required this.vehicleModel,
    required this.totalAmount,
    required this.sentDate,
    required this.status,
    required this.daysWaiting,
  });

  factory PendingQuotation.fromJson(Map<String, dynamic> json) {
    return PendingQuotation(
      quotationId: json['id'] as int? ?? 0,
      quotationNumber: json['quotation_number'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      vehicleModel: json['vehicle_model'] as String? ?? '',
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      sentDate: json['sent_date'] != null ? DateTime.parse(json['sent_date'] as String) : DateTime.now(),
      status: json['status'] as String? ?? 'pending',
      daysWaiting: json['days_waiting'] as int? ?? 0,
    );
  }
}

class ApprovedQuotation {
  final int quotationId;
  final String quotationNumber;
  final String customerName;
  final String vehicleModel;
  final double totalAmount;
  final String customerSignature;
  final DateTime approvedDate;
  final String status;

  ApprovedQuotation({
    required this.quotationId,
    required this.quotationNumber,
    required this.customerName,
    required this.vehicleModel,
    required this.totalAmount,
    required this.customerSignature,
    required this.approvedDate,
    required this.status,
  });

  factory ApprovedQuotation.fromJson(Map<String, dynamic> json) {
    return ApprovedQuotation(
      quotationId: json['id'] as int? ?? 0,
      quotationNumber: json['quotation_number'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      vehicleModel: json['vehicle_model'] as String? ?? '',
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      customerSignature: json['customer_signature'] as String? ?? '',
      approvedDate: json['approved_date'] != null ? DateTime.parse(json['approved_date'] as String) : DateTime.now(),
      status: json['status'] as String? ?? 'approved',
    );
  }
}

class ReadyForDeliveryItem {
  final int workOrderId;
  final String workOrderNumber;
  final String vehicleInfo;
  final String customerName;
  final String customerPhone;
  final List<String> servicesCompleted;
  final List<String> beforeImages;
  final List<String> afterImages;
  final double invoiceTotal;
  final String status;
  final DateTime completedAt;

  ReadyForDeliveryItem({
    required this.workOrderId,
    required this.workOrderNumber,
    required this.vehicleInfo,
    required this.customerName,
    required this.customerPhone,
    required this.servicesCompleted,
    required this.beforeImages,
    required this.afterImages,
    required this.invoiceTotal,
    required this.status,
    required this.completedAt,
  });

  factory ReadyForDeliveryItem.fromJson(Map<String, dynamic> json) {
    return ReadyForDeliveryItem(
      workOrderId: json['id'] as int? ?? 0,
      workOrderNumber: json['work_order_number'] as String? ?? '',
      vehicleInfo: json['vehicle_info'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      customerPhone: json['customer_phone'] as String? ?? '',
      servicesCompleted: (json['services_completed'] as List<dynamic>?)?.cast<String>() ?? [],
      beforeImages: (json['before_images'] as List<dynamic>?)?.cast<String>() ?? [],
      afterImages: (json['after_images'] as List<dynamic>?)?.cast<String>() ?? [],
      invoiceTotal: (json['invoice_total'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'ready_for_delivery',
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at'] as String) : DateTime.now(),
    );
  }
}

class DelayedApproval {
  final int quotationId;
  final String quotationNumber;
  final String customerName;
  final String vehicleModel;
  final DateTime sentDate;
  final int hoursWaiting;
  final String status;

  DelayedApproval({
    required this.quotationId,
    required this.quotationNumber,
    required this.customerName,
    required this.vehicleModel,
    required this.sentDate,
    required this.hoursWaiting,
    required this.status,
  });

  factory DelayedApproval.fromJson(Map<String, dynamic> json) {
    return DelayedApproval(
      quotationId: json['id'] as int? ?? 0,
      quotationNumber: json['quotation_number'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      vehicleModel: json['vehicle_model'] as String? ?? '',
      sentDate: json['sent_date'] != null ? DateTime.parse(json['sent_date'] as String) : DateTime.now(),
      hoursWaiting: json['hours_waiting'] as int? ?? 0,
      status: json['status'] as String? ?? 'pending',
    );
  }
}

class SalesWorkshopStatus {
  final int pendingInspections;
  final int pendingQuotations;
  final int approvedQuotations;
  final int readyForDelivery;

  SalesWorkshopStatus({
    required this.pendingInspections,
    required this.pendingQuotations,
    required this.approvedQuotations,
    required this.readyForDelivery,
  });

  factory SalesWorkshopStatus.fromJson(Map<String, dynamic> json) {
    return SalesWorkshopStatus(
      pendingInspections: json['pending_inspections'] as int? ?? 0,
      pendingQuotations: json['pending_quotations'] as int? ?? 0,
      approvedQuotations: json['approved_quotations'] as int? ?? 0,
      readyForDelivery: json['ready_for_delivery'] as int? ?? 0,
    );
  }
}

class SalesService {
  final Dio _dio;
  final String? _token;

  SalesService({Dio? dio, String? token})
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

  Future<List<PendingInspectionItem>> getPendingInspections() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/work-orders/pending-sales',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((e) => PendingInspectionItem.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw SalesException('Error fetching pending inspections: $e');
    }
  }

  Future<List<PendingQuotation>> getPendingQuotations() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/sales/quotations/pending',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((e) => PendingQuotation.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw SalesException('Error fetching pending quotations: $e');
    }
  }

  Future<List<ApprovedQuotation>> getApprovedQuotations() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/sales/quotations/approved',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((e) => ApprovedQuotation.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw SalesException('Error fetching approved quotations: $e');
    }
  }

  Future<List<ReadyForDeliveryItem>> getReadyForDelivery() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/work-orders/ready-for-delivery',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((e) => ReadyForDeliveryItem.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw SalesException('Error fetching ready for delivery: $e');
    }
  }

  Future<List<DelayedApproval>> getDelayedApprovals() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/sales/quotations/delayed',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((e) => DelayedApproval.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw SalesException('Error fetching delayed approvals: $e');
    }
  }

  Future<SalesWorkshopStatus> getWorkshopStatus() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/sales/workshop-status',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return SalesWorkshopStatus.fromJson(response.data['data'] as Map<String, dynamic>);
      }
      return SalesWorkshopStatus(pendingInspections: 0, pendingQuotations: 0, approvedQuotations: 0, readyForDelivery: 0);
    } catch (e) {
      throw SalesException('Error fetching workshop status: $e');
    }
  }

  Future<Map<String, dynamic>> createQuotation({
    required int inspectionId,
    required List<Map<String, dynamic>> services,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/sales/quotation/create',
        options: Options(headers: _buildHeaders()),
        data: {
          'inspection_id': inspectionId,
          'services': services,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return response.data['data'] as Map<String, dynamic>;
      }
      throw SalesException('Failed to create quotation');
    } catch (e) {
      throw SalesException('Error creating quotation: $e');
    }
  }

  Future<Map<String, dynamic>> updateQuotation({
    required int quotationId,
    required List<Map<String, dynamic>> services,
  }) async {
    try {
      final response = await _dio.put(
        '${AppConstants.workOrderManagementServiceUrl}/sales/quotation/$quotationId',
        options: Options(headers: _buildHeaders()),
        data: {
          'services': services,
        },
      );

      if (response.statusCode == 200) {
        return response.data['data'] as Map<String, dynamic>;
      }
      throw SalesException('Failed to update quotation');
    } catch (e) {
      throw SalesException('Error updating quotation: $e');
    }
  }

  Future<void> sendQuotation({
    required int quotationId,
    required String sendMethod,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/sales/quotation/$quotationId/send',
        options: Options(headers: _buildHeaders()),
        data: {
          'send_method': sendMethod,
        },
      );

      if (response.statusCode != 200) {
        throw SalesException('Failed to send quotation');
      }
    } catch (e) {
      throw SalesException('Error sending quotation: $e');
    }
  }

  Future<void> convertToWorkOrder({
    required int quotationId,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/sales/quotation/$quotationId/convert',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode != 200) {
        throw SalesException('Failed to convert to work order');
      }
    } catch (e) {
      throw SalesException('Error converting quotation: $e');
    }
  }

  Future<void> deliverVehicle({
    required int workOrderId,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/work-orders/$workOrderId/deliver',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode != 200) {
        throw SalesException('Failed to deliver vehicle');
      }
    } catch (e) {
      throw SalesException('Error delivering vehicle: $e');
    }
  }

  Future<void> closeWorkOrder({
    required int workOrderId,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/work-orders/$workOrderId/close',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode != 200) {
        throw SalesException('Failed to close work order');
      }
    } catch (e) {
      throw SalesException('Error closing work order: $e');
    }
  }
}

class SalesControllerState {
  final bool isLoading;
  final String? error;
  final List<PendingInspectionItem> pendingInspections;
  final List<PendingQuotation> pendingQuotations;
  final List<ApprovedQuotation> approvedQuotations;
  final List<ReadyForDeliveryItem> readyForDelivery;
  final List<DelayedApproval> delayedApprovals;

  SalesControllerState({
    this.isLoading = false,
    this.error,
    this.pendingInspections = const [],
    this.pendingQuotations = const [],
    this.approvedQuotations = const [],
    this.readyForDelivery = const [],
    this.delayedApprovals = const [],
  });

  SalesControllerState copyWith({
    bool? isLoading,
    String? error,
    List<PendingInspectionItem>? pendingInspections,
    List<PendingQuotation>? pendingQuotations,
    List<ApprovedQuotation>? approvedQuotations,
    List<ReadyForDeliveryItem>? readyForDelivery,
    List<DelayedApproval>? delayedApprovals,
  }) {
    return SalesControllerState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      pendingInspections: pendingInspections ?? this.pendingInspections,
      pendingQuotations: pendingQuotations ?? this.pendingQuotations,
      approvedQuotations: approvedQuotations ?? this.approvedQuotations,
      readyForDelivery: readyForDelivery ?? this.readyForDelivery,
      delayedApprovals: delayedApprovals ?? this.delayedApprovals,
    );
  }
}

class SalesControllerNotifier extends StateNotifier<SalesControllerState> {
  final SalesService _service;

  SalesControllerNotifier(this._service) : super(SalesControllerState());

  Future<void> loadAllData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final pendingInspections = await _service.getPendingInspections();
      final pendingQuotations = await _service.getPendingQuotations();
      final approvedQuotations = await _service.getApprovedQuotations();
      final readyForDelivery = await _service.getReadyForDelivery();
      final delayedApprovals = await _service.getDelayedApprovals();

      state = state.copyWith(
        isLoading: false,
        pendingInspections: pendingInspections,
        pendingQuotations: pendingQuotations,
        approvedQuotations: approvedQuotations,
        readyForDelivery: readyForDelivery,
        delayedApprovals: delayedApprovals,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}

final salesServiceProvider = FutureProvider<SalesService>((ref) async {
  final storage = const FlutterSecureStorage();
  final token = await storage.read(key: 'auth_access_token');
  return SalesService(token: token);
});

final salesControllerProvider = StateNotifierProvider<SalesControllerNotifier, SalesControllerState>((ref) {
  final salesService = ref.watch(salesServiceProvider).value ?? SalesService();
  return SalesControllerNotifier(salesService);
});

final workshopStatusProvider = FutureProvider<SalesWorkshopStatus>((ref) async {
  final salesService = ref.watch(salesServiceProvider).value ?? SalesService();
  return salesService.getWorkshopStatus();
});
