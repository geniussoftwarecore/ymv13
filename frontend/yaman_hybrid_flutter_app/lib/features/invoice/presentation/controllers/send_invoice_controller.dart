import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/pdf_remote_datasource.dart';
import '../../data/datasources/send_invoice_remote_datasource.dart';
import '../../data/repositories/pdf_repository_impl.dart';
import '../../data/repositories/send_invoice_repository_impl.dart';
import '../../domain/entities/pdf_file.dart';
import '../../domain/entities/send_status_entity.dart';
import '../../domain/repositories/send_invoice_repository.dart';
import '../../domain/usecases/get_pdf_file_usecase.dart';
import '../../domain/usecases/send_invoice_usecase.dart';

class SendInvoiceControllerState {
  final bool isLoading;
  final bool isSending;
  final String? error;
  final PdfFile? pdfFile;
  final SendStatus? lastSendStatus;
  final bool isSuccess;
  final String? successMessage;

  SendInvoiceControllerState({
    this.isLoading = false,
    this.isSending = false,
    this.error,
    this.pdfFile,
    this.lastSendStatus,
    this.isSuccess = false,
    this.successMessage,
  });

  SendInvoiceControllerState copyWith({
    bool? isLoading,
    bool? isSending,
    String? error,
    PdfFile? pdfFile,
    SendStatus? lastSendStatus,
    bool? isSuccess,
    String? successMessage,
  }) {
    return SendInvoiceControllerState(
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      error: error,
      pdfFile: pdfFile ?? this.pdfFile,
      lastSendStatus: lastSendStatus ?? this.lastSendStatus,
      isSuccess: isSuccess ?? this.isSuccess,
      successMessage: successMessage ?? this.successMessage,
    );
  }
}

class SendInvoiceController extends StateNotifier<SendInvoiceControllerState> {
  final GetPdfFile _getPdfFileUseCase;
  final SendInvoice _sendInvoiceUseCase;

  SendInvoiceController({
    GetPdfFile? getPdfFileUseCase,
    SendInvoice? sendInvoiceUseCase,
  })  : _getPdfFileUseCase = getPdfFileUseCase ??
            GetPdfFile(
              PdfRepositoryImpl(
                remoteDataSource: PdfRemoteDataSourceImpl(),
              ),
            ),
        _sendInvoiceUseCase = sendInvoiceUseCase ??
            SendInvoice(
              SendInvoiceRepositoryImpl(
                remoteDataSource: SendInvoiceRemoteDataSourceImpl(),
              ),
            ),
        super(SendInvoiceControllerState());

  Future<void> fetchPdfFile(String invoiceId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final pdfFile = await _getPdfFileUseCase(invoiceId);
      state = state.copyWith(
        isLoading: false,
        pdfFile: pdfFile,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> sendInvoice({
    required String invoiceId,
    required SendChannel channel,
    required String message,
    String? subject,
  }) async {
    state = state.copyWith(isSending: true, error: null, isSuccess: false);
    try {
      await _sendInvoiceUseCase(
        invoiceId: invoiceId,
        channel: channel,
        message: message,
        subject: subject,
      );

      state = state.copyWith(
        isSending: false,
        isSuccess: true,
        successMessage:
            'Invoice sent successfully via ${channel.displayName}',
      );
    } catch (e) {
      state = state.copyWith(
        isSending: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  void clearSuccess() {
    state = state.copyWith(isSuccess: false, successMessage: null);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void reset() {
    state = SendInvoiceControllerState();
  }
}

final sendInvoiceRemoteDataSourceProvider =
    Provider<SendInvoiceRemoteDataSource>(
  (ref) => SendInvoiceRemoteDataSourceImpl(),
);

final sendInvoiceRepositoryProvider = Provider<SendInvoiceRepository>(
  (ref) {
    final dataSource = ref.watch(sendInvoiceRemoteDataSourceProvider);
    return SendInvoiceRepositoryImpl(remoteDataSource: dataSource);
  },
);

final sendInvoiceControllerProvider =
    StateNotifierProvider<SendInvoiceController, SendInvoiceControllerState>(
  (ref) {
    return SendInvoiceController();
  },
);
