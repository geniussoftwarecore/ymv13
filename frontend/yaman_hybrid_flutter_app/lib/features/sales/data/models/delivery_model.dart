import 'package:equatable/equatable.dart';

enum PaymentMethod {
  cash,
  pos,
  bankTransfer;

  String get displayName {
    return switch (this) {
      PaymentMethod.cash => 'نقداً',
      PaymentMethod.pos => 'بطاقة (POS)',
      PaymentMethod.bankTransfer => 'تحويل بنكي',
    };
  }

  static PaymentMethod fromString(String value) {
    return switch (value.toLowerCase()) {
      'cash' => PaymentMethod.cash,
      'pos' => PaymentMethod.pos,
      'bank_transfer' => PaymentMethod.bankTransfer,
      _ => PaymentMethod.cash,
    };
  }
}

class PaymentRecord extends Equatable {
  final String id;
  final double amount;
  final PaymentMethod method;
  final DateTime recordedAt;
  final String? reference;

  const PaymentRecord({
    required this.id,
    required this.amount,
    required this.method,
    required this.recordedAt,
    this.reference,
  });

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    return PaymentRecord(
      id: json['id'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      method: PaymentMethod.fromString(json['method'] as String? ?? 'cash'),
      recordedAt: json['recorded_at'] != null
          ? DateTime.parse(json['recorded_at'] as String)
          : DateTime.now(),
      reference: json['reference'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'method': method.name,
      'recorded_at': recordedAt.toIso8601String(),
      'reference': reference,
    };
  }

  @override
  List<Object?> get props => [id, amount, method, recordedAt, reference];
}

class DeliveryService extends Equatable {
  final String id;
  final String name;
  final String description;
  final double price;

  const DeliveryService({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
  });

  factory DeliveryService.fromJson(Map<String, dynamic> json) {
    return DeliveryService(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
    };
  }

  @override
  List<Object?> get props => [id, name, description, price];
}

class DeliveryInvoiceData extends Equatable {
  final double servicesTotal;
  final double spareParts;
  final double? discountAmount;
  final double? discountPercentage;
  final double vat;
  final double total;
  final double paidAmount;
  final double remainingAmount;
  final List<PaymentRecord> payments;

  const DeliveryInvoiceData({
    required this.servicesTotal,
    required this.spareParts,
    this.discountAmount,
    this.discountPercentage,
    required this.vat,
    required this.total,
    required this.paidAmount,
    required this.remainingAmount,
    this.payments = const [],
  });

  factory DeliveryInvoiceData.fromJson(Map<String, dynamic> json) {
    return DeliveryInvoiceData(
      servicesTotal: (json['services_total'] as num?)?.toDouble() ?? 0.0,
      spareParts: (json['spare_parts'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble(),
      discountPercentage: (json['discount_percentage'] as num?)?.toDouble(),
      vat: (json['vat'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
      remainingAmount: (json['remaining_amount'] as num?)?.toDouble() ?? 0.0,
      payments: (json['payments'] as List<dynamic>?)
              ?.map((e) => PaymentRecord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'services_total': servicesTotal,
      'spare_parts': spareParts,
      'discount_amount': discountAmount,
      'discount_percentage': discountPercentage,
      'vat': vat,
      'total': total,
      'paid_amount': paidAmount,
      'remaining_amount': remainingAmount,
      'payments': payments.map((p) => p.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [
        servicesTotal,
        spareParts,
        discountAmount,
        discountPercentage,
        vat,
        total,
        paidAmount,
        remainingAmount,
        payments,
      ];
}

class DeliveryConfirmationData extends Equatable {
  final String workOrderId;
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  final String vehicleMake;
  final String vehicleModel;
  final int vehicleYear;
  final String vehicleColor;
  final String vehiclePlate;
  final List<DeliveryService> services;
  final DeliveryInvoiceData invoice;
  final bool hasSignature;
  final String? signaturePath;
  final DateTime createdAt;

  const DeliveryConfirmationData({
    required this.workOrderId,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail,
    required this.vehicleMake,
    required this.vehicleModel,
    required this.vehicleYear,
    required this.vehicleColor,
    required this.vehiclePlate,
    required this.services,
    required this.invoice,
    this.hasSignature = false,
    this.signaturePath,
    required this.createdAt,
  });

  factory DeliveryConfirmationData.fromJson(Map<String, dynamic> json) {
    return DeliveryConfirmationData(
      workOrderId: json['work_order_id'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      customerPhone: json['customer_phone'] as String? ?? '',
      customerEmail: json['customer_email'] as String?,
      vehicleMake: json['vehicle_make'] as String? ?? '',
      vehicleModel: json['vehicle_model'] as String? ?? '',
      vehicleYear: json['vehicle_year'] as int? ?? 0,
      vehicleColor: json['vehicle_color'] as String? ?? '',
      vehiclePlate: json['vehicle_plate'] as String? ?? '',
      services: (json['services'] as List<dynamic>?)
              ?.map((e) => DeliveryService.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      invoice: DeliveryInvoiceData.fromJson(json['invoice'] as Map<String, dynamic>? ?? {}),
      hasSignature: json['has_signature'] as bool? ?? false,
      signaturePath: json['signature_path'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'work_order_id': workOrderId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_email': customerEmail,
      'vehicle_make': vehicleMake,
      'vehicle_model': vehicleModel,
      'vehicle_year': vehicleYear,
      'vehicle_color': vehicleColor,
      'vehicle_plate': vehiclePlate,
      'services': services.map((s) => s.toJson()).toList(),
      'invoice': invoice.toJson(),
      'has_signature': hasSignature,
      'signature_path': signaturePath,
      'created_at': createdAt.toIso8601String(),
    };
  }

  DeliveryConfirmationData copyWith({
    String? workOrderId,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    String? vehicleMake,
    String? vehicleModel,
    int? vehicleYear,
    String? vehicleColor,
    String? vehiclePlate,
    List<DeliveryService>? services,
    DeliveryInvoiceData? invoice,
    bool? hasSignature,
    String? signaturePath,
    DateTime? createdAt,
  }) {
    return DeliveryConfirmationData(
      workOrderId: workOrderId ?? this.workOrderId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerEmail: customerEmail ?? this.customerEmail,
      vehicleMake: vehicleMake ?? this.vehicleMake,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleYear: vehicleYear ?? this.vehicleYear,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      services: services ?? this.services,
      invoice: invoice ?? this.invoice,
      hasSignature: hasSignature ?? this.hasSignature,
      signaturePath: signaturePath ?? this.signaturePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        workOrderId,
        customerName,
        customerPhone,
        customerEmail,
        vehicleMake,
        vehicleModel,
        vehicleYear,
        vehicleColor,
        vehiclePlate,
        services,
        invoice,
        hasSignature,
        signaturePath,
        createdAt,
      ];
}
