import 'package:equatable/equatable.dart';
import '../../domain/entities/send_status_entity.dart';

class SendStatusModel extends Equatable {
  final String id;
  final String invoiceId;
  final String channel;
  final String result;
  final DateTime sentAt;
  final String? errorMessage;

  const SendStatusModel({
    required this.id,
    required this.invoiceId,
    required this.channel,
    required this.result,
    required this.sentAt,
    this.errorMessage,
  });

  SendStatus toEntity() {
    return SendStatus(
      id: id,
      invoiceId: invoiceId,
      channel: SendChannel.fromString(channel),
      result: SendResult.fromString(result),
      sentAt: sentAt,
      errorMessage: errorMessage,
    );
  }

  factory SendStatusModel.fromJson(Map<String, dynamic> json) {
    return SendStatusModel(
      id: json['id'] as String? ?? '',
      invoiceId: json['invoice_id'] as String? ?? '',
      channel: json['channel'] as String? ?? 'whatsapp',
      result: json['result'] as String? ?? 'pending',
      sentAt: json['sent_at'] != null
          ? DateTime.parse(json['sent_at'] as String)
          : DateTime.now(),
      errorMessage: json['error_message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'channel': channel,
      'result': result,
      'sent_at': sentAt.toIso8601String(),
      'error_message': errorMessage,
    };
  }

  @override
  List<Object?> get props => [
        id,
        invoiceId,
        channel,
        result,
        sentAt,
        errorMessage,
      ];
}
