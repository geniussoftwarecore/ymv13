import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/pdf_model.dart';

abstract class PdfRemoteDataSource {
  Future<PdfFileModel> generatePdf(String invoiceId);
  Future<PdfFileModel> getPdf(String invoiceId);
  Future<void> sendPdf(SendPdfRequestModel request);
}

class PdfRemoteDataSourceImpl implements PdfRemoteDataSource {
  final Dio _dio;

  PdfRemoteDataSourceImpl({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConstants.baseUrl,
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
              ),
            );

  @override
  Future<PdfFileModel> generatePdf(String invoiceId) async {
    try {
      final response = await _dio.post(
        '/invoice/$invoiceId/pdf/generate',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        return PdfFileModel.fromJson(data);
      } else {
        throw PdfRemoteDataSourceException(
          'Failed to generate PDF: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw PdfRemoteDataSourceException(
        e.response?.data?['message'] ?? 'Failed to generate PDF: ${e.message}',
      );
    } catch (e) {
      throw PdfRemoteDataSourceException('Error: ${e.toString()}');
    }
  }

  @override
  Future<PdfFileModel> getPdf(String invoiceId) async {
    try {
      final response = await _dio.get(
        '/invoice/$invoiceId/pdf',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return PdfFileModel.fromJson(data);
      } else {
        throw PdfRemoteDataSourceException(
          'Failed to fetch PDF: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw PdfRemoteDataSourceException(
        e.response?.data?['message'] ?? 'Failed to fetch PDF: ${e.message}',
      );
    } catch (e) {
      throw PdfRemoteDataSourceException('Error: ${e.toString()}');
    }
  }

  @override
  Future<void> sendPdf(SendPdfRequestModel request) async {
    try {
      final response = await _dio.post(
        '/invoice/${request.invoiceId}/pdf/send',
        data: request.toJson(),
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw PdfRemoteDataSourceException(
          'Failed to send PDF: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw PdfRemoteDataSourceException(
        e.response?.data?['message'] ?? 'Failed to send PDF: ${e.message}',
      );
    } catch (e) {
      throw PdfRemoteDataSourceException('Error: ${e.toString()}');
    }
  }
}

class PdfRemoteDataSourceException implements Exception {
  final String message;
  PdfRemoteDataSourceException(this.message);

  @override
  String toString() => message;
}
