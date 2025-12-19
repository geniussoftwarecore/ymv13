import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import 'sales_review_controller.dart';

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
});

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final authTokenProvider = FutureProvider<String?>((ref) async {
  final storage = ref.watch(secureStorageProvider);
  return storage.read(key: AppConstants.tokenKey);
});

final salesReviewServiceProvider = FutureProvider<SalesReviewService>((ref) async {
  final dio = ref.watch(dioProvider);
  final token = await ref.watch(authTokenProvider.future);
  return SalesReviewService(dio: dio, token: token);
});

final salesReviewControllerProvider = StateNotifierProvider<
    SalesReviewController,
    SalesReviewControllerState>((ref) {
  return SalesReviewController(
    SalesReviewService(token: null),
  );
});
