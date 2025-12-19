import 'package:flutter/material.dart';
import '../../data/models/service_model.dart';

class ServiceItemWidget extends StatelessWidget {
  final Service service;
  final List<Map<String, dynamic>> availableEngineers;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final int index;
  final bool isDragging;

  const ServiceItemWidget({
    super.key,
    required this.service,
    required this.availableEngineers,
    required this.onEdit,
    required this.onDelete,
    required this.index,
    this.isDragging = false,
  });

  Color _getPriorityColor(ServicePriority priority) {
    return switch (priority) {
      ServicePriority.high => Colors.red,
      ServicePriority.medium => Colors.orange,
      ServicePriority.low => Colors.green,
    };
  }

  String _getEngineerName() {
    if (service.assignedEngineerName != null && service.assignedEngineerName!.isNotEmpty) {
      return service.assignedEngineerName!;
    }
    if (service.assignedEngineerId != null) {
      final engineer = availableEngineers.firstWhere(
        (e) => e['id'] == service.assignedEngineerId,
        orElse: () => {'name': 'غير محدد'},
      );
      return engineer['name'] as String? ?? 'غير محدد';
    }
    return 'غير محدد';
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('حذف الخدمة'),
          content: Text('هل أنت متأكد من حذف ${service.name}؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onDelete();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isDragging ? 8 : 2,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border(
            left: BorderSide(
              color: _getPriorityColor(service.priority),
              width: 4,
            ),
          ),
        ),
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
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                service.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getPriorityColor(service.priority)
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                service.priority.displayName,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _getPriorityColor(service.priority),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          service.description,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        onEdit();
                      } else if (value == 'delete') {
                        _showDeleteConfirmation(context);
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
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.schedule, size: 16),
                    label: Text('${service.estimatedTimeMinutes} دقيقة'),
                    backgroundColor:
                        Colors.blue.withValues(alpha: 0.2),
                  ),
                  Chip(
                    avatar: const Icon(Icons.attach_money, size: 16),
                    label: Text('${service.estimatedPrice.toStringAsFixed(2)} ريال'),
                    backgroundColor:
                        Colors.green.withValues(alpha: 0.2),
                  ),
                  Chip(
                    avatar: const Icon(Icons.engineering, size: 16),
                    label: Text(_getEngineerName()),
                    backgroundColor:
                        Colors.purple.withValues(alpha: 0.2),
                  ),
                ],
              ),
              if (service.attachmentUrls.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'المرفقات',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: service.attachmentUrls
                      .map(
                        (url) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.image, size: 14),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  url.split('/').last,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
              if (service.notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ملاحظات',
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        service.notes,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
