import 'package:flutter/material.dart';
import '../../domain/entities/send_status_entity.dart';

class MessageEditor extends StatefulWidget {
  final SendChannel channel;
  final String initialMessage;
  final String? initialSubject;
  final Function(String message, String? subject) onMessageChanged;

  const MessageEditor({
    super.key,
    required this.channel,
    required this.initialMessage,
    this.initialSubject,
    required this.onMessageChanged,
  });

  @override
  State<MessageEditor> createState() => _MessageEditorState();
}

class _MessageEditorState extends State<MessageEditor> {
  late TextEditingController _messageController;
  late TextEditingController _subjectController;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController(text: widget.initialMessage);
    _subjectController =
        TextEditingController(text: widget.initialSubject ?? '');
  }

  @override
  void didUpdateWidget(MessageEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.channel != widget.channel) {
      _messageController.text = widget.initialMessage;
      _subjectController.text = widget.initialSubject ?? '';
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _subjectController.dispose();
    super.dispose();
  }

  void _notifyChanges() {
    widget.onMessageChanged(
      _messageController.text,
      widget.channel == SendChannel.email ? _subjectController.text : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.channel == SendChannel.email) ...[
            Text(
              'Email Subject',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _subjectController,
              onChanged: (_) => _notifyChanges(),
              decoration: InputDecoration(
                hintText: 'Enter email subject',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            widget.channel == SendChannel.email
                ? 'Email Message'
                : 'WhatsApp Message',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _messageController,
            onChanged: (_) => _notifyChanges(),
            maxLines: 5,
            minLines: 3,
            decoration: InputDecoration(
              hintText: 'Edit your message here...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              '${_messageController.text.length} characters',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
