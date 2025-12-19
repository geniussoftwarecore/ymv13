import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/payment_model.dart';

abstract class PaymentHistoryRemoteDataSource {
  Future<List<PaymentModel>> getPaymentHistory(String invoiceId);
}

class PaymentHistoryRemoteDataSourceImpl implements PaymentHistoryRemoteDataSource {
  final Dio _dio;

  PaymentHistoryRemoteDataSourceImpl({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConstants.baseUrl,
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
              ),
            );

  @override
  Future<List<PaymentModel>> getPaymentHistory(String invoiceId) async {
    try {
      final response = await _dio.get(
        '/invoice/$invoiceId/payments',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final paymentsList = data['payments'] as List<dynamic>? ?? [];
        return paymentsList
            .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw PaymentHistoryRemoteDataSourceException(
          'Failed to fetch payment history: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw PaymentHistoryRemoteDataSourceException(
        e.response?.data?['message'] ?? 'Failed to fetch payment history: ${e.message}',
      );
    } catch (e) {
      throw PaymentHistoryRemoteDataSourceException('Error: ${e.toString()}');
    }
  }
}

class PaymentHistoryRemoteDataSourceException implements Exception {
  final String message;
  PaymentHistoryRemoteDataSourceException(this.message);

  @override
  String toString() => message;
}
