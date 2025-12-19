import 'package:flutter/material.dart';

class DashboardFilters extends StatefulWidget {
  final Function(Map<String, String?> filters) onApplyFilters;

  const DashboardFilters({super.key, required this.onApplyFilters});

  @override
  State<DashboardFilters> createState() => _DashboardFiltersState();
}

class _DashboardFiltersState extends State<DashboardFilters> {
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  String? _selectedPaymentMethod;
  String? _selectedEngineer;
  String? _selectedService;

  final paymentMethods = ['Cash', 'POS', 'Bank Transfer'];
  final engineers = ['Engineer 1', 'Engineer 2', 'Engineer 3', 'Engineer 4'];
  final services = ['Service 1', 'Service 2', 'Service 3', 'Service 4'];

  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        controller.text = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  void _applyFilters() {
    widget.onApplyFilters({
      'startDate': _startDateController.text.isNotEmpty ? _startDateController.text : null,
      'endDate': _endDateController.text.isNotEmpty ? _endDateController.text : null,
      'paymentMethod': _selectedPaymentMethod,
      'engineerId': _selectedEngineer,
      'serviceType': _selectedService,
    });
  }

  void _clearFilters() {
    setState(() {
      _startDateController.clear();
      _endDateController.clear();
      _selectedPaymentMethod = null;
      _selectedEngineer = null;
      _selectedService = null;
    });
    _applyFilters();
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filters',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          if (isMobile) _buildMobileLayout(context) else _buildDesktopLayout(context),
          const SizedBox(height: 16),
          Row(
            children: [
              ElevatedButton(
                onPressed: _applyFilters,
                child: const Text('Apply Filters'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _clearFilters,
                child: const Text('Clear'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        SizedBox(
          width: 180,
          child: _buildDateField(
            'Start Date',
            _startDateController,
            context,
          ),
        ),
        SizedBox(
          width: 180,
          child: _buildDateField(
            'End Date',
            _endDateController,
            context,
          ),
        ),
        SizedBox(
          width: 180,
          child: _buildDropdownField(
            'Payment Method',
            _selectedPaymentMethod,
            paymentMethods,
            (value) {
              setState(() => _selectedPaymentMethod = value);
            },
          ),
        ),
        SizedBox(
          width: 180,
          child: _buildDropdownField(
            'Engineer',
            _selectedEngineer,
            engineers,
            (value) {
              setState(() => _selectedEngineer = value);
            },
          ),
        ),
        SizedBox(
          width: 180,
          child: _buildDropdownField(
            'Service',
            _selectedService,
            services,
            (value) {
              setState(() => _selectedService = value);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Column(
      children: [
        _buildDateField('Start Date', _startDateController, context),
        const SizedBox(height: 12),
        _buildDateField('End Date', _endDateController, context),
        const SizedBox(height: 12),
        _buildDropdownField(
          'Payment Method',
          _selectedPaymentMethod,
          paymentMethods,
          (value) {
            setState(() => _selectedPaymentMethod = value);
          },
        ),
        const SizedBox(height: 12),
        _buildDropdownField(
          'Engineer',
          _selectedEngineer,
          engineers,
          (value) {
            setState(() => _selectedEngineer = value);
          },
        ),
        const SizedBox(height: 12),
        _buildDropdownField(
          'Service',
          _selectedService,
          services,
          (value) {
            setState(() => _selectedService = value);
          },
        ),
      ],
    );
  }

  Widget _buildDateField(
    String label,
    TextEditingController controller,
    BuildContext context,
  ) {
    return TextField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        suffixIcon: IconButton(
          icon: const Icon(Icons.calendar_today),
          onPressed: () => _selectDate(context, controller),
        ),
      ),
    );
  }

  Widget _buildDropdownField(
    String label,
    String? value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      items: [
        DropdownMenuItem(
          value: null,
          child: Text('All $label'),
        ),
        ...items.map(
          (item) => DropdownMenuItem(
            value: item,
            child: Text(item),
          ),
        ),
      ],
      onChanged: onChanged,
    );
  }
}
