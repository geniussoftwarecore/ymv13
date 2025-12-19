import 'package:flutter/material.dart';

enum NotificationChannel {
  whatsapp,
  sms,
  email;

  String get displayName {
    return switch (this) {
      NotificationChannel.whatsapp => 'واتس آب',
      NotificationChannel.sms => 'رسالة نصية',
      NotificationChannel.email => 'بريد إلكتروني',
    };
  }

  String get value {
    return switch (this) {
      NotificationChannel.whatsapp => 'whatsapp',
      NotificationChannel.sms => 'sms',
      NotificationChannel.email => 'email',
    };
  }
}

class CustomerNotificationDialog extends StatefulWidget {
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  final VoidCallback? onCancel;
  final Function(String channel, String message)? onSend;
  final bool isLoading;

  const CustomerNotificationDialog({
    super.key,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail,
    this.onCancel,
    this.onSend,
    this.isLoading = false,
  });

  @override
  State<CustomerNotificationDialog> createState() => _CustomerNotificationDialogState();
}

class _CustomerNotificationDialogState extends State<CustomerNotificationDialog> {
  late NotificationChannel selectedChannel;
  late TextEditingController messageController;

  @override
  void initState() {
    super.initState();
    selectedChannel = NotificationChannel.whatsapp;
    messageController = TextEditingController(
      text: 'السلام عليكم ورحمة الله وبركاته\nسيارتكم جاهزة للاستلام. يرجى التواصل بنا لتحديد موعد التسليم.',
    );
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  bool _isChannelAvailable() {
    return switch (selectedChannel) {
      NotificationChannel.whatsapp => widget.customerPhone.isNotEmpty,
      NotificationChannel.sms => widget.customerPhone.isNotEmpty,
      NotificationChannel.email => widget.customerEmail?.isNotEmpty ?? false,
    };
  }

  String? _getChannelWarning() {
    if (!_isChannelAvailable()) {
      return switch (selectedChannel) {
        NotificationChannel.whatsapp => 'رقم الهاتف غير متوفر',
        NotificationChannel.sms => 'رقم الهاتف غير متوفر',
        NotificationChannel.email => 'البريد الإلكتروني غير متوفر',
      };
    }
    return null;
  }

  void _handleSend() {
    if (messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال نص الرسالة')),
      );
      return;
    }

    widget.onSend?.call(selectedChannel.value, messageController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'إخطار العميل',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: widget.onCancel,
                    tooltip: 'إغلاق',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'اختر طريقة الإخطار:',
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
              const SizedBox(height: 12),
              _buildChannelSelector(),
              const SizedBox(height: 16),
              Text(
                'نص الرسالة:',
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: messageController,
                maxLines: 5,
                minLines: 4,
                enabled: !widget.isLoading,
                decoration: InputDecoration(
                  hintText: 'أدخل نص الرسالة...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 20),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChannelSelector() {
    return Wrap(
      spacing: 8,
      children: NotificationChannel.values.map((channel) {
        final isAvailable = switch (channel) {
          NotificationChannel.whatsapp => widget.customerPhone.isNotEmpty,
          NotificationChannel.sms => widget.customerPhone.isNotEmpty,
          NotificationChannel.email => widget.customerEmail?.isNotEmpty ?? false,
        };

        return Opacity(
          opacity: isAvailable ? 1.0 : 0.5,
          child: ChoiceChip(
            label: Text(channel.displayName),
            selected: selectedChannel == channel && isAvailable,
            onSelected: isAvailable && !widget.isLoading
                ? (selected) {
                    setState(() {
                      if (selected) {
                        selectedChannel = channel;
                      }
                    });
                  }
                : null,
            avatar: Icon(_getChannelIcon(channel)),
          ),
        );
      }).toList(),
    );
  }

  IconData _getChannelIcon(NotificationChannel channel) {
    return switch (channel) {
      NotificationChannel.whatsapp => Icons.chat,
      NotificationChannel.sms => Icons.sms,
      NotificationChannel.email => Icons.email,
    };
  }

  Widget _buildActionButtons() {
    final warning = _getChannelWarning();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (warning != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              border: Border.all(color: Colors.orange[300]!),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              warning,
              style: TextStyle(color: Colors.orange[900], fontSize: 12),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: widget.isLoading ? null : widget.onCancel,
              child: const Text('إلغاء'),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: (!widget.isLoading && _isChannelAvailable()) ? _handleSend : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
              ),
              child: widget.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('إرسال', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ],
    );
  }
}
