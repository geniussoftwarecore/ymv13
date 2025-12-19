import '../../domain/entities/payment.dart';
import '../../domain/repositories/payment_history_repository.dart';
import '../datasources/payment_history_remote_datasource.dart';

class PaymentHistoryRepositoryImpl implements PaymentHistoryRepository {
  final PaymentHistoryRemoteDataSource remoteDataSource;

  PaymentHistoryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Payment>> getPaymentHistory(String invoiceId) async {
    try {
      final models = await remoteDataSource.getPaymentHistory(invoiceId);
      return models.map((model) => model.toDomain()).toList();
    } on PaymentHistoryRemoteDataSourceException catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception('Failed to get payment history: ${e.toString()}');
    }
  }
}
