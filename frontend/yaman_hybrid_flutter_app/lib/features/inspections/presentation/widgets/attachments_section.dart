import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/initial_inspection_provider.dart';

class AttachmentsSection extends ConsumerWidget {
  final VoidCallback onAddAttachment;

  const AttachmentsSection({
    super.key,
    required this.onAddAttachment,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inspection = ref.watch(initialInspectionProvider);
    final inspectionType = inspection.inspectionType;
    final attachments = inspection.attachments;

    final canAddMore = inspectionType == InspectionType.custom ||
        (inspectionType == InspectionType.normal && attachments.isEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          inspectionType == InspectionType.normal
              ? 'رفع ملف واحد'
              : 'رفع عدة ملفات (حتى 5 ملفات)',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
        ),
        const SizedBox(height: 12),
        if (canAddMore)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onAddAttachment,
              icon: const Icon(Icons.attach_file),
              label: const Text('إضافة ملف'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF00A651),
                side: const BorderSide(color: Color(0xFF00A651)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        if (attachments.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'الملفات المرفوعة (${attachments.length})',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: attachments.length,
            itemBuilder: (context, index) {
              final file = attachments[index];
              final fileName = file.path.split('/').last;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: _buildAttachmentChip(
                  fileName: fileName,
                  index: index,
                  onDelete: () {
                    ref
                        .read(initialInspectionProvider.notifier)
                        .removeAttachment(index);
                  },
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildAttachmentChip({
    required String fileName,
    required int index,
    required VoidCallback onDelete,
  }) {
    return Chip(
      label: Text(
        fileName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onDeleted: onDelete,
      deleteIcon: const Icon(Icons.close, size: 18),
      backgroundColor: const Color(0xFF00A651).withValues(alpha: 0.1),
      side: const BorderSide(color: Color(0xFF00A651)),
    );
  }
}
