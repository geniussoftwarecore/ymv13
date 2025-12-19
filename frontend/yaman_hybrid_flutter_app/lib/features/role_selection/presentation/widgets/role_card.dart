import 'package:flutter/material.dart';

import '../pages/role_selection_page.dart';

class RoleCard extends StatefulWidget {
  final RoleData roleData;
  final VoidCallback onTap;

  const RoleCard({
    super.key,
    required this.roleData,
    required this.onTap,
  });

  @override
  State<RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<RoleCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Card(
        elevation: _isHovered ? 8 : 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
          onTap: widget.onTap,
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 12.0 : 16.0),
            child: isMobile ? _buildMobileLayout() : _buildTabletLayout(),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Row(
      children: [
        Icon(
          widget.roleData.icon,
          size: 40,
          color: widget.roleData.color,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.roleData.displayName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.roleData.displayDescription,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (_isHovered) ...[
          const SizedBox(width: 8),
          Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: widget.roleData.color,
          ),
        ],
      ],
    );
  }

  Widget _buildTabletLayout() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          widget.roleData.icon,
          size: 50,
          color: widget.roleData.color,
        ),
        const SizedBox(height: 12),
        Text(
          widget.roleData.displayName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.roleData.displayDescription,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[600],
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        if (_isHovered) ...[
          const SizedBox(height: 12),
          Icon(
            Icons.check_circle_outline,
            color: widget.roleData.color,
          ),
        ],
      ],
    );
  }
}
