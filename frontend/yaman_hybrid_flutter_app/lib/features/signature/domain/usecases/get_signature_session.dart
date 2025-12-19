import '../entities/signature_session.dart';
import '../repositories/signature_repository.dart';

class GetSignatureSession {
  final SignatureRepository repository;

  GetSignatureSession(this.repository);

  Future<SignatureSession> call(String token) async {
    final session = await repository.getSession(token);
    
    if (!session.isValid) {
      throw InvalidSignatureSessionException(
        session.isExpired ? 'Session has expired' : 'Session has already been used',
      );
    }
    
    return session;
  }
}

class InvalidSignatureSessionException implements Exception {
  final String message;
  InvalidSignatureSessionException(this.message);

  @override
  String toString() => message;
}
