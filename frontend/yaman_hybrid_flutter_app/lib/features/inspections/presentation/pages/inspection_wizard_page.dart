import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yaman_hybrid_flutter_app/core/mock/mock_inspections_repository.dart';
import 'package:yaman_hybrid_flutter_app/core/providers/locale_provider.dart';
import '../widgets/service_engineer_assignment_widget.dart';

class InspectionWizardPage extends ConsumerStatefulWidget {
  const InspectionWizardPage({super.key});

  @override
  ConsumerState<InspectionWizardPage> createState() =>
      _InspectionWizardPageState();
}

class _InspectionWizardPageState extends ConsumerState<InspectionWizardPage> {
  final _repository = MockInspectionsRepository();
  int _currentStep = 0;

  late List<MockCustomer> _customers;
  late List<MockVehicle> _vehicleOptions;
  late List<MockEngineer> _engineers;
  late List<MockService> _services;

  int? _selectedCustomerId;
  int? _selectedVehicleId;
  String? _selectedBrand;
  String? _selectedModel;
  int? _selectedYear;
  String _inspectionType = 'standard';
  List<ServiceEngineerAssignment> _serviceAssignments = [];

  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _customerEmailController = TextEditingController();
  final _vehiclePlateController = TextEditingController();
  final _vehicleKmController = TextEditingController();
  final _inspectionNotesController = TextEditingController();

  static const List<String> _carBrands = [
    'Toyota',
    'Lexus',
    'Land Cruiser',
  ];

  static const Map<String, List<String>> _modelsByBrand = {
    'Toyota': ['Prius', 'Camry Hybrid', 'Corolla Hybrid', 'RAV4 Hybrid', 'Land Cruiser Hybrid', 'Highlander Hybrid'],
    'Lexus': ['Lexus Hybrid', 'UX Hybrid', 'NX Hybrid', 'RX Hybrid'],
    'Land Cruiser': ['Land Cruiser Hybrid', 'Land Cruiser Prado Hybrid'],
  };

  @override
  void initState() {
    super.initState();
    _customers = [];
    _vehicleOptions = [];
    _engineers = [];
    _services = [];
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final customers = await _repository.getCustomers();
      final engineers = await _repository.getEngineers();
      final services = await _repository.getServices();

      if (mounted) {
        setState(() {
          _customers = _deduplicateCustomers(customers);
          _engineers = engineers;
          _services = _deduplicateServices(services);
        });
      }
    } catch (e) {
      debugPrint('Error loading data: $e');
    }
  }

  Future<void> _loadCustomerVehicles() async {
    if (_selectedCustomerId == null) return;
    try {
      final vehicles = await _repository.getCustomerVehicles(_selectedCustomerId!);
      if (mounted) {
        setState(() {
          _vehicleOptions = vehicles;
          _selectedVehicleId = null;
        });
      }
    } catch (e) {
      debugPrint('Error loading vehicles: $e');
    }
  }

  List<MockCustomer> _deduplicateCustomers(List<MockCustomer> customers) {
    final seen = <int>{};
    return customers.where((c) => seen.add(c.id)).toList();
  }

  List<MockService> _deduplicateServices(List<MockService> services) {
    final seen = <int>{};
    return services.where((s) => seen.add(s.id)).toList();
  }

  List<int> _getYearsList() {
    final currentYear = DateTime.now().year;
    return List.generate(currentYear - 2013 + 1, (index) => currentYear - index)
        .toList();
  }

  void _nextStep() {
    if (_validateCurrentStep()) {
      setState(() {
        if (_currentStep < 4) _currentStep++;
      });
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        if (_selectedCustomerId == null) {
          _showError('الرجاء اختيار عميل');
          return false;
        }
        return true;
      case 1:
        if (_selectedVehicleId == null && _selectedBrand == null) {
          _showError('الرجاء اختيار أو إضافة سيارة');
          return false;
        }
        return true;
      case 2:
        return true;
      case 3:
        if (_serviceAssignments.isEmpty) {
          _showError('الرجاء اختيار خدمة واحدة على الأقل');
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _submitInspection() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم إرسال الفحص بنجاح'),
        backgroundColor: Colors.green,
      ),
    );
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) context.go('/inspections');
    });
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _customerEmailController.dispose();
    _vehiclePlateController.dispose();
    _vehicleKmController.dispose();
    _inspectionNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('معالج إنشاء فحص جديد'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/inspections'),
          ),
        ),
        body: Stepper(
          currentStep: _currentStep,
          onStepContinue: _nextStep,
          onStepCancel: _previousStep,
          steps: [
            _buildCustomerStep(),
            _buildVehicleStep(),
            _buildInspectionTypeStep(),
            _buildServicesStep(),
            _buildReviewStep(),
          ],
          controlsBuilder: (context, details) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  ElevatedButton(
                    onPressed: _currentStep == 4 ? _submitInspection : details.onStepContinue,
                    child: Text(_currentStep == 4 ? 'إرسال الفحص' : 'التالي'),
                  ),
                  const SizedBox(width: 12),
                  if (_currentStep > 0)
                    OutlinedButton(
                      onPressed: details.onStepCancel,
                      child: const Text('السابق'),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Step _buildCustomerStep() {
    return Step(
      title: const Text('بيانات العميل'),
      isActive: _currentStep >= 0,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('اختر عميل موجود أو أضف عميل جديد'),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            initialValue: _selectedCustomerId,
            items: _customers.map((c) {
              return DropdownMenuItem(
                value: c.id,
                child: Text(c.fullName),
              );
            }).toList(),
            onChanged: (id) {
              setState(() {
                _selectedCustomerId = id;
                _selectedVehicleId = null;
              });
              if (id != null) _loadCustomerVehicles();
            },
            decoration: InputDecoration(
              labelText: 'اسم العميل',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.person_add),
              label: const Text('إضافة عميل جديد'),
              onPressed: _showAddCustomerDialog,
            ),
          ),
          if (_selectedCustomerId != null) ...[
            const SizedBox(height: 24),
            const Text('بيانات العميل المختار:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildReadOnlyField(
              'الاسم',
              _customers
                  .firstWhere((c) => c.id == _selectedCustomerId!)
                  .fullName,
            ),
            _buildReadOnlyField(
              'الهاتف',
              _customers
                  .firstWhere((c) => c.id == _selectedCustomerId!)
                  .phone,
            ),
            _buildReadOnlyField(
              'البريد',
              _customers
                  .firstWhere((c) => c.id == _selectedCustomerId!)
                  .email,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value),
        ],
      ),
    );
  }

  Step _buildVehicleStep() {
    return Step(
      title: const Text('بيانات السيارة'),
      isActive: _currentStep >= 1,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_vehicleOptions.isNotEmpty) ...[
            const Text('اختر سيارة موجودة'),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _selectedVehicleId,
              items: _vehicleOptions.map((v) {
                return DropdownMenuItem(
                  value: v.id,
                  child: Text('${v.brand} ${v.model} - ${v.plateNumber}'),
                );
              }).toList(),
              onChanged: (id) {
                setState(() => _selectedVehicleId = id);
              },
              decoration: InputDecoration(
                labelText: 'السيارة المسجلة',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 24),
            const Text('أو أضف سيارة جديدة'),
            const SizedBox(height: 12),
          ],
          DropdownButtonFormField<String>(
            initialValue: _selectedBrand,
            items: _carBrands.map((b) {
              return DropdownMenuItem(value: b, child: Text(b));
            }).toList(),
            onChanged: (brand) {
              setState(() {
                _selectedBrand = brand;
                _selectedModel = null;
              });
            },
            decoration: InputDecoration(
              labelText: 'الماركة',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 12),
          if (_selectedBrand != null)
            DropdownButtonFormField<String>(
              initialValue: _selectedModel,
              items: (_modelsByBrand[_selectedBrand] ?? []).map((m) {
                return DropdownMenuItem(value: m, child: Text(m));
              }).toList(),
              onChanged: (model) {
                setState(() => _selectedModel = model);
              },
              decoration: InputDecoration(
                labelText: 'الموديل',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _selectedYear,
            items: _getYearsList().map((year) {
              return DropdownMenuItem(
                value: year,
                child: Text(year.toString()),
              );
            }).toList(),
            onChanged: (year) {
              setState(() => _selectedYear = year);
            },
            decoration: InputDecoration(
              labelText: 'سنة الصنع',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _vehiclePlateController,
            decoration: InputDecoration(
              labelText: 'رقم اللوحة',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _vehicleKmController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'عدد الكيلومترات',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  Step _buildInspectionTypeStep() {
    return Step(
      title: const Text('نوع الفحص'),
      isActive: _currentStep >= 2,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RadioMenuButton<String>(
            value: 'standard',
            groupValue: _inspectionType,
            onChanged: (v) => setState(() => _inspectionType = v ?? 'standard'),
            child: const Text('فحص عادي - ملف واحد'),
          ),
          RadioMenuButton<String>(
            value: 'custom',
            groupValue: _inspectionType,
            onChanged: (v) => setState(() => _inspectionType = v ?? 'custom'),
            child: const Text('فحص مخصص - ملفات متعددة'),
          ),
          const SizedBox(height: 24),
          const Text('ملاحظات:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _inspectionNotesController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'أدخل ملاحظات إضافية عن الفحص',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  Step _buildServicesStep() {
    return Step(
      title: const Text('الخدمات والمهندسون'),
      isActive: _currentStep >= 3,
      content: ServiceEngineerAssignmentWidget(
        availableServices: _services,
        availableEngineers: _engineers,
        assignments: _serviceAssignments,
        onAssignmentsChanged: (assignments) {
          setState(() {
            _serviceAssignments = assignments;
          });
        },
      ),
    );
  }

  Step _buildReviewStep() {
    final selectedCustomer = _selectedCustomerId != null
        ? _customers.firstWhere((c) => c.id == _selectedCustomerId!)
        : null;

    final selectedVehicle = _selectedVehicleId != null
        ? _vehicleOptions.firstWhere((v) => v.id == _selectedVehicleId!)
        : null;

    final vehicleDisplay = selectedVehicle != null
        ? '${selectedVehicle.brand} ${selectedVehicle.model}'
        : '${_selectedBrand ?? ''} ${_selectedModel ?? ''}'.trim();

    return Step(
      title: const Text('مراجعة والإرسال'),
      isActive: _currentStep >= 4,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('ملخص الفحص', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          _buildReviewCard('بيانات العميل', [
            ('الاسم', selectedCustomer?.fullName ?? ''),
            ('الهاتف', selectedCustomer?.phone ?? ''),
            ('البريد', selectedCustomer?.email ?? ''),
          ]),
          const SizedBox(height: 16),
          _buildReviewCard('بيانات السيارة', [
            ('الماركة والموديل', vehicleDisplay),
            ('السنة', _selectedYear?.toString() ?? ''),
            ('رقم اللوحة', _vehiclePlateController.text),
            ('الكيلومترات', _vehicleKmController.text),
          ]),
          const SizedBox(height: 16),
          _buildReviewCard('نوع الفحص', [
            ('النوع', _inspectionType == 'standard' ? 'فحص عادي' : 'فحص مخصص'),
            ('الملاحظات', _inspectionNotesController.text.isEmpty ? 'لا توجد' : _inspectionNotesController.text),
          ]),
          const SizedBox(height: 16),
          _buildReviewCard('الخدمات المختارة', [
            ('عدد الخدمات', _serviceAssignments.length.toString()),
          ]),
          const SizedBox(height: 24),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text('جاهز للإرسال',
                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(String title, List<(String, String)> items) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 12),
            ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(item.$1, style: const TextStyle(color: Colors.grey)),
                  Expanded(
                    child: Text(item.$2,
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddCustomerDialog() async {
    final fullNameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة عميل جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: fullNameController,
                decoration: InputDecoration(
                  labelText: 'الاسم الكامل',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'رقم الهاتف',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (fullNameController.text.isEmpty ||
                  phoneController.text.isEmpty ||
                  emailController.text.isEmpty) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('الرجاء ملء جميع الحقول'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              try {
                await _repository.addCustomer(
                  fullName: fullNameController.text,
                  phone: phoneController.text,
                  email: emailController.text,
                );

                if (mounted && context.mounted) {
                  Navigator.pop(context);
                  await _loadInitialData();
                  if (mounted && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تمت إضافة العميل بنجاح'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                }
              } catch (e) {
                if (mounted && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('خطأ: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    fullNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
  }
}
