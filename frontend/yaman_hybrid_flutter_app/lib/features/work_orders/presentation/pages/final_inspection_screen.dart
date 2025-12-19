import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/final_inspection_model.dart' as models;
import '../providers/final_inspection_provider.dart';
import '../providers/final_inspection_controller.dart';
import '../widgets/service_review_item.dart';
import '../widgets/supervisor_notes_widget.dart';

class FinalInspectionScreen extends ConsumerStatefulWidget {
  final String workOrderId;

  const FinalInspectionScreen({
    super.key,
    required this.workOrderId,
  });

  @override
  ConsumerState<FinalInspectionScreen> createState() =>
      _FinalInspectionScreenState();
}

class _FinalInspectionScreenState
    extends ConsumerState<FinalInspectionScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(finalInspectionControllerProvider.notifier)
          .loadWorkOrder(widget.workOrderId);
    });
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

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _handleMarkReady() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد تجهيز المركبة'),
        content: const Text(
          'هل أنت متأكد من أن جميع الخدمات مكتملة وموافق عليها؟\nستتم إبلاغ فريق المبيعات بتجهيز المركبة للتسليم.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
            ),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref
          .read(finalInspectionControllerProvider.notifier)
          .markReadyForDelivery();

      if (mounted) {
        final state = ref.read(finalInspectionControllerProvider);
        if (state.error == null) {
          _showSuccessMessage('تم تجهيز المركبة للتسليم بنجاح');
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) context.pop();
          });
        } else {
          _showErrorMessage(state.error ?? 'حدث خطأ');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(finalInspectionControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('مراجعة الفحص النهائي'),
        elevation: 0,
        backgroundColor: const Color(0xFF3B82F6),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.workOrder == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64),
                      const SizedBox(height: 16),
                      Text(state.error ?? 'فشل في تحميل بيانات المراجعة'),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderSection(state.workOrder!),
                      _buildProgressIndicator(state),
                      _buildServicesReviewSection(state),
                      SupervisorNotesWidget(
                        initialNotes: state.supervisorNotes,
                        onNotesChanged: (notes) {
                          ref
                              .read(
                                  finalInspectionControllerProvider.notifier)
                              .setSupervisorNotes(notes);
                        },
                      ),
                      _buildReadyForDeliverySection(state),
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
                                Icon(Icons.error,
                                    color: Colors.red.shade700),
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

  Widget _buildHeaderSection(models.WorkOrderReview workOrder) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF3B82F6),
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
                      workOrder.vehicleMake,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      '${workOrder.vehicleModel} - ${workOrder.vehicleColor}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'لوحة: ${workOrder.vehiclePlate}',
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
                  'طلب: ${workOrder.workOrderId}',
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
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderInfo('العميل', workOrder.customerName),
                const SizedBox(height: 8),
                _buildHeaderInfo('المهندس', workOrder.engineerName),
                const SizedBox(height: 8),
                _buildHeaderInfo(
                  'إجمالي الخدمات',
                  '${workOrder.totalServices}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderInfo(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 13,
            color: Colors.white70,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressIndicator(FinalInspectionControllerState state) {
    final total = state.totalServices;
    final approved = state.approvedCount;
    final percentage = total == 0 ? 0.0 : approved / total;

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
          const Text(
            'تقدم المراجعة',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: percentage,
                    minHeight: 24,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      percentage == 1.0
                          ? Colors.green
                          : const Color(0xFF3B82F6),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${(percentage * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3B82F6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatusChip('موافق عليه', state.workOrder!.approvedServices,
                  Colors.green),
              _buildStatusChip(
                  'قيد المراجعة',
                  state.workOrder!.pendingServices,
                  Colors.orange),
              _buildStatusChip('مرفوض', state.workOrder!.rejectedServices,
                  Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, int count, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildServicesReviewSection(FinalInspectionControllerState state) {
    if (state.workOrder!.services.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Column(
            children: [
              Icon(Icons.folder_open, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              Text(
                'لا توجد خدمات للمراجعة',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.assignment_turned_in,
                  color: Color(0xFF3B82F6)),
              const SizedBox(width: 12),
              Text(
                'مراجعة الخدمات (${state.workOrder!.services.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
        ...state.workOrder!.services.map((service) {
          return ServiceReviewItem(
            serviceItem: service,
            onApprove: (notes) async {
              await ref
                  .read(finalInspectionControllerProvider.notifier)
                  .approveService(service.serviceId, notes);
              if (mounted) {
                _showSuccessMessage('تم الموافقة على الخدمة');
              }
            },
            onReject: (reason) async {
              await ref
                  .read(finalInspectionControllerProvider.notifier)
                  .rejectService(service.serviceId, reason);
              if (mounted) {
                _showSuccessMessage('تم رفض الخدمة');
              }
            },
            isLoading: state.isSaving,
          );
        }),
      ],
    );
  }

  Widget _buildReadyForDeliverySection(FinalInspectionControllerState state) {
    final canMarkReady = state.canMarkReady;
    final allApproved = state.workOrder!.allServicesApproved;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(
          color: canMarkReady
              ? const Color(0xFF10B981)
              : Colors.grey.shade300,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
        color: canMarkReady
            ? const Color(0xFF10B981).withValues(alpha: 0.05)
            : Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                canMarkReady ? Icons.check_circle : Icons.pending,
                color: canMarkReady
                    ? const Color(0xFF10B981)
                    : Colors.orange,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'تجهيز المركبة للتسليم',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!allApproved)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                border: Border.all(color: Colors.orange.shade200),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: Colors.orange.shade700),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'يجب الموافقة على جميع الخدمات قبل تجهيز المركبة',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (state.workOrder!.isReadyForDelivery)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                border: Border.all(color: Colors.green.shade200),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green.shade700),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'تم تجهيز المركبة للتسليم',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed:
                  (canMarkReady && !state.isSaving && !state.workOrder!.isReadyForDelivery)
                      ? _handleMarkReady
                      : null,
              icon: state.isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Colors.white),
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.check_circle),
              label: state.workOrder!.isReadyForDelivery
                  ? const Text('تم التجهيز للتسليم')
                  : const Text('تجهيز المركبة للتسليم'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                disabledBackgroundColor: Colors.grey.shade300,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
