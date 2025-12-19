import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/payment.dart';
import '../models/payment_model.dart';

abstract class PaymentRemoteDataSource {
  Future<PaymentModel> addPayment(PaymentRequest request);
}

class PaymentRemoteDataSourceImpl implements PaymentRemoteDataSource {
  final Dio _dio;

  PaymentRemoteDataSourceImpl({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConstants.baseUrl,
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
              ),
            );

  @override
  Future<PaymentModel> addPayment(PaymentRequest request) async {
    try {
      final requestModel = PaymentRequestModel.fromDomain(request);
      final response = await _dio.post(
        '/invoice/${request.invoiceId}/payment',
        data: requestModel.toJson(),
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        return PaymentModel.fromJson(data);
      } else {
        throw PaymentRemoteDataSourceException(
          'Failed to add payment: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw PaymentRemoteDataSourceException(
        e.response?.data?['message'] ?? 'Failed to add payment: ${e.message}',
      );
    } catch (e) {
      throw PaymentRemoteDataSourceException('Error: ${e.toString()}');
    }
  }
}

class PaymentRemoteDataSourceException implements Exception {
  final String message;
  PaymentRemoteDataSourceException(this.message);

  @override
  String toString() => message;
}
