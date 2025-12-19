import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/send_status_model.dart';

abstract class SendInvoiceRemoteDataSource {
  Future<void> sendInvoice({
    required String invoiceId,
    required String channel,
    required String message,
    String? subject,
  });

  Future<SendStatusModel?> getLastSendStatus(String invoiceId);
}

class SendInvoiceRemoteDataSourceImpl implements SendInvoiceRemoteDataSource {
  final Dio _dio;

  SendInvoiceRemoteDataSourceImpl({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConstants.baseUrl,
                receiveTimeout: const Duration(seconds: 30),
                connectTimeout: const Duration(seconds: 30),
                sendTimeout: const Duration(seconds: 30),
              ),
            );

  @override
  Future<void> sendInvoice({
    required String invoiceId,
    required String channel,
    required String message,
    String? subject,
  }) async {
    try {
      final Map<String, dynamic> payload = {
        'channel': channel,
        'message': message,
      };

      if (subject != null && channel == 'email') {
        payload['subject'] = subject;
      }

      await _dio.post(
        '/invoice/$invoiceId/pdf/send',
        data: payload,
      );
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            e.message ??
            'Failed to send invoice',
      );
    } catch (e) {
      throw Exception('An error occurred while sending invoice: $e');
    }
  }

  @override
  Future<SendStatusModel?> getLastSendStatus(String invoiceId) async {
    try {
      final response = await _dio.get(
        '/invoice/$invoiceId/send-status',
      );

      if (response.statusCode == 200 && response.data != null) {
        return SendStatusModel.fromJson(response.data as Map<String, dynamic>);
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      throw Exception(
        e.response?.data?['message'] ??
            e.message ??
            'Failed to fetch send status',
      );
    } catch (e) {
      throw Exception('An error occurred while fetching send status: $e');
    }
  }
}
