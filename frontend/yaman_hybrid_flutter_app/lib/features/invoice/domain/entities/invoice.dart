import 'package:equatable/equatable.dart';

enum InvoiceStatus {
  draft,
  issued,
  paid,
  overdue,
  cancelled;

  String get displayName {
    return switch (this) {
      InvoiceStatus.draft => 'Draft',
      InvoiceStatus.issued => 'Issued',
      InvoiceStatus.paid => 'Paid',
      InvoiceStatus.overdue => 'Overdue',
      InvoiceStatus.cancelled => 'Cancelled',
    };
  }

  static InvoiceStatus fromString(String value) {
    return switch (value.toLowerCase()) {
      'draft' => InvoiceStatus.draft,
      'issued' => InvoiceStatus.issued,
      'paid' => InvoiceStatus.paid,
      'overdue' => InvoiceStatus.overdue,
      'cancelled' => InvoiceStatus.cancelled,
      _ => InvoiceStatus.draft,
    };
  }
}

class InvoiceService extends Equatable {
  final String id;
  final String name;
  final double price;
  final int durationHours;
  final String assignedEngineer;
  final String status;

  const InvoiceService({
    required this.id,
    required this.name,
    required this.price,
    required this.durationHours,
    required this.assignedEngineer,
    required this.status,
  });

  @override
  List<Object?> get props => [id, name, price, durationHours, assignedEngineer, status];
}

class InvoicePart extends Equatable {
  final String id;
  final String name;
  final int quantity;
  final double unitPrice;

  const InvoicePart({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  double get totalPrice => quantity * unitPrice;

  @override
  List<Object?> get props => [id, name, quantity, unitPrice];
}

class PaymentEntry extends Equatable {
  final String id;
  final DateTime date;
  final double amount;
  final String method;
  final String recordedBy;

  const PaymentEntry({
    required this.id,
    required this.date,
    required this.amount,
    required this.method,
    required this.recordedBy,
  });

  @override
  List<Object?> get props => [id, date, amount, method, recordedBy];
}

class CustomerInfo extends Equatable {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? address;

  const CustomerInfo({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.address,
  });

  @override
  List<Object?> get props => [id, name, phone, email, address];
}

class VehicleInfo extends Equatable {
  final String id;
  final String make;
  final String model;
  final int year;
  final String color;
  final String plate;

  const VehicleInfo({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.color,
    required this.plate,
  });

  String get displayName => '$year $make $model ($plate)';

  @override
  List<Object?> get props => [id, make, model, year, color, plate];
}

class Invoice extends Equatable {
  final String id;
  final String workOrderId;
  final CustomerInfo customer;
  final VehicleInfo vehicle;
  final List<InvoiceService> services;
  final List<InvoicePart> parts;
  final double servicesTotal;
  final double partsTotal;
  final double? discountAmount;
  final double? discountPercentage;
  final double vatPercentage;
  final double vat;
  final double total;
  final double paidAmount;
  final List<PaymentEntry> paymentHistory;
  final InvoiceStatus status;
  final DateTime issueDate;
  final DateTime dueDate;
  final DateTime createdAt;

  const Invoice({
    required this.id,
    required this.workOrderId,
    required this.customer,
    required this.vehicle,
    required this.services,
    required this.parts,
    required this.servicesTotal,
    required this.partsTotal,
    this.discountAmount,
    this.discountPercentage,
    required this.vatPercentage,
    required this.vat,
    required this.total,
    required this.paidAmount,
    required this.paymentHistory,
    required this.status,
    required this.issueDate,
    required this.dueDate,
    required this.createdAt,
  });

  double get remainingAmount => (total - paidAmount).clamp(0.0, double.infinity);
  bool get isPaidInFull => remainingAmount == 0.0;

  @override
  List<Object?> get props => [
        id,
        workOrderId,
        customer,
        vehicle,
        services,
        parts,
        servicesTotal,
        partsTotal,
        discountAmount,
        discountPercentage,
        vatPercentage,
        vat,
        total,
        paidAmount,
        paymentHistory,
        status,
        issueDate,
        dueDate,
        createdAt,
      ];
}
