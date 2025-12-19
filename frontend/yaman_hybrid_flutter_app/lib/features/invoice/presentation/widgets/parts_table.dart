import 'package:flutter/material.dart';
import '../../domain/entities/invoice.dart';

class PartsTable extends StatelessWidget {
  final List<InvoicePart> parts;
  final double total;

  const PartsTable({
    super.key,
    required this.parts,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Spare Parts',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            if (parts.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'No spare parts',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ),
              )
            else if (isMobile)
              _buildMobilePartsList()
            else
              _buildDesktopPartsTable(),
            const Divider(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Parts Total',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    '${total.toStringAsFixed(2)} SAR',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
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

  Widget _buildDesktopPartsTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateColor.resolveWith(
          (states) => Colors.grey[100]!,
        ),
        columns: const [
          DataColumn(label: Text('Part Name')),
          DataColumn(label: Text('Quantity'), numeric: true),
          DataColumn(label: Text('Unit Price'), numeric: true),
          DataColumn(label: Text('Total'), numeric: true),
        ],
        rows: parts
            .map(
              (part) => DataRow(
                cells: [
                  DataCell(
                    SizedBox(
                      width: 200,
                      child: Text(part.name),
                    ),
                  ),
                  DataCell(
                    Text(part.quantity.toString()),
                  ),
                  DataCell(
                    Text('${part.unitPrice.toStringAsFixed(2)} SAR'),
                  ),
                  DataCell(
                    Text(
                      '${part.totalPrice.toStringAsFixed(2)} SAR',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildMobilePartsList() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: parts.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (context, index) {
        final part = parts[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      part.name,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  Text(
                    '${part.totalPrice.toStringAsFixed(2)} SAR',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.blue[700],
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Qty: ${part.quantity} × ${part.unitPrice.toStringAsFixed(2)} SAR',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }
}
