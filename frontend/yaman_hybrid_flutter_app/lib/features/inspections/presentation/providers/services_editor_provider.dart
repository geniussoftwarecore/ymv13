import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import 'services_editor_controller.dart';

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

final servicesEditorServiceProvider = FutureProvider<ServicesEditorService>((ref) async {
  final dio = ref.watch(dioProvider);
  final token = await ref.watch(authTokenProvider.future);
  return ServicesEditorService(dio: dio, token: token);
});

final servicesEditorControllerProvider =
    StateNotifierProvider<ServicesEditorController, ServicesEditorControllerState>((ref) {
  return ServicesEditorController(
    ServicesEditorService(token: null),
  );
});
