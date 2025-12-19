import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/entities/invoice.dart';
import '../controllers/generate_pdf_controller.dart';
import '../widgets/pdf_preview_widget.dart';
import '../widgets/share_buttons_widget.dart';

class GeneratePdfScreen extends ConsumerStatefulWidget {
  final Invoice invoice;

  const GeneratePdfScreen({
    super.key,
    required this.invoice,
  });

  @override
  ConsumerState<GeneratePdfScreen> createState() => _GeneratePdfScreenState();
}

class _GeneratePdfScreenState extends ConsumerState<GeneratePdfScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(generatePdfControllerProvider.notifier).fetchPdf(widget.invoice.id);
    });
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open URL: $url')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(generatePdfControllerProvider);
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate Invoice PDF'),
        elevation: 0,
      ),
      body: state.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeaderCard(),
                    const SizedBox(height: 24),
                    if (state.error != null && !state.isGenerating)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red[100],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red[400]!),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Error',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: Colors.red[900],
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              state.error!,
                              style: TextStyle(color: Colors.red[900]),
                            ),
                          ],
                        ),
                      ),
                    if (state.error != null && !state.isGenerating)
                      const SizedBox(height: 24),
                    if (state.isSuccess && !state.isGenerating && !state.isSending)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green[400]!),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.green[700]),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                state.successMessage ?? 'Success',
                                style: TextStyle(color: Colors.green[700]),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (state.isSuccess && !state.isGenerating && !state.isSending)
                      const SizedBox(height: 24),
                    _buildGenerateButton(state),
                    const SizedBox(height: 24),
                    if (state.pdfFile != null && state.pdfFile!.isGenerated) ...[
                      PdfPreviewWidget(
                        pdfFile: state.pdfFile!,
                        onViewFullPdf: () {
                          if (state.pdfFile!.viewUrl != null) {
                            _launchUrl(state.pdfFile!.viewUrl!);
                          }
                        },
                        onDownload: () {
                          if (state.pdfFile!.downloadUrl != null) {
                            _launchUrl(state.pdfFile!.downloadUrl!);
                          }
                        },
                      ),
                      const SizedBox(height: 24),
                      ShareButtonsWidget(
                        customerPhone: widget.invoice.customer.phone,
                        customerEmail: widget.invoice.customer.email ?? '',
                        isLoading: state.isSending,
                        onShare: (method, recipient) {
                          ref.read(generatePdfControllerProvider.notifier).sendPdf(
                                invoiceId: widget.invoice.id,
                                method: method,
                                recipient: recipient,
                              );
                        },
                      ),
                    ] else if (state.pdfFile == null && !state.isGenerating)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.file_present,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No PDF generated yet',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Click the button above to generate the invoice PDF',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[500],
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Invoice #${widget.invoice.id}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Customer: ${widget.invoice.customer.name}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[700],
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Amount',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  '${widget.invoice.total.toStringAsFixed(2)} SAR',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenerateButton(GeneratePdfControllerState state) {
    return ElevatedButton.icon(
      onPressed: state.isGenerating ? null : () {
        ref.read(generatePdfControllerProvider.notifier).generatePdf(widget.invoice.id);
      },
      icon: state.isGenerating
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
            )
          : const Icon(Icons.picture_as_pdf),
      label: Text(state.isGenerating ? 'Generating PDF...' : 'Generate PDF'),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }
}
