import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/payment_history_remote_datasource.dart';
import '../../data/repositories/payment_history_repository_impl.dart';
import '../../domain/entities/payment.dart';
import '../../domain/repositories/payment_history_repository.dart';
import '../../domain/usecases/get_payment_history.dart';

class PaymentHistoryControllerState {
  final bool isLoading;
  final String? error;
  final List<Payment> payments;

  PaymentHistoryControllerState({
    this.isLoading = false,
    this.error,
    this.payments = const [],
  });

  PaymentHistoryControllerState copyWith({
    bool? isLoading,
    String? error,
    List<Payment>? payments,
  }) {
    return PaymentHistoryControllerState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      payments: payments ?? this.payments,
    );
  }
}

class PaymentHistoryController extends StateNotifier<PaymentHistoryControllerState> {
  final GetPaymentHistory _getPaymentHistoryUseCase;

  PaymentHistoryController({
    GetPaymentHistory? getPaymentHistoryUseCase,
  })  : _getPaymentHistoryUseCase = getPaymentHistoryUseCase ??
            GetPaymentHistory(
              PaymentHistoryRepositoryImpl(
                remoteDataSource: PaymentHistoryRemoteDataSourceImpl(),
              ),
            ),
        super(PaymentHistoryControllerState());

  Future<void> fetchPaymentHistory(String invoiceId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final payments = await _getPaymentHistoryUseCase(invoiceId);
      payments.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
      state = state.copyWith(
        isLoading: false,
        payments: payments,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void reset() {
    state = PaymentHistoryControllerState();
  }
}

final paymentHistoryRemoteDataSourceProvider = Provider<PaymentHistoryRemoteDataSource>(
  (ref) => PaymentHistoryRemoteDataSourceImpl(),
);

final paymentHistoryRepositoryProvider = Provider<PaymentHistoryRepository>(
  (ref) {
    final dataSource = ref.watch(paymentHistoryRemoteDataSourceProvider);
    return PaymentHistoryRepositoryImpl(remoteDataSource: dataSource);
  },
);

final getPaymentHistoryUseCaseProvider = Provider<GetPaymentHistory>(
  (ref) {
    final repository = ref.watch(paymentHistoryRepositoryProvider);
    return GetPaymentHistory(repository);
  },
);

final paymentHistoryControllerProvider =
    StateNotifierProvider<PaymentHistoryController, PaymentHistoryControllerState>(
  (ref) {
    return PaymentHistoryController(
      getPaymentHistoryUseCase: ref.watch(getPaymentHistoryUseCaseProvider),
    );
  },
);
