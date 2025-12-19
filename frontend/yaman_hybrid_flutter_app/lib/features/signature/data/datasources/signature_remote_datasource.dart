import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/signature_session_model.dart';

abstract class SignatureRemoteDataSource {
  Future<SignatureSessionModel> getSession(String token);
  Future<void> uploadQuotationSignature({
    required String quotationId,
    required String signatureImage,
    required String signedBy,
    required String token,
  });
  Future<void> uploadDeliverySignature({
    required String workOrderId,
    required String signatureImage,
    required String signedBy,
    required String token,
  });
}

class SignatureRemoteDataSourceImpl implements SignatureRemoteDataSource {
  final Dio _dio;

  SignatureRemoteDataSourceImpl({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConstants.baseUrl,
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
              ),
            );

  @override
  Future<SignatureSessionModel> getSession(String token) async {
    try {
      final response = await _dio.get(
        '/signature/session/$token',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return SignatureSessionModel.fromJson(data);
      } else {
        throw SignatureRemoteDataSourceException(
          'Failed to fetch signature session: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw SignatureRemoteDataSourceException(
        e.response?.data?['message'] ?? 'Failed to fetch session: ${e.message}',
      );
    } catch (e) {
      throw SignatureRemoteDataSourceException('Error: ${e.toString()}');
    }
  }

  @override
  Future<void> uploadQuotationSignature({
    required String quotationId,
    required String signatureImage,
    required String signedBy,
    required String token,
  }) async {
    try {
      final response = await _dio.post(
        '/signature/quotation/$quotationId',
        data: {
          'signature_image': signatureImage,
          'signed_by': signedBy,
          'token': token,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw SignatureRemoteDataSourceException(
          'Failed to upload quotation signature: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw SignatureRemoteDataSourceException(
        e.response?.data?['message'] ?? 'Failed to upload signature: ${e.message}',
      );
    } catch (e) {
      throw SignatureRemoteDataSourceException('Error: ${e.toString()}');
    }
  }

  @override
  Future<void> uploadDeliverySignature({
    required String workOrderId,
    required String signatureImage,
    required String signedBy,
    required String token,
  }) async {
    try {
      final response = await _dio.post(
        '/signature/delivery/$workOrderId',
        data: {
          'signature_image': signatureImage,
          'signed_by': signedBy,
          'token': token,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw SignatureRemoteDataSourceException(
          'Failed to upload delivery signature: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw SignatureRemoteDataSourceException(
        e.response?.data?['message'] ?? 'Failed to upload signature: ${e.message}',
      );
    } catch (e) {
      throw SignatureRemoteDataSourceException('Error: ${e.toString()}');
    }
  }
}

class SignatureRemoteDataSourceException implements Exception {
  final String message;
  SignatureRemoteDataSourceException(this.message);

  @override
  String toString() => message;
}
