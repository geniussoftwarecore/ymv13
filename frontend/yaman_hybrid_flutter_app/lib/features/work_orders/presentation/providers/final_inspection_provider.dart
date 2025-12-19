import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../providers/final_inspection_controller.dart';

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
});

final tokenProvider = FutureProvider<String?>((ref) async {
  final storage = ref.watch(secureStorageProvider);
  return await storage.read(key: 'auth_access_token');
});

final finalInspectionServiceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final tokenAsync = ref.watch(tokenProvider);

  return tokenAsync.when(
    data: (token) => FinalInspectionService(dio: dio, token: token),
    loading: () => FinalInspectionService(dio: dio),
    error: (_, _) => FinalInspectionService(dio: dio),
  );
});

final finalInspectionControllerProvider = StateNotifierProvider<
    FinalInspectionController,
    FinalInspectionControllerState>((ref) {
  final service = ref.watch(finalInspectionServiceProvider);
  return FinalInspectionController(service);
});
