import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:yaman_hybrid_flutter_app/core/navigation/route_guard.dart';

class AdminMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const AdminMetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
          ),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontSize: 11),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class AdminMonitoringCard extends StatelessWidget {
  final String title;
  final String count;
  final Color color;
  final VoidCallback? onTap;

  const AdminMonitoringCard({
    required this.title,
    required this.count,
    required this.color,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 1,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha: 0.1),
                color.withValues(alpha: 0.05)
              ],
            ),
          ),
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: color.withValues(alpha: 0.2),
                child: Text(
                  count,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String route;
  final Color color;
  final bool isEnabled;
  final VoidCallback? onDisabledTap;

  const AdminSectionCard({
    required this.title,
    required this.icon,
    required this.route,
    required this.color,
    this.isEnabled = true,
    this.onDisabledTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isEnabled ? () => context.go(route) : onDisabledTap,
      child: Opacity(
        opacity: isEnabled ? 1.0 : 0.4,
        child: Card(
          elevation: isEnabled ? 1 : 0,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: isEnabled ? 0.15 : 0.08),
                  color.withValues(alpha: isEnabled ? 0.05 : 0.02)
                ],
              ),
            ),
            padding: const EdgeInsets.all(6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isEnabled ? color : color.withValues(alpha: 0.5),
                  size: 26,
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                        color: isEnabled ? null : Colors.grey,
                      ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AdminToolItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final String route;

  const AdminToolItem({
    required this.title,
    required this.icon,
    required this.route,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isValid = RouteGuard.canNavigate(context, route);
    return InkWell(
      onTap: isValid
          ? () => context.go(route)
          : () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('المسار "$title" غير متاح حاليًا'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
      child: Opacity(
        opacity: isValid ? 1.0 : 0.4,
        child: Card(
          elevation: isValid ? 1 : 0,
          margin: const EdgeInsets.only(bottom: 6),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isValid
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.primary.withValues(
                            alpha: 0.4,
                          ),
                  size: 22,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 13,
                          color: isValid ? null : Colors.grey,
                        ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: isValid
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.primary.withValues(
                            alpha: 0.4,
                          ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AdminDrawerItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final String route;

  const AdminDrawerItem({
    required this.title,
    required this.icon,
    required this.route,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isValid = RouteGuard.canNavigate(context, route);
    return ListTile(
      leading: Icon(
        icon,
        color: isValid ? null : Colors.grey,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isValid ? null : Colors.grey,
        ),
      ),
      enabled: isValid,
      onTap: isValid
          ? () {
              Navigator.pop(context);
              context.go(route);
            }
          : () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('المسار "$title" غير متاح حاليًا'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
    );
  }
}
