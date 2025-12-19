import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../../../engineers/presentation/providers/engineer_task_controller.dart';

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

final engineerTaskServiceProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  final tokenAsync = ref.watch(tokenProvider);

  return tokenAsync.when(
    data: (token) => EngineerTaskService(dio: dio, token: token),
    loading: () => EngineerTaskService(dio: dio),
    error: (_, _) => EngineerTaskService(dio: dio),
  );
});

final engineerTaskControllerProvider = StateNotifierProvider<
    EngineerTaskController,
    EngineerTaskControllerState>((ref) {
  final service = ref.watch(engineerTaskServiceProvider);
  return EngineerTaskController(service);
});
