import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../sales/data/models/delivery_model.dart';

class DeliveryException implements Exception {
  final String message;
  DeliveryException(this.message);

  @override
  String toString() => message;
}

class DeliveryControllerState {
  final bool isLoading;
  final bool isSaving;
  final bool isClosing;
  final String? error;
  final DeliveryConfirmationData? deliveryData;
  final bool hasSignature;
  final List<PaymentRecord> recordedPayments;
  final double currentRemaining;

  DeliveryControllerState({
    this.isLoading = false,
    this.isSaving = false,
    this.isClosing = false,
    this.error,
    this.deliveryData,
    this.hasSignature = false,
    this.recordedPayments = const [],
    this.currentRemaining = 0.0,
  });

  DeliveryControllerState copyWith({
    bool? isLoading,
    bool? isSaving,
    bool? isClosing,
    String? error,
    DeliveryConfirmationData? deliveryData,
    bool? hasSignature,
    List<PaymentRecord>? recordedPayments,
    double? currentRemaining,
  }) {
    return DeliveryControllerState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isClosing: isClosing ?? this.isClosing,
      error: error,
      deliveryData: deliveryData ?? this.deliveryData,
      hasSignature: hasSignature ?? this.hasSignature,
      recordedPayments: recordedPayments ?? this.recordedPayments,
      currentRemaining: currentRemaining ?? this.currentRemaining,
    );
  }

  bool get canCloseWorkOrder => hasSignature && currentRemaining == 0.0;
  bool get isPaidInFull => currentRemaining == 0.0;
  double get totalInvoice => deliveryData?.invoice.total ?? 0.0;
}

class DeliveryService {
  final Dio _dio;
  final String? _token;
  final FlutterSecureStorage _storage;

  DeliveryService({Dio? dio, String? token})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
              ),
            ),
        _token = token,
        _storage = const FlutterSecureStorage();

  Future<String?> _getToken() async {
    if (_token != null) return _token;
    return await _storage.read(key: 'auth_access_token');
  }

  Future<DeliveryConfirmationData> getDeliveryDetails(String workOrderId) async {
    try {
      final token = await _getToken();
      final url = '${AppConstants.baseUrl}/work-orders/$workOrderId/delivery-details';
      final response = await _dio.get(
        url,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return DeliveryConfirmationData.fromJson(data);
      } else {
        throw DeliveryException('Failed to fetch delivery details');
      }
    } on DioException catch (e) {
      throw DeliveryException(
        e.response?.data?['message'] ?? 'Failed to fetch delivery details: ${e.message}',
      );
    } catch (e) {
      throw DeliveryException('Error: ${e.toString()}');
    }
  }

  Future<PaymentRecord> recordPayment({
    required String workOrderId,
    required double amount,
    required String method,
    String? reference,
  }) async {
    try {
      final token = await _getToken();
      final url = '${AppConstants.baseUrl}/work-orders/$workOrderId/record-payment';
      final response = await _dio.post(
        url,
        data: {
          'amount': amount,
          'method': method,
          'reference': reference,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        return PaymentRecord.fromJson(data);
      } else {
        throw DeliveryException('Failed to record payment');
      }
    } on DioException catch (e) {
      throw DeliveryException(
        e.response?.data?['message'] ?? 'Failed to record payment: ${e.message}',
      );
    } catch (e) {
      throw DeliveryException('Error: ${e.toString()}');
    }
  }

  Future<void> uploadSignature({
    required String workOrderId,
    required String signatureBase64,
  }) async {
    try {
      final token = await _getToken();
      final url = '${AppConstants.baseUrl}/work-orders/$workOrderId/upload-signature';
      await _dio.post(
        url,
        data: {
          'signature': signatureBase64,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );
    } on DioException catch (e) {
      throw DeliveryException(
        e.response?.data?['message'] ?? 'Failed to upload signature: ${e.message}',
      );
    } catch (e) {
      throw DeliveryException('Error: ${e.toString()}');
    }
  }

  Future<void> closeWorkOrder({
    required String workOrderId,
    String? deliveryNotes,
  }) async {
    try {
      final token = await _getToken();
      final url = '${AppConstants.baseUrl}/work-orders/$workOrderId/close';
      await _dio.post(
        url,
        data: {
          'delivery_notes': deliveryNotes,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );
    } on DioException catch (e) {
      throw DeliveryException(
        e.response?.data?['message'] ?? 'Failed to close work order: ${e.message}',
      );
    } catch (e) {
      throw DeliveryException('Error: ${e.toString()}');
    }
  }
}

class DeliveryController extends StateNotifier<DeliveryControllerState> {
  final DeliveryService _service;

  DeliveryController({DeliveryService? service})
      : _service = service ?? DeliveryService(),
        super(DeliveryControllerState());

  Future<void> loadDeliveryDetails(String workOrderId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _service.getDeliveryDetails(workOrderId);
      state = state.copyWith(
        isLoading: false,
        deliveryData: data,
        hasSignature: data.hasSignature,
        recordedPayments: data.invoice.payments,
        currentRemaining: data.invoice.remainingAmount,
      );
    } on DeliveryException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    }
  }

  Future<void> recordPayment({
    required String workOrderId,
    required double amount,
    required PaymentMethod method,
    String? reference,
  }) async {
    state = state.copyWith(isSaving: true, error: null);
    try {
      final payment = await _service.recordPayment(
        workOrderId: workOrderId,
        amount: amount,
        method: method.name,
        reference: reference,
      );

      final newPayments = [...state.recordedPayments, payment];
      final newRemaining = state.currentRemaining - amount;

      state = state.copyWith(
        isSaving: false,
        recordedPayments: newPayments,
        currentRemaining: newRemaining.clamp(0.0, double.infinity),
      );
    } on DeliveryException catch (e) {
      state = state.copyWith(isSaving: false, error: e.message);
    }
  }

  Future<void> uploadSignature(String workOrderId, String signatureBase64) async {
    state = state.copyWith(isSaving: true, error: null);
    try {
      await _service.uploadSignature(
        workOrderId: workOrderId,
        signatureBase64: signatureBase64,
      );
      state = state.copyWith(isSaving: false, hasSignature: true);
    } on DeliveryException catch (e) {
      state = state.copyWith(isSaving: false, error: e.message);
    }
  }

  Future<void> closeWorkOrder({
    required String workOrderId,
    String? deliveryNotes,
  }) async {
    state = state.copyWith(isClosing: true, error: null);
    try {
      await _service.closeWorkOrder(
        workOrderId: workOrderId,
        deliveryNotes: deliveryNotes,
      );
      state = state.copyWith(isClosing: false);
    } on DeliveryException catch (e) {
      state = state.copyWith(isClosing: false, error: e.message);
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void clearSignature() {
    state = state.copyWith(hasSignature: false);
  }
}

final deliveryControllerProvider =
    StateNotifierProvider<DeliveryController, DeliveryControllerState>(
  (ref) => DeliveryController(),
);
