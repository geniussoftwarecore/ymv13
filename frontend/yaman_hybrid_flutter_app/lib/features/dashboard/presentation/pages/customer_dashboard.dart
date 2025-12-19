import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../data/customer_controller.dart';
import '../../data/customer_service.dart';
import '../../data/role_navigation_logic.dart';
import '../widgets/dashboard_skeleton_loader.dart';

class CustomerDashboardPage extends ConsumerStatefulWidget {
  const CustomerDashboardPage({super.key});

  @override
  ConsumerState<CustomerDashboardPage> createState() => _CustomerDashboardPageState();
}

class _CustomerDashboardPageState extends ConsumerState<CustomerDashboardPage> {
  late RoleNavigationLogic _roleNavigation;

  @override
  void initState() {
    super.initState();
    _roleNavigation = RoleNavigationLogic();
  }

  Future<void> _handleLogout() async {
    await _roleNavigation.clearUserSession();
    if (mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final currentOrder = ref.watch(currentOrderProvider);

    ref.listen(customerControllerProvider, (previous, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: ${next.error}')),
        );
      }
    });

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('لوحة تحكم العميل'),
          elevation: 2,
          actions: [
            FutureBuilder(
              future: _roleNavigation.getCurrentUserName(),
              builder: (context, snapshot) {
                final name = snapshot.data ?? 'العميل';
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Center(
                    child: Row(
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF06B6D4).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'عميل',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF06B6D4),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        CircleAvatar(
                          backgroundColor: const Color(0xFF06B6D4).withValues(alpha: 0.2),
                          child: const Icon(
                            Icons.person,
                            color: Color(0xFF06B6D4),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'settings':
                    context.go('/settings');
                    break;
                  case 'logout':
                    _handleLogout();
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'settings',
                  child: Row(
                    children: [
                      const Icon(Icons.settings_outlined),
                      const SizedBox(width: 8),
                      Text(AppLocalizations.of(context)!.settings),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      const Icon(Icons.logout_outlined),
                      const SizedBox(width: 8),
                      Text(AppLocalizations.of(context)!.logout),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            await ref.read(customerControllerProvider.notifier).loadDashboardData();
          },
          child: currentOrder.when(
            data: (order) {
              if (order == null) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'لا توجد سيارات قيد الخدمة حالياً',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWelcomeSection(),
                    const SizedBox(height: 24),
                    _buildVehicleInfoCard(order),
                    const SizedBox(height: 24),
                    _buildWorkflowStatusSection(order),
                    const SizedBox(height: 24),
                    _buildInvoiceSection(context, order.orderId),
                    const SizedBox(height: 24),
                    _buildImagesSection(context, order.orderId),
                    const SizedBox(height: 24),
                    _buildActionButtons(context, order),
                    const SizedBox(height: 24),
                    _buildQuickLinksSection(context, order.orderId),
                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
            loading: () => const DashboardSkeletonLoader(itemCount: 5),
            error: (err, _) => Center(
              child: Text('خطأ: ${err.toString()}'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(
          color: Color(0xFF06B6D4),
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: const Color(0xFF06B6D4).withValues(alpha: 0.2),
              child: const Icon(
                Icons.person,
                size: 36,
                color: Color(0xFF06B6D4),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'أهلاً بك في خدماتنا',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'تابع حالة سيارتك والتحديثات الهامة',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleInfoCard(CurrentOrderStatus order) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'بيانات السيارة',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildVehicleDetail(
                    'الموديل',
                    '${order.vehicleInfo.make} ${order.vehicleInfo.model}',
                  ),
                ),
                Expanded(
                  child: _buildVehicleDetail(
                    'اللون',
                    order.vehicleInfo.color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildVehicleDetail(
                    'لوحة الترخيص',
                    order.vehicleInfo.licensePlate,
                  ),
                ),
                Expanded(
                  child: _buildVehicleDetail(
                    'المسافة',
                    '${order.vehicleInfo.mileage} كم',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildVehicleDetail(
              'رقم الطلب',
              order.orderNumber,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleDetail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildWorkflowStatusSection(CurrentOrderStatus order) {
    final stages = [
      'الفحص الأولي',
      'بانتظار الموافقة',
      'الإصلاح',
      'الفحص النهائي',
      'جاهزة للتسليم',
    ];

    final stageKeys = [
      'initial_inspection',
      'awaiting_approval',
      'in_repair',
      'final_inspection',
      'ready_for_delivery',
    ];

    final currentIndex = stageKeys.indexOf(order.currentStage);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'حالة الخدمة',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: order.progressPercentage / 100,
                    minHeight: 8,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF06B6D4),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${order.progressPercentage.toStringAsFixed(0)}% مكتمل',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF06B6D4),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 60,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: stages.length,
                    itemBuilder: (context, index) {
                      final isCompleted = index <= currentIndex;
                      final isCurrent = index == currentIndex;

                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isCompleted
                                    ? const Color(0xFF06B6D4)
                                    : Colors.grey[300],
                              ),
                              child: Center(
                                child: Text(
                                  (index + 1).toString(),
                                  style: TextStyle(
                                    color: isCompleted ? Colors.white : Colors.grey,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              stages[index],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                                color: isCurrent ? const Color(0xFF06B6D4) : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInvoiceSection(BuildContext context, int orderId) {
    final invoiceData = ref.watch(invoiceProvider(orderId));

    return invoiceData.when(
      data: (invoice) {
        if (invoice == null) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الفاتورة والمبلغ',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(
                  color: Color(0xFF10B981),
                  width: 2,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildInvoiceRow(
                      'الإجمالي:',
                      '${invoice.totalAmount.toStringAsFixed(2)} ريال',
                      isBold: true,
                    ),
                    const SizedBox(height: 8),
                    _buildInvoiceRow(
                      'المدفوع:',
                      '${invoice.paidAmount.toStringAsFixed(2)} ريال',
                    ),
                    const SizedBox(height: 8),
                    _buildInvoiceRow(
                      'المتبقي:',
                      '${invoice.remainingBalance.toStringAsFixed(2)} ريال',
                      color: invoice.remainingBalance > 0 ? Colors.red : Colors.green,
                    ),
                    if (invoice.discountAmount > 0) ...[
                      const SizedBox(height: 8),
                      _buildInvoiceRow(
                        'الخصم:',
                        '${invoice.discountAmount.toStringAsFixed(2)} ريال',
                        color: Colors.green,
                      ),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          context.push('/customer/invoice/$orderId', extra: invoice);
                        },
                        icon: const Icon(Icons.description),
                        label: const Text('عرض الفاتورة كاملة'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const DashboardSkeletonLoader(itemCount: 1),
      error: (err, _) => const SizedBox.shrink(),
    );
  }

  Widget _buildInvoiceRow(String label, String value, {Color? color, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildImagesSection(BuildContext context, int orderId) {
    final imagesData = ref.watch(serviceImagesProvider(orderId));

    return imagesData.when(
      data: (images) {
        if (images.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'صور قبل وبعد',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                itemBuilder: (context, index) {
                  final image = images[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Column(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.grey[300],
                            border: Border.all(
                              color: image.type == 'before'
                                  ? const Color(0xFFF59E0B)
                                  : const Color(0xFF10B981),
                              width: 2,
                            ),
                          ),
                          child: const Icon(Icons.image, size: 40),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          image.type == 'before' ? 'قبل' : 'بعد',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const DashboardSkeletonLoader(itemCount: 1),
      error: (err, _) => const SizedBox.shrink(),
    );
  }

  Widget _buildActionButtons(BuildContext context, CurrentOrderStatus order) {
    final isWaitingApproval = order.currentStage == 'awaiting_approval';
    final isReadyForDelivery = order.currentStage == 'ready_for_delivery';

    if (!isWaitingApproval && !isReadyForDelivery) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isWaitingApproval) ...[
          const Text(
            'الإجراءات',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                _showApprovalDialog(context, order.orderId);
              },
              icon: const Icon(Icons.check_circle),
              label: const Text('الموافقة على العرض'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
        if (isReadyForDelivery) ...[
          const Text(
            'التسليم',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                _showDeliveryConfirmationDialog(context, order.orderId);
              },
              icon: const Icon(Icons.local_shipping),
              label: const Text('تأكيد استلام السيارة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B5CF6),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuickLinksSection(BuildContext context, int orderId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'روابط سريعة',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            _buildQuickLink(
              context,
              'المحادثة',
              Icons.chat,
              const Color(0xFF3B82F6),
              () {
                context.push('/customer/chat/$orderId');
              },
            ),
            _buildQuickLink(
              context,
              'السجل',
              Icons.history,
              const Color(0xFF8B5CF6),
              () {
                context.push('/customer/history');
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickLink(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  void _showApprovalDialog(BuildContext context, int orderId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('الموافقة على العرض'),
        content: const Text('هل تؤكد موافقتك على هذا العرض؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(customerControllerProvider.notifier).approveQuotation(orderId);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
            child: const Text('الموافقة'),
          ),
        ],
      ),
    );
  }

  void _showDeliveryConfirmationDialog(BuildContext context, int orderId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد استلام السيارة'),
        content: const Text('هل تؤكد استلام سيارتك؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(customerControllerProvider.notifier).confirmDelivery(orderId);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B5CF6)),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }
}
