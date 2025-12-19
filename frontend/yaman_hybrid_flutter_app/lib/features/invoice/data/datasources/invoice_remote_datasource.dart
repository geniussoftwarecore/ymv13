import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/invoice_model.dart';

abstract class InvoiceRemoteDataSource {
  Future<InvoiceModel> getInvoiceDetails(String invoiceId);
  Future<String> generatePdf(String invoiceId);
  Future<void> sendInvoice({
    required String invoiceId,
    required String method,
    required String recipient,
  });
}

class InvoiceRemoteDataSourceImpl implements InvoiceRemoteDataSource {
  final Dio _dio;

  InvoiceRemoteDataSourceImpl({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConstants.baseUrl,
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
              ),
            );

  @override
  Future<InvoiceModel> getInvoiceDetails(String invoiceId) async {
    try {
      final response = await _dio.get(
        '/invoice/$invoiceId',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return InvoiceModel.fromJson(data);
      } else {
        throw InvoiceRemoteDataSourceException(
          'Failed to fetch invoice: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw InvoiceRemoteDataSourceException(
        e.response?.data?['message'] ?? 'Failed to fetch invoice: ${e.message}',
      );
    } catch (e) {
      throw InvoiceRemoteDataSourceException('Error: ${e.toString()}');
    }
  }

  @override
  Future<String> generatePdf(String invoiceId) async {
    try {
      final response = await _dio.get(
        '/invoice/$invoiceId/pdf',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
          responseType: ResponseType.bytes,
        ),
      );

      if (response.statusCode == 200) {
        return response.data as String;
      } else {
        throw InvoiceRemoteDataSourceException(
          'Failed to generate PDF: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw InvoiceRemoteDataSourceException(
        e.response?.data?['message'] ?? 'Failed to generate PDF: ${e.message}',
      );
    } catch (e) {
      throw InvoiceRemoteDataSourceException('Error: ${e.toString()}');
    }
  }

  @override
  Future<void> sendInvoice({
    required String invoiceId,
    required String method,
    required String recipient,
  }) async {
    try {
      final response = await _dio.post(
        '/invoice/$invoiceId/send',
        data: {
          'method': method,
          'recipient': recipient,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw InvoiceRemoteDataSourceException(
          'Failed to send invoice: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw InvoiceRemoteDataSourceException(
        e.response?.data?['message'] ?? 'Failed to send invoice: ${e.message}',
      );
    } catch (e) {
      throw InvoiceRemoteDataSourceException('Error: ${e.toString()}');
    }
  }
}

class InvoiceRemoteDataSourceException implements Exception {
  final String message;
  InvoiceRemoteDataSourceException(this.message);

  @override
  String toString() => message;
}
