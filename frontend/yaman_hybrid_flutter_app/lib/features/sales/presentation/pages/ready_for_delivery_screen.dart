import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../sales/data/models/ready_for_delivery_model.dart';
import '../../../sales/presentation/providers/ready_for_delivery_controller.dart';
import '../../../sales/presentation/widgets/delivery_summary_widget.dart';
import '../../../sales/presentation/widgets/customer_notification_dialog.dart';

class ReadyForDeliveryScreen extends ConsumerStatefulWidget {
  final String workOrderId;

  const ReadyForDeliveryScreen({
    super.key,
    required this.workOrderId,
  });

  @override
  ConsumerState<ReadyForDeliveryScreen> createState() => _ReadyForDeliveryScreenState();
}

class _ReadyForDeliveryScreenState extends ConsumerState<ReadyForDeliveryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(readyForDeliveryControllerProvider.notifier).loadDeliveryDetails(widget.workOrderId);
    });
  }

  void _showNotificationDialog(ReadyForDeliveryData data) {
    showDialog(
      context: context,
      barrierDismissible: !ref.watch(readyForDeliveryControllerProvider).isNotifying,
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final state = ref.watch(readyForDeliveryControllerProvider);
            return CustomerNotificationDialog(
              customerName: data.customerName,
              customerPhone: data.customerPhone,
              customerEmail: data.customerEmail,
              isLoading: state.isNotifying,
              onCancel: () => Navigator.pop(context),
              onSend: (channel, message) async {
                await ref.read(readyForDeliveryControllerProvider.notifier).notifyCustomer(
                      workOrderId: widget.workOrderId,
                      channel: channel,
                      message: message,
                    );
                final ctx = context;
                await Future.delayed(const Duration(milliseconds: 500));
                if (mounted) {
                  final isNotified = ref.read(readyForDeliveryControllerProvider).isCustomerNotified;
                  if (isNotified) {
                    Navigator.pop(ctx); // ignore: use_build_context_synchronously
                  }
                }
              },
            );
          },
        );
      },
    );
  }

  void _proceedToDelivery() {
    context.push('/sales/delivery/${widget.workOrderId}');
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final state = ref.watch(readyForDeliveryControllerProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('جاهز للتسليم'),
          elevation: 2,
          centerTitle: true,
        ),
        body: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : state.error != null
                ? _buildErrorWidget(state.error!)
                : state.deliveryData == null
                    ? const Center(child: Text('لم يتم العثور على البيانات'))
                    : _buildContent(state, state.deliveryData!),
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.red),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(readyForDeliveryControllerProvider.notifier).loadDeliveryDetails(widget.workOrderId);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة محاولة'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(ReadyForDeliveryControllerState state, ReadyForDeliveryData data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderCard(data),
          const SizedBox(height: 24),
          _buildDeliveryStatusCard(data),
          const SizedBox(height: 24),
          DeliverySummaryWidget(deliveryData: data),
          const SizedBox(height: 24),
          _buildNotificationSection(state, data),
          const SizedBox(height: 24),
          _buildActionButtons(state, data),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(ReadyForDeliveryData data) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.customerName,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.phone, size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 8),
                          Text(
                            data.customerPhone,
                            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      if (data.customerEmail?.isNotEmpty ?? false) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.email, size: 16, color: Colors.grey[600]),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                data.customerEmail!,
                                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'طلب رقم:\n${data.workOrderId}',
                  textAlign: TextAlign.end,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Text(
              'السيارة',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${data.vehicleMake} ${data.vehicleModel}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    data.vehiclePlate,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.palette, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 6),
                Text(
                  '${data.vehicleColor} - ${data.vehicleYear}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryStatusCard(ReadyForDeliveryData data) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'حالة التسليم',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getStatusColor(data.deliveryStatus).withAlpha(26),
                border: Border.all(color: _getStatusColor(data.deliveryStatus)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    _getStatusIcon(data.deliveryStatus),
                    size: 16,
                    color: _getStatusColor(data.deliveryStatus),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    data.deliveryStatus.displayName,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _getStatusColor(data.deliveryStatus),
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

  Widget _buildNotificationSection(ReadyForDeliveryControllerState state, ReadyForDeliveryData data) {
    if (state.isCustomerNotified) {
      return Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        color: Colors.green[50],
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green[700]),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'تم إخطار العميل',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'تم إرسال الإخطار للعميل بنجاح',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'إخطار العميل',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'إرسال إخطار للعميل بأن السيارة جاهزة للاستلام',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: state.isNotifying ? null : () => _showNotificationDialog(data),
                icon: const Icon(Icons.notifications_active),
                label: state.isNotifying ? const Text('جاري الإرسال...') : const Text('إخطار العميل'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  disabledBackgroundColor: Colors.grey[400],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(ReadyForDeliveryControllerState state, ReadyForDeliveryData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!state.canProceedToDelivery)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              border: Border.all(color: Colors.orange[300]!),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Icon(Icons.info, color: Colors.orange[900], size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'يجب إخطار العميل قبل الانتقال إلى التسليم',
                    style: TextStyle(color: Colors.orange[900], fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        if (!state.canProceedToDelivery) const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: state.canProceedToDelivery ? _proceedToDelivery : null,
            icon: const Icon(Icons.check),
            label: const Text('الانتقال إلى تسليم السيارة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              disabledBackgroundColor: Colors.grey[400],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('عودة'),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(DeliveryStatus status) {
    return switch (status) {
      DeliveryStatus.ready => Colors.blue,
      DeliveryStatus.notified => Colors.orange,
      DeliveryStatus.delivered => Colors.green,
    };
  }

  IconData _getStatusIcon(DeliveryStatus status) {
    return switch (status) {
      DeliveryStatus.ready => Icons.hourglass_empty,
      DeliveryStatus.notified => Icons.notifications_active,
      DeliveryStatus.delivered => Icons.check_circle,
    };
  }
}
