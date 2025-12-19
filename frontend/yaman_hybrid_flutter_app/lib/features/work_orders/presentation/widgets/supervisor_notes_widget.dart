import 'package:flutter/material.dart';

class SupervisorNotesWidget extends StatefulWidget {
  final String initialNotes;
  final Function(String notes) onNotesChanged;

  const SupervisorNotesWidget({
    super.key,
    required this.initialNotes,
    required this.onNotesChanged,
  });

  @override
  State<SupervisorNotesWidget> createState() => _SupervisorNotesWidgetState();
}

class _SupervisorNotesWidgetState extends State<SupervisorNotesWidget> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNotes);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.notes, color: Color(0xFF3B82F6)),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'ملاحظات المشرف العامة',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            onChanged: widget.onNotesChanged,
            maxLines: 5,
            minLines: 4,
            decoration: InputDecoration(
              hintText: 'أضف ملاحظاتك حول حالة المركبة والخدمات المنجزة...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFF3B82F6),
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.all(12),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${_controller.text.length} حرف',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
