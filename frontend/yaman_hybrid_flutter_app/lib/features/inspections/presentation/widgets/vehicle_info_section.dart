import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/initial_inspection_provider.dart';

class VehicleInfoSection extends ConsumerWidget {
  const VehicleInfoSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inspection = ref.watch(initialInspectionProvider);
    final vehicleMakes = ref.watch(vehicleMakesProvider);
    final colors = ref.watch(vehicleColorsProvider);
    final categories = ref.watch(vehicleCategoriesProvider);

    final selectedMake = inspection.carMake;
    final models = selectedMake != null ? vehicleMakes[selectedMake] ?? [] : [];

    return Column(
      children: [
        DropdownButtonFormField<String>(
          decoration: _buildInputDecoration(
            label: 'ماركة السيارة',
            icon: Icons.directions_car,
            hint: 'اختر ماركة السيارة',
          ),
          initialValue: selectedMake,
          items: vehicleMakes.keys
              .map<DropdownMenuItem<String>>((make) => DropdownMenuItem(value: make, child: Text(make)))
              .toList(),
          onChanged: (value) {
            if (value != null) {
              ref.read(initialInspectionProvider.notifier).setCarMake(value);
            }
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'يرجى اختيار ماركة السيارة';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          decoration: _buildInputDecoration(
            label: 'موديل السيارة',
            icon: Icons.directions_car_filled,
            hint: 'اختر الموديل',
          ),
          initialValue: inspection.carModel,
          items: models
              .map<DropdownMenuItem<String>>((model) => DropdownMenuItem(value: model, child: Text(model)))
              .toList(),
          onChanged: models.isEmpty
              ? null
              : (value) {
                  if (value != null) {
                    ref
                        .read(initialInspectionProvider.notifier)
                        .setCarModel(value);
                  }
                },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'يرجى اختيار موديل السيارة';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          decoration: _buildInputDecoration(
            label: 'اللون',
            icon: Icons.palette,
            hint: 'اختر لون السيارة',
          ),
          initialValue: inspection.color,
          items: colors
              .map<DropdownMenuItem<String>>((color) => DropdownMenuItem(value: color, child: Text(color)))
              .toList(),
          onChanged: (value) {
            if (value != null) {
              ref.read(initialInspectionProvider.notifier).setColor(value);
            }
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'يرجى اختيار لون السيارة';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          decoration: _buildInputDecoration(
            label: 'فئة السيارة',
            icon: Icons.category,
            hint: 'اختر فئة السيارة',
          ),
          initialValue: inspection.category,
          items: categories
              .map<DropdownMenuItem<String>>((category) =>
                  DropdownMenuItem(value: category, child: Text(category)))
              .toList(),
          onChanged: (value) {
            if (value != null) {
              ref.read(initialInspectionProvider.notifier).setCategory(value);
            }
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'يرجى اختيار فئة السيارة';
            }
            return null;
          },
        ),
      ],
    );
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required IconData icon,
    required String hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF00A651)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF00A651), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.red),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }
}
