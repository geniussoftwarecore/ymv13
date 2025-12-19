import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/initial_inspection_provider.dart';

class ServicesSection extends ConsumerWidget {
  const ServicesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(servicesProvider);
    final engineers = ref.watch(engineersProvider);
    final inspection = ref.watch(initialInspectionProvider);

    return Column(
      children: List.generate(
        services.length,
        (index) {
          final service = services[index];
          final isSelected = inspection.selectedServices.contains(service.id);
          final assignedEngineerId =
              inspection.serviceEngineers[service.id];

          final availableEngineers = engineers
              .where((e) =>
                  e.isAvailable &&
                  (service.specialization == null ||
                      e.specialization == service.specialization))
              .toList();

          return Column(
            children: [
              CheckboxListTile(
                value: isSelected,
                onChanged: (value) {
                  if (value != null) {
                    ref
                        .read(initialInspectionProvider.notifier)
                        .toggleService(service.id, value);
                  }
                },
                title: Text(service.displayName),
                secondary: const Icon(Icons.miscellaneous_services,
                    color: Color(0xFF00A651)),
              ),
              if (isSelected) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 56, right: 16, bottom: 8),
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'المهندس المعين',
                      hintText: 'اختر المهندس المسؤول',
                      prefixIcon:
                          const Icon(Icons.engineering, color: Color(0xFF00A651)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                            color: Color(0xFF00A651), width: 2),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                    ),
                    initialValue: assignedEngineerId,
                    items: availableEngineers
                        .map((engineer) => DropdownMenuItem(
                              value: engineer.id,
                              child: Text(engineer.name),
                            ))
                        .toList(),
                    onChanged: (engineerId) {
                      if (engineerId != null) {
                        ref
                            .read(initialInspectionProvider.notifier)
                            .assignEngineer(service.id, engineerId);
                      }
                    },
                    validator: (value) {
                      if (isSelected && (value == null || value.isEmpty)) {
                        return 'يرجى تعيين مهندس لهذه الخدمة';
                      }
                      return null;
                    },
                  ),
                ),
              ],
              if (index < services.length - 1)
                const Divider(height: 24, indent: 16, endIndent: 16),
            ],
          );
        },
      ),
    );
  }
}
