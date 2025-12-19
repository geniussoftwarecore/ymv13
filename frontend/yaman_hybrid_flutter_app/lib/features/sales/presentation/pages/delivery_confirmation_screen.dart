import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../sales/data/models/delivery_model.dart';
import '../../../sales/presentation/providers/delivery_controller.dart';
import '../../../sales/presentation/widgets/invoice_summary_widget.dart';
import '../../../sales/presentation/widgets/signature_pad_widget.dart';
import '../../../sales/presentation/widgets/payment_section_widget.dart';

class DeliveryConfirmationScreen extends ConsumerStatefulWidget {
  final String workOrderId;

  const DeliveryConfirmationScreen({
    super.key,
    required this.workOrderId,
  });

  @override
  ConsumerState<DeliveryConfirmationScreen> createState() => _DeliveryConfirmationScreenState();
}

class _DeliveryConfirmationScreenState extends ConsumerState<DeliveryConfirmationScreen> {
  late TextEditingController _deliveryNotesController;
  late GlobalKey<SignaturePadWidgetState> _signaturePadKey;

  @override
  void initState() {
    super.initState();
    _deliveryNotesController = TextEditingController();
    _signaturePadKey = GlobalKey<SignaturePadWidgetState>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(deliveryControllerProvider.notifier).loadDeliveryDetails(widget.workOrderId);
    });
  }

  @override
  void dispose() {
    _deliveryNotesController.dispose();
    super.dispose();
  }

  Future<void> _handlePaymentRecorded(double amount, PaymentMethod method, String? reference) async {
    await ref.read(deliveryControllerProvider.notifier).recordPayment(
          workOrderId: widget.workOrderId,
          amount: amount,
          method: method,
          reference: reference,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تسجيل الدفع بنجاح')),
      );
    }
  }

  Future<void> _handleSignatureCaptured() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ التوقيع بنجاح')),
    );
  }

  Future<void> _handleCloseWorkOrder() async {
    final state = ref.read(deliveryControllerProvider);

    if (!state.hasSignature) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى التوقيع قبل إغلاق الطلب')),
      );
      return;
    }

    if (state.currentRemaining > 0.01) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى استيفاء جميع المبالغ المستحقة')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد إغلاق الطلب'),
        content: const Text('هل تريد تأكيد إغلاق طلب العمل وإتمام التسليم؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(deliveryControllerProvider.notifier).closeWorkOrder(
                    workOrderId: widget.workOrderId,
                    deliveryNotes:
                        _deliveryNotesController.text.isNotEmpty ? _deliveryNotesController.text : null,
                  );

              if (mounted) {
                final ctx = context;
                ScaffoldMessenger.of(ctx).showSnackBar( // ignore: use_build_context_synchronously
                  const SnackBar(content: Text('تم إغلاق الطلب بنجاح')),
                );
                await Future.delayed(const Duration(milliseconds: 1500));
                if (mounted) {
                  ctx.pop(); // ignore: use_build_context_synchronously
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
            child: const Text('تأكيد', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final state = ref.watch(deliveryControllerProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تسليم السيارة'),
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
                ref.read(deliveryControllerProvider.notifier).loadDeliveryDetails(widget.workOrderId);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة محاولة'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(DeliveryControllerState state, DeliveryConfirmationData data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProgressSection(state),
          const SizedBox(height: 24),
          _buildHeaderCard(data),
          const SizedBox(height: 24),
          InvoiceSummaryWidget(
            invoice: data.invoice,
            services: data.services,
          ),
          const SizedBox(height: 24),
          if (state.currentRemaining > 0.01)
            PaymentSectionWidget(
              remainingAmount: state.currentRemaining,
              recordedPayments: state.recordedPayments,
              isLoading: state.isSaving,
              onPaymentRecorded: _handlePaymentRecorded,
            )
          else
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              color: Colors.green[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green[700], size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'تم الدفع بالكامل',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'تم استيفاء جميع المبالغ المستحقة',
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          SignaturePadWidget(
            key: _signaturePadKey,
            onSignatureCaptured: _handleSignatureCaptured,
            onSignatureData: (signatureData) async {
              await ref.read(deliveryControllerProvider.notifier).uploadSignature(
                    widget.workOrderId,
                    signatureData.toString(),
                  );
            },
          ),
          const SizedBox(height: 24),
          _buildDeliveryNotesSection(),
          const SizedBox(height: 24),
          _buildActionButtons(state),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildProgressSection(DeliveryControllerState state) {
    final steps = [
      ('الفحص', true),
      ('الخدمات', true),
      ('المراجعة', true),
      ('الدفع', state.isPaidInFull),
      ('التوقيع', state.hasSignature),
      ('الإغلاق', false),
    ];

    int completedSteps = steps.where((step) => step.$2).length;
    double progress = completedSteps / steps.length;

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
              children: [
                const Text(
                  'خطوات التسليم',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                Text(
                  '$completedSteps/${steps.length}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                  Color.lerp(Colors.orange, Colors.green, progress)!,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(DeliveryConfirmationData data) {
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

  Widget _buildDeliveryNotesSection() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ملاحظات التسليم',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _deliveryNotesController,
              maxLines: 3,
              minLines: 2,
              decoration: InputDecoration(
                hintText: 'أدخل أي ملاحظات إضافية (اختياري)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(DeliveryControllerState state) {
    final canClose = state.canCloseWorkOrder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!canClose)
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
                    state.currentRemaining > 0.01
                        ? 'يرجى استيفاء جميع المبالغ المستحقة'
                        : 'يرجى التوقيع قبل إغلاق الطلب',
                    style: TextStyle(color: Colors.orange[900], fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        if (!canClose) const SizedBox(height: 12),
        SizedBox(
          height: 50,
          child: ElevatedButton.icon(
            onPressed: (state.isClosing || !canClose) ? null : _handleCloseWorkOrder,
            icon: state.isClosing
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.check_circle),
            label: const Text('إغلاق الطلب وإتمام التسليم'),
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
}
