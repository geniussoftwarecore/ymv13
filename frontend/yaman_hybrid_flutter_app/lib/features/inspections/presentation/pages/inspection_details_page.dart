import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../application/inspection_controller.dart';
import '../../application/inspection_state.dart';
import '../../domain/entities/inspection_entity.dart';

class InspectionDetailsPage extends ConsumerWidget {
  final int inspectionId;

  const InspectionDetailsPage({
    required this.inspectionId,
    super.key,
  });

  String _getStatusLabel(InspectionStatus status) {
    switch (status) {
      case InspectionStatus.draft:
        return 'مسودة';
      case InspectionStatus.inProgress:
        return 'قيد المراجعة';
      case InspectionStatus.completed:
        return 'مكتمل';
      case InspectionStatus.convertedToWorkOrder:
        return 'محول إلى أمر عمل';
    }
  }

  Color _getStatusColor(InspectionStatus status) {
    switch (status) {
      case InspectionStatus.draft:
        return Colors.orange;
      case InspectionStatus.inProgress:
        return Colors.blue;
      case InspectionStatus.completed:
        return Colors.green;
      case InspectionStatus.convertedToWorkOrder:
        return Colors.purple;
    }
  }

  String _getInspectionType(InspectionType type) {
    switch (type) {
      case InspectionType.standard:
        return 'فحص عادي';
      case InspectionType.custom:
        return 'فحص شامل';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(inspectionDetailProvider(inspectionId));

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) context.go('/inspections');
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تفاصيل الفحص'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/inspections'),
          ),
        ),
        body: _buildBody(context, state, ref),
      ),
    );
  }

  Widget _buildBody(BuildContext context, InspectionState state, WidgetRef ref) {
    if (state is InspectionLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    } else if (state is InspectionError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(state.message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref
                    .read(inspectionDetailProvider(inspectionId).notifier)
                    .retry();
              },
              child: const Text('إعادة محاولة'),
            ),
          ],
        ),
      );
    } else if (state is InspectionDetailLoaded) {
      final inspection = state.inspection;
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusCard(context, inspection),
            const SizedBox(height: 16),
            _buildVehicleInfoSection(context, inspection),
            const SizedBox(height: 16),
            _buildInspectionDetailsSection(context, inspection),
            const SizedBox(height: 16),
            _buildComplaintAndObservationsSection(context, inspection),
            const SizedBox(height: 24),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildStatusCard(BuildContext context, InspectionEntity inspection) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getStatusColor(inspection.status).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.verified,
                color: _getStatusColor(inspection.status),
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    inspection.inspectionNumber ?? 'فحص بدون رقم',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(inspection.status).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getStatusLabel(inspection.status),
                      style: TextStyle(
                        color: _getStatusColor(inspection.status),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleInfoSection(
    BuildContext context,
    InspectionEntity inspection,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'معلومات المركبة',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _buildInfoRow(
                  context,
                  'الصنع',
                  inspection.vehicleMake ?? 'غير محدد',
                ),
                _buildDivider(),
                _buildInfoRow(
                  context,
                  'الموديل',
                  inspection.vehicleModel ?? 'غير محدد',
                ),
                _buildDivider(),
                _buildInfoRow(
                  context,
                  'السنة',
                  (inspection.vehicleYear ?? 0).toString(),
                ),
                _buildDivider(),
                _buildInfoRow(
                  context,
                  'رقم اللوحة',
                  inspection.vehicleLicensePlate ?? 'غير محدد',
                ),
                _buildDivider(),
                _buildInfoRow(
                  context,
                  'اللون',
                  inspection.vehicleColor ?? 'غير محدد',
                ),
                _buildDivider(),
                _buildInfoRow(
                  context,
                  'المسافة المقطوعة',
                  '${inspection.vehicleMileage ?? 0} كم',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInspectionDetailsSection(
    BuildContext context,
    InspectionEntity inspection,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'بيانات الفحص',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _buildInfoRow(
                  context,
                  'نوع الفحص',
                  _getInspectionType(inspection.inspectionType),
                ),
                _buildDivider(),
                _buildInfoRow(
                  context,
                  'التاريخ',
                  DateFormat('yyyy-MM-dd HH:mm').format(inspection.createdAt),
                ),
                _buildDivider(),
                _buildInfoRow(
                  context,
                  'آخر تحديث',
                  DateFormat('yyyy-MM-dd HH:mm').format(inspection.updatedAt),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildComplaintAndObservationsSection(
    BuildContext context,
    InspectionEntity inspection,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الشكوى والملاحظات',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if ((inspection.customerComplaint ?? '').isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'شكوى العميل',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    inspection.customerComplaint ?? '',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        if ((inspection.customerComplaint ?? '').isNotEmpty)
          const SizedBox(height: 12),
        if ((inspection.observations ?? '').isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الملاحظات',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    inspection.observations ?? '',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Divider(height: 1),
    );
  }
}
