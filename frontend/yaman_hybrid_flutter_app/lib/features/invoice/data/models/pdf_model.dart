import 'package:equatable/equatable.dart';
import '../../domain/entities/pdf_file.dart';

class PdfFileModel extends Equatable {
  final String id;
  final String invoiceId;
  final String? downloadUrl;
  final String? thumbnailUrl;
  final String? viewUrl;
  final String status;
  final String? generatedAt;
  final String? lastModified;

  const PdfFileModel({
    required this.id,
    required this.invoiceId,
    this.downloadUrl,
    this.thumbnailUrl,
    this.viewUrl,
    required this.status,
    this.generatedAt,
    this.lastModified,
  });

  factory PdfFileModel.fromJson(Map<String, dynamic> json) {
    return PdfFileModel(
      id: json['id'] as String? ?? '',
      invoiceId: json['invoice_id'] as String? ?? '',
      downloadUrl: json['download_url'] as String?,
      thumbnailUrl: json['thumbnail_url'] as String?,
      viewUrl: json['view_url'] as String?,
      status: json['status'] as String? ?? 'up_to_date',
      generatedAt: json['generated_at'] as String?,
      lastModified: json['last_modified'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'download_url': downloadUrl,
      'thumbnail_url': thumbnailUrl,
      'view_url': viewUrl,
      'status': status,
      'generated_at': generatedAt,
      'last_modified': lastModified,
    };
  }

  PdfFile toDomain() {
    return PdfFile(
      id: id,
      invoiceId: invoiceId,
      downloadUrl: downloadUrl,
      thumbnailUrl: thumbnailUrl,
      viewUrl: viewUrl,
      status: PdfStatus.fromString(status),
      generatedAt: generatedAt != null ? DateTime.parse(generatedAt!) : null,
      lastModified: lastModified != null ? DateTime.parse(lastModified!) : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        invoiceId,
        downloadUrl,
        thumbnailUrl,
        viewUrl,
        status,
        generatedAt,
        lastModified,
      ];
}

class SendPdfRequestModel extends Equatable {
  final String invoiceId;
  final String method;
  final String recipient;

  const SendPdfRequestModel({
    required this.invoiceId,
    required this.method,
    required this.recipient,
  });

  factory SendPdfRequestModel.fromDomain(SendPdfRequest request) {
    return SendPdfRequestModel(
      invoiceId: request.invoiceId,
      method: request.method,
      recipient: request.recipient,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'method': method,
      'recipient': recipient,
    };
  }

  @override
  List<Object?> get props => [invoiceId, method, recipient];
}
