import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/locale_provider.dart';
import '../providers/inspection_controller.dart';

class ServiceAssignmentScreen extends ConsumerStatefulWidget {
  final int inspectionId;

  const ServiceAssignmentScreen({
    super.key,
    required this.inspectionId,
  });

  @override
  ConsumerState<ServiceAssignmentScreen> createState() => _ServiceAssignmentScreenState();
}

class _ServiceAssignmentScreenState extends ConsumerState<ServiceAssignmentScreen> {
  final List<ServiceAssignment> _assignments = [];
  int? _selectedServiceId;
  int? _selectedEngineerId;
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final controller = ref.read(inspectionControllerProvider.notifier);
    await controller.loadEngineers();
    await controller.loadServices();
  }

  Future<void> _addService() async {
    if (_selectedServiceId == null || _selectedEngineerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار خدمة ومهندس')),
      );
      return;
    }

    final state = ref.read(inspectionControllerProvider);
    final selectedService = state.availableServices.firstWhere(
      (s) => s['id'] == _selectedServiceId,
      orElse: () => {},
    );

    if (selectedService.isEmpty) return;

    final assignment = ServiceAssignment(
      serviceId: _selectedServiceId!,
      serviceName: selectedService['name'] ?? 'خدمة',
      estimatedCost: (selectedService['cost'] as num?)?.toDouble() ?? 0.0,
      assignedEngineerId: _selectedEngineerId!,
      notes: _notesController.text,
    );

    setState(() {
      _assignments.add(assignment);
    });

    _selectedServiceId = null;
    _selectedEngineerId = null;
    _notesController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم إضافة الخدمة بنجاح')),
    );
  }

  Future<void> _submitServices() async {
    if (_assignments.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إضافة خدمة واحدة على الأقل')),
      );
      return;
    }

    final controller = ref.read(inspectionControllerProvider.notifier);

    try {
      for (final assignment in _assignments) {
        await controller.addService(
          inspectionId: widget.inspectionId,
          serviceId: assignment.serviceId,
          serviceName: assignment.serviceName,
          estimatedCost: assignment.estimatedCost,
          assignedEngineerId: assignment.assignedEngineerId,
          notes: assignment.notes,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إضافة الخدمات بنجاح')),
        );
        context.go('/dashboard/engineer');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final state = ref.watch(inspectionControllerProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تعيين الخدمات'),
          elevation: 2,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildServiceSelector(state),
              const SizedBox(height: 24),
              if (_assignments.isNotEmpty) ...[
                _buildAssignmentsList(),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    if (_selectedServiceId == null || _selectedEngineerId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('يرجى اختيار خدمة ومهندس')),
                      );
                    } else {
                      _addService();
                    }
                  },
                  child: const Text('إضافة خدمة'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: state.isLoading ? null : _submitServices,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                  ),
                  child: state.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('إرسال إلى المبيعات'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'تعيين الخدمات للفحص',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'اختر الخدمات المطلوبة وحدد المهندس المسؤول عن كل خدمة',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
        ),
      ],
    );
  }

  Widget _buildServiceSelector(InspectionControllerState state) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'اختر الخدمة',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            if (state.availableServices.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'جاري التحميل...',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              )
            else
              DropdownButtonFormField<int>(
                initialValue: _selectedServiceId,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  hintText: 'اختر خدمة',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                items: state.availableServices.map((service) {
                  return DropdownMenuItem<int>(
                    value: service['id'] as int,
                    child: Text(service['name'] as String? ?? 'خدمة'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedServiceId = value);
                },
              ),
            const SizedBox(height: 16),
            Text(
              'اختر المهندس',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            if (state.availableEngineers.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'جاري التحميل...',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              )
            else
              DropdownButtonFormField<int>(
                initialValue: _selectedEngineerId,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  hintText: 'اختر مهندس',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                items: state.availableEngineers.map((engineer) {
                  return DropdownMenuItem<int>(
                    value: engineer['id'] as int,
                    child: Text(engineer['name'] as String? ?? 'مهندس'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedEngineerId = value);
                },
              ),
            const SizedBox(height: 16),
            Text(
              'ملاحظات (اختياري)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'أضف ملاحظات إضافية للخدمة',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssignmentsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الخدمات المعينة (${_assignments.length})',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _assignments.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final assignment = _assignments[index];
            return Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(
                  color: Color(0xFF10B981),
                  width: 1,
                ),
              ),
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
                                assignment.serviceName,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'السعر: ${assignment.estimatedCost.toStringAsFixed(2)} ر.س',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() => _assignments.removeAt(index));
                          },
                          icon: const Icon(Icons.close),
                          color: Colors.red,
                        ),
                      ],
                    ),
                    if (assignment.notes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'ملاحظات: ${assignment.notes}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class ServiceAssignment {
  final int serviceId;
  final String serviceName;
  final double estimatedCost;
  final int assignedEngineerId;
  final String notes;

  ServiceAssignment({
    required this.serviceId,
    required this.serviceName,
    required this.estimatedCost,
    required this.assignedEngineerId,
    required this.notes,
  });
}
