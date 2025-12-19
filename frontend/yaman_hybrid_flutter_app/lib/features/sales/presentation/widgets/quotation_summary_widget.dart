import 'package:flutter/material.dart';
import '../../data/models/sales_review_model.dart';

class QuotationSummaryWidget extends StatefulWidget {
  final Quotation quotation;
  final Function(double?) onDiscountChanged;
  final Function(double) onVATChanged;

  const QuotationSummaryWidget({
    super.key,
    required this.quotation,
    required this.onDiscountChanged,
    required this.onVATChanged,
  });

  @override
  State<QuotationSummaryWidget> createState() => _QuotationSummaryWidgetState();
}

class _QuotationSummaryWidgetState extends State<QuotationSummaryWidget> {
  late TextEditingController _discountController;
  late TextEditingController _vatController;
  bool _isDiscountPercentage = false;

  @override
  void initState() {
    super.initState();
    _discountController = TextEditingController(
      text: widget.quotation.discountAmount?.toString() ?? '',
    );
    _vatController = TextEditingController(
      text: ((widget.quotation.vat / widget.quotation.subtotal) * 100)
          .toStringAsFixed(2),
    );
  }

  @override
  void didUpdateWidget(QuotationSummaryWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.quotation.id != widget.quotation.id) {
      _discountController.text =
          widget.quotation.discountAmount?.toString() ?? '';
      _vatController.text = ((widget.quotation.vat / widget.quotation.subtotal) * 100)
          .toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _discountController.dispose();
    _vatController.dispose();
    super.dispose();
  }

  void _handleDiscountChange(String value) {
    if (value.isEmpty) {
      widget.onDiscountChanged(null);
      return;
    }

    final discount = double.tryParse(value);
    if (discount != null && discount > 0) {
      if (_isDiscountPercentage) {
        widget.onDiscountChanged(discount);
      } else {
        widget.onDiscountChanged(discount);
      }
    }
  }

  void _handleVATChange(String value) {
    if (value.isEmpty) return;
    final vatPercentage = double.tryParse(value);
    if (vatPercentage != null && vatPercentage >= 0) {
      widget.onVATChanged(vatPercentage);
    }
  }

  double _calculateTotal() {
    final serviceTotal = widget.quotation.services.fold<double>(
      0.0,
      (sum, service) => sum + (service.finalPrice ?? 0.0),
    );

    final sparePartsTotal = widget.quotation.services.fold<double>(
      0.0,
      (sum, service) => sum + service.getTotalSpareParts(),
    );

    final subtotal = serviceTotal + sparePartsTotal;
    final discountAmount = widget.quotation.discountAmount ?? 0.0;
    final afterDiscount = subtotal - discountAmount;
    final vat = widget.quotation.vat;

    return afterDiscount + vat;
  }

  @override
  Widget build(BuildContext context) {
    final serviceTotal = widget.quotation.services.fold<double>(
      0.0,
      (sum, service) => sum + (service.finalPrice ?? 0.0),
    );

    final sparePartsTotal = widget.quotation.services.fold<double>(
      0.0,
      (sum, service) => sum + service.getTotalSpareParts(),
    );

    final subtotal = serviceTotal + sparePartsTotal;
    final discountAmount = widget.quotation.discountAmount ?? 0.0;
    final afterDiscount = subtotal - discountAmount;
    final vat = widget.quotation.vat;
    final total = _calculateTotal();

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ملخص العرض',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildSummaryRow(
              context,
              'مجموع الخدمات',
              '${serviceTotal.toStringAsFixed(2)} ريال',
              Colors.blue,
            ),
            const Divider(height: 16),
            _buildSummaryRow(
              context,
              'مجموع قطع الغيار',
              '${sparePartsTotal.toStringAsFixed(2)} ريال',
              Colors.green,
            ),
            const Divider(height: 16),
            _buildSummaryRow(
              context,
              'الإجمالي',
              '${subtotal.toStringAsFixed(2)} ريال',
              Colors.black,
              isBold: true,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _discountController,
                          decoration: InputDecoration(
                            labelText: 'الخصم ${_isDiscountPercentage ? '(%)' : '(ريال)'}',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.discount),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: _handleDiscountChange,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SegmentedButton<bool>(
                        onSelectionChanged: (selected) {
                          setState(() => _isDiscountPercentage = selected.first);
                        },
                        selected: {_isDiscountPercentage},
                        segments: const [
                          ButtonSegment(
                            value: false,
                            label: Text('مبلغ'),
                          ),
                          ButtonSegment(
                            value: true,
                            label: Text('%'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (discountAmount > 0) ...[
              _buildSummaryRow(
                context,
                'بعد الخصم',
                '${afterDiscount.toStringAsFixed(2)} ريال',
                Colors.orange,
              ),
              const Divider(height: 16),
            ],
            TextField(
              controller: _vatController,
              decoration: InputDecoration(
                labelText: 'الضريبة (%)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.percent),
              ),
              keyboardType: TextInputType.number,
              onChanged: _handleVATChange,
            ),
            const SizedBox(height: 8),
            if (vat > 0) ...[
              _buildSummaryRow(
                context,
                'قيمة الضريبة',
                '${vat.toStringAsFixed(2)} ريال',
                Colors.red,
              ),
              const Divider(height: 16),
            ],
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue[700]!, Colors.blue[500]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الإجمالي النهائي',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Colors.white,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${total.toStringAsFixed(2)} ريال',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                    ],
                  ),
                  Icon(
                    total > 0 ? Icons.check_circle : Icons.error,
                    color: total > 0 ? Colors.lightGreen : Colors.red,
                    size: 48,
                  ),
                ],
              ),
            ),
            if (total == 0)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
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
                          'يجب أن يكون الإجمالي أكبر من صفر قبل الإرسال',
                          style: TextStyle(color: Colors.red[700]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String value,
    Color color, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: color,
              ),
        ),
      ],
    );
  }
}
