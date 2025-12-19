import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../sales/data/models/ready_for_delivery_model.dart';

class DeliverySummaryWidget extends ConsumerWidget {
  final ReadyForDeliveryData deliveryData;

  const DeliverySummaryWidget({
    super.key,
    required this.deliveryData,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _buildServicesSection(context),
        const SizedBox(height: 24),
        _buildInvoiceSection(context),
      ],
    );
  }

  Widget _buildServicesSection(BuildContext context) {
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
                  'الخدمات المنجزة',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${deliveryData.services.length} خدمة',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: deliveryData.services.length,
              separatorBuilder: (context, index) => const Divider(height: 16),
              itemBuilder: (context, index) {
                final service = deliveryData.services[index];
                return _buildServiceItem(service);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceItem(ReadyForDeliveryService service) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                service.name,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              if (service.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  service.description,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'د.إ${service.price.toStringAsFixed(2)}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Color(0xFF2E7D32),
          ),
        ),
      ],
    );
  }

  Widget _buildInvoiceSection(BuildContext context) {
    final invoice = deliveryData.invoice;
    final subtotal = invoice.servicesTotal + invoice.spareParts;
    final discountValue = invoice.discountAmount ?? 0.0;
    final total = invoice.total;
    final remaining = invoice.remainingAmount;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ملخص الفاتورة',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildInvoiceRow(
              'إجمالي الخدمات',
              'د.إ${invoice.servicesTotal.toStringAsFixed(2)}',
            ),
            _buildInvoiceRow(
              'قطع الغيار',
              'د.إ${invoice.spareParts.toStringAsFixed(2)}',
            ),
            _buildInvoiceRow(
              'الإجمالي الفرعي',
              'د.إ${subtotal.toStringAsFixed(2)}',
            ),
            if (discountValue > 0) ...[
              const Divider(height: 12),
              _buildInvoiceRow(
                'الخصم',
                '-د.إ${discountValue.toStringAsFixed(2)}',
                isDiscount: true,
              ),
            ],
            if (invoice.vat > 0) ...[
              _buildInvoiceRow(
                'ضريبة القيمة المضافة',
                'د.إ${invoice.vat.toStringAsFixed(2)}',
              ),
            ],
            const Divider(height: 16),
            _buildInvoiceRow(
              'الإجمالي',
              'د.إ${total.toStringAsFixed(2)}',
              isBold: true,
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(6),
              ),
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'المبلغ المدفوع',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      Text(
                        'د.إ${invoice.paidAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: Colors.grey[400],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'المتبقي',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      Text(
                        remaining > 0
                            ? 'د.إ${remaining.toStringAsFixed(2)}'
                            : 'مدفوع',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: remaining > 0
                              ? const Color(0xFFD32F2F)
                              : const Color(0xFF2E7D32),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceRow(String label, String value, {bool isBold = false, bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isBold ? 14 : 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isDiscount ? const Color(0xFFD32F2F) : Colors.black87,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 14 : 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isDiscount ? const Color(0xFFD32F2F) : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
