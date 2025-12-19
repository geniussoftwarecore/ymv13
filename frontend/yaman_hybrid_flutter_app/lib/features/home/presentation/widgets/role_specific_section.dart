import 'package:flutter/material.dart';
import '../../../auth/domain/models/user_role.dart';

class RoleSpecificSection extends StatelessWidget {
  final UserRole role;

  const RoleSpecificSection({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline, color: Color(0xFF00A651)),
                const SizedBox(width: 8),
                Text(
                  _getRoleSectionTitle(role),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF00A651),
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildRoleSpecificContent(role),
          ],
        ),
      ),
    );
  }

  String _getRoleSectionTitle(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'ملخص الأداء';
      case UserRole.supervisor:
        return 'الفحوصات النهائية';
      case UserRole.engineer:
        return 'مهامي اليوم';
      case UserRole.sales:
        return 'التسليمات الجاهزة';
      case UserRole.client:
        return 'حالة سيارتي';
    }
  }

  Widget _buildRoleSpecificContent(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return _buildAdminContent();
      case UserRole.supervisor:
        return _buildSupervisorContent();
      case UserRole.engineer:
        return _buildEngineerContent();
      case UserRole.sales:
        return _buildSalesContent();
      case UserRole.client:
        return _buildClientContent();
    }
  }

  Widget _buildAdminContent() {
    return Column(
      children: [
        _buildInfoRow('إجمالي الإيرادات الشهرية:', '125,500 ريال'),
        _buildInfoRow('نسبة الإكمال:', '87.5%'),
        _buildInfoRow('رضا العملاء:', '4.8/5.0'),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.analytics),
            label: const Text('عرض التقارير المفصلة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A651),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSupervisorContent() {
    return Column(
      children: [
        _buildInfoRow('السيارات بانتظار الفحص:', '8 سيارات'),
        _buildInfoRow('الفحوصات المتبقية اليوم:', '5'),
        _buildInfoRow('متوسط وقت الفحص:', '45 دقيقة'),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.check_circle),
            label: const Text('عرض قائمة الفحص'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A651),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEngineerContent() {
    return Column(
      children: [
        _buildInfoRow('المهام المكلف بها:', '6 مهام'),
        _buildInfoRow('المهام المكتملة:', '4 مهام'),
        _buildInfoRow('الأولوية الحالية:', 'فحص محرك عالي'),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.task_alt),
            label: const Text('عرض مهامي'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A651),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSalesContent() {
    return Column(
      children: [
        _buildInfoRow('السيارات الجاهزة للتسليم:', '5 سيارات'),
        _buildInfoRow('عروض الأسعار بانتظار الموافقة:', '7 عروض'),
        _buildInfoRow('الفرص الجديدة:', '3 عملاء جدد'),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.local_shipping),
            label: const Text('عرض السيارات الجاهزة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A651),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildClientContent() {
    return Column(
      children: [
        _buildInfoRow('حالة السيارة:', 'تحت الصيانة - 65% مكتمل'),
        _buildInfoRow('الخدمات المتبقية:', 'فحص النهائي'),
        _buildInfoRow('التاريخ المتوقع للتسليم:', 'غدًا - 2025-12-06'),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.chat),
            label: const Text('تواصل مع الفني'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00A651),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00A651),
            ),
          ),
        ],
      ),
    );
  }
}
