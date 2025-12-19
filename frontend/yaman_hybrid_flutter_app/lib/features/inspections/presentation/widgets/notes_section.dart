import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/initial_inspection_provider.dart';

class NotesSection extends ConsumerWidget {
  final TextEditingController controller;

  const NotesSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TextFormField(
      controller: controller,
      maxLines: 4,
      minLines: 3,
      keyboardType: TextInputType.multiline,
      onChanged: (value) {
        ref.read(initialInspectionProvider.notifier).setNotes(value);
      },
      decoration: InputDecoration(
        labelText: 'ملاحظات الأعطال',
        hintText: 'اكتب أي ملاحظات أو مشاكل لاحظتها في السيارة...',
        prefixIcon: const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Icon(Icons.notes, color: Color(0xFF00A651)),
        ),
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}
