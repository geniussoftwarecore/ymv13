import '../../domain/entities/signature_session.dart';
import '../../domain/repositories/signature_repository.dart';
import '../datasources/signature_remote_datasource.dart';

class SignatureRepositoryImpl implements SignatureRepository {
  final SignatureRemoteDataSource remoteDataSource;

  SignatureRepositoryImpl({required this.remoteDataSource});

  @override
  Future<SignatureSession> getSession(String token) async {
    try {
      final model = await remoteDataSource.getSession(token);
      return model.toDomain();
    } on SignatureRemoteDataSourceException catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception('Failed to get signature session: ${e.toString()}');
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
      await remoteDataSource.uploadQuotationSignature(
        quotationId: quotationId,
        signatureImage: signatureImage,
        signedBy: signedBy,
        token: token,
      );
    } on SignatureRemoteDataSourceException catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception('Failed to upload quotation signature: ${e.toString()}');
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
      await remoteDataSource.uploadDeliverySignature(
        workOrderId: workOrderId,
        signatureImage: signatureImage,
        signedBy: signedBy,
        token: token,
      );
    } on SignatureRemoteDataSourceException catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception('Failed to upload delivery signature: ${e.toString()}');
    }
  }
}
