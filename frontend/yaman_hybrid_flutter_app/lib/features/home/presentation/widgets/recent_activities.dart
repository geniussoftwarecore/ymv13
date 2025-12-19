import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/models/user_dashboard_model.dart';

class RecentActivities extends StatelessWidget {
  final List<Activity> activities;

  const RecentActivities({
    super.key,
    required this.activities,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'آخر الأنشطة',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            if (activities.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'لا توجد أنشطة حالياً',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: activities.length,
                separatorBuilder: (context, index) => const Divider(height: 16),
                itemBuilder: (context, index) {
                  final activity = activities[index];
                  return _buildActivityItem(context, activity);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(BuildContext context, Activity activity) {
    final icon = _getActivityIcon(activity.type);
    final color = _getActivityColor(activity.type);
    final timeStr = _formatTime(activity.timestamp);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                activity.title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                activity.description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              if (activity.vehicleInfo != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    activity.vehicleInfo!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[500],
                          fontSize: 11,
                        ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          timeStr,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[500],
              ),
        ),
      ],
    );
  }

  IconData _getActivityIcon(ActivityType type) {
    switch (type) {
      case ActivityType.inspection:
        return Icons.assignment_turned_in;
      case ActivityType.delivery:
        return Icons.local_shipping;
      case ActivityType.maintenance:
        return Icons.build;
      case ActivityType.approval:
        return Icons.check_circle;
      case ActivityType.taskAssignment:
        return Icons.assignment;
      case ActivityType.taskCompletion:
        return Icons.task_alt;
      case ActivityType.vehicleService:
        return Icons.directions_car;
      case ActivityType.customerPickup:
        return Icons.person_outline;
    }
  }

  Color _getActivityColor(ActivityType type) {
    switch (type) {
      case ActivityType.inspection:
        return Colors.blue;
      case ActivityType.delivery:
        return Colors.green;
      case ActivityType.maintenance:
        return Colors.orange;
      case ActivityType.approval:
        return Colors.purple;
      case ActivityType.taskAssignment:
        return Colors.indigo;
      case ActivityType.taskCompletion:
        return Colors.teal;
      case ActivityType.vehicleService:
        return Colors.cyan;
      case ActivityType.customerPickup:
        return Colors.pink;
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'الآن';
    } else if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} ق';
    } else if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} س';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} أيام';
    } else {
      return DateFormat('dd/MM').format(dateTime);
    }
  }
}
