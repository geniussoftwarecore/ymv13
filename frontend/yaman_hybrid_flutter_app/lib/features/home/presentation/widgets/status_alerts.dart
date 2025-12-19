import 'package:flutter/material.dart';

import '../../domain/models/user_dashboard_model.dart';

class StatusAlerts extends StatefulWidget {
  final List<SystemAlert> alerts;

  const StatusAlerts({
    super.key,
    required this.alerts,
  });

  @override
  State<StatusAlerts> createState() => _StatusAlertsState();
}

class _StatusAlertsState extends State<StatusAlerts> {
  late List<SystemAlert> _displayAlerts;

  @override
  void initState() {
    super.initState();
    _displayAlerts = widget.alerts.where((a) => !a.isDismissed).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_displayAlerts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'التنبيهات والإشعارات',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _displayAlerts.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            return _buildAlertCard(context, _displayAlerts[index], index);
          },
        ),
      ],
    );
  }

  Widget _buildAlertCard(BuildContext context, SystemAlert alert, int index) {
    final (backgroundColor, borderColor, textColor, icon) =
        _getAlertColors(alert.level);

    return Card(
      elevation: 0,
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: textColor,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alert.title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    alert.message,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: textColor.withValues(alpha: 0.8),
                        ),
                  ),
                  if (alert.actionLabel != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: SizedBox(
                        height: 28,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: textColor),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 2,
                            ),
                          ),
                          onPressed: () {},
                          child: Text(
                            alert.actionLabel!,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: textColor),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(Icons.close, color: textColor, size: 20),
              onPressed: () {
                setState(() {
                  _displayAlerts.removeAt(index);
                });
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }

  (Color, Color, Color, IconData) _getAlertColors(AlertLevel level) {
    switch (level) {
      case AlertLevel.success:
        return (
          const Color(0xFF00A651).withValues(alpha: 0.1),
          const Color(0xFF00A651).withValues(alpha: 0.3),
          const Color(0xFF00A651),
          Icons.check_circle,
        );
      case AlertLevel.warning:
        return (
          Colors.orange.withValues(alpha: 0.1),
          Colors.orange.withValues(alpha: 0.3),
          Colors.orange[700]!,
          Icons.warning,
        );
      case AlertLevel.error:
        return (
          Colors.red.withValues(alpha: 0.1),
          Colors.red.withValues(alpha: 0.3),
          Colors.red[700]!,
          Icons.error,
        );
      case AlertLevel.info:
        return (
          Colors.blue.withValues(alpha: 0.1),
          Colors.blue.withValues(alpha: 0.3),
          Colors.blue[700]!,
          Icons.info,
        );
    }
  }
}
