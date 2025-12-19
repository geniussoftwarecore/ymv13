import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../application/inspection_controller.dart';
import '../../application/inspection_state.dart';
import '../../domain/entities/inspection_entity.dart';

class DealConfirmationPage extends ConsumerStatefulWidget {
  final int inspectionId;

  const DealConfirmationPage({
    required this.inspectionId,
    super.key,
  });

  @override
  ConsumerState<DealConfirmationPage> createState() =>
      _DealConfirmationPageState();
}

class _DealConfirmationPageState extends ConsumerState<DealConfirmationPage> {
  bool _agreeToTerms = false;
  bool _isSigned = false;

  @override
  Widget build(BuildContext context) {
    final inspectionState = ref.watch(inspectionDetailProvider(widget.inspectionId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('تأكيد الصفقة'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/inspections'),
        ),
      ),
      body: inspectionState is InspectionDetailLoaded
          ? _buildDealContent(context, inspectionState.inspection)
          : const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildDealContent(BuildContext context, InspectionEntity inspection) {
    final totalPrice = 0.0;
    final totalTime = 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ملخص الفحص والصفقة',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildInfoRow(context, 'رقم الفحص', inspection.inspectionNumber ?? 'N/A'),
                  const Divider(),
                  _buildInfoRow(context, 'حالة الفحص', _getStatusLabel(inspection.status)),
                  const Divider(),
                  _buildInfoRow(context, 'تاريخ الفحص',
                      DateFormat('yyyy-MM-dd').format(inspection.createdAt)),
                  const Divider(),
                  Text(
                    'بيانات المركبة',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(context, 'الماركة والموديل',
                      '${inspection.vehicleMake ?? 'N/A'} ${inspection.vehicleModel ?? 'N/A'}'),
                  _buildInfoRow(context, 'سنة الصنع', inspection.vehicleYear?.toString() ?? 'N/A'),
                  _buildInfoRow(context, 'لوحة الترخيص', inspection.vehicleLicensePlate ?? 'N/A'),
                  _buildInfoRow(context, 'عدد الكيلومترات',
                      '${inspection.vehicleMileage ?? 0} كم'),
                  const Divider(),
                  if ((inspection.customerComplaint ?? '').isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'شكوى العميل',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(inspection.customerComplaint ?? ''),
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                      ],
                    ),
                  Text(
                    'الملاحظات والتوصيات',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      (inspection.observations ?? '').isNotEmpty
                          ? inspection.observations ?? ''
                          : 'لا توجد ملاحظات إضافية',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ملخص التسعير',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildPriceRow(context, 'الخدمات', totalPrice),
                  const Divider(),
                  _buildPriceRow(
                    context,
                    'الإجمالي',
                    totalPrice,
                    isTotal: true,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'الوقت المتوقع: $totalTime دقيقة',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          CheckboxListTile(
            value: _agreeToTerms,
            onChanged: (value) {
              setState(() {
                _agreeToTerms = value ?? false;
              });
            },
            title: const Text('أوافق على شروط الخدمة والتسعير'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          const SizedBox(height: 16),
          if (_agreeToTerms) ...[
            Text(
              'التوقيع الإلكتروني',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 120,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Stack(
                children: [
                  if (!_isSigned)
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.edit, size: 40, color: Colors.grey),
                          const SizedBox(height: 8),
                          Text(
                            'انقر للتوقيع',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    )
                  else
                    Center(
                      child: Text(
                        'تم التوقيع بنجاح',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _isSigned = !_isSigned;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSigned ? _submitDeal : null,
                icon: const Icon(Icons.check_circle),
                label: const Text(
                  'تحويل إلى أمر عمل',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.green,
                  disabledBackgroundColor: Colors.grey,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.go('/inspections'),
              icon: const Icon(Icons.close),
              label: const Text('إلغاء'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(BuildContext context, String label, double value,
      {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '${value.toStringAsFixed(2)} ريال',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.green : null,
            ),
          ),
        ],
      ),
    );
  }

  void _submitDeal() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم تحويل الفحص إلى أمر عمل بنجاح'),
        backgroundColor: Colors.green,
      ),
    );
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) context.go('/work-orders');
    });
  }

  String _getStatusLabel(InspectionStatus status) {
    switch (status) {
      case InspectionStatus.draft:
        return 'مسودة';
      case InspectionStatus.inProgress:
        return 'قيد المراجعة';
      case InspectionStatus.completed:
        return 'مكتمل';
      case InspectionStatus.convertedToWorkOrder:
        return 'محول إلى أمر عمل';
    }
  }
}
