import 'package:equatable/equatable.dart';
import '../../domain/entities/signature_session.dart';

class VehicleInfoModel extends Equatable {
  final String make;
  final String model;
  final int year;
  final String color;
  final String plate;

  const VehicleInfoModel({
    required this.make,
    required this.model,
    required this.year,
    required this.color,
    required this.plate,
  });

  factory VehicleInfoModel.fromJson(Map<String, dynamic> json) {
    return VehicleInfoModel(
      make: json['make'] as String? ?? '',
      model: json['model'] as String? ?? '',
      year: json['year'] as int? ?? 0,
      color: json['color'] as String? ?? '',
      plate: json['plate'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'make': make,
      'model': model,
      'year': year,
      'color': color,
      'plate': plate,
    };
  }

  VehicleInfo toDomain() {
    return VehicleInfo(
      make: make,
      model: model,
      year: year,
      color: color,
      plate: plate,
    );
  }

  @override
  List<Object?> get props => [make, model, year, color, plate];
}

class SignatureSessionModel extends Equatable {
  final String token;
  final String mode;
  final String? quotationId;
  final String? workOrderId;
  final String customerName;
  final VehicleInfoModel? vehicleInfo;
  final String agreementText;
  final String expiresAt;
  final bool isUsed;

  const SignatureSessionModel({
    required this.token,
    required this.mode,
    this.quotationId,
    this.workOrderId,
    required this.customerName,
    this.vehicleInfo,
    required this.agreementText,
    required this.expiresAt,
    this.isUsed = false,
  });

  factory SignatureSessionModel.fromJson(Map<String, dynamic> json) {
    return SignatureSessionModel(
      token: json['token'] as String? ?? '',
      mode: json['mode'] as String? ?? 'quotation',
      quotationId: json['quotation_id'] as String?,
      workOrderId: json['work_order_id'] as String?,
      customerName: json['customer_name'] as String? ?? '',
      vehicleInfo: json['vehicle_info'] != null
          ? VehicleInfoModel.fromJson(json['vehicle_info'] as Map<String, dynamic>)
          : null,
      agreementText: json['agreement_text'] as String? ?? '',
      expiresAt: json['expires_at'] as String? ?? '',
      isUsed: json['is_used'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'mode': mode,
      'quotation_id': quotationId,
      'work_order_id': workOrderId,
      'customer_name': customerName,
      'vehicle_info': vehicleInfo?.toJson(),
      'agreement_text': agreementText,
      'expires_at': expiresAt,
      'is_used': isUsed,
    };
  }

  SignatureSession toDomain() {
    return SignatureSession(
      token: token,
      mode: SignatureMode.fromString(mode),
      quotationId: quotationId,
      workOrderId: workOrderId,
      customerName: customerName,
      vehicleInfo: vehicleInfo?.toDomain(),
      agreementText: agreementText,
      expiresAt: DateTime.parse(expiresAt),
      isUsed: isUsed,
    );
  }

  @override
  List<Object?> get props => [
        token,
        mode,
        quotationId,
        workOrderId,
        customerName,
        vehicleInfo,
        agreementText,
        expiresAt,
        isUsed,
      ];
}
