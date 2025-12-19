import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/payment_remote_datasource.dart';
import '../../data/repositories/payment_repository_impl.dart';
import '../../domain/entities/payment.dart';
import '../../domain/repositories/payment_repository.dart';
import '../../domain/usecases/add_payment.dart';

class AddPaymentControllerState {
  final bool isLoading;
  final bool isSubmitting;
  final String? error;
  final Payment? payment;
  final bool isSuccess;
  final String? successMessage;

  AddPaymentControllerState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.error,
    this.payment,
    this.isSuccess = false,
    this.successMessage,
  });

  AddPaymentControllerState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? error,
    Payment? payment,
    bool? isSuccess,
    String? successMessage,
  }) {
    return AddPaymentControllerState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
      payment: payment ?? this.payment,
      isSuccess: isSuccess ?? this.isSuccess,
      successMessage: successMessage ?? this.successMessage,
    );
  }
}

class AddPaymentController extends StateNotifier<AddPaymentControllerState> {
  final AddPayment _addPaymentUseCase;

  AddPaymentController({
    PaymentRepository? repository,
    AddPayment? addPaymentUseCase,
  })  : _addPaymentUseCase = addPaymentUseCase ??
            AddPayment(
              PaymentRepositoryImpl(
                remoteDataSource: PaymentRemoteDataSourceImpl(),
              ),
            ),
        super(AddPaymentControllerState());

  Future<void> submitPayment({
    required String invoiceId,
    required double amount,
    required PaymentMethod method,
    required String userId,
    String? reference,
    String? note,
  }) async {
    state = state.copyWith(isSubmitting: true, error: null);
    try {
      final paymentRequest = PaymentRequest(
        invoiceId: invoiceId,
        amount: amount,
        method: method,
        reference: reference,
        note: note,
        userId: userId,
      );

      final payment = await _addPaymentUseCase(paymentRequest);
      state = state.copyWith(
        isSubmitting: false,
        payment: payment,
        isSuccess: true,
        successMessage: 'Payment of ${amount.toStringAsFixed(2)} SAR recorded successfully',
      );
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: e.toString(),
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void clearSuccess() {
    state = state.copyWith(isSuccess: false, successMessage: null);
  }

  void reset() {
    state = AddPaymentControllerState();
  }
}

final paymentRemoteDataSourceProvider = Provider<PaymentRemoteDataSource>(
  (ref) => PaymentRemoteDataSourceImpl(),
);

final paymentRepositoryProvider = Provider<PaymentRepository>(
  (ref) {
    final dataSource = ref.watch(paymentRemoteDataSourceProvider);
    return PaymentRepositoryImpl(remoteDataSource: dataSource);
  },
);

final addPaymentUseCaseProvider = Provider<AddPayment>(
  (ref) {
    final repository = ref.watch(paymentRepositoryProvider);
    return AddPayment(repository);
  },
);

final addPaymentControllerProvider =
    StateNotifierProvider<AddPaymentController, AddPaymentControllerState>(
  (ref) {
    return AddPaymentController(
      repository: ref.watch(paymentRepositoryProvider),
      addPaymentUseCase: ref.watch(addPaymentUseCaseProvider),
    );
  },
);
