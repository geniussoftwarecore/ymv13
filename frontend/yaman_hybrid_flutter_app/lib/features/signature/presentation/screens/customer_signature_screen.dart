import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/signature_session.dart';
import '../controllers/customer_signature_controller.dart';
import '../widgets/customer_signature_pad_widget.dart';

class CustomerSignatureScreen extends ConsumerStatefulWidget {
  final String token;

  const CustomerSignatureScreen({
    super.key,
    required this.token,
  });

  @override
  ConsumerState<CustomerSignatureScreen> createState() => _CustomerSignatureScreenState();
}

class _CustomerSignatureScreenState extends ConsumerState<CustomerSignatureScreen> {
  late TextEditingController _nameController;
  GlobalKey<CustomerSignaturePadWidgetState>? _signaturePadKey;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _signaturePadKey = GlobalKey<CustomerSignaturePadWidgetState>();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(customerSignatureControllerProvider.notifier).fetchSession(widget.token);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _handleSignatureData(dynamic signatureData) {
    ref.read(customerSignatureControllerProvider.notifier).setSignatureData(signatureData);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signature captured successfully')),
    );
  }

  void _handleClearSignature() {
    ref.read(customerSignatureControllerProvider.notifier).clearSignature();
  }

  void _handleSubmit() async {
    await ref.read(customerSignatureControllerProvider.notifier).submitSignature();
    
    final state = ref.read(customerSignatureControllerProvider);
    if (state.isSuccess && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.successMessage ?? 'Signature submitted successfully'),
          backgroundColor: Colors.green,
        ),
      );
      
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(customerSignatureControllerProvider);
    final isMobile = MediaQuery.of(context).size.width < 600;

    return PopScope(
      canPop: !(state.isSubmitting || state.isLoading),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sign Document'),
          elevation: 0,
        ),
        body: state.isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : state.error != null && state.session == null
                ? _buildErrorState(state)
                : _buildFormState(state, isMobile),
      ),
    );
  }

  Widget _buildErrorState(CustomerSignatureControllerState state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Error',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.error ?? 'An error occurred',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormState(CustomerSignatureControllerState state, bool isMobile) {
    final session = state.session;
    if (session == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSessionHeader(session, context),
            const SizedBox(height: 24),
            _buildAgreementSection(session, context),
            const SizedBox(height: 24),
            _buildVehicleInfo(session, context),
            const SizedBox(height: 24),
            _buildSignaturePad(state),
            const SizedBox(height: 24),
            _buildNameInput(state),
            const SizedBox(height: 24),
            if (state.error != null && !state.isLoading)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[400]!),
                  ),
                  child: Text(
                    state.error!,
                    style: TextStyle(
                      color: Colors.red[900],
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            _buildActionButtons(state),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionHeader(SignatureSession session, BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: session.mode.displayName.contains('Quotation')
                        ? Colors.blue[100]
                        : Colors.green[100],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    session.mode.displayName.contains('Quotation')
                        ? Icons.description
                        : Icons.local_shipping,
                    color: session.mode.displayName.contains('Quotation')
                        ? Colors.blue
                        : Colors.green,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.mode.displayName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        'Customer: ${session.customerName}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.amber[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Expires: ${session.expiresAt.toString().split('.')[0]}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.amber[900],
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgreementSection(SignatureSession session, BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Agreement',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Container(
              constraints: const BoxConstraints(maxHeight: 150),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(6),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Text(
                  session.agreementText,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleInfo(SignatureSession session, BuildContext context) {
    final vehicleInfo = session.vehicleInfo;
    if (vehicleInfo == null) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Vehicle Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.directions_car, color: Colors.blue[700]),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vehicleInfo.displayName,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        '${vehicleInfo.color} • ${vehicleInfo.plate}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignaturePad(CustomerSignatureControllerState state) {
    return CustomerSignaturePadWidget(
      key: _signaturePadKey,
      onSignatureData: _handleSignatureData,
      onClear: _handleClearSignature,
      title: 'Please sign below',
    );
  }

  Widget _buildNameInput(CustomerSignatureControllerState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Full Name',
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          onChanged: (value) {
            ref.read(customerSignatureControllerProvider.notifier).setCustomerName(value);
          },
          decoration: InputDecoration(
            hintText: 'Enter your full name',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          enabled: !state.isSubmitting,
        ),
      ],
    );
  }

  Widget _buildActionButtons(CustomerSignatureControllerState state) {
    final isFormValid = state.isFormValid && !state.isSubmitting;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: state.isSubmitting ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: isFormValid ? _handleSubmit : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: state.isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Submit Signature',
                    style: TextStyle(color: Colors.white),
                  ),
          ),
        ),
      ],
    );
  }
}
