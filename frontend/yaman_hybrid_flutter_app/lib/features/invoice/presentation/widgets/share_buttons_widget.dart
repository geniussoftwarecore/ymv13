import 'package:flutter/material.dart';

class ShareButtonsWidget extends StatefulWidget {
  final String customerPhone;
  final String customerEmail;
  final bool isLoading;
  final Function(String method, String recipient) onShare;

  const ShareButtonsWidget({
    super.key,
    required this.customerPhone,
    required this.customerEmail,
    required this.isLoading,
    required this.onShare,
  });

  @override
  State<ShareButtonsWidget> createState() => _ShareButtonsWidgetState();
}

class _ShareButtonsWidgetState extends State<ShareButtonsWidget> {
  bool _showShareOptions = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Send to Customer',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            if (!_showShareOptions)
              ElevatedButton.icon(
                onPressed: () => setState(() => _showShareOptions = true),
                icon: const Icon(Icons.share),
                label: const Text('Choose Share Method'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.customerPhone.isNotEmpty)
                    _buildShareButton(
                      onPressed: () => _handleShare('whatsapp', widget.customerPhone),
                      icon: Icons.chat_bubble,
                      label: 'Send via WhatsApp',
                      color: Colors.green,
                      isLoading: widget.isLoading,
                    ),
                  if (widget.customerPhone.isNotEmpty)
                    const SizedBox(height: 12),
                  if (widget.customerEmail.isNotEmpty)
                    _buildShareButton(
                      onPressed: () => _handleShare('email', widget.customerEmail),
                      icon: Icons.email,
                      label: 'Send via Email',
                      color: Colors.blue,
                      isLoading: widget.isLoading,
                    ),
                  if (widget.customerEmail.isNotEmpty)
                    const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => setState(() => _showShareOptions = false),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 40),
                    ),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            if (!_showShareOptions && (widget.customerPhone.isEmpty && widget.customerEmail.isEmpty))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No contact information available to share',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildShareButton({
    required VoidCallback onPressed,
    required IconData icon,
    required String label,
    required Color color,
    required bool isLoading,
  }) {
    return ElevatedButton.icon(
      onPressed: isLoading ? null : onPressed,
      icon: isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 48),
      ),
    );
  }

  void _handleShare(String method, String recipient) {
    widget.onShare(method, recipient);
  }
}
