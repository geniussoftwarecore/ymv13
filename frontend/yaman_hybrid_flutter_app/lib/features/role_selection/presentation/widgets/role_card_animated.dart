import 'package:flutter/material.dart';

import '../pages/role_selection_page.dart';

class SecureRoleCard extends StatefulWidget {
  final RoleData roleData;
  final VoidCallback onTap;

  const SecureRoleCard({
    super.key,
    required this.roleData,
    required this.onTap,
  });

  @override
  State<SecureRoleCard> createState() => _SecureRoleCardState();
}

class _SecureRoleCardState extends State<SecureRoleCard> with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _handleTapDown() {
    _pressController.forward();
  }

  void _handleTapUp() {
    _pressController.reverse();
    widget.onTap();
  }

  void _handleTapCancel() {
    _pressController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: GestureDetector(
          onTapDown: (_) => _handleTapDown(),
          onTapUp: (_) => _handleTapUp(),
          onTapCancel: _handleTapCancel,
          child: Card(
            elevation: _isHovered ? 12 : 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
              side: BorderSide(
                color: _isHovered
                    ? widget.roleData.color
                    : Colors.grey[300] ?? Colors.grey,
                width: _isHovered ? 2 : 0,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
              onTap: widget.onTap,
              splashColor: widget.roleData.color.withValues(alpha: 0.2),
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 16.0 : 20.0),
                child: isMobile ? _buildMobileLayout() : _buildTabletLayout(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: widget.roleData.color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            widget.roleData.icon,
            size: 32,
            color: widget.roleData.color,
          ),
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
              const SizedBox(height: 6),
              Text(
                widget.roleData.displayDescription,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (_isHovered) ...[
          const SizedBox(width: 12),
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
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.roleData.color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            widget.roleData.icon,
            size: 56,
            color: widget.roleData.color,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          widget.roleData.displayName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          widget.roleData.displayDescription,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[600],
            height: 1.4,
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        if (_isHovered) ...[
          const SizedBox(height: 16),
          Icon(
            Icons.check_circle,
            size: 32,
            color: widget.roleData.color,
          ),
        ],
      ],
    );
  }
}
