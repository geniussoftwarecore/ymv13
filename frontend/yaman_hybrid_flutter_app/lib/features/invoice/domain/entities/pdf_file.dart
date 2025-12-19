import 'package:equatable/equatable.dart';

enum PdfStatus {
  upToDate,
  outdated;

  String get displayName {
    return switch (this) {
      PdfStatus.upToDate => 'Up-to-date',
      PdfStatus.outdated => 'Outdated',
    };
  }

  static PdfStatus fromString(String value) {
    return switch (value.toLowerCase()) {
      'up_to_date' || 'up-to-date' => PdfStatus.upToDate,
      'outdated' => PdfStatus.outdated,
      _ => PdfStatus.upToDate,
    };
  }
}

class PdfFile extends Equatable {
  final String id;
  final String invoiceId;
  final String? downloadUrl;
  final String? thumbnailUrl;
  final String? viewUrl;
  final PdfStatus status;
  final DateTime? generatedAt;
  final DateTime? lastModified;

  const PdfFile({
    required this.id,
    required this.invoiceId,
    this.downloadUrl,
    this.thumbnailUrl,
    this.viewUrl,
    required this.status,
    this.generatedAt,
    this.lastModified,
  });

  bool get isGenerated => downloadUrl != null;
  bool get isOutdated => status == PdfStatus.outdated;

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

class SendPdfRequest extends Equatable {
  final String invoiceId;
  final String method;
  final String recipient;

  const SendPdfRequest({
    required this.invoiceId,
    required this.method,
    required this.recipient,
  });

  @override
  List<Object?> get props => [invoiceId, method, recipient];
}
