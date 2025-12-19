import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/engineer_task_model.dart';
import '../providers/engineer_task_provider.dart';
import '../providers/engineer_task_controller.dart';
import '../widgets/task_execution_widget.dart';
import '../widgets/work_upload_widget.dart';

class EngineerTaskExecutionScreen extends ConsumerStatefulWidget {
  final String taskId;

  const EngineerTaskExecutionScreen({
    super.key,
    required this.taskId,
  });

  @override
  ConsumerState<EngineerTaskExecutionScreen> createState() =>
      _EngineerTaskExecutionScreenState();
}

class _EngineerTaskExecutionScreenState
    extends ConsumerState<EngineerTaskExecutionScreen> {
  final List<String> _uploadedAfterImages = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(engineerTaskControllerProvider.notifier).loadTask(
            widget.taskId,
          );
    });
  }

  void _showNeedsReworkDialog() {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تحديد احتياج إعادة عمل'),
        content: TextField(
          controller: reasonController,
          maxLines: 3,
          minLines: 2,
          decoration: InputDecoration(
            hintText: 'اشرح السبب...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (reasonController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('يجب إدخال السبب')),
                );
                return;
              }
              Navigator.pop(context);
              await ref
                  .read(engineerTaskControllerProvider.notifier)
                  .markNeedsRework(reasonController.text);
              reasonController.dispose();
              if (mounted) {
                _showSuccessMessage('تم تحديد المهمة لإعادة العمل');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(engineerTaskControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('تنفيذ المهمة'),
        elevation: 0,
        backgroundColor: const Color(0xFF10B981),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.currentTask == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64),
                      const SizedBox(height: 16),
                      Text(state.error ?? 'فشل في تحميل المهمة'),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderSection(state.currentTask!),
                      _buildProblemDetailsSection(state.currentTask!),
                      TaskExecutionWidget(
                        taskStarted: state.taskStarted,
                        estimatedMinutes: state.currentTask!.estimatedTimeMinutes,
                        elapsedMinutes: state.currentTask!.elapsedMinutes,
                        executionNotes: state.executionNotes,
                        onNotesChanged: (notes) {
                          ref
                              .read(
                                  engineerTaskControllerProvider.notifier)
                              .setExecutionNotes(notes);
                        },
                        onStartTask: () async {
                          await ref
                              .read(
                                  engineerTaskControllerProvider.notifier)
                              .startTask();
                          if (mounted &&
                              state.error == null &&
                              state.currentTask!.status == TaskStatus.started) {
                            _showSuccessMessage('تم بدء المهمة');
                          }
                        },
                        isLoading: state.isSaving,
                      ),
                      if (state.taskStarted) ...[
                        WorkUploadWidget(
                          title: 'إضافة صور العمل (بعد الإصلاح)',
                          onImageSelected: (path) {
                            setState(() {
                              _uploadedAfterImages.add(path);
                            });
                            ref
                                .read(engineerTaskControllerProvider.notifier)
                                .uploadImage(path, true);
                          },
                          uploadedImagePaths: _uploadedAfterImages,
                          isLoading: state.isSaving,
                        ),
                        _buildCompletionSection(state, context),
                      ],
                      if (state.error != null) ...[
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              border:
                                  Border.all(color: Colors.red.shade200),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.error, color: Colors.red.shade700),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    state.error!,
                                    style: TextStyle(
                                      color: Colors.red.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeaderSection(EngineerTask task) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF10B981),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.vehicleMake,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      '${task.vehicleModel} - ${task.vehicleColor}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'لوحة: ${task.vehiclePlate}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  task.status.displayName,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.serviceName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.schedule,
                            size: 16,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${task.estimatedTimeMinutes} دقيقة',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getPriorityColor(task.servicePriority)
                            .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        task.servicePriority,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: _getPriorityColor(task.servicePriority),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProblemDetailsSection(EngineerTask task) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.blue),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'تفاصيل المشكلة',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            task.problemTitle,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            task.problemDescription,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
              height: 1.5,
            ),
          ),
          if (task.problemImages.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'صور قبل الإصلاح',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: task.problemImages.length,
              itemBuilder: (context, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    task.problemImages[index].filePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.image_not_supported),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompletionSection(
    EngineerTaskControllerState state,
    BuildContext context,
  ) {
    final canComplete = state.canComplete;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.green),
              SizedBox(width: 12),
              Text(
                'الإكمال',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!state.hasAfterImages)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                border: Border.all(color: Colors.orange.shade200),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.orange.shade700),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'يجب إضافة صور العمل (بعد الإصلاح)',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (state.executionNotes.isEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                border: Border.all(color: Colors.orange.shade200),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.orange.shade700),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'يجب إضافة ملاحظات التنفيذ',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: (canComplete && !state.isSaving)
                  ? () async {
                      final ctx = context;
                      await ref
                          .read(engineerTaskControllerProvider.notifier)
                          .completeTask();
                      if (mounted && state.error == null) {
                        _showSuccessMessage('تم إكمال المهمة وإرسالها للتدقيق');
                        Future.delayed(const Duration(seconds: 2), () {
                          if (mounted) ctx.pop(); // ignore: use_build_context_synchronously
                        });
                      }
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: state.isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Colors.white),
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('إكمال المهمة وإرسالها للتدقيق'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: state.isSaving ? null : _showNeedsReworkDialog,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.orange,
                side: const BorderSide(color: Colors.orange),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('تحديد احتياج إعادة عمل'),
            ),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    return switch (priority.toLowerCase()) {
      'high' || 'عالية' => Colors.red,
      'medium' || 'متوسطة' => Colors.orange,
      'low' || 'منخفضة' => Colors.green,
      _ => Colors.grey,
    };
  }
}
