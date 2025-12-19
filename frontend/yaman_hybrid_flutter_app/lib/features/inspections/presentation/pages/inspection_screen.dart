import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../data/models/inspection_models_extended.dart';
import '../../data/services/inspection_draft_service.dart';
import '../../data/utilities/image_compression.dart';
import '../providers/inspection_controller.dart';
import '../widgets/problem_card.dart';
import '../widgets/service_item_card.dart';

class InspectionScreen extends ConsumerStatefulWidget {
  const InspectionScreen({super.key});

  @override
  ConsumerState<InspectionScreen> createState() => _InspectionScreenState();
}

class _InspectionScreenState extends ConsumerState<InspectionScreen> {
  late PageController _pageController;
  int _currentStep = 0;
  late InspectionDraftService _draftService;
  late InspectionDraft _draft;
  bool _isLoading = false;

  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _customerSecondaryPhoneController = TextEditingController();
  final _customerEmailController = TextEditingController();
  final _customerNotesController = TextEditingController();

  final _vehiclePlateController = TextEditingController();
  final _vehicleVinController = TextEditingController();
  final _vehicleMakeController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _vehicleYearController = TextEditingController();
  final _vehicleColorController = TextEditingController();
  final _vehicleMileageController = TextEditingController();

  final _problemTitleController = TextEditingController();
  final _problemDescriptionController = TextEditingController();
  final _problemNotesController = TextEditingController();
  List<Attachment> _problemAttachments = [];

  final _serviceNameController = TextEditingController();
  final _serviceDescriptionController = TextEditingController();
  final _serviceTimeController = TextEditingController();
  final _servicePriceController = TextEditingController();
  final _serviceNotesController = TextEditingController();
  int? _selectedEngineerId;

  String? _editingProblemId;
  String? _editingServiceId;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _draftService = InspectionDraftService(prefs);

      final lastDraft = await _draftService.getLastDraft();
      setState(() {
        _draft = lastDraft ??
            InspectionDraft(
              draftId: const Uuid().v4(),
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            );
      });

      _loadDraftToControllers();
      ref.read(inspectionControllerProvider.notifier).loadEngineers();
      ref.read(inspectionControllerProvider.notifier).loadServices();
    } catch (e) {
      _showErrorSnackbar('خطأ في تحميل البيانات: $e');
    }
  }

  void _loadDraftToControllers() {
    _customerNameController.text = _draft.customerName ?? '';
    _customerPhoneController.text = _draft.customerPhone ?? '';
    _customerSecondaryPhoneController.text =
        _draft.customerSecondaryPhone ?? '';
    _customerEmailController.text = _draft.customerEmail ?? '';
    _customerNotesController.text = _draft.customerNotes ?? '';

    _vehiclePlateController.text = _draft.vehiclePlate ?? '';
    _vehicleVinController.text = _draft.vehicleVin ?? '';
    _vehicleMakeController.text = _draft.vehicleMake ?? '';
    _vehicleModelController.text = _draft.vehicleModel ?? '';
    _vehicleYearController.text = _draft.vehicleYear?.toString() ?? '';
    _vehicleColorController.text = _draft.vehicleColor ?? '';
    _vehicleMileageController.text = _draft.vehicleMileage?.toString() ?? '';
  }

  Future<void> _saveDraft() async {
    try {
      final updatedDraft = _draft.copyWith(
        customerName: _customerNameController.text,
        customerPhone: _customerPhoneController.text,
        customerSecondaryPhone: _customerSecondaryPhoneController.text,
        customerEmail: _customerEmailController.text,
        customerNotes: _customerNotesController.text,
        vehiclePlate: _vehiclePlateController.text,
        vehicleVin: _vehicleVinController.text,
        vehicleMake: _vehicleMakeController.text,
        vehicleModel: _vehicleModelController.text,
        vehicleYear: int.tryParse(_vehicleYearController.text),
        vehicleColor: _vehicleColorController.text,
        vehicleMileage: int.tryParse(_vehicleMileageController.text),
        updatedAt: DateTime.now(),
      );
      await _draftService.saveDraft(updatedDraft);
      setState(() => _draft = updatedDraft);
    } catch (e) {
      _showErrorSnackbar('خطأ في حفظ المسودة: $e');
    }
  }

  Future<void> _addProblem() async {
    if (_problemTitleController.text.isEmpty ||
        _problemDescriptionController.text.isEmpty) {
      _showErrorSnackbar('يرجى ملء عنوان وصف المشكلة');
      return;
    }

    try {
      final problem = InspectionProblem(
        id: const Uuid().v4(),
        title: _problemTitleController.text,
        description: _problemDescriptionController.text,
        notes: _problemNotesController.text,
        attachments: _problemAttachments,
        createdAt: DateTime.now(),
      );

      if (_editingProblemId != null) {
        await _draftService.updateProblem(_draft.draftId, problem.copyWith(
          id: _editingProblemId,
        ));
      } else {
        await _draftService.addProblem(_draft.draftId, problem);
      }

      final updatedDraft = await _draftService.getDraft(_draft.draftId);
      if (updatedDraft != null) {
        setState(() {
          _draft = updatedDraft;
          _problemTitleController.clear();
          _problemDescriptionController.clear();
          _problemNotesController.clear();
          _problemAttachments = [];
          _editingProblemId = null;
        });
        _showSuccessSnackbar('تم إضافة المشكلة بنجاح');
      }
    } catch (e) {
      _showErrorSnackbar('خطأ في إضافة المشكلة: $e');
    }
  }

  Future<void> _removeProblem(String problemId) async {
    try {
      await _draftService.removeProblem(_draft.draftId, problemId);
      final updatedDraft = await _draftService.getDraft(_draft.draftId);
      if (updatedDraft != null) {
        setState(() => _draft = updatedDraft);
        _showSuccessSnackbar('تم حذف المشكلة');
      }
    } catch (e) {
      _showErrorSnackbar('خطأ في حذف المشكلة: $e');
    }
  }

  Future<void> _editProblem(InspectionProblem problem) async {
    setState(() {
      _editingProblemId = problem.id;
      _problemTitleController.text = problem.title;
      _problemDescriptionController.text = problem.description;
      _problemNotesController.text = problem.notes;
      _problemAttachments = problem.attachments;
    });
  }

  Future<void> _addAttachment(bool isImage) async {
    try {
      final picker = ImagePicker();
      final file = isImage
          ? await picker.pickImage(source: ImageSource.gallery)
          : await picker.pickVideo(source: ImageSource.gallery);

      if (file != null) {
        final compressedFile =
            await ImageCompressionUtil.getCompressedImage(File(file.path));
        final fileSize = await compressedFile.length();
        final fileName = ImageCompressionUtil.getFileNameFromPath(file.path);
        final fileType = ImageCompressionUtil.getFileExtension(file.path);

        final attachment = Attachment(
          id: const Uuid().v4(),
          filePath: compressedFile.path,
          fileName: fileName,
          fileType: fileType,
          fileSizeBytes: fileSize,
          isCompressed: true,
          uploadedAt: DateTime.now(),
        );

        setState(() => _problemAttachments.add(attachment));
      }
    } catch (e) {
      _showErrorSnackbar('خطأ في تحميل الملف: $e');
    }
  }

  Future<void> _addService() async {
    if (_serviceNameController.text.isEmpty ||
        _selectedEngineerId == null ||
        _servicePriceController.text.isEmpty ||
        _serviceTimeController.text.isEmpty) {
      _showErrorSnackbar('يرجى ملء جميع الحقول المطلوبة');
      return;
    }

    try {
      final service = ProposedService(
        id: const Uuid().v4(),
        serviceName: _serviceNameController.text,
        description: _serviceDescriptionController.text,
        estimatedTimeMinutes: int.parse(_serviceTimeController.text),
        estimatedPrice: double.parse(_servicePriceController.text),
        assignedEngineerId: _selectedEngineerId,
        assignedEngineerName: _getEngineerName(_selectedEngineerId),
        notes: _serviceNotesController.text,
        createdAt: DateTime.now(),
      );

      if (_editingServiceId != null) {
        await _draftService.updateService(_draft.draftId, service.copyWith(
          id: _editingServiceId,
        ));
      } else {
        await _draftService.addService(_draft.draftId, service);
      }

      final updatedDraft = await _draftService.getDraft(_draft.draftId);
      if (updatedDraft != null) {
        setState(() {
          _draft = updatedDraft;
          _serviceNameController.clear();
          _serviceDescriptionController.clear();
          _serviceTimeController.clear();
          _servicePriceController.clear();
          _serviceNotesController.clear();
          _selectedEngineerId = null;
          _editingServiceId = null;
        });
        _showSuccessSnackbar('تم إضافة الخدمة بنجاح');
      }
    } catch (e) {
      _showErrorSnackbar('خطأ في إضافة الخدمة: $e');
    }
  }

  Future<void> _removeService(String serviceId) async {
    try {
      await _draftService.removeService(_draft.draftId, serviceId);
      final updatedDraft = await _draftService.getDraft(_draft.draftId);
      if (updatedDraft != null) {
        setState(() => _draft = updatedDraft);
        _showSuccessSnackbar('تم حذف الخدمة');
      }
    } catch (e) {
      _showErrorSnackbar('خطأ في حذف الخدمة: $e');
    }
  }

  Future<void> _editService(ProposedService service) async {
    setState(() {
      _editingServiceId = service.id;
      _serviceNameController.text = service.serviceName;
      _serviceDescriptionController.text = service.description;
      _serviceTimeController.text = service.estimatedTimeMinutes.toString();
      _servicePriceController.text = service.estimatedPrice.toString();
      _serviceNotesController.text = service.notes;
      _selectedEngineerId = service.assignedEngineerId;
    });
  }

  String? _getEngineerName(int? engineerId) {
    if (engineerId == null) return null;
    final state = ref.read(inspectionControllerProvider);
    final engineer = state.availableEngineers
        .firstWhere((e) => e['id'] == engineerId, orElse: () => {});
    return engineer['name'] as String?;
  }

  Future<void> _submitInspection() async {
    if (!_draft.isReadyForSubmission) {
      _showErrorSnackbar('يرجى ملء جميع البيانات المطلوبة');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _saveDraft();

      final controller = ref.read(inspectionControllerProvider.notifier);
      await controller.createInspection(
        customerId: _draft.customerId ?? 0,
        vehicleMake: _draft.vehicleMake ?? '',
        vehicleModel: _draft.vehicleModel ?? '',
        vehicleYear: _draft.vehicleYear ?? 0,
        vehicleLicensePlate: _draft.vehiclePlate ?? '',
        vehicleMileage: _draft.vehicleMileage ?? 0,
        vehicleColor: _draft.vehicleColor ?? '',
        inspectionType: 'standard',
        customerComplaint: _draft.problems
                .map((p) => '${p.title}: ${p.description}')
                .join('; '),
        notes: _draft.customerNotes ?? '',
      );

      await _draftService.markDraftAsSubmitted(_draft.draftId);

      if (mounted) {
        _showSuccessSnackbar('تم إرسال الفحص للمبيعات بنجاح');
        context.go('/dashboard/engineer');
      }
    } catch (e) {
      _showErrorSnackbar('خطأ في إرسال الفحص: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _customerSecondaryPhoneController.dispose();
    _customerEmailController.dispose();
    _customerNotesController.dispose();
    _vehiclePlateController.dispose();
    _vehicleVinController.dispose();
    _vehicleMakeController.dispose();
    _vehicleModelController.dispose();
    _vehicleYearController.dispose();
    _vehicleColorController.dispose();
    _vehicleMileageController.dispose();
    _problemTitleController.dispose();
    _problemDescriptionController.dispose();
    _problemNotesController.dispose();
    _serviceNameController.dispose();
    _serviceDescriptionController.dispose();
    _serviceTimeController.dispose();
    _servicePriceController.dispose();
    _serviceNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final state = ref.watch(inspectionControllerProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('فحص أولي جديد'),
          elevation: 2,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: _draft.draftId.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentStep = index);
                },
                children: [
                  _buildStep1CustomerInfo(),
                  _buildStep2VehicleInfo(),
                  _buildStep3Problems(),
                  _buildStep4Services(),
                  _buildStep5Review(),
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
                  onPressed: _isLoading || state.isLoading
                      ? null
                      : () {
                          if (_currentStep < 4) {
                            if (_validateCurrentStep()) {
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            }
                          } else {
                            _submitInspection();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                  ),
                  child: _isLoading || state.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          _currentStep == 4 ? 'إرسال للمبيعات' : 'التالي',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        if (_customerNameController.text.isEmpty ||
            _customerPhoneController.text.isEmpty) {
          _showErrorSnackbar('يرجى ملء بيانات العميل المطلوبة');
          return false;
        }
        return true;
      case 1:
        if (_vehiclePlateController.text.isEmpty ||
            _vehicleMakeController.text.isEmpty ||
            _vehicleModelController.text.isEmpty ||
            _vehicleYearController.text.isEmpty) {
          _showErrorSnackbar('يرجى ملء بيانات المركبة المطلوبة');
          return false;
        }
        return true;
      case 2:
        if (_draft.problems.isEmpty) {
          _showErrorSnackbar('يرجى إضافة مشكلة واحدة على الأقل');
          return false;
        }
        return true;
      case 3:
        if (_draft.services.isEmpty) {
          _showErrorSnackbar('يرجى إضافة خدمة واحدة على الأقل');
          return false;
        }
        if (!_draft.allServicesHaveEngineers) {
          _showErrorSnackbar('يرجى تعيين مهندس لكل خدمة');
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  Widget _buildStep1CustomerInfo() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader('معلومات العميل', 1),
          const SizedBox(height: 24),
          _buildTextField(
            controller: _customerNameController,
            label: 'اسم العميل *',
            hint: 'أدخل اسم العميل',
            icon: Icons.person,
            onChanged: (_) => _saveDraft(),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _customerPhoneController,
            label: 'رقم الهاتف الأساسي *',
            hint: 'أدخل رقم الهاتف',
            icon: Icons.phone,
            keyboardType: TextInputType.phone,
            onChanged: (_) => _saveDraft(),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _customerSecondaryPhoneController,
            label: 'رقم الهاتف الثانوي',
            hint: 'أدخل رقم هاتف بديل',
            icon: Icons.phone_in_talk,
            keyboardType: TextInputType.phone,
            onChanged: (_) => _saveDraft(),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _customerEmailController,
            label: 'البريد الإلكتروني',
            hint: 'أدخل البريد الإلكتروني',
            icon: Icons.email,
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) => _saveDraft(),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _customerNotesController,
            label: 'ملاحظات',
            hint: 'أضف أي ملاحظات إضافية',
            icon: Icons.note,
            maxLines: 3,
            onChanged: (_) => _saveDraft(),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2VehicleInfo() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader('معلومات المركبة', 2),
          const SizedBox(height: 24),
          _buildTextField(
            controller: _vehiclePlateController,
            label: 'لوحة المركبة *',
            hint: 'أدخل رقم اللوحة',
            icon: Icons.badge,
            onChanged: (_) => _saveDraft(),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _vehicleVinController,
            label: 'رقم الهيكل (VIN)',
            hint: 'أدخل رقم الهيكل',
            icon: Icons.pin,
            onChanged: (_) => _saveDraft(),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _vehicleMakeController,
            label: 'الماركة *',
            hint: 'مثال: تويوتا',
            icon: Icons.directions_car,
            onChanged: (_) => _saveDraft(),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _vehicleModelController,
            label: 'الموديل *',
            hint: 'مثال: كاميري',
            icon: Icons.directions_car,
            onChanged: (_) => _saveDraft(),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _vehicleYearController,
            label: 'السنة *',
            hint: '2024',
            icon: Icons.calendar_today,
            keyboardType: TextInputType.number,
            onChanged: (_) => _saveDraft(),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _vehicleColorController,
            label: 'اللون',
            hint: 'مثال: أبيض',
            icon: Icons.color_lens,
            onChanged: (_) => _saveDraft(),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _vehicleMileageController,
            label: 'عداد المسافة (كم)',
            hint: 'أدخل عداد المسافة',
            icon: Icons.speed,
            keyboardType: TextInputType.number,
            onChanged: (_) => _saveDraft(),
          ),
        ],
      ),
    );
  }

  Widget _buildStep3Problems() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader('المشاكل والملاحظات', 3),
          const SizedBox(height: 24),
          _buildTextField(
            controller: _problemTitleController,
            label: 'عنوان المشكلة',
            hint: 'مثال: صوت غريب من المحرك',
            icon: Icons.warning,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _problemDescriptionController,
            label: 'وصف المشكلة',
            hint: 'وصف تفصيلي للمشكلة',
            icon: Icons.description,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _problemNotesController,
            label: 'ملاحظات إضافية',
            hint: 'ملاحظات المهندس',
            icon: Icons.note,
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          Text(
            'المرفقات',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _addAttachment(true),
                  icon: const Icon(Icons.image),
                  label: const Text('صورة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _addAttachment(false),
                  icon: const Icon(Icons.videocam),
                  label: const Text('فيديو'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                ),
              ),
            ],
          ),
          if (_problemAttachments.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _problemAttachments.asMap().entries.map((e) {
                final attachment = e.value;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFF10B981)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        attachment.isImage ? Icons.image : Icons.videocam,
                        size: 14,
                        color: const Color(0xFF10B981),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        attachment.fileName,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: const Color(0xFF10B981),
                            ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () {
                          setState(() =>
                              _problemAttachments.removeAt(e.key));
                        },
                        child: const Icon(
                          Icons.close,
                          size: 14,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _problemTitleController.text.isEmpty ||
                    _problemDescriptionController.text.isEmpty
                ? null
                : _addProblem,
            icon: const Icon(Icons.add),
            label: Text(_editingProblemId != null
                ? 'تحديث المشكلة'
                : 'إضافة المشكلة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
            ),
          ),
          const SizedBox(height: 24),
          if (_draft.problems.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'المشاكل المضافة (${_draft.problems.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                ..._draft.problems.map((problem) => ProblemCard(
                      problem: problem,
                      onEdit: () => _editProblem(problem),
                      onDelete: () => _removeProblem(problem.id),
                    )),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStep4Services() {
    final state = ref.watch(inspectionControllerProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader('الخدمات المقترحة', 4),
          const SizedBox(height: 24),
          _buildTextField(
            controller: _serviceNameController,
            label: 'اسم الخدمة',
            hint: 'مثال: إصلاح المحرك',
            icon: Icons.handyman,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _serviceDescriptionController,
            label: 'وصف الخدمة',
            hint: 'وصف تفصيلي للخدمة',
            icon: Icons.description,
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _serviceTimeController,
            label: 'الوقت المتوقع (دقيقة)',
            hint: '120',
            icon: Icons.timer,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _servicePriceController,
            label: 'السعر المقترح (ر.س)',
            hint: '500',
            icon: Icons.attach_money,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _serviceNotesController,
            label: 'ملاحظات',
            hint: 'ملاحظات إضافية',
            icon: Icons.note,
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          Text(
            'تعيين المهندس *',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          if (state.availableEngineers.isEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber[50],
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.amber),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.amber[700]),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'جاري تحميل المهندسين...',
                    ),
                  ),
                ],
              ),
            )
          else
            DropdownButtonFormField<int>(
              initialValue: _selectedEngineerId,
              decoration: InputDecoration(
                hintText: 'اختر المهندس المسؤول',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: state.availableEngineers.map((engineer) {
                return DropdownMenuItem(
                  value: engineer['id'] as int,
                  child: Text(engineer['name'] as String? ?? 'Unknown'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedEngineerId = value);
              },
            ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _serviceNameController.text.isEmpty ||
                    _selectedEngineerId == null ||
                    _servicePriceController.text.isEmpty
                ? null
                : _addService,
            icon: const Icon(Icons.add),
            label: Text(_editingServiceId != null
                ? 'تحديث الخدمة'
                : 'إضافة الخدمة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
            ),
          ),
          const SizedBox(height: 24),
          if (_draft.services.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الخدمات المضافة (${_draft.services.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                ..._draft.services.map((service) => ServiceItemCard(
                      service: service,
                      availableEngineers: state.availableEngineers,
                      onEngineerChanged: (engineerId) {
                        if (engineerId != null) {
                          final updated = service.copyWith(
                            assignedEngineerId: engineerId,
                            assignedEngineerName: _getEngineerName(engineerId),
                          );
                          _draftService.updateService(
                            _draft.draftId,
                            updated,
                          );
                        }
                      },
                      onEdit: () => _editService(service),
                      onDelete: () => _removeService(service.id),
                    )),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStep5Review() {
    final totalPrice = _draft.services
        .fold<double>(0, (sum, service) => sum + service.estimatedPrice);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader('مراجعة البيانات', 5),
          const SizedBox(height: 24),
          _buildReviewSection(
            title: 'معلومات العميل',
            items: [
              ('الاسم', _draft.customerName ?? '-'),
              ('الهاتف الأساسي', _draft.customerPhone ?? '-'),
              ('الهاتف الثانوي', _draft.customerSecondaryPhone ?? '-'),
              ('البريد الإلكتروني', _draft.customerEmail ?? '-'),
            ],
          ),
          const SizedBox(height: 16),
          _buildReviewSection(
            title: 'معلومات المركبة',
            items: [
              ('اللوحة', _draft.vehiclePlate ?? '-'),
              ('الماركة / الموديل',
                  '${_draft.vehicleMake} ${_draft.vehicleModel}'),
              ('السنة', _draft.vehicleYear?.toString() ?? '-'),
              ('اللون', _draft.vehicleColor ?? '-'),
              ('عداد المسافة',
                  '${_draft.vehicleMileage ?? 0} كم'),
            ],
          ),
          const SizedBox(height: 16),
          if (_draft.problems.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('المشاكل المكتشفة'),
                const SizedBox(height: 12),
                ..._draft.problems.map((p) => ListTile(
                      title: Text(p.title),
                      subtitle: Text(p.description),
                      leading: const Icon(Icons.warning_amber, color: Colors.orange),
                    )),
              ],
            ),
          const SizedBox(height: 16),
          if (_draft.services.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('الخدمات المقترحة'),
                const SizedBox(height: 12),
                ..._draft.services.map((s) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  s.serviceName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                              Text(
                                '${s.estimatedPrice.toStringAsFixed(2)} ر.س',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color: const Color(0xFF10B981),
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'المهندس: ${s.assignedEngineerName ?? '-'}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'الوقت المتوقع: ${s.estimatedTimeMinutes} دقيقة',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'إجمالي السعر',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        '${totalPrice.toStringAsFixed(2)} ر.س',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF10B981),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue),
            ),
            child: Row(
              children: [
                Icon(Icons.info, color: Colors.blue[700]),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'سيتم إرسال الفحص لفريق المبيعات للمراجعة والموافقة',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.blue[900],
                        ),
                  ),
                ),
              ],
            ),
          ),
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
            widthFactor: (_currentStep + 1) / 5,
            child: Container(
              color: const Color(0xFF10B981),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    ValueChanged<String>? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
    );
  }

  Widget _buildReviewSection({
    required String title,
    required List<(String, String)> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(title),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: items.asMap().entries.map((e) {
              final isLast = e.key == items.length - 1;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          e.value.$1,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          e.value.$2,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    Divider(
                      height: 1,
                      color: Colors.grey[300],
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }
}
