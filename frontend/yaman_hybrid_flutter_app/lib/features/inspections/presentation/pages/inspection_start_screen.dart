import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/locale_provider.dart';
import '../providers/inspection_controller.dart';

class InspectionStartScreen extends ConsumerStatefulWidget {
  const InspectionStartScreen({super.key});

  @override
  ConsumerState<InspectionStartScreen> createState() => _InspectionStartScreenState();
}

class _InspectionStartScreenState extends ConsumerState<InspectionStartScreen> {
  late PageController _pageController;
  int _currentStep = 0;

  final _customerIdController = TextEditingController();
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();

  final _vehicleMakeController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _vehicleYearController = TextEditingController();
  final _vehiclePlateController = TextEditingController();
  final _vehicleColorController = TextEditingController();
  final _vehicleMileageController = TextEditingController();

  final _complaintController = TextEditingController();
  final _notesController = TextEditingController();

  String _inspectionType = 'standard';
  final List<String> _attachments = [];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _customerIdController.dispose();
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _vehicleMakeController.dispose();
    _vehicleModelController.dispose();
    _vehicleYearController.dispose();
    _vehiclePlateController.dispose();
    _vehicleColorController.dispose();
    _vehicleMileageController.dispose();
    _complaintController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitInspection() async {
    final controller = ref.read(inspectionControllerProvider.notifier);

    try {
      await controller.createInspection(
        customerId: int.parse(_customerIdController.text),
        vehicleMake: _vehicleMakeController.text,
        vehicleModel: _vehicleModelController.text,
        vehicleYear: int.parse(_vehicleYearController.text),
        vehicleLicensePlate: _vehiclePlateController.text,
        vehicleMileage: int.parse(_vehicleMileageController.text),
        vehicleColor: _vehicleColorController.text,
        inspectionType: _inspectionType,
        customerComplaint: _complaintController.text,
        notes: _notesController.text,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إنشاء الفحص بنجاح')),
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
          title: const Text('فحص جديد'),
          elevation: 2,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: PageView(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() => _currentStep = index);
          },
          children: [
            _buildCustomerStep(),
            _buildVehicleStep(),
            _buildProblemsStep(),
            _buildReviewStep(),
          ],
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              if (_currentStep > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: const Text('السابق'),
                  ),
                ),
              if (_currentStep > 0) const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: state.isLoading
                      ? null
                      : () {
                          if (_currentStep < 3) {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          } else {
                            _submitInspection();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                  ),
                  child: Text(
                    _currentStep == 3 ? 'إنشاء الفحص' : 'التالي',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader('معلومات العميل', 1),
          const SizedBox(height: 24),
          CustomTextField(
            controller: _customerIdController,
            label: 'معرف العميل',
            hintText: 'أدخل معرف العميل',
            keyboardType: TextInputType.number,
            prefixIcon: Icons.badge,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _customerNameController,
            label: 'اسم العميل',
            hintText: 'أدخل اسم العميل',
            prefixIcon: Icons.person,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _customerPhoneController,
            label: 'رقم الهاتف',
            hintText: 'أدخل رقم الهاتف',
            keyboardType: TextInputType.phone,
            prefixIcon: Icons.phone,
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader('معلومات المركبة', 2),
          const SizedBox(height: 24),
          CustomTextField(
            controller: _vehicleMakeController,
            label: 'الماركة',
            hintText: 'مثال: تويوتا',
            prefixIcon: Icons.directions_car,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _vehicleModelController,
            label: 'الموديل',
            hintText: 'مثال: كاميري',
            prefixIcon: Icons.directions_car,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _vehicleYearController,
            label: 'السنة',
            hintText: '2024',
            keyboardType: TextInputType.number,
            prefixIcon: Icons.calendar_today,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _vehiclePlateController,
            label: 'لوحة المركبة',
            hintText: 'أدخل رقم لوحة المركبة',
            prefixIcon: Icons.badge,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _vehicleColorController,
            label: 'اللون',
            hintText: 'مثال: أبيض',
            prefixIcon: Icons.color_lens,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _vehicleMileageController,
            label: 'عداد المسافة (كم)',
            hintText: 'أدخل عداد المسافة',
            keyboardType: TextInputType.number,
            prefixIcon: Icons.speed,
          ),
        ],
      ),
    );
  }

  Widget _buildProblemsStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader('المشاكل والملاحظات', 3),
          const SizedBox(height: 24),
          CustomTextField(
            controller: _complaintController,
            label: 'شكوى العميل',
            hintText: 'وصف المشكلة التي يشتكي منها العميل',
            maxLines: 4,
            prefixIcon: Icons.description,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _notesController,
            label: 'الملاحظات والتفاصيل',
            hintText: 'أضف أي ملاحظات إضافية',
            maxLines: 4,
            prefixIcon: Icons.note,
          ),
          const SizedBox(height: 24),
          Text(
            'نوع الفحص',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          _buildInspectionTypeSelector(),
          const SizedBox(height: 24),
          if (_attachments.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'المرفقات (${_attachments.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _attachments.length,
                  itemBuilder: (context, index) {
                    return Dismissible(
                      key: Key(_attachments[index]),
                      onDismissed: (direction) {
                        setState(() => _attachments.removeAt(index));
                      },
                      child: ListTile(
                        leading: const Icon(Icons.attachment),
                        title: Text(_attachments[index]),
                        trailing: const Icon(Icons.close),
                      ),
                    );
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildReviewStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader('مراجعة البيانات', 4),
          const SizedBox(height: 24),
          _buildReviewCard('معلومات العميل', [
            ('المعرف', _customerIdController.text),
            ('الاسم', _customerNameController.text),
            ('الهاتف', _customerPhoneController.text),
          ]),
          const SizedBox(height: 16),
          _buildReviewCard('معلومات المركبة', [
            ('الماركة', _vehicleMakeController.text),
            ('الموديل', _vehicleModelController.text),
            ('السنة', _vehicleYearController.text),
            ('لوحة المركبة', _vehiclePlateController.text),
            ('اللون', _vehicleColorController.text),
            ('عداد المسافة', '${_vehicleMileageController.text} كم'),
          ]),
          const SizedBox(height: 16),
          _buildReviewCard('التفاصيل', [
            ('شكوى العميل', _complaintController.text),
            ('نوع الفحص', _inspectionType),
            ('الملاحظات', _notesController.text),
          ]),
        ],
      ),
    );
  }

  Widget _buildStepHeader(String title, int stepNumber) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  '$stepNumber',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 4,
          color: const Color(0xFF10B981).withValues(alpha: 0.2),
          child: FractionallySizedBox(
            widthFactor: (_currentStep + 1) / 4,
            child: Container(
              color: const Color(0xFF10B981),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInspectionTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: _buildTypeOption('standard', 'معياري'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildTypeOption('comprehensive', 'شامل'),
        ),
      ],
    );
  }

  Widget _buildTypeOption(String value, String label) {
    final isSelected = _inspectionType == value;
    return GestureDetector(
      onTap: () => setState(() => _inspectionType = value),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? const Color(0xFF10B981) : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
          color: isSelected ? const Color(0xFF10B981).withValues(alpha: 0.1) : Colors.white,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isSelected ? const Color(0xFF10B981) : Colors.grey[600],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReviewCard(String title, List<(String, String)> items) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ...items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.$1,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                    Expanded(
                      child: Text(
                        item.$2,
                        textAlign: TextAlign.end,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hintText;
  final IconData? prefixIcon;
  final TextInputType keyboardType;
  final int maxLines;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hintText,
    this.prefixIcon,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          minLines: maxLines == 1 ? 1 : null,
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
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
    );
  }
}
