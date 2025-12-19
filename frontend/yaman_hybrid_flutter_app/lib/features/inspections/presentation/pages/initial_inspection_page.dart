import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../providers/initial_inspection_provider.dart';
import '../widgets/vehicle_info_section.dart';
import '../widgets/inspection_type_section.dart';
import '../widgets/attachments_section.dart';
import '../widgets/notes_section.dart';
import '../widgets/services_section.dart';

class InitialInspectionPage extends ConsumerStatefulWidget {
  const InitialInspectionPage({super.key});

  @override
  ConsumerState<InitialInspectionPage> createState() =>
      _InitialInspectionPageState();
}

class _InitialInspectionPageState extends ConsumerState<InitialInspectionPage> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleContinue() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final inspection = ref.read(initialInspectionProvider);

    if (inspection.carMake == null ||
        inspection.carModel == null ||
        inspection.color == null ||
        inspection.category == null) {
      _showErrorSnackbar('يرجى ملء جميع بيانات السيارة');
      return;
    }

    if (inspection.selectedServices.isEmpty) {
      _showErrorSnackbar('يرجى اختيار خدمة واحدة على الأقل');
      return;
    }

    for (final service in inspection.selectedServices) {
      if (!inspection.serviceEngineers.containsKey(service)) {
        _showErrorSnackbar('يرجى تعيين مهندس لكل خدمة');
        return;
      }
    }

    setState(() => _isSubmitting = true);

    try {
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        _showSuccessSnackbar('تم إرسال طلب الفحص بنجاح');
        Future.delayed(const Duration(seconds: 1)).then((_) {
          if (mounted) {
            ref.read(initialInspectionProvider.notifier).reset();
            Navigator.of(context).pop();
          }
        });
      }
    } catch (e) {
      _showErrorSnackbar('حدث خطأ: $e');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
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
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('فحص أولي للسيارة'),
          backgroundColor: const Color(0xFF00A651),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 16.0 : 24.0),
            child: Form(
              key: _formKey,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSectionCard(
                        title: 'معلومات السيارة',
                        icon: Icons.directions_car,
                        child: const VehicleInfoSection(),
                      ),
                      const SizedBox(height: 20),
                      _buildSectionCard(
                        title: 'نوع الفحص والمرفقات',
                        icon: Icons.file_upload,
                        child: Column(
                          children: [
                            const InspectionTypeSection(),
                            const SizedBox(height: 16),
                            AttachmentsSection(
                              onAddAttachment: () async {
                                final ImagePicker picker = ImagePicker();
                                final file = await picker.pickImage(
                                  source: ImageSource.gallery,
                                );
                                if (file != null) {
                                  if (mounted) {
                                    ref
                                        .read(
                                            initialInspectionProvider.notifier)
                                        .addAttachment(File(file.path));
                                  }
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildSectionCard(
                        title: 'ملاحظات الأعطال',
                        icon: Icons.notes,
                        child: NotesSection(controller: _notesController),
                      ),
                      const SizedBox(height: 20),
                      _buildSectionCard(
                        title: 'الخدمات المطلوبة',
                        icon: Icons.build,
                        child: const ServicesSection(),
                      ),
                      const SizedBox(height: 32),
                      _buildContinueButton(),
                      const SizedBox(height: 16),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF00A651), size: 24),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF00A651),
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildContinueButton() {
    return SizedBox(
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _isSubmitting ? null : _handleContinue,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00A651),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          disabledBackgroundColor: Colors.grey[400],
        ),
        icon: _isSubmitting
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.arrow_forward),
        label: Text(
          _isSubmitting ? 'جاري الإرسال...' : 'متابعة',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
