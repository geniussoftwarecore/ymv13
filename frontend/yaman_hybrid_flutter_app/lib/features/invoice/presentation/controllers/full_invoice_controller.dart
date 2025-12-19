import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/invoice_remote_datasource.dart';
import '../../data/repositories/invoice_repository_impl.dart';
import '../../domain/entities/invoice.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../../domain/usecases/get_invoice_details.dart';
import '../../domain/usecases/send_invoice.dart';

class FullInvoiceControllerState {
  final bool isLoading;
  final bool isSending;
  final bool isGeneratingPdf;
  final String? error;
  final Invoice? invoice;
  final bool isSuccess;
  final String? successMessage;

  FullInvoiceControllerState({
    this.isLoading = false,
    this.isSending = false,
    this.isGeneratingPdf = false,
    this.error,
    this.invoice,
    this.isSuccess = false,
    this.successMessage,
  });

  FullInvoiceControllerState copyWith({
    bool? isLoading,
    bool? isSending,
    bool? isGeneratingPdf,
    String? error,
    Invoice? invoice,
    bool? isSuccess,
    String? successMessage,
  }) {
    return FullInvoiceControllerState(
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      isGeneratingPdf: isGeneratingPdf ?? this.isGeneratingPdf,
      error: error,
      invoice: invoice ?? this.invoice,
      isSuccess: isSuccess ?? this.isSuccess,
      successMessage: successMessage ?? this.successMessage,
    );
  }
}

class FullInvoiceController extends StateNotifier<FullInvoiceControllerState> {
  final InvoiceRepository _repository;
  final GetInvoiceDetails _getInvoiceDetailsUseCase;
  final SendInvoice _sendInvoiceUseCase;

  FullInvoiceController({
    InvoiceRepository? repository,
    GetInvoiceDetails? getInvoiceDetailsUseCase,
    SendInvoice? sendInvoiceUseCase,
  })  : _repository = repository ??
            InvoiceRepositoryImpl(
              remoteDataSource: InvoiceRemoteDataSourceImpl(),
            ),
        _getInvoiceDetailsUseCase = getInvoiceDetailsUseCase ??
            GetInvoiceDetails(
              InvoiceRepositoryImpl(
                remoteDataSource: InvoiceRemoteDataSourceImpl(),
              ),
            ),
        _sendInvoiceUseCase = sendInvoiceUseCase ??
            SendInvoice(
              InvoiceRepositoryImpl(
                remoteDataSource: InvoiceRemoteDataSourceImpl(),
              ),
            ),
        super(FullInvoiceControllerState());

  Future<void> fetchInvoice(String invoiceId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final invoice = await _getInvoiceDetailsUseCase(invoiceId);
      state = state.copyWith(isLoading: false, invoice: invoice);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> generatePdf(String invoiceId) async {
    state = state.copyWith(isGeneratingPdf: true, error: null);
    try {
      await _repository.generatePdf(invoiceId);
      state = state.copyWith(
        isGeneratingPdf: false,
        isSuccess: true,
        successMessage: 'PDF generated successfully',
      );
    } catch (e) {
      state = state.copyWith(isGeneratingPdf: false, error: e.toString());
    }
  }

  Future<void> sendInvoice({
    required String invoiceId,
    required String method,
    required String recipient,
  }) async {
    state = state.copyWith(isSending: true, error: null);
    try {
      await _sendInvoiceUseCase(
        invoiceId: invoiceId,
        method: method,
        recipient: recipient,
      );
      state = state.copyWith(
        isSending: false,
        isSuccess: true,
        successMessage: 'Invoice sent successfully via $method',
      );
    } catch (e) {
      state = state.copyWith(isSending: false, error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void clearSuccess() {
    state = state.copyWith(isSuccess: false, successMessage: null);
  }

  void reset() {
    state = FullInvoiceControllerState();
  }
}

final invoiceRemoteDataSourceProvider = Provider<InvoiceRemoteDataSource>(
  (ref) => InvoiceRemoteDataSourceImpl(),
);

final invoiceRepositoryProvider = Provider<InvoiceRepository>(
  (ref) {
    final dataSource = ref.watch(invoiceRemoteDataSourceProvider);
    return InvoiceRepositoryImpl(remoteDataSource: dataSource);
  },
);

final getInvoiceDetailsUseCaseProvider = Provider<GetInvoiceDetails>(
  (ref) {
    final repository = ref.watch(invoiceRepositoryProvider);
    return GetInvoiceDetails(repository);
  },
);

final sendInvoiceUseCaseProvider = Provider<SendInvoice>(
  (ref) {
    final repository = ref.watch(invoiceRepositoryProvider);
    return SendInvoice(repository);
  },
);

final fullInvoiceControllerProvider =
    StateNotifierProvider<FullInvoiceController, FullInvoiceControllerState>(
  (ref) {
    return FullInvoiceController(
      repository: ref.watch(invoiceRepositoryProvider),
      getInvoiceDetailsUseCase: ref.watch(getInvoiceDetailsUseCaseProvider),
      sendInvoiceUseCase: ref.watch(sendInvoiceUseCaseProvider),
    );
  },
);
