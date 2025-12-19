import '../repositories/signature_repository.dart';

class UploadDeliverySignature {
  final SignatureRepository repository;

  UploadDeliverySignature(this.repository);

  Future<void> call({
    required String workOrderId,
    required String signatureImage,
    required String signedBy,
    required String token,
  }) async {
    if (workOrderId.isEmpty) {
      throw InvalidWorkOrderIdException('Work order ID cannot be empty');
    }
    if (signatureImage.isEmpty) {
      throw EmptySignatureException('Signature image cannot be empty');
    }
    if (signedBy.trim().isEmpty) {
      throw EmptyNameException('Signed by name cannot be empty');
    }
    if (token.isEmpty) {
      throw InvalidTokenException('Token cannot be empty');
    }

    await repository.uploadDeliverySignature(
      workOrderId: workOrderId,
      signatureImage: signatureImage,
      signedBy: signedBy,
      token: token,
    );
  }
}

class InvalidWorkOrderIdException implements Exception {
  final String message;
  InvalidWorkOrderIdException(this.message);
  @override
  String toString() => message;
}

class EmptySignatureException implements Exception {
  final String message;
  EmptySignatureException(this.message);
  @override
  String toString() => message;
}

class EmptyNameException implements Exception {
  final String message;
  EmptyNameException(this.message);
  @override
  String toString() => message;
}

class InvalidTokenException implements Exception {
  final String message;
  InvalidTokenException(this.message);
  @override
  String toString() => message;
}
