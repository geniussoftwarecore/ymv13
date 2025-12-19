import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/inspection_models_extended.dart';
import '../../data/models/service_model.dart';
import '../providers/services_editor_provider.dart';
import '../providers/services_editor_controller.dart';
import '../widgets/service_add_edit_modal.dart';
import '../widgets/service_item_widget.dart';

class ServicesEditorScreen extends ConsumerStatefulWidget {
  final List<InspectionProblem> problems;
  final List<ProposedService> existingServices;
  final String inspectionId;

  const ServicesEditorScreen({
    super.key,
    required this.problems,
    required this.existingServices,
    required this.inspectionId,
  });

  @override
  ConsumerState<ServicesEditorScreen> createState() =>
      _ServicesEditorScreenState();
}

class _ServicesEditorScreenState extends ConsumerState<ServicesEditorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _selectedProblemId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _selectedProblemId = widget.problems.isNotEmpty
        ? widget.problems.first.id
        : null;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddEditModal(BuildContext context, {Service? service}) {
    final state = ref.read(servicesEditorControllerProvider);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => ServiceAddEditModal(
        existingService: service,
        problemId: _selectedProblemId ?? '',
        availableEngineers: state.availableEngineers,
        categories: state.serviceCategories,
        onSave: (formData) async {
          final controller = ref.read(
            servicesEditorControllerProvider.notifier,
          );

          try {
            if (service != null) {
              await controller.updateService(
                inspectionId: widget.inspectionId,
                serviceId: service.id,
                name: formData.name,
                description: formData.description,
                estimatedTimeMinutes: formData.estimatedTimeMinutes,
                estimatedPrice: formData.estimatedPrice,
                priority: formData.priority.name,
                assignedEngineerId: formData.assignedEngineerId,
                serviceCategoryId: formData.serviceCategoryId,
                attachmentUrls: formData.attachmentUrls,
                notes: formData.notes,
              );
              _showSuccessSnackBar('تم تحديث الخدمة بنجاح');
            } else {
              await controller.createService(
                inspectionId: widget.inspectionId,
                problemId: _selectedProblemId ?? '',
                name: formData.name,
                description: formData.description,
                estimatedTimeMinutes: formData.estimatedTimeMinutes,
                estimatedPrice: formData.estimatedPrice,
                priority: formData.priority.name,
                assignedEngineerId: formData.assignedEngineerId,
                serviceCategoryId: formData.serviceCategoryId,
                attachmentUrls: formData.attachmentUrls,
                notes: formData.notes,
              );
              _showSuccessSnackBar('تم إضافة الخدمة بنجاح');
            }
          } catch (e) {
            _showErrorSnackBar('خطأ: $e');
          }
        },
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Service service) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الخدمة'),
        content: Text('هل أنت متأكد من حذف ${service.name}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final controller = ref.read(
                servicesEditorControllerProvider.notifier,
              );
              try {
                await controller.deleteService(
                  inspectionId: widget.inspectionId,
                  serviceId: service.id,
                );
                _showSuccessSnackBar('تم حذف الخدمة بنجاح');
              } catch (e) {
                _showErrorSnackBar('خطأ في حذف الخدمة: $e');
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  Widget _buildProblemsTab(ServicesEditorControllerState state) {
    if (widget.problems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.info_outline, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'لا توجد مشاكل مسجلة',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.problems.length,
      itemBuilder: (context, index) {
        final problem = widget.problems[index];
        final servicesCount = state.services
            .where((s) => s.id == problem.id)
            .length;
        final isSelected = _selectedProblemId == problem.id;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Theme(
            data: Theme.of(context).copyWith(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
            ),
            child: ExpansionTile(
              title: Text(
                problem.title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '$servicesCount خدمات',
                style: TextStyle(
                  color: servicesCount > 0 ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (servicesCount == 0)
                    Tooltip(
                      message: 'هذه المشكلة بدون خدمات',
                      child: Icon(Icons.warning_amber, color: Colors.orange),
                    ),
                  const SizedBox(width: 8),
                  Icon(isSelected ? Icons.expand_less : Icons.expand_more),
                ],
              ),
              onExpansionChanged: (expanded) {
                if (expanded) {
                  setState(() => _selectedProblemId = problem.id);
                }
              },
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الوصف',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              problem.description,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'الخدمات المقترحة',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() => _selectedProblemId = problem.id);
                              _tabController.animateTo(1);
                              _showAddEditModal(context);
                            },
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('إضافة خدمة'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (servicesCount == 0)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange[50],
                            border: Border.all(color: Colors.orange),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info, color: Colors.orange[700]),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'يجب إضافة خدمة واحدة على الأقل لكل مشكلة',
                                  style: TextStyle(color: Colors.orange[700]),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ..._buildServicesList(state, problem),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildServicesList(
    ServicesEditorControllerState state,
    InspectionProblem problem,
  ) {
    final services = state.services.where((s) => s.id == problem.id).toList();

    return [
      ...services.asMap().entries.map((entry) {
        final service = entry.value;
        final index = entry.key;

        return Padding(
          padding: EdgeInsets.only(
            bottom: index < services.length - 1 ? 12 : 0,
          ),
          child: ServiceItemWidget(
            service: service,
            availableEngineers: state.availableEngineers,
            index: index,
            onEdit: () => _showAddEditModal(context, service: service),
            onDelete: () => _showDeleteConfirmation(context, service),
          ),
        );
      }),
    ];
  }

  Widget _buildServicesTab(ServicesEditorControllerState state) {
    if (_selectedProblemId == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.select_all, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'اختر مشكلة من التبويب السابق',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          ],
        ),
      );
    }

    final selectedProblem = widget.problems.firstWhere(
      (p) => p.id == _selectedProblemId,
      orElse: () => widget.problems.first,
    );
    final services = state.services
        .where((s) => s.id == _selectedProblemId)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              border: Border.all(color: Colors.blue),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.info, color: Colors.blue[700]),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedProblem.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        selectedProblem.description,
                        style: TextStyle(color: Colors.blue[700], fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'الخدمات (${services.length})',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddEditModal(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('إضافة خدمة'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (services.isEmpty)
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد خدمات لهذه المشكلة',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            )
          else
            ...services.asMap().entries.map((entry) {
              final service = entry.value;
              final index = entry.key;

              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < services.length - 1 ? 12 : 0,
                ),
                child: ServiceItemWidget(
                  service: service,
                  availableEngineers: state.availableEngineers,
                  index: index,
                  onEdit: () => _showAddEditModal(context, service: service),
                  onDelete: () => _showDeleteConfirmation(context, service),
                ),
              );
            }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controllerState = ref.watch(servicesEditorControllerProvider);

    return PopScope(
      canPop: controllerState.allProblemsHaveServices(),
      // ignore: argument_type_not_assignable
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && result != true) {
          if (mounted) {
            _showIncompleteServicesDialog(context);
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('محرر الخدمات'),
          elevation: 2,
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'المشاكل'),
              Tab(text: 'الخدمات'),
            ],
          ),
        ),
        body: controllerState.isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildProblemsTab(controllerState),
                  _buildServicesTab(controllerState),
                ],
              ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.pop(),
                  child: const Text('إلغاء'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: controllerState.allProblemsHaveServices()
                      ? () => context.pop(true)
                      : null,
                  child: const Text('موافق'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showIncompleteServicesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('خدمات غير مكتملة'),
        content: const Text(
          'يجب إضافة خدمة واحدة على الأقل لكل مشكلة قبل المتابعة',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }
}
