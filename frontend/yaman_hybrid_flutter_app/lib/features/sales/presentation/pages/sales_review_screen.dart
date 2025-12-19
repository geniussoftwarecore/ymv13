import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/sales_review_model.dart';
import '../providers/sales_review_controller.dart';
import '../providers/sales_review_provider.dart';
import '../widgets/quotation_summary_widget.dart';
import '../widgets/service_pricing_widget.dart';
import '../widgets/spare_part_editor.dart';

class SalesReviewScreen extends ConsumerStatefulWidget {
  final int inspectionId;

  const SalesReviewScreen({
    super.key,
    required this.inspectionId,
  });

  @override
  ConsumerState<SalesReviewScreen> createState() => _SalesReviewScreenState();
}

class _SalesReviewScreenState extends ConsumerState<SalesReviewScreen> {

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(salesReviewControllerProvider.notifier).loadInspection(
            inspectionId: widget.inspectionId,
          );
    });
  }

  void _showSparePartEditor({
    required String serviceId,
    SparePart? existingSparePart,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => SparePartEditor(
        existingSparePart: existingSparePart,
        onSave: (formData) async {
          await ref.read(salesReviewControllerProvider.notifier).addSparePart(
                serviceId: serviceId,
                name: formData.name,
                price: formData.price,
                quantity: formData.quantity,
                description: formData.description,
              );
        },
      ),
    );
  }

  void _showSendQuotationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إرسال العرض'),
        content: const Text('اختر طريقة الإرسال'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(context);
              await ref
                  .read(salesReviewControllerProvider.notifier)
                  .sendQuotation(DeliveryMethod.email);
              _showSuccessMessage('تم إرسال العرض عبر البريد الإلكتروني');
            },
            icon: const Icon(Icons.email),
            label: const Text('بريد إلكتروني'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(context);
              await ref
                  .read(salesReviewControllerProvider.notifier)
                  .sendQuotation(DeliveryMethod.whatsapp);
              _showSuccessMessage('تم إرسال العرض عبر واتس أب');
            },
            icon: const Icon(Icons.message),
            label: const Text('واتس أب'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    final state = ref.watch(salesReviewControllerProvider);
    final quotation = state.quotation;

    if (state.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('مراجعة الفحص')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text(state.error ?? 'حدث خطأ ما'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.read(salesReviewControllerProvider.notifier).clearError();
                  ref.read(salesReviewControllerProvider.notifier).loadInspection(
                        inspectionId: widget.inspectionId,
                      );
                },
                child: const Text('حاول مجدداً'),
              ),
            ],
          ),
        ),
      );
    }

    if (quotation == null) {
      return const Scaffold(
        body: Center(child: Text('لا توجد بيانات')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('مراجعة الفحص والعرض'),
        elevation: 2,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: _getStatusColor(quotation.status),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  quotation.status.displayName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildCustomerVehicleSection(context, quotation),
            _buildProblemsSection(context, quotation),
            _buildServicesPricingSection(context, state, quotation),
            QuotationSummaryWidget(
              quotation: quotation,
              onDiscountChanged: (discount) {
                ref.read(salesReviewControllerProvider.notifier).setDiscount(
                  discountAmount: discount,
                );
              },
              onVATChanged: (vat) {
                ref.read(salesReviewControllerProvider.notifier).setVAT(vat);
              },
            ),
            _buildSendQuotationSection(context, state, quotation),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerVehicleSection(
      BuildContext context, Quotation quotation) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.blue[50],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'معلومات العميل والمركبة',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow('الاسم', quotation.customerName),
                  _infoRow('الهاتف', quotation.customerPhone),
                  if (quotation.customerEmail != null)
                    _infoRow('البريد', quotation.customerEmail!),
                  if (quotation.status != QuotationStatus.draft)
                    _infoRow(
                      'الحالة',
                      quotation.status.displayName,
                      valueColor: _getStatusColor(quotation.status),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow('المركبة', quotation.vehicleInfo),
                  if (quotation.status == QuotationStatus.sent && quotation.sentAt != null)
                    _infoRow(
                      'تاريخ الإرسال',
                      _formatDate(quotation.sentAt!),
                    ),
                  if (quotation.status == QuotationStatus.approved && quotation.approvedAt != null)
                    _infoRow(
                      'تاريخ الموافقة',
                      _formatDate(quotation.approvedAt!),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProblemsSection(BuildContext context, Quotation quotation) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'المشاكل المسجلة',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            'الخدمات والإصلاحات المقترحة للمشاكل التالية:',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber[50],
              border: Border.all(color: Colors.amber[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.info, color: Colors.amber[700]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'يجب أن تحتوي كل خدمة على سعر نهائي قبل الإرسال',
                    style: TextStyle(color: Colors.amber[700], fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesPricingSection(
      BuildContext context, SalesReviewControllerState state, Quotation quotation) {
    final hasAllPrices = quotation.services.every((s) => s.finalPrice != null);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'تسعير الخدمات',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: hasAllPrices ? Colors.green[100] : Colors.orange[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      hasAllPrices ? Icons.check_circle : Icons.pending,
                      size: 16,
                      color: hasAllPrices ? Colors.green : Colors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      hasAllPrices
                          ? 'جاهز للإرسال'
                          : 'ينقص ${quotation.services.where((s) => s.finalPrice == null).length} سعر',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: hasAllPrices ? Colors.green : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...quotation.services.map((service) {
            return ServicePricingWidget(
              service: service,
              onPriceChanged: (price) {
                ref
                    .read(salesReviewControllerProvider.notifier)
                    .updateServicePrice(
                      serviceId: service.id,
                      finalPrice: price,
                    );
              },
              onAddSparePart: () {
                _showSparePartEditor(serviceId: service.id);
              },
              onDeleteSparePart: (sparePartId) {
                ref
                    .read(salesReviewControllerProvider.notifier)
                    .deleteSparePart(
                      serviceId: service.id,
                      sparePartId: sparePartId,
                    );
              },
              onEditSparePart: (sparePart) {
                _showSparePartEditor(
                  serviceId: service.id,
                  existingSparePart: sparePart,
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSendQuotationSection(
      BuildContext context, SalesReviewControllerState state, Quotation quotation) {
    final total = quotation.totalAmount;
    final canSend = quotation.services.every((s) => s.finalPrice != null) && total > 0;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'إرسال العرض',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          if (state.sendingError != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                border: Border.all(color: Colors.red),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.error, color: Colors.red),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state.sendingError ?? '',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
          if (state.sendingError != null) const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.pop(),
                  child: const Text('رجوع'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: canSend && !state.isSending
                      ? _showSendQuotationDialog
                      : null,
                  icon: state.isSending
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Icon(Icons.send),
                  label: Text(state.isSending ? 'جاري الإرسال...' : 'إرسال العرض'),
                ),
              ),
            ],
          ),
          if (!canSend) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                border: Border.all(color: Colors.red),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.red[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      quotation.services.any((s) => s.finalPrice == null)
                          ? 'يجب إضافة سعر لجميع الخدمات'
                          : 'يجب أن يكون الإجمالي أكبر من صفر',
                      style: TextStyle(color: Colors.red[700]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(QuotationStatus status) {
    return switch (status) {
      QuotationStatus.draft => Colors.grey,
      QuotationStatus.sent => Colors.blue,
      QuotationStatus.viewed => Colors.purple,
      QuotationStatus.approved => Colors.green,
      QuotationStatus.rejected => Colors.red,
      QuotationStatus.expired => Colors.orange,
    };
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
