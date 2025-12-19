import 'package:equatable/equatable.dart';
import '../../domain/entities/payment.dart';

class PaymentModel extends Equatable {
  final String id;
  final String invoiceId;
  final double amount;
  final String method;
  final String? reference;
  final String? note;
  final String recordedBy;
  final String recordedAt;

  const PaymentModel({
    required this.id,
    required this.invoiceId,
    required this.amount,
    required this.method,
    this.reference,
    this.note,
    required this.recordedBy,
    required this.recordedAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] as String? ?? '',
      invoiceId: json['invoice_id'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      method: json['method'] as String? ?? 'cash',
      reference: json['reference'] as String?,
      note: json['note'] as String?,
      recordedBy: json['recorded_by'] as String? ?? '',
      recordedAt: json['recorded_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'amount': amount,
      'method': method,
      'reference': reference,
      'note': note,
      'recorded_by': recordedBy,
      'recorded_at': recordedAt,
    };
  }

  Payment toDomain() {
    return Payment(
      id: id,
      invoiceId: invoiceId,
      amount: amount,
      method: PaymentMethod.fromString(method),
      reference: reference,
      note: note,
      recordedBy: recordedBy,
      recordedAt: DateTime.parse(recordedAt),
    );
  }

  @override
  List<Object?> get props => [
        id,
        invoiceId,
        amount,
        method,
        reference,
        note,
        recordedBy,
        recordedAt,
      ];
}

class PaymentRequestModel extends Equatable {
  final String invoiceId;
  final double amount;
  final String method;
  final String? reference;
  final String? note;
  final String userId;

  const PaymentRequestModel({
    required this.invoiceId,
    required this.amount,
    required this.method,
    this.reference,
    this.note,
    required this.userId,
  });

  factory PaymentRequestModel.fromDomain(PaymentRequest request) {
    return PaymentRequestModel(
      invoiceId: request.invoiceId,
      amount: request.amount,
      method: request.method.name,
      reference: request.reference,
      note: request.note,
      userId: request.userId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'method': method,
      'reference': reference,
      'note': note,
      'user_id': userId,
    };
  }

  @override
  List<Object?> get props => [
        invoiceId,
        amount,
        method,
        reference,
        note,
        userId,
      ];
}
