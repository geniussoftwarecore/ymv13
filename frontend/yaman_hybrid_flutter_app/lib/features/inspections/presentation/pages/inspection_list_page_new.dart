import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../application/inspection_controller.dart';
import '../../application/inspection_state.dart';
import '../../domain/entities/inspection_entity.dart';
import 'create_inspection_page.dart';

class InspectionListPageNew extends ConsumerWidget {
  const InspectionListPageNew({super.key});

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(inspectionListProvider);

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) context.go('/admin-dashboard');
      },
      child: Scaffold(
          appBar: AppBar(
            title: const Text('فحوصات المركبات'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/admin-dashboard'),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  ref.read(inspectionListProvider.notifier).refresh();
                },
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreateInspectionPage(),
                ),
              ).then((result) {
                if (result == true) {
                  ref.read(inspectionListProvider.notifier).refresh();
                }
              });
            },
            label: const Text('فحص جديد'),
            icon: const Icon(Icons.add),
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
                ref.read(inspectionListProvider.notifier).retry();
              },
              child: const Text('إعادة محاولة'),
            ),
          ],
        ),
      );
    } else if (state is InspectionListLoaded) {
      if (state.inspections.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              const Text('لا توجد فحوصات'),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CreateInspectionPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('إنشاء فحص جديد'),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () async {
          await ref.read(inspectionListProvider.notifier).refresh();
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: state.inspections.length,
          itemBuilder: (context, index) {
            final inspection = state.inspections[index];
            return _buildInspectionCard(context, inspection);
          },
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildInspectionCard(BuildContext context, InspectionEntity inspection) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () {
          context.go('/inspections/${inspection.id}');
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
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
                        Text(
                          '${inspection.vehicleMake ?? 'غير محدد'} ${inspection.vehicleModel ?? ''}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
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
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'رقم اللوحة: ${inspection.vehicleLicensePlate}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'الشكوى: ${inspection.customerComplaint}',
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'التاريخ: ${DateFormat('yyyy-MM-dd').format(inspection.createdAt)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
