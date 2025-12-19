import 'package:flutter/material.dart';

class Service {
  final int id;
  final String name;
  final double estimatedPrice;
  final int estimatedTimeMinutes;
  
  Service({
    required this.id,
    required this.name,
    required this.estimatedPrice,
    required this.estimatedTimeMinutes,
  });
}

class MultiSelectServicesPicker extends StatefulWidget {
  final List<Service> availableServices;
  final List<int> selectedServiceIds;
  final Function(List<int>) onServiceSelectionChanged;

  const MultiSelectServicesPicker({
    required this.availableServices,
    required this.selectedServiceIds,
    required this.onServiceSelectionChanged,
    super.key,
  });

  @override
  State<MultiSelectServicesPicker> createState() =>
      _MultiSelectServicesPickerState();
}

class _MultiSelectServicesPickerState extends State<MultiSelectServicesPicker> {
  late List<int> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = List.from(widget.selectedServiceIds);
  }

  void _toggleService(int serviceId) {
    setState(() {
      if (_selectedIds.contains(serviceId)) {
        _selectedIds.remove(serviceId);
      } else {
        _selectedIds.add(serviceId);
      }
      widget.onServiceSelectionChanged(_selectedIds);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الخدمات المتاحة',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.availableServices.length,
          itemBuilder: (context, index) {
            final service = widget.availableServices[index];
            final isSelected = _selectedIds.contains(service.id);

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: CheckboxListTile(
                value: isSelected,
                onChanged: (value) => _toggleService(service.id),
                title: Text(service.name),
                subtitle: Text(
                  '${service.estimatedPrice.toStringAsFixed(2)} ريال • ${service.estimatedTimeMinutes} دقيقة',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                isThreeLine: false,
              ),
            );
          },
        ),
        if (_selectedIds.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الخدمات المختارة (${_selectedIds.length})',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'الإجمالي: ${widget.availableServices.where((s) => _selectedIds.contains(s.id)).fold<double>(0, (sum, s) => sum + s.estimatedPrice).toStringAsFixed(2)} ريال',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
