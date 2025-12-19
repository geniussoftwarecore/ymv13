import 'package:flutter/material.dart';
import '../../data/models/sales_review_model.dart';

class ServicePricingWidget extends StatefulWidget {
  final QuotationService service;
  final Function(double) onPriceChanged;
  final Function() onAddSparePart;
  final Function(String) onDeleteSparePart;
  final Function(SparePart) onEditSparePart;

  const ServicePricingWidget({
    super.key,
    required this.service,
    required this.onPriceChanged,
    required this.onAddSparePart,
    required this.onDeleteSparePart,
    required this.onEditSparePart,
  });

  @override
  State<ServicePricingWidget> createState() => _ServicePricingWidgetState();
}

class _ServicePricingWidgetState extends State<ServicePricingWidget> {
  late TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController(
      text: widget.service.finalPrice?.toString() ?? '',
    );
  }

  @override
  void didUpdateWidget(ServicePricingWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service.id != widget.service.id) {
      _priceController.text = widget.service.finalPrice?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  void _handlePriceChange(String value) {
    if (value.isEmpty) return;
    final price = double.tryParse(value);
    if (price != null) {
      widget.onPriceChanged(price);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalSpareParts = widget.service.getTotalSpareParts();
    final servicePrice = widget.service.finalPrice ?? 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.service.serviceName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.service.description,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(
                  widget.service.finalPrice != null
                      ? Icons.check_circle
                      : Icons.pending,
                  color: widget.service.finalPrice != null
                      ? Colors.green
                      : Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.engineering, size: 16),
                  label: Text(widget.service.assignedEngineer),
                  backgroundColor: Colors.purple.withValues(alpha: 0.2),
                ),
                Chip(
                  avatar: const Icon(Icons.schedule, size: 16),
                  label: Text('${widget.service.estimatedTimeMinutes} دقيقة'),
                  backgroundColor: Colors.blue.withValues(alpha: 0.2),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _priceController,
              decoration: InputDecoration(
                labelText: 'سعر الخدمة (ريال) *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.attach_money),
                suffix: widget.service.finalPrice != null
                    ? const Icon(Icons.verified, color: Colors.green)
                    : null,
              ),
              keyboardType: TextInputType.number,
              onChanged: _handlePriceChange,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'قطع الغيار (${widget.service.spareParts.length})',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                ElevatedButton.icon(
                  onPressed: widget.onAddSparePart,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('إضافة قطعة'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (widget.service.spareParts.isEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'لا توجد قطع غيار مضافة',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.service.spareParts.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final part = widget.service.spareParts[index];
                  return _buildSparePartItem(context, part);
                },
              ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'سعر الخدمة',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(
                        '${servicePrice.toStringAsFixed(2)} ريال',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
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
                        'قطع الغيار',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(
                        '${totalSpareParts.toStringAsFixed(2)} ريال',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                      ),
                    ],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Column(
                      children: [
                        Text(
                          'الإجمالي',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                              ),
                        ),
                        Text(
                          '${(servicePrice + totalSpareParts).toStringAsFixed(2)} ريال',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSparePartItem(BuildContext context, SparePart part) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  part.name,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Chip(
                      label: Text('${part.quantity}x'),
                      backgroundColor: Colors.grey.withValues(alpha: 0.2),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    const SizedBox(width: 8),
                    Chip(
                      label: Text('${part.price.toStringAsFixed(2)} ريال'),
                      backgroundColor: Colors.green.withValues(alpha: 0.2),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') {
                _showDeleteConfirmation(context, part);
              } else if (value == 'edit') {
                widget.onEditSparePart(part);
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 18),
                    SizedBox(width: 8),
                    Text('تعديل'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 18, color: Colors.red),
                    SizedBox(width: 8),
                    Text('حذف', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, SparePart part) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف قطعة الغيار'),
        content: Text('هل أنت متأكد من حذف ${part.name}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onDeleteSparePart(part.id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}
