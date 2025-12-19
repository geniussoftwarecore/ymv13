import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/initial_inspection_provider.dart';

class InspectionTypeSection extends ConsumerWidget {
  const InspectionTypeSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inspectionType = ref.watch(
      initialInspectionProvider.select((s) => s.inspectionType),
    );

    return RadioGroup<InspectionType>(
      groupValue: inspectionType,
      onChanged: (value) {
        if (value != null) {
          ref.read(initialInspectionProvider.notifier)
              .setInspectionType(value);
        }
      },
      child: Column(
        children: [
          ListTile(
            title: const Text('فحص عادي'),
            subtitle: const Text('يمكن رفع ملف واحد فقط'),
            leading: Radio<InspectionType>(
              value: InspectionType.normal,
            ),
            trailing: const Icon(Icons.check_circle_outline),
          ),
          ListTile(
            title: const Text('فحص متقدم'),
            subtitle: const Text('يمكن رفع عدة ملفات'),
            leading: Radio<InspectionType>(
              value: InspectionType.custom,
            ),
            trailing: const Icon(Icons.construction),
          ),
        ],
      ),
    );
  }
}
