import 'package:equatable/equatable.dart';

enum DeliveryStatus {
  ready,
  notified,
  delivered;

  String get displayName {
    return switch (this) {
      DeliveryStatus.ready => 'جاهز للتسليم',
      DeliveryStatus.notified => 'تم إخطار العميل',
      DeliveryStatus.delivered => 'تم التسليم',
    };
  }

  static DeliveryStatus fromString(String value) {
    return switch (value.toLowerCase()) {
      'ready' => DeliveryStatus.ready,
      'notified' => DeliveryStatus.notified,
      'delivered' => DeliveryStatus.delivered,
      _ => DeliveryStatus.ready,
    };
  }
}

class ReadyForDeliveryService extends Equatable {
  final String id;
  final String name;
  final String description;
  final double price;

  const ReadyForDeliveryService({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
  });

  factory ReadyForDeliveryService.fromJson(Map<String, dynamic> json) {
    return ReadyForDeliveryService(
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

class InvoiceData extends Equatable {
  final double servicesTotal;
  final double spareParts;
  final double? discountAmount;
  final double? discountPercentage;
  final double vat;
  final double total;
  final double paidAmount;
  final double remainingAmount;

  const InvoiceData({
    required this.servicesTotal,
    required this.spareParts,
    this.discountAmount,
    this.discountPercentage,
    required this.vat,
    required this.total,
    required this.paidAmount,
    required this.remainingAmount,
  });

  factory InvoiceData.fromJson(Map<String, dynamic> json) {
    return InvoiceData(
      servicesTotal: (json['services_total'] as num?)?.toDouble() ?? 0.0,
      spareParts: (json['spare_parts'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble(),
      discountPercentage: (json['discount_percentage'] as num?)?.toDouble(),
      vat: (json['vat'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
      remainingAmount: (json['remaining_amount'] as num?)?.toDouble() ?? 0.0,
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
      ];
}

class ReadyForDeliveryData extends Equatable {
  final String workOrderId;
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  final String vehicleMake;
  final String vehicleModel;
  final int vehicleYear;
  final String vehicleColor;
  final String vehiclePlate;
  final List<ReadyForDeliveryService> services;
  final InvoiceData invoice;
  final DeliveryStatus deliveryStatus;
  final DateTime readyAt;

  const ReadyForDeliveryData({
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
    this.deliveryStatus = DeliveryStatus.ready,
    required this.readyAt,
  });

  factory ReadyForDeliveryData.fromJson(Map<String, dynamic> json) {
    return ReadyForDeliveryData(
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
              ?.map((e) => ReadyForDeliveryService.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      invoice: InvoiceData.fromJson(json['invoice'] as Map<String, dynamic>? ?? {}),
      deliveryStatus: DeliveryStatus.fromString(json['delivery_status'] as String? ?? 'ready'),
      readyAt: json['ready_at'] != null
          ? DateTime.parse(json['ready_at'] as String)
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
      'delivery_status': deliveryStatus.name,
      'ready_at': readyAt.toIso8601String(),
    };
  }

  ReadyForDeliveryData copyWith({
    String? workOrderId,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    String? vehicleMake,
    String? vehicleModel,
    int? vehicleYear,
    String? vehicleColor,
    String? vehiclePlate,
    List<ReadyForDeliveryService>? services,
    InvoiceData? invoice,
    DeliveryStatus? deliveryStatus,
    DateTime? readyAt,
  }) {
    return ReadyForDeliveryData(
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
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      readyAt: readyAt ?? this.readyAt,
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
        deliveryStatus,
        readyAt,
      ];
}
