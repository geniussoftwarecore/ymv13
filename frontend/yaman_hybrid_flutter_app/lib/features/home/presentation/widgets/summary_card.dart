import 'package:flutter/material.dart';
import '../../domain/models/user_dashboard_model.dart';

class SummaryCardWidget extends StatelessWidget {
  final SummaryCard card;
  final VoidCallback? onTap;

  const SummaryCardWidget({
    super.key,
    required this.card,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: _getCardColor().withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      card.title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _buildIcon(),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                card.value.toString(),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _getCardColor(),
                    ),
              ),
              if (card.subtitle != null) ...[
                const SizedBox(height: 8),
                Text(
                  card.subtitle!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[500],
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: _getCardColor().withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        _getIconData(),
        color: _getCardColor(),
        size: 24,
      ),
    );
  }

  Color _getCardColor() {
    switch (card.type) {
      case CardType.primary:
        return const Color(0xFF00A651);
      case CardType.success:
        return Colors.green;
      case CardType.warning:
        return Colors.orange;
      case CardType.info:
        return Colors.blue;
    }
  }

  IconData _getIconData() {
    switch (card.icon) {
      case IconType.tasks:
        return Icons.assignment;
      case IconType.vehicles:
        return Icons.directions_car;
      case IconType.late:
        return Icons.schedule;
      case IconType.revenue:
        return Icons.attach_money;
      case IconType.inspections:
        return Icons.fact_check;
      case IconType.approvals:
        return Icons.check_circle;
      case IconType.delivery:
        return Icons.local_shipping;
      case IconType.engineers:
        return Icons.engineering;
      case IconType.chart:
        return Icons.bar_chart;
      case IconType.customer:
        return Icons.person;
    }
  }
}
