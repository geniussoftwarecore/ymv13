import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/models/service_model.dart';

class ServiceAddEditModal extends StatefulWidget {
  final Service? existingService;
  final String problemId;
  final List<Map<String, dynamic>> availableEngineers;
  final List<ServiceCategory> categories;
  final Function(ServiceFormData) onSave;

  const ServiceAddEditModal({
    super.key,
    this.existingService,
    required this.problemId,
    required this.availableEngineers,
    required this.categories,
    required this.onSave,
  });

  @override
  State<ServiceAddEditModal> createState() => _ServiceAddEditModalState();
}

class ServiceFormData {
  final String name;
  final String description;
  final int estimatedTimeMinutes;
  final double estimatedPrice;
  final ServicePriority priority;
  final int assignedEngineerId;
  final int? serviceCategoryId;
  final String notes;
  final List<String> attachmentUrls;

  ServiceFormData({
    required this.name,
    required this.description,
    required this.estimatedTimeMinutes,
    required this.estimatedPrice,
    required this.priority,
    required this.assignedEngineerId,
    this.serviceCategoryId,
    required this.notes,
    required this.attachmentUrls,
  });
}

class _ServiceAddEditModalState extends State<ServiceAddEditModal> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _timeController;
  late TextEditingController _priceController;
  late TextEditingController _notesController;

  late ServicePriority _selectedPriority;
  int? _selectedEngineerId;
  int? _selectedCategoryId;
  List<String> _attachmentUrls = [];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existingService?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.existingService?.description ?? '');
    _timeController = TextEditingController(
        text: widget.existingService?.estimatedTimeMinutes.toString() ?? '');
    _priceController =
        TextEditingController(text: widget.existingService?.estimatedPrice.toString() ?? '');
    _notesController = TextEditingController(text: widget.existingService?.notes ?? '');

    _selectedPriority = widget.existingService?.priority ?? ServicePriority.medium;
    _selectedEngineerId = widget.existingService?.assignedEngineerId;
    _selectedCategoryId = widget.existingService?.serviceCategoryId;
    _attachmentUrls = List.from(widget.existingService?.attachmentUrls ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _timeController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    if (_nameController.text.isEmpty) {
      _showErrorSnackBar('يرجى إدخال اسم الخدمة');
      return false;
    }
    if (_descriptionController.text.isEmpty) {
      _showErrorSnackBar('يرجى إدخال وصف الخدمة');
      return false;
    }
    if (_timeController.text.isEmpty) {
      _showErrorSnackBar('يرجى إدخال الوقت المتوقع');
      return false;
    }
    if (_priceController.text.isEmpty) {
      _showErrorSnackBar('يرجى إدخال السعر');
      return false;
    }
    if (_selectedEngineerId == null) {
      _showErrorSnackBar('يرجى اختيار المهندس');
      return false;
    }
    return true;
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    try {
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _attachmentUrls.add(pickedFile.path);
        });
        _showSuccessSnackBar('تم إضافة الصورة بنجاح');
      }
    } catch (e) {
      _showErrorSnackBar('خطأ في تحميل الصورة: $e');
    }
  }

  void _removeAttachment(String url) {
    setState(() {
      _attachmentUrls.remove(url);
    });
  }

  void _handleSave() {
    if (!_validateForm()) return;

    final formData = ServiceFormData(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      estimatedTimeMinutes: int.parse(_timeController.text),
      estimatedPrice: double.parse(_priceController.text),
      priority: _selectedPriority,
      assignedEngineerId: _selectedEngineerId!,
      serviceCategoryId: _selectedCategoryId,
      notes: _notesController.text.trim(),
      attachmentUrls: _attachmentUrls,
    );

    widget.onSave(formData);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingService != null;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'تعديل الخدمة' : 'إضافة خدمة جديدة',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'اسم الخدمة *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'وصف الخدمة *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _timeController,
                      decoration: InputDecoration(
                        labelText: 'الوقت المتوقع (دقيقة) *',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _priceController,
                      decoration: InputDecoration(
                        labelText: 'السعر المتوقع *',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ServicePriority>(
                initialValue: _selectedPriority,
                decoration: InputDecoration(
                  labelText: 'الأولوية',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: ServicePriority.values.map((priority) {
                  return DropdownMenuItem(
                    value: priority,
                    child: Text(priority.displayName),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedPriority = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _selectedEngineerId,
                decoration: InputDecoration(
                  labelText: 'المهندس المسؤول *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: widget.availableEngineers.map((engineer) {
                  final id = engineer['id'] as int?;
                  final name = engineer['name'] as String?;
                  return DropdownMenuItem(
                    value: id,
                    child: Text(name ?? 'غير محدد'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedEngineerId = value);
                },
              ),
              const SizedBox(height: 12),
              if (widget.categories.isNotEmpty)
                DropdownButtonFormField<int>(
                  initialValue: _selectedCategoryId,
                  decoration: InputDecoration(
                    labelText: 'فئة الخدمة',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('بدون فئة'),
                    ),
                    ...widget.categories.map((category) {
                      return DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedCategoryId = value);
                  },
                ),
              if (widget.categories.isNotEmpty) const SizedBox(height: 12),
              TextField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: 'ملاحظات',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'المرفقات',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          ElevatedButton.icon(
                            onPressed: _pickImage,
                            icon: const Icon(Icons.add_photo_alternate),
                            label: const Text('إضافة صورة'),
                          ),
                        ],
                      ),
                    ),
                    if (_attachmentUrls.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _attachmentUrls
                              .map(
                                (url) => Chip(
                                  label: Text(
                                    url.split('/').last,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  deleteIcon: const Icon(Icons.close),
                                  onDeleted: () => _removeAttachment(url),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    if (_attachmentUrls.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'لا توجد مرفقات',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('إلغاء'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _handleSave,
                      child: Text(isEditing ? 'تحديث' : 'إضافة'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
