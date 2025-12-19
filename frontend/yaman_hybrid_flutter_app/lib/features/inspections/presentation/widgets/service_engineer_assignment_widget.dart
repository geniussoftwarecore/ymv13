import 'package:flutter/material.dart';
import 'package:yaman_hybrid_flutter_app/core/mock/mock_inspections_repository.dart';

class ServiceEngineerAssignment {
  final int serviceId;
  final String serviceName;
  final List<int> engineerIds;
  
  ServiceEngineerAssignment({
    required this.serviceId,
    required this.serviceName,
    required this.engineerIds,
  });
}

class ServiceEngineerAssignmentWidget extends StatefulWidget {
  final List<MockService> availableServices;
  final List<MockEngineer> availableEngineers;
  final List<ServiceEngineerAssignment> assignments;
  final Function(List<ServiceEngineerAssignment>) onAssignmentsChanged;

  const ServiceEngineerAssignmentWidget({
    required this.availableServices,
    required this.availableEngineers,
    required this.assignments,
    required this.onAssignmentsChanged,
    super.key,
  });

  @override
  State<ServiceEngineerAssignmentWidget> createState() =>
      _ServiceEngineerAssignmentWidgetState();
}

class _ServiceEngineerAssignmentWidgetState
    extends State<ServiceEngineerAssignmentWidget> {
  late List<ServiceEngineerAssignment> _assignments;
  int? _selectedServiceId;
  final Set<int> _selectedEngineerIds = {};

  @override
  void initState() {
    super.initState();
    _assignments = List.from(widget.assignments);
  }

  void _addServiceWithEngineers() {
    if (_selectedServiceId == null || _selectedEngineerIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء اختيار خدمة ومهندس واحد على الأقل'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final service = widget.availableServices
        .firstWhere((s) => s.id == _selectedServiceId!);

    if (!_assignments.any((a) => a.serviceId == _selectedServiceId)) {
      _assignments.add(ServiceEngineerAssignment(
        serviceId: _selectedServiceId!,
        serviceName: service.name,
        engineerIds: List.from(_selectedEngineerIds),
      ));
    } else {
      final index =
          _assignments.indexWhere((a) => a.serviceId == _selectedServiceId!);
      _assignments[index] = ServiceEngineerAssignment(
        serviceId: _selectedServiceId!,
        serviceName: service.name,
        engineerIds: List.from(_selectedEngineerIds),
      );
    }

    setState(() {
      _selectedServiceId = null;
      _selectedEngineerIds.clear();
    });
    widget.onAssignmentsChanged(_assignments);
  }

  void _removeAssignment(int index) {
    setState(() {
      _assignments.removeAt(index);
    });
    widget.onAssignmentsChanged(_assignments);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'اختر الخدمات والمهندسين المكلفين',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          initialValue: _selectedServiceId,
          items: widget.availableServices.map((service) {
            return DropdownMenuItem(
              value: service.id,
              child: Text(
                '${service.name} (${service.estimatedPrice.toStringAsFixed(2)} ريال)',
              ),
            );
          }).toList(),
          onChanged: (serviceId) {
            setState(() => _selectedServiceId = serviceId);
          },
          decoration: InputDecoration(
            labelText: 'اختر خدمة',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'اختر مهندس واحد أو أكثر:',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.availableEngineers.length,
          itemBuilder: (context, index) {
            final engineer = widget.availableEngineers[index];
            final isSelected = _selectedEngineerIds.contains(engineer.id);

            return Card(
              child: Stack(
                children: [
                  CheckboxListTile(
                    value: isSelected,
                    onChanged: (value) {
                      setState(() {
                        if (value ?? false) {
                          _selectedEngineerIds.add(engineer.id);
                        } else {
                          _selectedEngineerIds.remove(engineer.id);
                        }
                      });
                    },
                    title: Text(engineer.fullName),
                    subtitle: Text(engineer.specialty),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: engineer.isAvailable
                        ? const Chip(
                            label: Text('متاح'),
                            backgroundColor: Colors.green,
                          )
                        : const Chip(
                            label: Text('مشغول'),
                            backgroundColor: Colors.orange,
                          ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _addServiceWithEngineers,
            icon: const Icon(Icons.add),
            label: const Text('إضافة الخدمة والمهندس'),
          ),
        ),
        const SizedBox(height: 24),
        if (_assignments.isNotEmpty) ...[
          const Text(
            'الخدمات المضافة:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _assignments.length,
            itemBuilder: (context, index) {
              final assignment = _assignments[index];
              final service = widget.availableServices
                  .firstWhere((s) => s.id == assignment.serviceId, orElse: () =>
                      MockService(id: 0, name: 'Unknown', estimatedPrice: 0, estimatedTimeMinutes: 0, category: 'Unknown'));
              final engineers = widget.availableEngineers
                  .where((e) => assignment.engineerIds.contains(e.id))
                  .toList();

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            assignment.serviceName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeAssignment(index),
                            constraints: const BoxConstraints(),
                            padding: EdgeInsets.zero,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'المهندسون المكلفون (${assignment.engineerIds.length}):',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        children: engineers.map((e) {
                          return Chip(
                            label: Text(
                              e.fullName,
                              style: const TextStyle(fontSize: 12),
                            ),
                            avatar: CircleAvatar(
                              child: Text(e.id.toString()),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'السعر: ${service.estimatedPrice.toStringAsFixed(2)} ريال',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
