import 'package:flutter/material.dart';
import '../../domain/entities/send_status_entity.dart';

class SendChannelSelector extends StatelessWidget {
  final SendChannel? selectedChannel;
  final Function(SendChannel) onChannelChanged;

  const SendChannelSelector({
    super.key,
    required this.selectedChannel,
    required this.onChannelChanged,
  });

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
          Text(
            'Send Via',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          _buildChannelOption(
            context,
            SendChannel.whatsapp,
            Icons.chat,
            'WhatsApp',
            'Send via WhatsApp',
          ),
          const SizedBox(height: 12),
          _buildChannelOption(
            context,
            SendChannel.email,
            Icons.email,
            'Email',
            'Send via Email',
          ),
        ],
      ),
    );
  }

  Widget _buildChannelOption(
    BuildContext context,
    SendChannel channel,
    IconData icon,
    String title,
    String subtitle,
  ) {
    final isSelected = selectedChannel == channel;

    return Material(
      color: isSelected ? Colors.blue[50] : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: () => onChannelChanged(channel),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Radio<SendChannel>(
                value: channel,
                groupValue: selectedChannel, // ignore: deprecated_member_use
                onChanged: (value) { // ignore: deprecated_member_use
                  if (value != null) {
                    onChannelChanged(value);
                  }
                },
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(icon, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          title,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ],
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
