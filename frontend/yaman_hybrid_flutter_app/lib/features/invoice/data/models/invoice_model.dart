import 'package:equatable/equatable.dart';
import '../../domain/entities/invoice.dart';

class InvoiceServiceModel extends Equatable {
  final String id;
  final String name;
  final double price;
  final int durationHours;
  final String assignedEngineer;
  final String status;

  const InvoiceServiceModel({
    required this.id,
    required this.name,
    required this.price,
    required this.durationHours,
    required this.assignedEngineer,
    required this.status,
  });

  factory InvoiceServiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceServiceModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      durationHours: json['duration_hours'] as int? ?? 0,
      assignedEngineer: json['assigned_engineer'] as String? ?? '',
      status: json['status'] as String? ?? 'completed',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'duration_hours': durationHours,
      'assigned_engineer': assignedEngineer,
      'status': status,
    };
  }

  InvoiceService toDomain() {
    return InvoiceService(
      id: id,
      name: name,
      price: price,
      durationHours: durationHours,
      assignedEngineer: assignedEngineer,
      status: status,
    );
  }

  @override
  List<Object?> get props => [id, name, price, durationHours, assignedEngineer, status];
}

class InvoicePartModel extends Equatable {
  final String id;
  final String name;
  final int quantity;
  final double unitPrice;

  const InvoicePartModel({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  factory InvoicePartModel.fromJson(Map<String, dynamic> json) {
    return InvoicePartModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 0,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'unit_price': unitPrice,
    };
  }

  InvoicePart toDomain() {
    return InvoicePart(
      id: id,
      name: name,
      quantity: quantity,
      unitPrice: unitPrice,
    );
  }

  @override
  List<Object?> get props => [id, name, quantity, unitPrice];
}

class PaymentEntryModel extends Equatable {
  final String id;
  final String date;
  final double amount;
  final String method;
  final String recordedBy;

  const PaymentEntryModel({
    required this.id,
    required this.date,
    required this.amount,
    required this.method,
    required this.recordedBy,
  });

  factory PaymentEntryModel.fromJson(Map<String, dynamic> json) {
    return PaymentEntryModel(
      id: json['id'] as String? ?? '',
      date: json['date'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      method: json['method'] as String? ?? 'cash',
      recordedBy: json['recorded_by'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'amount': amount,
      'method': method,
      'recorded_by': recordedBy,
    };
  }

  PaymentEntry toDomain() {
    return PaymentEntry(
      id: id,
      date: DateTime.parse(date),
      amount: amount,
      method: method,
      recordedBy: recordedBy,
    );
  }

  @override
  List<Object?> get props => [id, date, amount, method, recordedBy];
}

class CustomerInfoModel extends Equatable {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? address;

  const CustomerInfoModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.address,
  });

  factory CustomerInfoModel.fromJson(Map<String, dynamic> json) {
    return CustomerInfoModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String?,
      address: json['address'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
    };
  }

  CustomerInfo toDomain() {
    return CustomerInfo(
      id: id,
      name: name,
      phone: phone,
      email: email,
      address: address,
    );
  }

  @override
  List<Object?> get props => [id, name, phone, email, address];
}

class VehicleInfoModel extends Equatable {
  final String id;
  final String make;
  final String model;
  final int year;
  final String color;
  final String plate;

  const VehicleInfoModel({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.color,
    required this.plate,
  });

  factory VehicleInfoModel.fromJson(Map<String, dynamic> json) {
    return VehicleInfoModel(
      id: json['id'] as String? ?? '',
      make: json['make'] as String? ?? '',
      model: json['model'] as String? ?? '',
      year: json['year'] as int? ?? 0,
      color: json['color'] as String? ?? '',
      plate: json['plate'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'make': make,
      'model': model,
      'year': year,
      'color': color,
      'plate': plate,
    };
  }

  VehicleInfo toDomain() {
    return VehicleInfo(
      id: id,
      make: make,
      model: model,
      year: year,
      color: color,
      plate: plate,
    );
  }

  @override
  List<Object?> get props => [id, make, model, year, color, plate];
}

class InvoiceModel extends Equatable {
  final String id;
  final String workOrderId;
  final CustomerInfoModel customer;
  final VehicleInfoModel vehicle;
  final List<InvoiceServiceModel> services;
  final List<InvoicePartModel> parts;
  final double servicesTotal;
  final double partsTotal;
  final double? discountAmount;
  final double? discountPercentage;
  final double vatPercentage;
  final double vat;
  final double total;
  final double paidAmount;
  final List<PaymentEntryModel> paymentHistory;
  final String status;
  final String issueDate;
  final String dueDate;
  final String createdAt;

  const InvoiceModel({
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

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
      id: json['id'] as String? ?? '',
      workOrderId: json['work_order_id'] as String? ?? '',
      customer: CustomerInfoModel.fromJson(
        json['customer'] as Map<String, dynamic>? ?? {},
      ),
      vehicle: VehicleInfoModel.fromJson(
        json['vehicle'] as Map<String, dynamic>? ?? {},
      ),
      services: (json['services'] as List<dynamic>?)
              ?.map((e) => InvoiceServiceModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      parts: (json['parts'] as List<dynamic>?)
              ?.map((e) => InvoicePartModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      servicesTotal: (json['services_total'] as num?)?.toDouble() ?? 0.0,
      partsTotal: (json['parts_total'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble(),
      discountPercentage: (json['discount_percentage'] as num?)?.toDouble(),
      vatPercentage: (json['vat_percentage'] as num?)?.toDouble() ?? 15.0,
      vat: (json['vat'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
      paymentHistory: (json['payment_history'] as List<dynamic>?)
              ?.map((e) => PaymentEntryModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      status: json['status'] as String? ?? 'issued',
      issueDate: json['issue_date'] as String? ?? '',
      dueDate: json['due_date'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'work_order_id': workOrderId,
      'customer': customer.toJson(),
      'vehicle': vehicle.toJson(),
      'services': services.map((s) => s.toJson()).toList(),
      'parts': parts.map((p) => p.toJson()).toList(),
      'services_total': servicesTotal,
      'parts_total': partsTotal,
      'discount_amount': discountAmount,
      'discount_percentage': discountPercentage,
      'vat_percentage': vatPercentage,
      'vat': vat,
      'total': total,
      'paid_amount': paidAmount,
      'payment_history': paymentHistory.map((p) => p.toJson()).toList(),
      'status': status,
      'issue_date': issueDate,
      'due_date': dueDate,
      'created_at': createdAt,
    };
  }

  Invoice toDomain() {
    return Invoice(
      id: id,
      workOrderId: workOrderId,
      customer: customer.toDomain(),
      vehicle: vehicle.toDomain(),
      services: services.map((s) => s.toDomain()).toList(),
      parts: parts.map((p) => p.toDomain()).toList(),
      servicesTotal: servicesTotal,
      partsTotal: partsTotal,
      discountAmount: discountAmount,
      discountPercentage: discountPercentage,
      vatPercentage: vatPercentage,
      vat: vat,
      total: total,
      paidAmount: paidAmount,
      paymentHistory: paymentHistory.map((p) => p.toDomain()).toList(),
      status: InvoiceStatus.fromString(status),
      issueDate: DateTime.parse(issueDate),
      dueDate: DateTime.parse(dueDate),
      createdAt: DateTime.parse(createdAt),
    );
  }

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
