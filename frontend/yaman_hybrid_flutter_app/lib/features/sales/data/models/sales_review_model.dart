import 'package:equatable/equatable.dart';

enum QuotationStatus {
  draft,
  sent,
  viewed,
  approved,
  rejected,
  expired;

  String get displayName {
    return switch (this) {
      QuotationStatus.draft => 'مسودة',
      QuotationStatus.sent => 'مرسلة',
      QuotationStatus.viewed => 'مشاهدة',
      QuotationStatus.approved => 'موافق عليها',
      QuotationStatus.rejected => 'مرفوضة',
      QuotationStatus.expired => 'منتهية الصلاحية',
    };
  }

  static QuotationStatus fromString(String value) {
    return switch (value.toLowerCase()) {
      'draft' => QuotationStatus.draft,
      'sent' => QuotationStatus.sent,
      'viewed' => QuotationStatus.viewed,
      'approved' => QuotationStatus.approved,
      'rejected' => QuotationStatus.rejected,
      'expired' => QuotationStatus.expired,
      _ => QuotationStatus.draft,
    };
  }
}

enum DeliveryMethod {
  email,
  whatsapp;

  String get displayName {
    return switch (this) {
      DeliveryMethod.email => 'البريد الإلكتروني',
      DeliveryMethod.whatsapp => 'واتس أب',
    };
  }
}

class SparePart extends Equatable {
  final String id;
  final String name;
  final String? description;
  final double price;
  final int quantity;
  final double totalPrice;

  const SparePart({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.quantity,
    required this.totalPrice,
  });

  factory SparePart.fromJson(Map<String, dynamic> json) {
    final price = (json['price'] as num?)?.toDouble() ?? 0.0;
    final quantity = json['quantity'] as int? ?? 1;

    return SparePart(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      price: price,
      quantity: quantity,
      totalPrice: price * quantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'quantity': quantity,
      'total_price': totalPrice,
    };
  }

  SparePart copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    int? quantity,
    double? totalPrice,
  }) {
    final newPrice = price ?? this.price;
    final newQuantity = quantity ?? this.quantity;
    final newTotal = totalPrice ?? (newPrice * newQuantity);

    return SparePart(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: newPrice,
      quantity: newQuantity,
      totalPrice: newTotal,
    );
  }

  @override
  List<Object?> get props => [id, name, description, price, quantity, totalPrice];
}

class QuotationService extends Equatable {
  final String id;
  final String serviceName;
  final String description;
  final String assignedEngineer;
  final int estimatedTimeMinutes;
  final double? finalPrice;
  final List<SparePart> spareParts;

  const QuotationService({
    required this.id,
    required this.serviceName,
    required this.description,
    required this.assignedEngineer,
    required this.estimatedTimeMinutes,
    this.finalPrice,
    this.spareParts = const [],
  });

  factory QuotationService.fromJson(Map<String, dynamic> json) {
    return QuotationService(
      id: json['id'] as String? ?? '',
      serviceName: json['service_name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      assignedEngineer: json['assigned_engineer'] as String? ?? '',
      estimatedTimeMinutes: json['estimated_time_minutes'] as int? ?? 0,
      finalPrice: (json['final_price'] as num?)?.toDouble(),
      spareParts: (json['spare_parts'] as List<dynamic>?)
              ?.map((e) => SparePart.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'service_name': serviceName,
      'description': description,
      'assigned_engineer': assignedEngineer,
      'estimated_time_minutes': estimatedTimeMinutes,
      'final_price': finalPrice,
      'spare_parts': spareParts.map((s) => s.toJson()).toList(),
    };
  }

  QuotationService copyWith({
    String? id,
    String? serviceName,
    String? description,
    String? assignedEngineer,
    int? estimatedTimeMinutes,
    double? finalPrice,
    List<SparePart>? spareParts,
  }) {
    return QuotationService(
      id: id ?? this.id,
      serviceName: serviceName ?? this.serviceName,
      description: description ?? this.description,
      assignedEngineer: assignedEngineer ?? this.assignedEngineer,
      estimatedTimeMinutes: estimatedTimeMinutes ?? this.estimatedTimeMinutes,
      finalPrice: finalPrice ?? this.finalPrice,
      spareParts: spareParts ?? this.spareParts,
    );
  }

  double getTotalSpareParts() {
    return spareParts.fold(0.0, (sum, part) => sum + part.totalPrice);
  }

  @override
  List<Object?> get props => [
        id,
        serviceName,
        description,
        assignedEngineer,
        estimatedTimeMinutes,
        finalPrice,
        spareParts,
      ];
}

class Quotation extends Equatable {
  final String id;
  final int inspectionId;
  final String quotationNumber;
  final int customerId;
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  final String vehicleInfo;
  final List<QuotationService> services;
  final double subtotal;
  final double? discountAmount;
  final double? discountPercentage;
  final double vat;
  final double totalAmount;
  final QuotationStatus status;
  final DateTime createdAt;
  final DateTime? sentAt;
  final DateTime? approvedAt;
  final DeliveryMethod? lastDeliveryMethod;

  const Quotation({
    required this.id,
    required this.inspectionId,
    required this.quotationNumber,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail,
    required this.vehicleInfo,
    required this.services,
    required this.subtotal,
    this.discountAmount,
    this.discountPercentage,
    required this.vat,
    required this.totalAmount,
    this.status = QuotationStatus.draft,
    required this.createdAt,
    this.sentAt,
    this.approvedAt,
    this.lastDeliveryMethod,
  });

  factory Quotation.fromJson(Map<String, dynamic> json) {
    return Quotation(
      id: json['id'] as String? ?? '',
      inspectionId: json['inspection_id'] as int? ?? 0,
      quotationNumber: json['quotation_number'] as String? ?? '',
      customerId: json['customer_id'] as int? ?? 0,
      customerName: json['customer_name'] as String? ?? '',
      customerPhone: json['customer_phone'] as String? ?? '',
      customerEmail: json['customer_email'] as String?,
      vehicleInfo: json['vehicle_info'] as String? ?? '',
      services: (json['services'] as List<dynamic>?)
              ?.map((e) => QuotationService.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble(),
      discountPercentage: (json['discount_percentage'] as num?)?.toDouble(),
      vat: (json['vat'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      status: QuotationStatus.fromString(json['status'] as String? ?? 'draft'),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      sentAt: json['sent_at'] != null ? DateTime.parse(json['sent_at'] as String) : null,
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'] as String)
          : null,
      lastDeliveryMethod: json['last_delivery_method'] != null
          ? DeliveryMethod.values.firstWhere(
              (m) => m.name == (json['last_delivery_method'] as String).toLowerCase(),
              orElse: () => DeliveryMethod.email,
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'inspection_id': inspectionId,
      'quotation_number': quotationNumber,
      'customer_id': customerId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_email': customerEmail,
      'vehicle_info': vehicleInfo,
      'services': services.map((s) => s.toJson()).toList(),
      'subtotal': subtotal,
      'discount_amount': discountAmount,
      'discount_percentage': discountPercentage,
      'vat': vat,
      'total_amount': totalAmount,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
      'sent_at': sentAt?.toIso8601String(),
      'approved_at': approvedAt?.toIso8601String(),
      'last_delivery_method': lastDeliveryMethod?.name,
    };
  }

  Quotation copyWith({
    String? id,
    int? inspectionId,
    String? quotationNumber,
    int? customerId,
    String? customerName,
    String? customerPhone,
    String? customerEmail,
    String? vehicleInfo,
    List<QuotationService>? services,
    double? subtotal,
    double? discountAmount,
    double? discountPercentage,
    double? vat,
    double? totalAmount,
    QuotationStatus? status,
    DateTime? createdAt,
    DateTime? sentAt,
    DateTime? approvedAt,
    DeliveryMethod? lastDeliveryMethod,
  }) {
    return Quotation(
      id: id ?? this.id,
      inspectionId: inspectionId ?? this.inspectionId,
      quotationNumber: quotationNumber ?? this.quotationNumber,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerEmail: customerEmail ?? this.customerEmail,
      vehicleInfo: vehicleInfo ?? this.vehicleInfo,
      services: services ?? this.services,
      subtotal: subtotal ?? this.subtotal,
      discountAmount: discountAmount ?? this.discountAmount,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      vat: vat ?? this.vat,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      sentAt: sentAt ?? this.sentAt,
      approvedAt: approvedAt ?? this.approvedAt,
      lastDeliveryMethod: lastDeliveryMethod ?? this.lastDeliveryMethod,
    );
  }

  @override
  List<Object?> get props => [
        id,
        inspectionId,
        quotationNumber,
        customerId,
        customerName,
        customerPhone,
        customerEmail,
        vehicleInfo,
        services,
        subtotal,
        discountAmount,
        discountPercentage,
        vat,
        totalAmount,
        status,
        createdAt,
        sentAt,
        approvedAt,
        lastDeliveryMethod,
      ];
}
