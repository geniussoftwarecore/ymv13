import '../repositories/signature_repository.dart';

class UploadQuotationSignature {
  final SignatureRepository repository;

  UploadQuotationSignature(this.repository);

  Future<void> call({
    required String quotationId,
    required String signatureImage,
    required String signedBy,
    required String token,
  }) async {
    if (quotationId.isEmpty) {
      throw InvalidQuotationIdException('Quotation ID cannot be empty');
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

    await repository.uploadQuotationSignature(
      quotationId: quotationId,
      signatureImage: signatureImage,
      signedBy: signedBy,
      token: token,
    );
  }
}

class InvalidQuotationIdException implements Exception {
  final String message;
  InvalidQuotationIdException(this.message);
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
