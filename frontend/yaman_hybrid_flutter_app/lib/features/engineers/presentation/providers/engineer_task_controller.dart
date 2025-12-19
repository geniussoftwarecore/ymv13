import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../engineers/data/models/engineer_task_model.dart';

class EngineerTaskException implements Exception {
  final String message;
  EngineerTaskException(this.message);

  @override
  String toString() => message;
}

class EngineerTaskControllerState {
  final bool isLoading;
  final bool isSaving;
  final String? error;
  final EngineerTask? currentTask;
  final List<TaskImage> uploadedImages;
  final String executionNotes;
  final bool taskStarted;

  EngineerTaskControllerState({
    this.isLoading = false,
    this.isSaving = false,
    this.error,
    this.currentTask,
    this.uploadedImages = const [],
    this.executionNotes = '',
    this.taskStarted = false,
  });

  EngineerTaskControllerState copyWith({
    bool? isLoading,
    bool? isSaving,
    String? error,
    EngineerTask? currentTask,
    List<TaskImage>? uploadedImages,
    String? executionNotes,
    bool? taskStarted,
  }) {
    return EngineerTaskControllerState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      error: error,
      currentTask: currentTask ?? this.currentTask,
      uploadedImages: uploadedImages ?? this.uploadedImages,
      executionNotes: executionNotes ?? this.executionNotes,
      taskStarted: taskStarted ?? this.taskStarted,
    );
  }

  bool get hasAfterImages =>
      uploadedImages.any((img) => !img.isBeforeImage);

  bool get canComplete =>
      taskStarted && hasAfterImages && executionNotes.isNotEmpty;
}

class EngineerTaskService {
  final Dio _dio;
  final String? _token;

  EngineerTaskService({Dio? dio, String? token})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
              ),
            ),
        _token = token;

  Map<String, dynamic> _buildHeaders() {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Future<EngineerTask> getTask(String taskId) async {
    try {
      final response = await _dio.get(
        '${AppConstants.baseUrl}/tasks/$taskId',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return EngineerTask.fromJson(response.data as Map<String, dynamic>);
      }
      throw EngineerTaskException('فشل في تحميل المهمة');
    } on DioException catch (e) {
      throw EngineerTaskException(e.message ?? 'خطأ في الاتصال');
    }
  }

  Future<void> startTask(String taskId) async {
    try {
      final response = await _dio.post(
        '${AppConstants.baseUrl}/tasks/$taskId/start',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw EngineerTaskException('فشل في بدء المهمة');
      }
    } on DioException catch (e) {
      throw EngineerTaskException(e.message ?? 'خطأ في الاتصال');
    }
  }

  Future<String> uploadImage(String taskId, String filePath, bool isAfter) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
        'is_after': isAfter,
      });

      final response = await _dio.post(
        '${AppConstants.baseUrl}/tasks/$taskId/upload',
        data: formData,
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return response.data['image_id'] as String? ?? '';
      }
      throw EngineerTaskException('فشل في تحميل الصورة');
    } on DioException catch (e) {
      throw EngineerTaskException(e.message ?? 'خطأ في الاتصال');
    }
  }

  Future<void> completeTask(String taskId, String notes) async {
    try {
      final response = await _dio.post(
        '${AppConstants.baseUrl}/tasks/$taskId/complete',
        data: {'notes': notes},
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw EngineerTaskException('فشل في إكمال المهمة');
      }
    } on DioException catch (e) {
      throw EngineerTaskException(e.message ?? 'خطأ في الاتصال');
    }
  }

  Future<void> markNeedsRework(String taskId, String reason) async {
    try {
      final response = await _dio.post(
        '${AppConstants.baseUrl}/tasks/$taskId/needs-rework',
        data: {'reason': reason},
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw EngineerTaskException('فشل في تحديد احتياج الإعادة');
      }
    } on DioException catch (e) {
      throw EngineerTaskException(e.message ?? 'خطأ في الاتصال');
    }
  }
}

class EngineerTaskController extends StateNotifier<EngineerTaskControllerState> {
  final EngineerTaskService _service;

  EngineerTaskController(this._service)
      : super(EngineerTaskControllerState());

  Future<void> loadTask(String taskId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final task = await _service.getTask(taskId);
      state = state.copyWith(
        isLoading: false,
        currentTask: task,
        taskStarted: task.status == TaskStatus.started ||
            task.status == TaskStatus.completed ||
            task.status == TaskStatus.needsRework,
      );
    } on EngineerTaskException catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> startTask() async {
    if (state.currentTask == null) return;
    state = state.copyWith(isSaving: true, error: null);
    try {
      await _service.startTask(state.currentTask!.id);
      state = state.copyWith(
        isSaving: false,
        taskStarted: true,
        currentTask: state.currentTask!.copyWith(
          status: TaskStatus.started,
          startedAt: DateTime.now(),
        ),
      );
    } on EngineerTaskException catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
    }
  }

  Future<void> uploadImage(String filePath, bool isAfter) async {
    if (state.currentTask == null) return;
    state = state.copyWith(isSaving: true, error: null);
    try {
      await _service.uploadImage(state.currentTask!.id, filePath, isAfter);
      final updatedImages = [...state.uploadedImages];
      state = state.copyWith(
        isSaving: false,
        uploadedImages: updatedImages,
      );
    } on EngineerTaskException catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
    }
  }

  void setExecutionNotes(String notes) {
    state = state.copyWith(executionNotes: notes);
  }

  Future<void> completeTask() async {
    if (state.currentTask == null || !state.canComplete) return;
    state = state.copyWith(isSaving: true, error: null);
    try {
      await _service.completeTask(
        state.currentTask!.id,
        state.executionNotes,
      );
      state = state.copyWith(
        isSaving: false,
        currentTask: state.currentTask!.copyWith(
          status: TaskStatus.submitted,
          completedAt: DateTime.now(),
          executionNotes: state.executionNotes,
        ),
      );
    } on EngineerTaskException catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
    }
  }

  Future<void> markNeedsRework(String reason) async {
    if (state.currentTask == null) return;
    state = state.copyWith(isSaving: true, error: null);
    try {
      await _service.markNeedsRework(state.currentTask!.id, reason);
      state = state.copyWith(
        isSaving: false,
        currentTask: state.currentTask!.copyWith(
          status: TaskStatus.needsRework,
          reworkReason: reason,
        ),
      );
    } on EngineerTaskException catch (e) {
      state = state.copyWith(isSaving: false, error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}
