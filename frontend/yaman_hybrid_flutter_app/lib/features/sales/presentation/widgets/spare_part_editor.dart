import 'package:flutter/material.dart';
import '../../data/models/sales_review_model.dart';

class SparePartEditorData {
  final String name;
  final String? description;
  final double price;
  final int quantity;

  SparePartEditorData({
    required this.name,
    this.description,
    required this.price,
    required this.quantity,
  });
}

class SparePartEditor extends StatefulWidget {
  final SparePart? existingSparePart;
  final Function(SparePartEditorData) onSave;

  const SparePartEditor({
    super.key,
    this.existingSparePart,
    required this.onSave,
  });

  @override
  State<SparePartEditor> createState() => _SparePartEditorState();
}

class _SparePartEditorState extends State<SparePartEditor> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _quantityController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingSparePart?.name ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.existingSparePart?.description ?? '',
    );
    _priceController = TextEditingController(
      text: widget.existingSparePart?.price.toString() ?? '',
    );
    _quantityController = TextEditingController(
      text: widget.existingSparePart?.quantity.toString() ?? '1',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    if (_nameController.text.isEmpty) {
      _showErrorSnackBar('يرجى إدخال اسم القطعة');
      return false;
    }
    if (_priceController.text.isEmpty) {
      _showErrorSnackBar('يرجى إدخال السعر');
      return false;
    }
    if (_quantityController.text.isEmpty) {
      _showErrorSnackBar('يرجى إدخال الكمية');
      return false;
    }

    final price = double.tryParse(_priceController.text);
    final quantity = int.tryParse(_quantityController.text);

    if (price == null || price <= 0) {
      _showErrorSnackBar('السعر يجب أن يكون رقماً موجباً');
      return false;
    }

    if (quantity == null || quantity <= 0) {
      _showErrorSnackBar('الكمية يجب أن تكون رقماً موجباً');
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

  void _handleSave() {
    if (!_validateForm()) return;

    final formData = SparePartEditorData(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      price: double.parse(_priceController.text),
      quantity: int.parse(_quantityController.text),
    );

    widget.onSave(formData);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingSparePart != null;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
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
                    isEditing ? 'تعديل قطعة الغيار' : 'إضافة قطعة غيار جديدة',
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
                  labelText: 'اسم القطعة *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'الوصف (اختياري)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _priceController,
                      decoration: InputDecoration(
                        labelText: 'السعر (ريال) *',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.attach_money),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _quantityController,
                      decoration: InputDecoration(
                        labelText: 'الكمية *',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.numbers),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _priceController,
                  builder: (context, priceValue, _) {
                    return ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _quantityController,
                      builder: (context, quantityValue, _) {
                        final price =
                            double.tryParse(priceValue.text) ?? 0.0;
                        final quantity = int.tryParse(quantityValue.text) ?? 1;
                        final total = price * quantity;

                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'السعر الواحد',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall,
                                ),
                                Text(
                                  '${price.toStringAsFixed(2)} ريال',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue,
                                      ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'الكمية',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall,
                                ),
                                Text(
                                  quantity.toString(),
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue,
                                      ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'الإجمالي',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall,
                                ),
                                Text(
                                  '${total.toStringAsFixed(2)} ريال',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    );
                  },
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
