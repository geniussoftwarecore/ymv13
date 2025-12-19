import '../entities/signature_session.dart';

abstract class SignatureRepository {
  Future<SignatureSession> getSession(String token);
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
