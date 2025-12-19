import 'package:equatable/equatable.dart';

enum SendChannel {
  whatsapp,
  email;

  String get displayName {
    return switch (this) {
      SendChannel.whatsapp => 'WhatsApp',
      SendChannel.email => 'Email',
    };
  }

  static SendChannel fromString(String value) {
    return switch (value.toLowerCase()) {
      'whatsapp' => SendChannel.whatsapp,
      'email' => SendChannel.email,
      _ => SendChannel.whatsapp,
    };
  }
}

enum SendResult {
  success,
  pending,
  failed;

  String get displayName {
    return switch (this) {
      SendResult.success => 'Sent Successfully',
      SendResult.pending => 'Pending',
      SendResult.failed => 'Failed',
    };
  }

  static SendResult fromString(String value) {
    return switch (value.toLowerCase()) {
      'success' => SendResult.success,
      'pending' => SendResult.pending,
      'failed' => SendResult.failed,
      _ => SendResult.pending,
    };
  }
}

class SendStatus extends Equatable {
  final String id;
  final String invoiceId;
  final SendChannel channel;
  final SendResult result;
  final DateTime sentAt;
  final String? errorMessage;

  const SendStatus({
    required this.id,
    required this.invoiceId,
    required this.channel,
    required this.result,
    required this.sentAt,
    this.errorMessage,
  });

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
