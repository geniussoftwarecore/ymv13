import 'package:equatable/equatable.dart';

enum SignatureMode {
  quotation,
  delivery;

  String get displayName {
    return switch (this) {
      SignatureMode.quotation => 'Quotation Approval',
      SignatureMode.delivery => 'Delivery Confirmation',
    };
  }

  static SignatureMode fromString(String value) {
    return switch (value.toLowerCase()) {
      'quotation' => SignatureMode.quotation,
      'delivery' => SignatureMode.delivery,
      _ => SignatureMode.quotation,
    };
  }
}

class VehicleInfo extends Equatable {
  final String make;
  final String model;
  final int year;
  final String color;
  final String plate;

  const VehicleInfo({
    required this.make,
    required this.model,
    required this.year,
    required this.color,
    required this.plate,
  });

  String get displayName => '$year $make $model ($plate)';

  @override
  List<Object?> get props => [make, model, year, color, plate];
}

class SignatureSession extends Equatable {
  final String token;
  final SignatureMode mode;
  final String? quotationId;
  final String? workOrderId;
  final String customerName;
  final VehicleInfo? vehicleInfo;
  final String agreementText;
  final DateTime expiresAt;
  final bool isUsed;

  const SignatureSession({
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

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isValid => !isExpired && !isUsed;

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
