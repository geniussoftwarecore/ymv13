import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/signature_remote_datasource.dart';
import '../../data/repositories/signature_repository_impl.dart';
import '../../domain/entities/signature_session.dart';
import '../../domain/repositories/signature_repository.dart';
import '../../domain/usecases/get_signature_session.dart';
import '../../domain/usecases/upload_delivery_signature.dart';
import '../../domain/usecases/upload_quotation_signature.dart';

class CustomerSignatureControllerState {
  final bool isLoading;
  final bool isSaving;
  final bool isSubmitting;
  final String? error;
  final SignatureSession? session;
  final String? customerName;
  final Uint8List? signatureData;
  final bool hasSignature;
  final bool isSuccess;
  final String? successMessage;

  CustomerSignatureControllerState({
    this.isLoading = false,
    this.isSaving = false,
    this.isSubmitting = false,
    this.error,
    this.session,
    this.customerName,
    this.signatureData,
    this.hasSignature = false,
    this.isSuccess = false,
    this.successMessage,
  });

  CustomerSignatureControllerState copyWith({
    bool? isLoading,
    bool? isSaving,
    bool? isSubmitting,
    String? error,
    SignatureSession? session,
    String? customerName,
    Uint8List? signatureData,
    bool? hasSignature,
    bool? isSuccess,
    String? successMessage,
  }) {
    return CustomerSignatureControllerState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
      session: session ?? this.session,
      customerName: customerName ?? this.customerName,
      signatureData: signatureData ?? this.signatureData,
      hasSignature: hasSignature ?? this.hasSignature,
      isSuccess: isSuccess ?? this.isSuccess,
      successMessage: successMessage ?? this.successMessage,
    );
  }

  bool get isFormValid => hasSignature && (customerName?.isNotEmpty ?? false);
}

class CustomerSignatureController extends StateNotifier<CustomerSignatureControllerState> {
  final GetSignatureSession _getSessionUseCase;
  final UploadQuotationSignature _uploadQuotationSignatureUseCase;
  final UploadDeliverySignature _uploadDeliverySignatureUseCase;

  CustomerSignatureController({
    GetSignatureSession? getSessionUseCase,
    UploadQuotationSignature? uploadQuotationSignatureUseCase,
    UploadDeliverySignature? uploadDeliverySignatureUseCase,
  })  : _getSessionUseCase = getSessionUseCase ??
            GetSignatureSession(
              SignatureRepositoryImpl(
                remoteDataSource: SignatureRemoteDataSourceImpl(),
              ),
            ),
        _uploadQuotationSignatureUseCase = uploadQuotationSignatureUseCase ??
            UploadQuotationSignature(
              SignatureRepositoryImpl(
                remoteDataSource: SignatureRemoteDataSourceImpl(),
              ),
            ),
        _uploadDeliverySignatureUseCase = uploadDeliverySignatureUseCase ??
            UploadDeliverySignature(
              SignatureRepositoryImpl(
                remoteDataSource: SignatureRemoteDataSourceImpl(),
              ),
            ),
        super(CustomerSignatureControllerState());

  Future<void> fetchSession(String token) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final session = await _getSessionUseCase(token);
      state = state.copyWith(
        isLoading: false,
        session: session,
        customerName: session.customerName,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void setCustomerName(String name) {
    state = state.copyWith(customerName: name);
  }

  void setSignatureData(Uint8List data) {
    state = state.copyWith(
      signatureData: data,
      hasSignature: true,
      isSaving: false,
    );
  }

  void clearSignature() {
    state = state.copyWith(
      signatureData: null,
      hasSignature: false,
    );
  }

  String? validateForm() {
    if (state.session == null) {
      return 'Session not loaded';
    }

    if (!state.session!.isValid) {
      if (state.session!.isExpired) {
        return 'This signing session has expired';
      } else {
        return 'This session has already been used';
      }
    }

    if (!state.hasSignature) {
      return 'Please provide your signature';
    }

    if (state.customerName == null || state.customerName!.trim().isEmpty) {
      return 'Please enter your name';
    }

    return null;
  }

  Future<void> submitSignature() async {
    final validationError = validateForm();
    if (validationError != null) {
      state = state.copyWith(error: validationError);
      return;
    }

    state = state.copyWith(isSubmitting: true, error: null);
    try {
      final session = state.session!;
      final signatureBase64 = base64Encode(state.signatureData!);
      final customerName = state.customerName!;
      final token = session.token;

      if (session.mode == SignatureMode.quotation) {
        await _uploadQuotationSignatureUseCase(
          quotationId: session.quotationId!,
          signatureImage: signatureBase64,
          signedBy: customerName,
          token: token,
        );
      } else if (session.mode == SignatureMode.delivery) {
        await _uploadDeliverySignatureUseCase(
          workOrderId: session.workOrderId!,
          signatureImage: signatureBase64,
          signedBy: customerName,
          token: token,
        );
      }

      state = state.copyWith(
        isSubmitting: false,
        isSuccess: true,
        successMessage:
            'Signature submitted successfully for ${session.mode.displayName}',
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
    state = CustomerSignatureControllerState();
  }
}

final signatureRemoteDataSourceProvider = Provider<SignatureRemoteDataSource>(
  (ref) => SignatureRemoteDataSourceImpl(),
);

final signatureRepositoryProvider = Provider<SignatureRepository>(
  (ref) {
    final dataSource = ref.watch(signatureRemoteDataSourceProvider);
    return SignatureRepositoryImpl(remoteDataSource: dataSource);
  },
);

final getSignatureSessionUseCaseProvider = Provider<GetSignatureSession>(
  (ref) {
    final repository = ref.watch(signatureRepositoryProvider);
    return GetSignatureSession(repository);
  },
);

final uploadQuotationSignatureUseCaseProvider =
    Provider<UploadQuotationSignature>(
  (ref) {
    final repository = ref.watch(signatureRepositoryProvider);
    return UploadQuotationSignature(repository);
  },
);

final uploadDeliverySignatureUseCaseProvider = Provider<UploadDeliverySignature>(
  (ref) {
    final repository = ref.watch(signatureRepositoryProvider);
    return UploadDeliverySignature(repository);
  },
);

final customerSignatureControllerProvider =
    StateNotifierProvider<CustomerSignatureController, CustomerSignatureControllerState>(
  (ref) {
    return CustomerSignatureController(
      getSessionUseCase: ref.watch(getSignatureSessionUseCaseProvider),
      uploadQuotationSignatureUseCase: ref.watch(uploadQuotationSignatureUseCaseProvider),
      uploadDeliverySignatureUseCase: ref.watch(uploadDeliverySignatureUseCaseProvider),
    );
  },
);
