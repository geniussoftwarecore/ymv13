import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/themes/app_theme.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../generated/app_localizations.dart' show AppLocalizations;
import '../../../../shared/widgets/language_toggle_button.dart';
import '../../domain/models/user_role.dart';
import '../providers/role_provider.dart';

class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen>
    with TickerProviderStateMixin {
  UserRole? _selectedRole;
  late AnimationController _animationController;
  late List<AnimationController> _cardAnimationControllers;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _cardAnimationControllers = List.generate(
      5,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 600),
        vsync: this,
      ),
    );

    _animationController.forward();
    _staggeredCardAnimation();
  }

  void _staggeredCardAnimation() {
    Future.delayed(const Duration(milliseconds: 100), () {
      for (int i = 0; i < _cardAnimationControllers.length; i++) {
        Future.delayed(
          Duration(milliseconds: i * 100),
          () {
            if (mounted) {
              _cardAnimationControllers[i].forward();
            }
          },
        );
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    for (var controller in _cardAnimationControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onRoleSelected(UserRole role) {
    setState(() {
      _selectedRole = role;
    });
  }

  Future<void> _onNextPressed() async {
    if (_selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.pleaseSelectRole),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    final roleNotifier = ref.read(roleProvider.notifier);
    final success = await roleNotifier.setRole(_selectedRole!);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.roleSelectedSuccess),
          backgroundColor: AppTheme.successGreen,
        ),
      );

      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        _navigateBasedOnRole(_selectedRole!);
      }
    }
  }

  void _navigateBasedOnRole(UserRole role) {
    switch (role) {
      case UserRole.client:
        context.goNamed('dashboard-customer');
        break;
      case UserRole.sales:
        context.goNamed('sales-dashboard');
        break;
      case UserRole.engineer:
        context.goNamed('dashboard-engineer');
        break;
      case UserRole.supervisor:
        context.goNamed('dashboard-supervisor');
        break;
      case UserRole.admin:
        context.goNamed('admin-dashboard');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(localeProvider).languageCode == 'ar';
    final localization = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: Text(localization.roleSelection),
        elevation: 0,
        actions: const [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: LanguageToggleButton(),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(localization, isArabic),
                const SizedBox(height: 32),
                _buildRoleCards(localization, isArabic),
                const SizedBox(height: 40),
                _buildNextButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations localization, bool isArabic) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0, end: 1).animate(_animationController),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
            .animate(_animationController),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localization.selectYourRole,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: AppTheme.darkGray,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              localization.selectRoleDescription,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.darkGray.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleCards(AppLocalizations localization, bool isArabic) {
    final roles = [
      (
        role: UserRole.client,
        title: localization.client,
        description: localization.clientDescription,
        icon: Icons.person_outline,
      ),
      (
        role: UserRole.sales,
        title: localization.sales,
        description: localization.salesDescription,
        icon: Icons.shopping_cart_outlined,
      ),
      (
        role: UserRole.engineer,
        title: localization.engineer,
        description: localization.engineerDescription,
        icon: Icons.engineering,
      ),
      (
        role: UserRole.supervisor,
        title: localization.supervisor,
        description: localization.supervisorDescription,
        icon: Icons.group_outlined,
      ),
      (
        role: UserRole.admin,
        title: localization.admin,
        description: localization.adminDescription,
        icon: Icons.admin_panel_settings_outlined,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1,
        childAspectRatio: 1.1,
        mainAxisSpacing: 16,
      ),
      itemCount: roles.length,
      itemBuilder: (context, index) {
        final roleData = roles[index];
        final isSelected = _selectedRole == roleData.role;

        return ScaleTransition(
          scale: Tween<double>(begin: 0.8, end: 1.0).animate(
            CurvedAnimation(
              parent: _cardAnimationControllers[index],
              curve: Curves.elasticOut,
            ),
          ),
          child: _buildRoleCard(
            role: roleData.role,
            title: roleData.title,
            description: roleData.description,
            icon: roleData.icon,
            isSelected: isSelected,
            onTap: () => _onRoleSelected(roleData.role),
          ),
        );
      },
    );
  }

  Widget _buildRoleCard({
    required UserRole role,
    required String title,
    required String description,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.lightGreen.withValues(alpha: 0.1) : AppTheme.primaryWhite,
        border: Border.all(
          color: isSelected ? AppTheme.primaryGreen : AppTheme.mediumGray,
          width: isSelected ? 2.5 : 1.5,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          if (isSelected)
            BoxShadow(
              color: AppTheme.primaryGreen.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            )
          else
            BoxShadow(
              color: AppTheme.darkGray.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primaryGreen : AppTheme.lightGray,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      icon,
                      size: 36,
                      color: isSelected ? AppTheme.primaryWhite : AppTheme.darkGray,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: isSelected ? AppTheme.primaryGreen : AppTheme.darkGray,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.darkGray.withValues(alpha: 0.6),
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  const Padding(
                    padding: EdgeInsets.only(left: 12.0),
                    child: Icon(
                      Icons.check_circle,
                      color: AppTheme.primaryGreen,
                      size: 28,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton() {
    return ElevatedButton(
      onPressed: _selectedRole != null ? _onNextPressed : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: _selectedRole != null ? AppTheme.primaryGreen : AppTheme.mediumGray,
        foregroundColor: AppTheme.primaryWhite,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: _selectedRole != null ? 4 : 0,
      ),
      child: Text(
        AppLocalizations.of(context)!.next,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppTheme.primaryWhite,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
