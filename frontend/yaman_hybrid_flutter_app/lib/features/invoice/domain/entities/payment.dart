import 'package:equatable/equatable.dart';

enum PaymentMethod {
  cash,
  pos,
  bank;

  String get displayName {
    return switch (this) {
      PaymentMethod.cash => 'Cash',
      PaymentMethod.pos => 'POS / Card',
      PaymentMethod.bank => 'Bank Transfer',
    };
  }

  static PaymentMethod fromString(String value) {
    return switch (value.toLowerCase()) {
      'cash' => PaymentMethod.cash,
      'pos' => PaymentMethod.pos,
      'card' => PaymentMethod.pos,
      'bank' => PaymentMethod.bank,
      'bank_transfer' => PaymentMethod.bank,
      _ => PaymentMethod.cash,
    };
  }
}

class Payment extends Equatable {
  final String id;
  final String invoiceId;
  final double amount;
  final PaymentMethod method;
  final String? reference;
  final String? note;
  final String recordedBy;
  final DateTime recordedAt;

  const Payment({
    required this.id,
    required this.invoiceId,
    required this.amount,
    required this.method,
    this.reference,
    this.note,
    required this.recordedBy,
    required this.recordedAt,
  });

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

class PaymentRequest extends Equatable {
  final String invoiceId;
  final double amount;
  final PaymentMethod method;
  final String? reference;
  final String? note;
  final String userId;

  const PaymentRequest({
    required this.invoiceId,
    required this.amount,
    required this.method,
    this.reference,
    this.note,
    required this.userId,
  });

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
