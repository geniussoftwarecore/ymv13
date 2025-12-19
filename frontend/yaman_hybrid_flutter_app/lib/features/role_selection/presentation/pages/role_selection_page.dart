import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/navigation_service.dart';
import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/role_provider.dart';
import '../widgets/role_card.dart';
import '../providers/roles_list_provider.dart';

class RoleSelectionPage extends ConsumerWidget {
  const RoleSelectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roles = ref.watch(rolesListProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('اختر دورك'),
          backgroundColor: const Color(0xFF00A651),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 600) {
              return _buildListView(context, ref, roles);
            } else {
              return _buildGridView(context, ref, roles, constraints);
            }
          },
        ),
      ),
    );
  }

  Widget _buildListView(BuildContext context, WidgetRef ref, List<RoleData> roles) {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: roles.length,
      itemBuilder: (context, index) {
        final roleData = roles[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: RoleCard(
            roleData: roleData,
            onTap: () => _onRoleSelected(context, ref, roleData.role),
          ),
        );
      },
    );
  }

  Widget _buildGridView(BuildContext context, WidgetRef ref, List<RoleData> roles, BoxConstraints constraints) {
    int columns;
    if (constraints.maxWidth >= 1000) {
      columns = 3;
    } else if (constraints.maxWidth >= 600) {
      columns = 2;
    } else {
      columns = 1;
    }

    return GridView.builder(
      padding: const EdgeInsets.all(20.0),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: columns == 1 ? 5 : 0.85,
      ),
      itemCount: roles.length,
      itemBuilder: (context, index) {
        final roleData = roles[index];
        return RoleCard(
          roleData: roleData,
          onTap: () => _onRoleSelected(context, ref, roleData.role),
        );
      },
    );
  }

  Future<void> _onRoleSelected(BuildContext context, WidgetRef ref, UserRole role) async {
    try {
      final roleNotifier = ref.read(roleProvider.notifier);
      final success = await roleNotifier.setRole(role);

      if (!success) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('فشل حفظ الدور. حاول مجدداً')),
          );
        }
        return;
      }

      if (context.mounted) {
        NavigationService.goToDashboardByRole(role);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }
}

class RoleData {
  final UserRole role;
  final String arabicName;
  final String englishName;
  final String arabicDescription;
  final String englishDescription;
  final IconData icon;
  final Color color;

  RoleData({
    required this.role,
    required this.arabicName,
    required this.englishName,
    required this.arabicDescription,
    required this.englishDescription,
    required this.icon,
    required this.color,
  });

  String get displayName => arabicName;
  String get displayDescription => arabicDescription;
}
