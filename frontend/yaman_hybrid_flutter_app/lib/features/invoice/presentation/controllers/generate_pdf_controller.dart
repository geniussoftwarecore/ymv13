import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/pdf_remote_datasource.dart';
import '../../data/repositories/pdf_repository_impl.dart';
import '../../domain/entities/pdf_file.dart';
import '../../domain/repositories/pdf_repository.dart';
import '../../domain/usecases/generate_pdf.dart';
import '../../domain/usecases/get_pdf.dart';
import '../../domain/usecases/send_pdf.dart';

class GeneratePdfControllerState {
  final bool isLoading;
  final bool isGenerating;
  final bool isSending;
  final String? error;
  final PdfFile? pdfFile;
  final bool isSuccess;
  final String? successMessage;

  GeneratePdfControllerState({
    this.isLoading = false,
    this.isGenerating = false,
    this.isSending = false,
    this.error,
    this.pdfFile,
    this.isSuccess = false,
    this.successMessage,
  });

  GeneratePdfControllerState copyWith({
    bool? isLoading,
    bool? isGenerating,
    bool? isSending,
    String? error,
    PdfFile? pdfFile,
    bool? isSuccess,
    String? successMessage,
  }) {
    return GeneratePdfControllerState(
      isLoading: isLoading ?? this.isLoading,
      isGenerating: isGenerating ?? this.isGenerating,
      isSending: isSending ?? this.isSending,
      error: error,
      pdfFile: pdfFile ?? this.pdfFile,
      isSuccess: isSuccess ?? this.isSuccess,
      successMessage: successMessage ?? this.successMessage,
    );
  }
}

class GeneratePdfController extends StateNotifier<GeneratePdfControllerState> {
  final GeneratePdf _generatePdfUseCase;
  final GetPdf _getPdfUseCase;
  final SendPdf _sendPdfUseCase;

  GeneratePdfController({
    GeneratePdf? generatePdfUseCase,
    GetPdf? getPdfUseCase,
    SendPdf? sendPdfUseCase,
  })  : _generatePdfUseCase = generatePdfUseCase ??
            GeneratePdf(
              PdfRepositoryImpl(
                remoteDataSource: PdfRemoteDataSourceImpl(),
              ),
            ),
        _getPdfUseCase = getPdfUseCase ??
            GetPdf(
              PdfRepositoryImpl(
                remoteDataSource: PdfRemoteDataSourceImpl(),
              ),
            ),
        _sendPdfUseCase = sendPdfUseCase ??
            SendPdf(
              PdfRepositoryImpl(
                remoteDataSource: PdfRemoteDataSourceImpl(),
              ),
            ),
        super(GeneratePdfControllerState());

  Future<void> fetchPdf(String invoiceId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final pdfFile = await _getPdfUseCase(invoiceId);
      state = state.copyWith(
        isLoading: false,
        pdfFile: pdfFile,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> generatePdf(String invoiceId) async {
    state = state.copyWith(isGenerating: true, error: null);
    try {
      final pdfFile = await _generatePdfUseCase(invoiceId);
      state = state.copyWith(
        isGenerating: false,
        pdfFile: pdfFile,
        isSuccess: true,
        successMessage: 'PDF generated successfully',
      );
    } catch (e) {
      state = state.copyWith(
        isGenerating: false,
        error: e.toString(),
      );
    }
  }

  Future<void> sendPdf({
    required String invoiceId,
    required String method,
    required String recipient,
  }) async {
    state = state.copyWith(isSending: true, error: null);
    try {
      final request = SendPdfRequest(
        invoiceId: invoiceId,
        method: method,
        recipient: recipient,
      );
      await _sendPdfUseCase(request);
      state = state.copyWith(
        isSending: false,
        isSuccess: true,
        successMessage: 'PDF sent successfully via $method',
      );
    } catch (e) {
      state = state.copyWith(
        isSending: false,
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
    state = GeneratePdfControllerState();
  }
}

final pdfRemoteDataSourceProvider = Provider<PdfRemoteDataSource>(
  (ref) => PdfRemoteDataSourceImpl(),
);

final pdfRepositoryProvider = Provider<PdfRepository>(
  (ref) {
    final dataSource = ref.watch(pdfRemoteDataSourceProvider);
    return PdfRepositoryImpl(remoteDataSource: dataSource);
  },
);

final generatePdfUseCaseProvider = Provider<GeneratePdf>(
  (ref) {
    final repository = ref.watch(pdfRepositoryProvider);
    return GeneratePdf(repository);
  },
);

final getPdfUseCaseProvider = Provider<GetPdf>(
  (ref) {
    final repository = ref.watch(pdfRepositoryProvider);
    return GetPdf(repository);
  },
);

final sendPdfUseCaseProvider = Provider<SendPdf>(
  (ref) {
    final repository = ref.watch(pdfRepositoryProvider);
    return SendPdf(repository);
  },
);

final generatePdfControllerProvider =
    StateNotifierProvider<GeneratePdfController, GeneratePdfControllerState>(
  (ref) {
    return GeneratePdfController(
      generatePdfUseCase: ref.watch(generatePdfUseCaseProvider),
      getPdfUseCase: ref.watch(getPdfUseCaseProvider),
      sendPdfUseCase: ref.watch(sendPdfUseCaseProvider),
    );
  },
);
