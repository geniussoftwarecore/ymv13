import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../sales/data/models/ready_for_delivery_model.dart';

class ReadyForDeliveryException implements Exception {
  final String message;
  ReadyForDeliveryException(this.message);

  @override
  String toString() => message;
}

class ReadyForDeliveryControllerState {
  final bool isLoading;
  final bool isNotifying;
  final String? error;
  final ReadyForDeliveryData? deliveryData;
  final bool isCustomerNotified;

  ReadyForDeliveryControllerState({
    this.isLoading = false,
    this.isNotifying = false,
    this.error,
    this.deliveryData,
    this.isCustomerNotified = false,
  });

  ReadyForDeliveryControllerState copyWith({
    bool? isLoading,
    bool? isNotifying,
    String? error,
    ReadyForDeliveryData? deliveryData,
    bool? isCustomerNotified,
  }) {
    return ReadyForDeliveryControllerState(
      isLoading: isLoading ?? this.isLoading,
      isNotifying: isNotifying ?? this.isNotifying,
      error: error,
      deliveryData: deliveryData ?? this.deliveryData,
      isCustomerNotified: isCustomerNotified ?? this.isCustomerNotified,
    );
  }

  bool get canProceedToDelivery => isCustomerNotified && !isLoading;
}

class ReadyForDeliveryService {
  final Dio _dio;
  final String? _token;
  final FlutterSecureStorage _storage;

  ReadyForDeliveryService({Dio? dio, String? token})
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

  Future<ReadyForDeliveryData> getDeliveryDetails(String workOrderId) async {
    try {
      final token = await _getToken();
      final url = '${AppConstants.baseUrl}/work-orders/$workOrderId/ready-delivery-details';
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
        return ReadyForDeliveryData.fromJson(data);
      } else {
        throw ReadyForDeliveryException('Failed to fetch delivery details');
      }
    } on DioException catch (e) {
      throw ReadyForDeliveryException(
        e.response?.data?['message'] ?? 'Failed to fetch delivery details: ${e.message}',
      );
    } catch (e) {
      throw ReadyForDeliveryException('Error: ${e.toString()}');
    }
  }

  Future<void> notifyCustomer({
    required String workOrderId,
    required String notificationChannel,
    required String message,
  }) async {
    try {
      final token = await _getToken();
      final url = '${AppConstants.baseUrl}/work-orders/$workOrderId/notify-customer';
      await _dio.post(
        url,
        data: {
          'channel': notificationChannel,
          'message': message,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        ),
      );
    } on DioException catch (e) {
      throw ReadyForDeliveryException(
        e.response?.data?['message'] ?? 'Failed to notify customer: ${e.message}',
      );
    } catch (e) {
      throw ReadyForDeliveryException('Error: ${e.toString()}');
    }
  }
}

class ReadyForDeliveryController extends StateNotifier<ReadyForDeliveryControllerState> {
  final ReadyForDeliveryService _service;

  ReadyForDeliveryController({ReadyForDeliveryService? service})
      : _service = service ?? ReadyForDeliveryService(),
        super(ReadyForDeliveryControllerState());

  Future<void> loadDeliveryDetails(String workOrderId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _service.getDeliveryDetails(workOrderId);
      state = state.copyWith(
        isLoading: false,
        deliveryData: data,
        isCustomerNotified: data.deliveryStatus == DeliveryStatus.notified,
      );
    } on ReadyForDeliveryException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    }
  }

  Future<void> notifyCustomer({
    required String workOrderId,
    required String channel,
    required String message,
  }) async {
    state = state.copyWith(isNotifying: true, error: null);
    try {
      await _service.notifyCustomer(
        workOrderId: workOrderId,
        notificationChannel: channel,
        message: message,
      );
      state = state.copyWith(
        isNotifying: false,
        isCustomerNotified: true,
        deliveryData: state.deliveryData?.copyWith(
          deliveryStatus: DeliveryStatus.notified,
        ),
      );
    } on ReadyForDeliveryException catch (e) {
      state = state.copyWith(isNotifying: false, error: e.message);
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final readyForDeliveryControllerProvider =
    StateNotifierProvider<ReadyForDeliveryController, ReadyForDeliveryControllerState>(
  (ref) => ReadyForDeliveryController(),
);
