import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/locale_provider.dart';
import '../../data/secure_role_controller.dart';
import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/role_provider.dart';
import '../pages/role_selection_page.dart';
import '../widgets/role_card_animated.dart';
import '../../../../core/services/navigation_service.dart';

class SecureRoleSelectionPage extends ConsumerStatefulWidget {
  const SecureRoleSelectionPage({super.key});

  @override
  ConsumerState<SecureRoleSelectionPage> createState() => _SecureRoleSelectionPageState();
}

class _SecureRoleSelectionPageState extends ConsumerState<SecureRoleSelectionPage>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeRoleSelection();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));

    _fadeController.forward();
    _slideController.forward();
  }

  Future<void> _initializeRoleSelection() async {
    final roleController = ref.read(secureRoleControllerProvider.notifier);
    await roleController.initializeWithToken();

    if (!mounted) return;

    final roleState = ref.read(secureRoleControllerProvider);

    if (roleState.shouldSkipRoleSelection) {
      final autoRole = roleState.autoSelectRole;
      if (autoRole != null) {
        _selectRole(autoRole);
      }
    }
  }

  Future<void> _selectRole(UserRole role) async {
    final roleController = ref.read(secureRoleControllerProvider.notifier);
    
    final success = await roleController.selectRole(role);

    if (!mounted) return;

    if (success) {
      final roleNotifier = ref.read(roleProvider.notifier);
      await roleNotifier.setRole(role);

      if (mounted) {
        NavigationService.goToDashboardByRole(role);
      }
    } else {
      final roleState = ref.read(secureRoleControllerProvider);
      _showErrorDialog(roleState.error ?? 'خطأ غير معروف');
    }
  }

  void _showErrorDialog(String message) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('خطأ'),
        content: Text(message),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final isRTL = locale.isRTL;
    final roleState = ref.watch(secureRoleControllerProvider);

    if (roleState.isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('جاري التحميل...'),
          backgroundColor: const Color(0xFF00A651),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (roleState.error != null || roleState.allowedRoles.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('خطأ'),
          backgroundColor: const Color(0xFF00A651),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 80, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                roleState.error ?? 'لم يتم العثور على أدوار متاحة',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => context.go('/login'),
                child: const Text('العودة إلى تسجيل الدخول'),
              )
            ],
          ),
        ),
      );
    }

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('اختر دورك'),
          backgroundColor: const Color(0xFF00A651),
          foregroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: false,
        ),
        body: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF00A651).withValues(alpha: 0.05),
                    Colors.white,
                  ],
                ),
              ),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'مرحباً ${roleState.tokenData?.username}',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF00A651),
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'يرجى اختيار دورك في النظام',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Colors.grey[700],
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                  if (roleState.allowedRoles.length == 1)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue, width: 1),
                          ),
                          child: Text(
                            'سيتم توجيهك إلى ${roleState.allowedRoles.isNotEmpty ? _getRoleDisplayName(roleState.allowedRoles.first) : ""}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.blue,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                    sliver: MediaQuery.of(context).size.width < 600
                        ? _buildListSliverView(roleState, isRTL)
                        : _buildGridSliverView(roleState),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListSliverView(RoleSelectionState roleState, bool isRTL) {
    return SliverList.builder(
      itemCount: roleState.allowedRoles.length,
      itemBuilder: (context, index) {
        final role = roleState.allowedRoles[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: _buildAnimatedRoleCard(role, index),
        );
      },
    );
  }

  Widget _buildGridSliverView(RoleSelectionState roleState) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 1200 ? 3 : 2;
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final role = roleState.allowedRoles[index];
          return _buildAnimatedRoleCard(role, index);
        },
        childCount: roleState.allowedRoles.length,
      ),
    );
  }

  Widget _buildAnimatedRoleCard(UserRole role, int index) {
    return _AnimatedRoleCardWrapper(
      delay: Duration(milliseconds: 100 * (index + 1)),
      child: _buildRoleCard(role),
    );
  }

  Widget _buildRoleCard(UserRole role) {
    final roleData = _getRoleData(role);
    return SecureRoleCard(
      roleData: roleData,
      onTap: () => _selectRole(role),
    );
  }

  RoleData _getRoleData(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return RoleData(
          role: UserRole.admin,
          arabicName: 'المسؤول',
          englishName: 'Administrator',
          arabicDescription: 'إدارة جميع عمليات النظام والمستخدمين',
          englishDescription: 'Manage all system operations and users',
          icon: Icons.admin_panel_settings,
          color: const Color(0xFF00A651),
        );
      case UserRole.supervisor:
        return RoleData(
          role: UserRole.supervisor,
          arabicName: 'المشرف',
          englishName: 'Supervisor',
          arabicDescription: 'الإشراف على المهام والفريق وضمان الجودة',
          englishDescription: 'Supervise tasks, team, and quality assurance',
          icon: Icons.supervisor_account,
          color: const Color(0xFF00A651),
        );
      case UserRole.engineer:
        return RoleData(
          role: UserRole.engineer,
          arabicName: 'المهندس',
          englishName: 'Engineer',
          arabicDescription: 'تنفيذ المهام والفحوصات الفنية',
          englishDescription: 'Execute tasks and technical inspections',
          icon: Icons.build,
          color: const Color(0xFF00A651),
        );
      case UserRole.sales:
        return RoleData(
          role: UserRole.sales,
          arabicName: 'المبيعات',
          englishName: 'Sales',
          arabicDescription: 'إدارة العروض والطلبات والعملاء',
          englishDescription: 'Manage quotes, orders, and customers',
          icon: Icons.point_of_sale,
          color: const Color(0xFF00A651),
        );
      case UserRole.client:
        return RoleData(
          role: UserRole.client,
          arabicName: 'العميل',
          englishName: 'Customer',
          arabicDescription: 'عرض حالة الطلبات والخدمات',
          englishDescription: 'View order status and services',
          icon: Icons.person,
          color: const Color(0xFF00A651),
        );
    }
  }

  String _getRoleDisplayName(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'لوحة تحكم الإدارة';
      case UserRole.supervisor:
        return 'لوحة تحكم المشرف';
      case UserRole.engineer:
        return 'قائمة المهام';
      case UserRole.sales:
        return 'لوحة تحكم المبيعات';
      case UserRole.client:
        return 'تتبع الطلبات';
    }
  }
}

class _AnimatedRoleCardWrapper extends StatefulWidget {
  final Duration delay;
  final Widget child;

  const _AnimatedRoleCardWrapper({
    required this.delay,
    required this.child,
  });

  @override
  State<_AnimatedRoleCardWrapper> createState() => _AnimatedRoleCardWrapperState();
}

class _AnimatedRoleCardWrapperState extends State<_AnimatedRoleCardWrapper>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    Future.delayed(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: widget.child,
      ),
    );
  }
}
