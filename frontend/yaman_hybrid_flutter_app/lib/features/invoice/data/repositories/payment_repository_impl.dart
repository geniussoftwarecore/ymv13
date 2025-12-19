import '../../domain/entities/payment.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/payment_remote_datasource.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final PaymentRemoteDataSource remoteDataSource;

  PaymentRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Payment> addPayment(PaymentRequest request) async {
    try {
      final model = await remoteDataSource.addPayment(request);
      return model.toDomain();
    } on PaymentRemoteDataSourceException catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception('Failed to add payment: ${e.toString()}');
    }
  }
}
